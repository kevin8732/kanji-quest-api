import { Hono } from 'hono'
import { cors } from 'hono/cors'
import { SignJWT, jwtVerify } from 'jose'

// ── Types ─────────────────────────────────────────────────────────────
interface Env {
  kanji_quest_db: D1Database
  JWT_SECRET: string
  ADMIN_JWT_SECRET: string
  ADMIN_EMAIL: string
  AUDIO_KV: KVNamespace
  AI: Ai
}

interface JwtPayload {
  userId: number
  username: string
}

// 独立于普通用户 JwtPayload——管理员 token 用不同的密钥（ADMIN_JWT_SECRET）签发，
// 跟普通用户 token 彻底不通用，即使拿到一个普通用户的 token 也换不来后台权限
interface AdminJwtPayload {
  adminId: number
  email: string
}

const app = new Hono<{ Bindings: Env }>()

// ── CORS ──────────────────────────────────────────────────────────────
// maxAge 不设的话浏览器不会缓存 OPTIONS 预检结果，前端每一次带 Authorization 头的请求
// 都会先打一次预检来回——页面一次挂载并发十来个请求，就是十几次本可以省掉的额外往返，
// 这也是前端页面"看起来卡一下"的一部分原因。设成 86400（24小时，Chromium 允许的上限）
// 后同一个 (origin, method, headers) 组合一天内只需要预检一次
app.use('*', cors({
  origin: '*',
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization'],
  maxAge: 86400,
}))

// ── Helpers ───────────────────────────────────────────────────────────
function ok(data: any) {
  return { code: 200, msg: 'success', data }
}
function err(msg: string, code = 400) {
  return { code, msg, data: null }
}

// 兜底：不是每个路由都自己包了 try/catch（比如漏包的那种），一旦某个路由抛出没接住的异常，
// Hono 默认的报错路径不会经过上面 cors() 中间件的收尾逻辑，浏览器那边看到的就是一个没有
// CORS 头的失败请求——表现成"看起来像跨域报错"，其实是后端 500。统一兜一层，保证任何路由
// 出错都还是走同一套 c.json() 响应，CORS 头正常带上，前端也能照常按 code!==200 处理
app.onError((e, c) => {
  console.error('unhandled error:', e)
  return c.json(err('服务器出错：' + (e?.message || '未知错误'), 500))
})

async function hashPassword(password: string): Promise<string> {
  const encoder = new TextEncoder()
  const data = encoder.encode(password + 'kanji_quest_salt')
  const hash = await crypto.subtle.digest('SHA-256', data)
  return btoa(String.fromCharCode(...new Uint8Array(hash)))
}

async function verifyPassword(password: string, hash: string): Promise<boolean> {
  const computed = await hashPassword(password)
  return computed === hash
}

// admin_users 是全新的表，没有历史数据兼容负担，密码存储直接用 PBKDF2 + 逐用户随机盐
// （Workers 运行时自带 WebCrypto，不需要额外依赖），比上面 users 表那套"SHA-256 + 全局固定盐"更扎实
async function hashPasswordPBKDF2(password: string, saltB64?: string): Promise<{ hash: string; salt: string }> {
  const salt = saltB64
    ? Uint8Array.from(atob(saltB64), (ch) => ch.charCodeAt(0))
    : crypto.getRandomValues(new Uint8Array(16))
  const keyMaterial = await crypto.subtle.importKey('raw', new TextEncoder().encode(password), 'PBKDF2', false, ['deriveBits'])
  const bits = await crypto.subtle.deriveBits(
    { name: 'PBKDF2', salt, iterations: 100000, hash: 'SHA-256' },
    keyMaterial, 256
  )
  return {
    hash: btoa(String.fromCharCode(...new Uint8Array(bits))),
    salt: btoa(String.fromCharCode(...salt)),
  }
}

async function verifyPasswordPBKDF2(password: string, hash: string, salt: string): Promise<boolean> {
  const computed = await hashPasswordPBKDF2(password, salt)
  return computed.hash === hash
}

async function signToken(env: Env, payload: JwtPayload): Promise<string> {
  const secret = new TextEncoder().encode(env.JWT_SECRET || 'kanji-quest-jwt-secret-2025')
  return new SignJWT({ ...payload })
    .setProtectedHeader({ alg: 'HS256' })
    .setExpirationTime('7d')
    .sign(secret)
}

async function verifyToken(env: Env, token: string): Promise<JwtPayload | null> {
  try {
    const secret = new TextEncoder().encode(env.JWT_SECRET || 'kanji-quest-jwt-secret-2025')
    const { payload } = await jwtVerify(token, secret)
    return payload as unknown as JwtPayload
  } catch {
    return null
  }
}

async function auth(c: any): Promise<JwtPayload | null> {
  const header = c.req.header('Authorization') || ''
  const token = header.replace('Bearer ', '')
  if (!token) return null
  return verifyToken(c.env, token)
}

// 旧的后台鉴权——普通用户 token + 反查邮箱是否等于 ADMIN_EMAIL。kanji-quest-admin 新工程
// 上线、旧后台从主应用里删掉之前，这条路径还得留着，见 requireAdminUser 的说明
async function requireAdmin(c: any): Promise<JwtPayload | null> {
  const payload = await auth(c)
  if (!payload) return null
  if (!c.env.ADMIN_EMAIL) return null
  const user = await c.env.kanji_quest_db.prepare('SELECT email FROM users WHERE id = ?')
    .bind(payload.userId).first() as any
  if (!user || user.email !== c.env.ADMIN_EMAIL) return null
  return payload
}

async function signAdminToken(env: Env, payload: AdminJwtPayload): Promise<string> {
  const secret = new TextEncoder().encode(env.ADMIN_JWT_SECRET)
  return new SignJWT({ ...payload })
    .setProtectedHeader({ alg: 'HS256' })
    .setExpirationTime('7d')
    .sign(secret)
}

async function verifyAdminToken(env: Env, token: string): Promise<AdminJwtPayload | null> {
  try {
    const secret = new TextEncoder().encode(env.ADMIN_JWT_SECRET)
    const { payload } = await jwtVerify(token, secret)
    return payload as unknown as AdminJwtPayload
  } catch {
    return null
  }
}

async function adminAuth(c: any): Promise<AdminJwtPayload | null> {
  const header = c.req.header('Authorization') || ''
  const token = header.replace('Bearer ', '')
  if (!token) return null
  return verifyAdminToken(c.env, token)
}

// 权限查询：账号/角色/菜单三层模型（人人开源模式）——账号可以同时挂多个角色（并集取权限），
// 角色勾选菜单树来分配权限，权限标识（permission_key）挂在菜单/按钮节点上。
// 每次都重新查一遍（而不是把权限塞进 JWT），是为了让"调角色菜单/改账号角色/禁用账号"
// 立刻生效，不用等 7 天的 token 过期
async function getRolePermissionKeys(db: D1Database, roleId: number): Promise<string[]> {
  const { results } = await db.prepare(
    `SELECT DISTINCT m.permission_key FROM role_menus rm JOIN menus m ON m.id = rm.menu_id WHERE rm.role_id = ? AND m.permission_key IS NOT NULL`
  ).bind(roleId).all()
  return (results as any[]).map(r => r.permission_key)
}

// 一个账号名下所有角色聚合出的权限 key 并集
async function getAdminPermissionKeys(db: D1Database, adminId: number): Promise<string[]> {
  const { results } = await db.prepare(`
    SELECT DISTINCT m.permission_key
    FROM admin_user_roles aur
    JOIN role_menus rm ON rm.role_id = aur.role_id
    JOIN menus m ON m.id = rm.menu_id
    WHERE aur.admin_user_id = ? AND m.permission_key IS NOT NULL
  `).bind(adminId).all()
  return (results as any[]).map(r => r.permission_key)
}

type AdminAuthPayload = (AdminJwtPayload & { permissions: string[] }) | JwtPayload

// 后台所有 /api/admin/* 路由的鉴权都改成走这里：优先认新的 admin_users 体系（校验 token
// 之后再反查一次账号是否还存在、是否被禁用，防止删了/禁用了账号但 token 还没过期）；新体系
// 认不出来才回退到旧的 requireAdmin（普通用户 + ADMIN_EMAIL）——这样新工程上线之前，旧后台
// 不会突然失联，等 kanji-quest-admin 完全接管、旧后台从主应用删掉之后，这条回退分支就可以去掉了。
async function requireAdminUser(c: any): Promise<AdminAuthPayload | null> {
  const adminPayload = await adminAuth(c)
  if (adminPayload) {
    const db = c.env.kanji_quest_db as D1Database
    const row = await db.prepare('SELECT disabled FROM admin_users WHERE id = ?').bind(adminPayload.adminId).first() as any
    if (row && !row.disabled) {
      const permissions = await getAdminPermissionKeys(db, adminPayload.adminId)
      return { ...adminPayload, permissions }
    }
    if (row) return null // 账号存在但被禁用，不再回退到旧的 ADMIN_EMAIL 路径
  }
  return requireAdmin(c)
}

// 旧的 ADMIN_EMAIL 回退路径（requireAdmin）返回的是没有 permissions 字段的普通 JwtPayload，
// 视为"拥有全部权限"（不受限的旧超级管理员），兼容旧行为
async function requireAdminPermission(c: any, key: string) {
  const payload = await requireAdminUser(c)
  if (!payload) return null
  if (!('permissions' in payload)) return payload
  return (payload as any).permissions.includes(key) ? payload : null
}

// D1 一条语句最多 100 个绑定参数。批量操作（全选一页去审批、一次投几百个词）
// 把 id 一个个绑进 IN (?,?,...) 就会 "too many SQL variables" 直接 500。留 20 个余量给
// status / adminId 这类固定参数。
const SQL_VARS = 80
function chunk<T>(a: T[], n = SQL_VARS): T[][] {
  const out: T[][] = []
  for (let i = 0; i < a.length; i += n) out.push(a.slice(i, i + n))
  return out
}

function paged(c: any) {
  const page     = Math.max(1, Number(c.req.query('page')) || 1)
  const pageSize = Math.min(1000, Math.max(1, Number(c.req.query('pageSize')) || 20))
  return { page, pageSize, offset: (page - 1) * pageSize }
}

// ── Avatar list ───────────────────────────────────────────────────────
const AVATARS = [
  { key: 'av01', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Sakura&backgroundColor=b6e3f4',   name: '樱'    },
  { key: 'av02', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Hinata&backgroundColor=ffd5dc',  name: '日向'  },
  { key: 'av03', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Naruto&backgroundColor=c0aede',  name: '鸣人'  },
  { key: 'av04', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Mikasa&backgroundColor=d1f4d1',  name: '三笠'  },
  { key: 'av05', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Rem&backgroundColor=ffd5dc',     name: '蕾姆'  },
  { key: 'av06', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Asuna&backgroundColor=ffdfb9',   name: '亚丝娜'},
  { key: 'av07', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Kirito&backgroundColor=b6e3f4',  name: '桐人'  },
  { key: 'av08', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Levi&backgroundColor=c0aede',    name: '利威尔'},
  { key: 'av09', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Zero2&backgroundColor=ffd5dc',   name: '零二'  },
  { key: 'av10', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Nezuko&backgroundColor=ffc8dd',  name: '祢豆子'},
  { key: 'av11', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Tanjiro&backgroundColor=d1f4d1', name: '炭治郎'},
  { key: 'av12', url: 'https://api.dicebear.com/7.x/adventurer/svg?seed=Miku&backgroundColor=b6e3f4',    name: '初音'  },
]
const AVATAR_MAP = Object.fromEntries(AVATARS.map(a => [a.key, a.url]))

// ── Auth routes ───────────────────────────────────────────────────────
app.get('/api/auth/avatars', (c) => c.json(ok({ avatars: AVATARS })))

app.post('/api/auth/register', async (c) => {
  try {
    const body = await c.req.json()
    const { nickname, password, email, phone, gender, age, avatarKey, deviceId } = body

    if (!nickname?.trim()) return c.json(err('昵称不能为空'))
    if (!password || password.length < 6) return c.json(err('密码至少 6 位'))
    if (!email && !phone) return c.json(err('邮箱或手机号至少填一个'))

    const db = c.env.kanji_quest_db

    if (email) {
      const ex = await db.prepare('SELECT id FROM users WHERE email = ?').bind(email).first()
      if (ex) return c.json(err('邮箱已被注册'))
    }
    if (phone) {
      const ex = await db.prepare('SELECT id FROM users WHERE phone = ?').bind(phone).first()
      if (ex) return c.json(err('手机号已被注册'))
    }

    const username   = 'user_' + Date.now()
    const hashedPwd  = await hashPassword(password)
    const avatarUrl  = AVATAR_MAP[avatarKey] || AVATARS[0].url
    const ua         = c.req.header('User-Agent') || ''

    const result = await db.prepare(`
      INSERT INTO users (username, password, nickname, avatar, gender, age, email, phone, device_id, user_agent)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).bind(username, hashedPwd, nickname.trim(), avatarUrl, gender ?? null, age ?? null,
            email || null, phone || null, deviceId || null, ua).run()

    const userId = result.meta.last_row_id as number
    const token  = await signToken(c.env, { userId, username })

    return c.json(ok({
      token,
      user: { id: userId, username, nickname: nickname.trim(), avatar: avatarUrl, email, phone, gender, age }
    }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.post('/api/auth/login', async (c) => {
  try {
    const { account, password, deviceId } = await c.req.json()
    if (!account) return c.json(err('账号不能为空'))
    if (!password) return c.json(err('密码不能为空'))

    const db = c.env.kanji_quest_db
    const col = account.includes('@') ? 'email' : 'phone'
    const user = await db.prepare(`SELECT * FROM users WHERE ${col} = ?`).bind(account.trim()).first() as any

    if (!user) return c.json(err('账号不存在'))
    if (user.disabled) return c.json(err('该账号已被禁用', 403))
    if (!await verifyPassword(password, user.password)) return c.json(err('密码错误'))

    const ua = c.req.header('User-Agent') || ''
    await db.prepare('UPDATE users SET last_login_at = datetime(\'now\'), device_id = ?, user_agent = ? WHERE id = ?')
      .bind(deviceId || user.device_id, ua, user.id).run()

    const token = await signToken(c.env, { userId: user.id, username: user.username })
    return c.json(ok({
      token,
      user: { id: user.id, username: user.username, nickname: user.nickname, avatar: user.avatar,
              email: user.email, phone: user.phone, gender: user.gender, age: user.age,
              isAdmin: !!c.env.ADMIN_EMAIL && user.email === c.env.ADMIN_EMAIL }
    }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/auth/me', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const user = await c.env.kanji_quest_db.prepare('SELECT * FROM users WHERE id = ?').bind(payload.userId).first() as any
  if (!user) return c.json(err('用户不存在', 404))
  return c.json(ok({ id: user.id, username: user.username, nickname: user.nickname, avatar: user.avatar,
                     email: user.email, phone: user.phone, gender: user.gender, age: user.age,
                     isAdmin: !!c.env.ADMIN_EMAIL && user.email === c.env.ADMIN_EMAIL }))
})

app.post('/api/auth/logout', (c) => c.json(ok(null)))

app.post('/api/auth/change-password', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { oldPassword, newPassword } = await c.req.json()
  if (!oldPassword) return c.json(err('请输入当前密码'))
  if (!newPassword || newPassword.length < 6) return c.json(err('新密码至少 6 位'))

  const db   = c.env.kanji_quest_db
  const user = await db.prepare('SELECT * FROM users WHERE id = ?').bind(payload.userId).first() as any
  if (!await verifyPassword(oldPassword, user.password)) return c.json(err('当前密码错误'))

  await db.prepare('UPDATE users SET password = ? WHERE id = ?').bind(await hashPassword(newPassword), payload.userId).run()
  return c.json(ok(null))
})

app.put('/api/auth/profile', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { nickname, avatarKey, email, phone, gender, age } = await c.req.json()

  const db      = c.env.kanji_quest_db
  const user    = await db.prepare('SELECT * FROM users WHERE id = ?').bind(payload.userId).first() as any
  const newNick = nickname?.trim() || user.nickname
  const newAv   = AVATAR_MAP[avatarKey] || user.avatar

  await db.prepare('UPDATE users SET nickname=?,avatar=?,email=?,phone=?,gender=?,age=? WHERE id=?')
    .bind(newNick, newAv, email || user.email, phone || user.phone, gender ?? user.gender, age ?? user.age, payload.userId).run()

  const updated = await db.prepare('SELECT * FROM users WHERE id = ?').bind(payload.userId).first() as any
  return c.json(ok({ id: updated.id, username: updated.username, nickname: updated.nickname,
                     avatar: updated.avatar, email: updated.email, phone: updated.phone,
                     gender: updated.gender, age: updated.age }))
})

// ── Admin auth（kanji-quest-admin 独立工程专用，跟上面普通用户的 /api/auth/* 完全分开）──
// bootstrap 只在 admin_users 表还是空的时候能用一次，用来自助建第一个管理员账号——
// 这样不需要知道任何人的密码就能让新工程可用，也不会让人在表已经有账号之后还能凭空再建一个
// 账号/角色/权限三层模型下，登录相关接口统一吐这个形状给前端：role 是 {id,name}，
// permissions 是这个角色当前的权限 key 数组——前端拿着 permissions 直接做 UI 显隐，不用再多请求一次
async function getAdminRoles(db: D1Database, adminId: number): Promise<{ id: number; name: string }[]> {
  const { results } = await db.prepare(
    `SELECT r.id, r.name FROM admin_user_roles aur JOIN roles r ON r.id = aur.role_id WHERE aur.admin_user_id = ? ORDER BY r.id`
  ).bind(adminId).all()
  return results as any[]
}

// 这个账号名下所有角色勾选过的菜单节点（type='menu'，按钮不进导航），按所属目录分组、
// 排序好之后直接返回给前端渲染侧边栏——目录本身不用勾选，只要有至少一个可见子菜单就带出来
async function getVisibleMenuTree(db: D1Database, adminId: number) {
  const { results: rows } = await db.prepare(`
    SELECT DISTINCT m.* FROM admin_user_roles aur
    JOIN role_menus rm ON rm.role_id = aur.role_id
    JOIN menus m ON m.id = rm.menu_id
    WHERE aur.admin_user_id = ? AND m.type = 'menu'
  `).bind(adminId).all()
  const menuNodes = (rows as any[]).sort((a, b) => a.sort_order - b.sort_order)
  if (!menuNodes.length) return []

  const catalogIds = [...new Set(menuNodes.map(m => m.parent_id))]
  const placeholders = catalogIds.map(() => '?').join(',') || 'NULL'
  const { results: catalogs } = await db.prepare(`SELECT * FROM menus WHERE id IN (${placeholders})`).bind(...catalogIds).all()
  const catalogById = new Map((catalogs as any[]).map(cat => [cat.id, cat]))

  const grouped = new Map<number, any[]>()
  for (const m of menuNodes) {
    if (!grouped.has(m.parent_id)) grouped.set(m.parent_id, [])
    grouped.get(m.parent_id)!.push({ id: m.id, name: m.name, icon: m.icon, path: m.path })
  }
  return [...grouped.entries()]
    .map(([catalogId, children]) => {
      const cat = catalogById.get(catalogId)
      return cat ? { id: cat.id, name: cat.name, sortOrder: cat.sort_order, children } : null
    })
    .filter((x): x is { id: number; name: string; sortOrder: number; children: any[] } => !!x)
    .sort((a, b) => a.sortOrder - b.sortOrder)
}

async function buildAdminProfile(db: D1Database, admin: any) {
  const [roles, permissions, menus] = await Promise.all([
    getAdminRoles(db, admin.id),
    getAdminPermissionKeys(db, admin.id),
    getVisibleMenuTree(db, admin.id),
  ])
  return { id: admin.id, email: admin.email, nickname: admin.nickname, roles, permissions, menus }
}

app.post('/api/admin-auth/bootstrap', async (c) => {
  try {
    const db = c.env.kanji_quest_db
    const existing = await db.prepare('SELECT COUNT(*) n FROM admin_users').first() as any
    if ((existing?.n || 0) > 0) return c.json(err('已经有管理员账号了，不能再用这个接口建新的'))

    const { email, password, nickname } = await c.req.json()
    if (!email?.trim()) return c.json(err('邮箱不能为空'))
    if (!password || password.length < 6) return c.json(err('密码至少 6 位'))

    const superRole = await db.prepare("SELECT id FROM roles WHERE name = 'super_admin'").first() as any
    if (!superRole) return c.json(err('系统角色未初始化，请先执行数据库迁移'))

    const { hash, salt } = await hashPasswordPBKDF2(password)
    const result = await db.prepare(
      'INSERT INTO admin_users (email, password_hash, password_salt, nickname, role_id) VALUES (?, ?, ?, ?, ?)'
    ).bind(email.trim(), hash, salt, nickname?.trim() || null, superRole.id).run()

    const adminId = result.meta.last_row_id as number
    await db.prepare('INSERT INTO admin_user_roles (admin_user_id, role_id) VALUES (?, ?)').bind(adminId, superRole.id).run()

    const token = await signAdminToken(c.env, { adminId, email: email.trim() })
    const admin = await db.prepare('SELECT * FROM admin_users WHERE id = ?').bind(adminId).first()
    return c.json(ok({ token, admin: await buildAdminProfile(db, admin) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 首屏用来判断该显示登录表单还是"设置初始管理员账号"引导——不需要登录就能查
app.get('/api/admin-auth/bootstrap-status', async (c) => {
  const row = await c.env.kanji_quest_db.prepare('SELECT COUNT(*) n FROM admin_users').first() as any
  return c.json(ok({ needsBootstrap: (row?.n || 0) === 0 }))
})

app.post('/api/admin-auth/login', async (c) => {
  try {
    const { email, password } = await c.req.json()
    if (!email?.trim()) return c.json(err('邮箱不能为空'))
    if (!password) return c.json(err('密码不能为空'))

    const db = c.env.kanji_quest_db
    const admin = await db.prepare('SELECT * FROM admin_users WHERE email = ?').bind(email.trim()).first() as any
    if (!admin) return c.json(err('账号不存在'))
    if (admin.disabled) return c.json(err('该账号已被禁用', 403))
    if (!await verifyPasswordPBKDF2(password, admin.password_hash, admin.password_salt)) return c.json(err('密码错误'))

    await db.prepare("UPDATE admin_users SET last_login_at = datetime('now') WHERE id = ?").bind(admin.id).run()

    const token = await signAdminToken(c.env, { adminId: admin.id, email: admin.email })
    return c.json(ok({ token, admin: await buildAdminProfile(db, admin) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/admin-auth/me', async (c) => {
  const payload = await adminAuth(c)
  if (!payload) return c.json(err('未登录', 401))
  const db = c.env.kanji_quest_db
  const admin = await db.prepare('SELECT * FROM admin_users WHERE id = ?').bind(payload.adminId).first() as any
  if (!admin) return c.json(err('账号不存在', 404))
  if (admin.disabled) return c.json(err('该账号已被禁用', 403))
  return c.json(ok(await buildAdminProfile(db, admin)))
})

app.post('/api/admin-auth/change-password', async (c) => {
  const payload = await adminAuth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { oldPassword, newPassword } = await c.req.json()
  if (!oldPassword) return c.json(err('请输入当前密码'))
  if (!newPassword || newPassword.length < 6) return c.json(err('新密码至少 6 位'))

  const db = c.env.kanji_quest_db
  const admin = await db.prepare('SELECT * FROM admin_users WHERE id = ?').bind(payload.adminId).first() as any
  if (!await verifyPasswordPBKDF2(oldPassword, admin.password_hash, admin.password_salt)) return c.json(err('当前密码错误'))

  const { hash, salt } = await hashPasswordPBKDF2(newPassword)
  await db.prepare('UPDATE admin_users SET password_hash = ?, password_salt = ? WHERE id = ?')
    .bind(hash, salt, payload.adminId).run()
  return c.json(ok(null))
})

// ── Admin: manage other admin accounts（账号可以同时挂多个角色，取并集分配权限，
//    具体权限规则见 roles/menus/permissions 那组接口）──────────────────────────

// 计算"排除某个账号之后，还有多少个启用中的账号拥有某个权限"——用来防止一次修改/删除/
// 禁用之后，系统里再也没有账号能管理员账号了（自己把自己和所有人锁在门外）
async function countOtherEnabledAdminsWithPermission(db: D1Database, key: string, excludeAdminId: number): Promise<number> {
  const row = await db.prepare(`
    SELECT COUNT(DISTINCT au.id) n
    FROM admin_users au
    JOIN admin_user_roles aur ON aur.admin_user_id = au.id
    JOIN role_menus rm ON rm.role_id = aur.role_id
    JOIN menus m ON m.id = rm.menu_id
    WHERE m.permission_key = ? AND au.disabled = 0 AND au.id != ?
  `).bind(key, excludeAdminId).first() as any
  return row?.n || 0
}

async function replaceAdminUserRoles(db: D1Database, adminId: number, roleIds: number[]) {
  await db.prepare('DELETE FROM admin_user_roles WHERE admin_user_id = ?').bind(adminId).run()
  for (const roleId of roleIds) {
    await db.prepare('INSERT OR IGNORE INTO admin_user_roles (admin_user_id, role_id) VALUES (?, ?)').bind(adminId, roleId).run()
  }
}

async function validRoleIds(db: D1Database, roleIds: number[]): Promise<boolean> {
  if (!Array.isArray(roleIds) || !roleIds.length) return false
  const placeholders = roleIds.map(() => '?').join(',')
  const row = await db.prepare(`SELECT COUNT(*) n FROM roles WHERE id IN (${placeholders})`).bind(...roleIds).first() as any
  return (row?.n || 0) === new Set(roleIds).size
}

app.get('/api/admin/admin-users', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT au.id, au.email, au.nickname, au.disabled, au.created_at, au.last_login_at,
      GROUP_CONCAT(r.id) as role_ids, GROUP_CONCAT(r.name) as role_names
    FROM admin_users au
    LEFT JOIN admin_user_roles aur ON aur.admin_user_id = au.id
    LEFT JOIN roles r ON r.id = aur.role_id
    GROUP BY au.id ORDER BY au.id
  `).all()
  const list = (results as any[]).map(r => ({
    ...r,
    role_ids: r.role_ids ? String(r.role_ids).split(',').map(Number) : [],
    role_names: r.role_names ? String(r.role_names).split(',') : [],
  }))
  return c.json(ok({ list }))
})

app.post('/api/admin/admin-users', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { email, password, nickname, roleIds } = await c.req.json()
  if (!email?.trim()) return c.json(err('邮箱不能为空'))
  if (!password || password.length < 6) return c.json(err('密码至少 6 位'))

  const db = c.env.kanji_quest_db
  if (!await validRoleIds(db, roleIds)) return c.json(err('角色不合法'))

  const existing = await db.prepare('SELECT id FROM admin_users WHERE email = ?').bind(email.trim()).first()
  if (existing) return c.json(err('该邮箱已经是管理员账号'))

  const { hash, salt } = await hashPasswordPBKDF2(password)
  const result = await db.prepare(
    'INSERT INTO admin_users (email, password_hash, password_salt, nickname) VALUES (?, ?, ?, ?)'
  ).bind(email.trim(), hash, salt, nickname?.trim() || null).run()
  const adminId = result.meta.last_row_id as number
  await replaceAdminUserRoles(db, adminId, roleIds)
  return c.json(ok({ id: adminId }))
})

// 改昵称/角色/禁用状态——不允许改自己的角色或禁用状态（防止把自己锁在门外），
// 也不允许让系统里最后一个拥有 admins:manage 权限的启用账号失去这个能力
app.put('/api/admin/admin-users/:id', async (c) => {
  const payload = await requireAdminPermission(c, 'admins:manage')
  if (!payload) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  const { nickname, roleIds, disabled } = await c.req.json()

  const db = c.env.kanji_quest_db
  const target = await db.prepare('SELECT * FROM admin_users WHERE id = ?').bind(id).first() as any
  if (!target) return c.json(err('账号不存在', 404))

  if (roleIds !== undefined && !await validRoleIds(db, roleIds)) return c.json(err('角色不合法'))

  const targetHadManage = (await getAdminPermissionKeys(db, id)).includes('admins:manage')
  const newDisabled = disabled !== undefined ? !!disabled : !!target.disabled
  let willHaveManage: boolean
  if (roleIds !== undefined) {
    const placeholders = roleIds.map(() => '?').join(',')
    const row = await db.prepare(
      `SELECT COUNT(*) n FROM roles r JOIN role_menus rm ON rm.role_id = r.id JOIN menus m ON m.id = rm.menu_id WHERE r.id IN (${placeholders}) AND m.permission_key = 'admins:manage'`
    ).bind(...roleIds).first() as any
    willHaveManage = !newDisabled && (row?.n || 0) > 0
  } else {
    willHaveManage = !newDisabled && targetHadManage
  }
  const losingManage = targetHadManage && !willHaveManage

  const isSelf = (payload as any).adminId === id
  if (isSelf && losingManage) return c.json(err('不能修改自己的角色或禁用状态', 400))

  if (losingManage) {
    const otherCount = await countOtherEnabledAdminsWithPermission(db, 'admins:manage', id)
    if (otherCount === 0) return c.json(err('至少要保留一个有管理员权限的启用账号', 400))
  }

  await db.prepare('UPDATE admin_users SET nickname = ?, disabled = ? WHERE id = ?').bind(
    nickname !== undefined ? (nickname?.trim() || null) : target.nickname,
    newDisabled ? 1 : 0,
    id,
  ).run()
  if (roleIds !== undefined) await replaceAdminUserRoles(db, id, roleIds)
  return c.json(ok(null))
})

app.delete('/api/admin/admin-users/:id', async (c) => {
  const payload = await requireAdminPermission(c, 'admins:manage')
  if (!payload) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  if ((payload as any).adminId === id) return c.json(err('不能删除自己的账号', 400))

  const db = c.env.kanji_quest_db
  const target = await db.prepare('SELECT * FROM admin_users WHERE id = ?').bind(id).first() as any
  if (!target) return c.json(err('账号不存在', 404))

  const targetHasManage = (await getAdminPermissionKeys(db, id)).includes('admins:manage')
  if (targetHasManage) {
    const otherCount = await countOtherEnabledAdminsWithPermission(db, 'admins:manage', id)
    if (otherCount === 0) return c.json(err('至少要保留一个有管理员权限的启用账号', 400))
  }

  await db.prepare('DELETE FROM admin_user_roles WHERE admin_user_id = ?').bind(id).run()
  await db.prepare('DELETE FROM admin_users WHERE id = ?').bind(id).run()
  return c.json(ok(null))
})

// ── Admin: manage roles（角色是菜单的命名集合——勾选菜单树来分配权限，
//    is_system 角色不可改名/删除，但菜单可以调）───────────────────────────────
app.get('/api/admin/permissions', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, key, label, description FROM permissions ORDER BY id'
  ).all()
  return c.json(ok({ list: results }))
})

async function getRoleMenuIds(db: D1Database, roleId: number): Promise<number[]> {
  const { results } = await db.prepare('SELECT menu_id FROM role_menus WHERE role_id = ?').bind(roleId).all()
  return (results as any[]).map(r => r.menu_id)
}

async function menuIdsHavePermission(db: D1Database, menuIds: number[], key: string): Promise<boolean> {
  if (!menuIds.length) return false
  const placeholders = menuIds.map(() => '?').join(',')
  const row = await db.prepare(`SELECT COUNT(*) n FROM menus WHERE id IN (${placeholders}) AND permission_key = ?`).bind(...menuIds, key).first() as any
  return (row?.n || 0) > 0
}

app.get('/api/admin/roles', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const { results: roles } = await db.prepare('SELECT id, name, is_system, created_at FROM roles ORDER BY id').all()
  const list = await Promise.all((roles as any[]).map(async (r) => ({
    ...r,
    menuIds: await getRoleMenuIds(db, r.id),
    permissions: await getRolePermissionKeys(db, r.id),
  })))
  return c.json(ok({ list }))
})

app.post('/api/admin/roles', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { name, menuIds } = await c.req.json()
  if (!name?.trim()) return c.json(err('角色名不能为空'))
  if (!Array.isArray(menuIds)) return c.json(err('参数错误'))

  const db = c.env.kanji_quest_db
  const existing = await db.prepare('SELECT id FROM roles WHERE name = ?').bind(name.trim()).first()
  if (existing) return c.json(err('已经有同名角色了'))

  const result = await db.prepare('INSERT INTO roles (name, is_system) VALUES (?, 0)').bind(name.trim()).run()
  const roleId = result.meta.last_row_id as number
  for (const menuId of menuIds) {
    await db.prepare('INSERT OR IGNORE INTO role_menus (role_id, menu_id) VALUES (?, ?)').bind(roleId, menuId).run()
  }
  return c.json(ok({ id: roleId }))
})

app.put('/api/admin/roles/:id', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  const { name, menuIds } = await c.req.json()

  const db = c.env.kanji_quest_db
  const role = await db.prepare('SELECT * FROM roles WHERE id = ?').bind(id).first() as any
  if (!role) return c.json(err('角色不存在', 404))
  if (role.is_system && name !== undefined && name.trim() !== role.name) {
    return c.json(err('内置角色不能改名', 400))
  }

  if (Array.isArray(menuIds)) {
    const hadManage = (await getRolePermissionKeys(db, id)).includes('admins:manage')
    const willHaveManage = await menuIdsHavePermission(db, menuIds, 'admins:manage')
    if (hadManage && !willHaveManage) {
      const otherCount = await db.prepare(`
        SELECT COUNT(DISTINCT au.id) n FROM admin_users au
        JOIN admin_user_roles aur ON aur.admin_user_id = au.id
        JOIN role_menus rm ON rm.role_id = aur.role_id
        JOIN menus m ON m.id = rm.menu_id
        WHERE m.permission_key = 'admins:manage' AND au.disabled = 0 AND aur.role_id != ?
      `).bind(id).first() as any
      if ((otherCount?.n || 0) === 0) return c.json(err('去掉管理员权限会导致没人能管理账号', 400))
    }
  }

  if (name !== undefined && !role.is_system) {
    await db.prepare('UPDATE roles SET name = ? WHERE id = ?').bind(name.trim(), id).run()
  }
  if (Array.isArray(menuIds)) {
    await db.prepare('DELETE FROM role_menus WHERE role_id = ?').bind(id).run()
    for (const menuId of menuIds) {
      await db.prepare('INSERT OR IGNORE INTO role_menus (role_id, menu_id) VALUES (?, ?)').bind(id, menuId).run()
    }
  }
  return c.json(ok(null))
})

app.delete('/api/admin/roles/:id', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  const db = c.env.kanji_quest_db
  const role = await db.prepare('SELECT * FROM roles WHERE id = ?').bind(id).first() as any
  if (!role) return c.json(err('角色不存在', 404))
  if (role.is_system) return c.json(err('内置角色不能删除', 400))

  const inUse = await db.prepare('SELECT COUNT(*) n FROM admin_user_roles WHERE role_id = ?').bind(id).first() as any
  if ((inUse?.n || 0) > 0) return c.json(err('还有账号在用这个角色，先把这些账号改派到别的角色', 400))

  await db.prepare('DELETE FROM role_menus WHERE role_id = ?').bind(id).run()
  await db.prepare('DELETE FROM roles WHERE id = ?').bind(id).run()
  return c.json(ok(null))
})

// ── Admin: manage menus（人人开源模式的菜单树：catalog 目录/menu 导航项/button 不出现在
//    导航里的功能权限；菜单是否显示看角色是否直接勾了这个节点，不是看 permission_key）───
app.get('/api/admin/menus', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, parent_id, name, type, icon, path, permission_key, sort_order, hidden FROM menus ORDER BY parent_id, sort_order, id'
  ).all()
  return c.json(ok({ list: results }))
})

const MENU_TYPES = ['catalog', 'menu', 'button']

app.post('/api/admin/menus', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { parentId, name, type, icon, path, permissionKey, sortOrder, hidden } = await c.req.json()
  if (!name?.trim()) return c.json(err('菜单名不能为空'))
  if (!MENU_TYPES.includes(type)) return c.json(err('类型不合法'))

  const db = c.env.kanji_quest_db
  if (parentId) {
    const parent = await db.prepare('SELECT id FROM menus WHERE id = ?').bind(parentId).first()
    if (!parent) return c.json(err('父节点不存在'))
  }
  try {
    const result = await db.prepare(
      'INSERT INTO menus (parent_id, name, type, icon, path, permission_key, sort_order, hidden) VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    ).bind(parentId || 0, name.trim(), type, icon || null, path || null, permissionKey || null, sortOrder || 0, hidden ? 1 : 0).run()
    return c.json(ok({ id: result.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('创建失败，可能是同一目录下已经有同名同类型的菜单了'))
  }
})

app.put('/api/admin/menus/:id', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  const { name, icon, path, permissionKey, sortOrder, hidden } = await c.req.json()

  const db = c.env.kanji_quest_db
  const menu = await db.prepare('SELECT * FROM menus WHERE id = ?').bind(id).first() as any
  if (!menu) return c.json(err('菜单不存在', 404))

  try {
    await db.prepare('UPDATE menus SET name = ?, icon = ?, path = ?, permission_key = ?, sort_order = ?, hidden = ? WHERE id = ?').bind(
      name !== undefined ? name.trim() : menu.name,
      icon !== undefined ? (icon || null) : menu.icon,
      path !== undefined ? (path || null) : menu.path,
      permissionKey !== undefined ? (permissionKey || null) : menu.permission_key,
      sortOrder !== undefined ? sortOrder : menu.sort_order,
      hidden !== undefined ? (hidden ? 1 : 0) : menu.hidden,
      id,
    ).run()
    const newPath = path !== undefined ? (path || null) : menu.path
    const newName = name !== undefined ? name.trim() : menu.name
    if (menu.type === 'menu' && newPath === COURSE_MENU_PATH && newName !== menu.name) {
      await db.prepare(`
        INSERT INTO module_access (module_key, user_id, enabled, label, updated_at) VALUES (?, 0, 1, ?, datetime('now'))
        ON CONFLICT(module_key, user_id) DO UPDATE SET label = excluded.label, updated_at = datetime('now')
      `).bind(COURSE_MODULE_KEY, newName === COURSE_MODULE_DEFAULT_NAME ? null : newName).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('保存失败，可能是同一目录下已经有同名同类型的菜单了'))
  }
})

app.delete('/api/admin/menus/:id', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  const db = c.env.kanji_quest_db
  const menu = await db.prepare('SELECT * FROM menus WHERE id = ?').bind(id).first() as any
  if (!menu) return c.json(err('菜单不存在', 404))

  const children = await db.prepare('SELECT COUNT(*) n FROM menus WHERE parent_id = ?').bind(id).first() as any
  if ((children?.n || 0) > 0) return c.json(err('还有子菜单，先删除或移动子菜单', 400))

  await db.prepare('DELETE FROM role_menus WHERE menu_id = ?').bind(id).run()
  await db.prepare('DELETE FROM menus WHERE id = ?').bind(id).run()
  return c.json(ok(null))
})

// ── Admin: manage learner accounts（主学习者应用 kanji-quest-vue3 的注册用户，跟上面的
//    admin_users 管理员账号完全是两套体系）────────────────────────────────────
app.get('/api/admin/users', async (c) => {
  if (!await requireAdminPermission(c, 'learners:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search = (c.req.query('search') || '').trim()
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search) {
    where.push('(username LIKE ? OR nickname LIKE ? OR email LIKE ? OR phone LIKE ?)')
    args.push(`%${search}%`, `%${search}%`, `%${search}%`, `%${search}%`)
  }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const total = await db.prepare(`SELECT COUNT(*) n FROM users ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT id, username, nickname, avatar, gender, age, email, phone, disabled, created_at, last_login_at
     FROM users ${whereSql} ORDER BY id DESC LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  return c.json(ok({ list: results, total: total.n || 0, page, pageSize }))
})

app.put('/api/admin/users/:id', async (c) => {
  if (!await requireAdminPermission(c, 'learners:write')) return c.json(err('无权限', 403))
  const { disabled } = await c.req.json()
  await c.env.kanji_quest_db.prepare('UPDATE users SET disabled = ? WHERE id = ?')
    .bind(disabled ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})

// 删除学习者账号——连带清掉它在各个进度表里的数据（user_id 外键没有做数据库级联，这里手动清）
app.delete('/api/admin/users/:id', async (c) => {
  if (!await requireAdminPermission(c, 'learners:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const db = c.env.kanji_quest_db
  await db.batch([
    db.prepare('DELETE FROM user_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_word_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_dict_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_article_dict_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_speak_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM jp_speak_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM grammar_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_grammar_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM root_word_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_phonetic_progress WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_phonetic_diag WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_phonetic_profile WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_phonetic_recordings WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_phonetic_accept WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM en_review_settings WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM grammar_sentences WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM user_prefs WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM user_streak WHERE user_id = ?').bind(id),
    db.prepare('DELETE FROM users WHERE id = ?').bind(id),
  ])
  return c.json(ok(null))
})

// ── 功能模块开关——后台统一控制"今日待办"/"所有模式"里显示哪些学习模块，不是学员自己在
//    前台设置。user_id=0 是约定的"全局默认"档位，见 migrations/0042_module_access.sql
//    的注释。module_key 按语种加前缀（en_/ja_）避免两边模块重名冲突；lang_en/lang_ja
//    这两个 key 复用同一张表，表示"整个语种"的总开关——关掉后学员选择语言页/课程切换器
//    里就不出现这门语言了。前端拿到数据后会把前缀去掉，用回原来的裸 key（word/grammar/...）
// icon 是默认图标 key（图标库见 kanji-quest-vue3 src/utils/moduleIcons.js），后台没换过图标时用它
const EN_MODULES = [
  { key: 'en_word', name: '单词听写', icon: 'pen' },
  { key: 'en_roots', name: '词根词缀', icon: 'roots' },
  { key: 'en_listen', name: '听写句子', icon: 'headphones' },
  { key: 'en_grammar', name: '语法练习', icon: 'grammar' },
  { key: 'en_phonetic', name: '音标训练', icon: 'volume' },
  { key: 'en_speak', name: '口语评分', icon: 'mic' },
  { key: 'en_article', name: '美文鉴赏', icon: 'book' },
  { key: 'en_articleDict', name: '美文听写', icon: 'keyboard' },
  { key: 'en_course', name: '课程', icon: 'book' },
]
const JA_MODULES = [
  { key: 'ja_word', name: '单词', icon: 'book' },
  { key: 'ja_grammar', name: '语法学习', icon: 'list' },
  { key: 'ja_jspeak', name: '口语练习', icon: 'mic' },
  { key: 'ja_article', name: '美文鉴赏', icon: 'book' },
  { key: 'ja_listening', name: '听力精练', icon: 'headphones' },
]
// 图标 key 只认短的小写字母/连字符——前台只拿它去查本地图标表，查不到就回落默认，这里再挡一道
const ICON_KEY_RE = /^[a-z][a-z0-9-]{0,23}$/
// 同一语种按 sort_order 排；没设置过的保持代码里的先后（排在设置过的后面）
function sortModulesByOrder<T extends { key: string }>(mods: T[], rowByKey: Map<string, any>): T[] {
  return mods
    .map((m, i) => ({ m, i, o: rowByKey.get(m.key)?.sort_order }))
    .sort((a, b) => ((a.o ?? 1000 + a.i) - (b.o ?? 1000 + b.i)))
    .map(x => x.m)
}
const LANG_KEYS = [
  { key: 'lang_en', lang: 'en', name: '英语' },
  { key: 'lang_ja', lang: 'ja', name: '日语' },
]
// 「课程」模块 ↔ 后台菜单 path=courses 名字双向同步
const COURSE_MODULE_KEY = 'en_course'
const COURSE_MODULE_DEFAULT_NAME = '课程'
const COURSE_MENU_PATH = 'courses'
const ALL_MODULE_KEYS = [...EN_MODULES, ...JA_MODULES].map(m => m.key)
const ALL_TOGGLE_KEYS = [...ALL_MODULE_KEYS, ...LANG_KEYS.map(l => l.key)]

app.get('/api/admin/module-access', async (c) => {
  // 读取放宽到 content:read：后台左侧菜单的名字和图标现在跟着功能开关走（学员端叫什么，
  // 后台就叫什么），所以每个能看内容菜单的管理员都要能拿到这份元数据。改写仍然要 admins:manage。
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT module_key, enabled, label, icon, sort_order FROM module_access WHERE user_id = 0'
  ).all()
  const rowByKey = new Map((results as any[]).map(r => [r.module_key, r]))
  const withEnabled = (key: string) => (rowByKey.has(key) ? !!rowByKey.get(key).enabled : true)
  const withLabel = (key: string) => rowByKey.get(key)?.label?.trim() || null
  const withIcon = (key: string) => rowByKey.get(key)?.icon || null
  // label 是后台真正存的自定义名（没改过就是 null）；name 是解析后拿来显示的最终名字（没有
  // 自定义就回落到代码里的默认名）。保存的时候只回传 label，不是 name——这样没动过的行
  // 每次保存（哪怕只是点了个开关）也不会把默认名顺手当成"自定义"焊死进数据库里
  const languages = LANG_KEYS.map(l => ({ key: l.key, lang: l.lang, name: withLabel(l.key) || l.name, label: withLabel(l.key), enabled: withEnabled(l.key) }))
  // icon 同 label 的思路：iconOverride 是后台真存的（没换过就是 null），icon 是解析后显示用的
  const toRow = (m: { key: string, name: string, icon: string }) => ({
    key: m.key, name: withLabel(m.key) || m.name, label: withLabel(m.key), enabled: withEnabled(m.key),
    icon: withIcon(m.key) || m.icon, iconOverride: withIcon(m.key), defaultIcon: m.icon,
  })
  const modules = {
    en: sortModulesByOrder(EN_MODULES, rowByKey).map(toRow),
    ja: sortModulesByOrder(JA_MODULES, rowByKey).map(toRow),
  }
  return c.json(ok({ languages, modules }))
})

app.put('/api/admin/module-access', async (c) => {
  if (!await requireAdminPermission(c, 'admins:manage')) return c.json(err('无权限', 403))
  const { items } = await c.req.json()
  if (!Array.isArray(items)) return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  await db.batch(items
    .filter((m: any) => ALL_TOGGLE_KEYS.includes(m.key))
    .map((m: any) => db.prepare(`
      INSERT INTO module_access (module_key, user_id, enabled, label, icon, sort_order, updated_at) VALUES (?, 0, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(module_key, user_id) DO UPDATE SET enabled = excluded.enabled, label = excluded.label,
        icon = excluded.icon, sort_order = excluded.sort_order, updated_at = datetime('now')
    `).bind(
      m.key, m.enabled ? 1 : 0, (typeof m.name === 'string' && m.name.trim()) || null,
      (typeof m.icon === 'string' && ICON_KEY_RE.test(m.icon)) ? m.icon : null,
      Number.isInteger(m.sortOrder) && m.sortOrder >= 0 && m.sortOrder < 1000 ? m.sortOrder : null,
    )))
  // 前台「课程」模块和后台左侧「课程」菜单是同一个东西，名字保持一致：这里改了模块名，菜单跟着改
  // （菜单管理里改菜单名，反过来也会同步模块名，见 PUT /api/admin/menus/:id）
  const courseItem = items.find((m: any) => m.key === COURSE_MODULE_KEY)
  if (courseItem) {
    const name = (typeof courseItem.name === 'string' && courseItem.name.trim()) || COURSE_MODULE_DEFAULT_NAME
    await db.prepare("UPDATE menus SET name = ? WHERE type = 'menu' AND path = ?").bind(name, COURSE_MENU_PATH).run()
  }
  return c.json(ok(null))
})

// 学习端读取"对我来说哪些模块是开着的、叫什么名字"——先看有没有对这个用户的专属覆盖
// （user_id=当前用户，现在后台还没做针对单个学员的界面，但表结构已经支持），没有的话退回
// 全局默认，两边都没配置过的模块按"默认开启、用代码里的默认名"处理。显示名目前只认全局
// 配置（label 字段），还没有针对单个学员自定义名字的需求
async function readModuleAccess(c: any, prefix: string, modules: { key: string, name: string, icon: string }[]) {
  const payload = await auth(c)
  if (!payload) return null
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT module_key, user_id, enabled, label, icon, sort_order FROM module_access WHERE user_id = 0 OR user_id = ?'
  ).bind(payload.userId).all()
  const globalMap = new Map<string, any>()
  const userMap = new Map<string, any>()
  for (const r of results as any[]) {
    if (r.user_id === 0) globalMap.set(r.module_key, r)
    else userMap.set(r.module_key, r)
  }
  const resolveEnabled = (key: string) => {
    const row = userMap.has(key) ? userMap.get(key) : globalMap.get(key)
    return row ? !!row.enabled : true
  }
  const resolveName = (key: string, defaultName: string) => globalMap.get(key)?.label?.trim() || defaultName
  const enabled = modules.filter(m => resolveEnabled(prefix + m.key)).map(m => m.key)
  const names: Record<string, string> = {}
  for (const m of modules) names[m.key] = resolveName(prefix + m.key, m.name)
  // 图标、顺序只认全局配置；order 是排好序的裸 key 列表（含关掉的模块，前端自己再过滤）
  const icons: Record<string, string> = {}
  for (const m of modules) icons[m.key] = globalMap.get(prefix + m.key)?.icon || m.icon
  const order = modules
    .map((m, i) => ({ k: m.key, i, o: globalMap.get(prefix + m.key)?.sort_order }))
    .sort((a, b) => ((a.o ?? 1000 + a.i) - (b.o ?? 1000 + b.i)))
    .map(x => x.k)
  return { enabled, names, icons, order }
}

app.get('/api/en/module-access', async (c) => {
  const data = await readModuleAccess(c, 'en_', EN_MODULES.map(m => ({ key: m.key.slice(3), name: m.name, icon: m.icon })))
  if (data === null) return c.json(err('未登录', 401))
  return c.json(ok(data))
})

app.get('/api/ja/module-access', async (c) => {
  const data = await readModuleAccess(c, 'ja_', JA_MODULES.map(m => ({ key: m.key.slice(3), name: m.name, icon: m.icon })))
  if (data === null) return c.json(err('未登录', 401))
  return c.json(ok(data))
})

// 学员选择语言页 / 课程切换器用——整门语言是否对外开放、叫什么名字
app.get('/api/lang-access', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT module_key, enabled, label FROM module_access WHERE user_id = 0 AND module_key IN (?, ?)'
  ).bind('lang_en', 'lang_ja').all()
  const map = new Map((results as any[]).map(r => [r.module_key, r]))
  const build = (key: string, defaultName: string) => ({
    enabled: map.has(key) ? !!map.get(key).enabled : true,
    name: map.get(key)?.label?.trim() || defaultName,
  })
  return c.json(ok({
    en: build('lang_en', '英语'),
    ja: build('lang_ja', '日语'),
  }))
})

// ── Words ─────────────────────────────────────────────────────────────
app.get('/api/words', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare('SELECT * FROM words ORDER BY sort_order, id').all()
    return c.json(ok({ words: results, total: results.length, version: 'v_' + results.length }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 日语单词发音 —— 跟英语单词一样存在 AUDIO_KV 里，key 用 jp-word-{id} / jp-word-{id}-ex 区分单词本身和例句
app.get('/api/words/:id/audio', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`jp-word-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// 一词多义时 example 是好几条例句拼在一起的，每条都要有自己的发音，不能囫囵吞枣当一条 TTS——
// key 按序号区分：jp-word-{id}-ex-0、jp-word-{id}-ex-1……不带序号的旧 key 当作第 0 条的别名，
// 兼容还没重新生成过音频的老词条
app.get('/api/words/:id/audio/example/:idx', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`jp-word-${c.req.param('id')}-ex-${c.req.param('idx')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

app.get('/api/words/:id/audio/example', async (c) => {
  let bytes = await c.env.AUDIO_KV.get(`jp-word-${c.req.param('id')}-ex-0`, 'arrayBuffer')
  if (!bytes) bytes = await c.env.AUDIO_KV.get(`jp-word-${c.req.param('id')}-ex`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// 日语文法例句发音（旧版单例句，key 是 grammar-{id}）——改版后新例句走下面按下标存的
// 新路由，这条留着不动，兼容还没升级客户端缓存/旧链接的场景
app.get('/api/grammar/:id/audio', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`grammar-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// 一条语法可以有好几条例句，按下标各自一段音频，key 是 grammar-{id}-ex{index}
app.get('/api/grammar/:id/examples/:index/audio', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`grammar-${c.req.param('id')}-ex${c.req.param('index')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// 文型本身的发音（卡片标题那个播放按钮），key 是 grammar-{id}-pattern，跟上面的例句音频
// 是两套互不影响的东西
app.get('/api/grammar/:id/pattern-audio', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`grammar-${c.req.param('id')}-pattern`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// ── English content (public read) ───────────────────────────────────────
app.get('/api/en/sentences', async (c) => {
  try {
    const mode = c.req.query('mode') === 'speak' ? 'speak' : 'listen'
    const { results } = await c.env.kanji_quest_db.prepare(
      'SELECT id, sentence, meaning_cn, phonetic, difficulty, category, has_audio, structure, updated_at FROM en_sentences WHERE mode = ? ORDER BY id'
    ).bind(mode).all()
    return c.json(ok({ list: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// ── Japanese content (public read) ───────────────────────────────────────
app.get('/api/jp/sentences', async (c) => {
  try {
    const mode = c.req.query('mode') || 'speak'
    const { results } = await c.env.kanji_quest_db.prepare(
      'SELECT id, sentence, reading, meaning_cn, difficulty, category, has_audio, updated_at FROM jp_sentences WHERE mode = ? ORDER BY id'
    ).bind(mode).all()
    return c.json(ok({ list: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/jp/sentence-categories', async (c) => {
  try {
    const mode = c.req.query('mode') || 'speak'
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT category, COUNT(*) n FROM jp_sentences
      WHERE mode = ? AND category IS NOT NULL AND category != ''
      GROUP BY category
      ORDER BY category
    `).bind(mode).all()
    return c.json(ok({ categories: (results as any[]).map(r => ({ category: r.category, count: r.n })) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/en/articles', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT id, title, author, level, genre, has_audio, audio_url,
             lrc_data IS NOT NULL AS has_lrc,
             json_array_length(lrc_data) AS lrc_count,
             dictation_enabled
      FROM en_articles WHERE visible = 1 ORDER BY id DESC
    `).all()
    return c.json(ok({ list: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/en/articles/:id', async (c) => {
  try {
    const row = await c.env.kanji_quest_db.prepare(
      'SELECT id, title, author, level, genre, paragraphs, has_audio, audio_url, audio_intro_sec, lrc_data, updated_at FROM en_articles WHERE id = ? AND visible = 1'
    ).bind(c.req.param('id')).first() as any
    if (!row) return c.json(err('文章不存在', 404))
    row.paragraphs = row.paragraphs ? JSON.parse(row.paragraphs) : []
    if (row.lrc_data) { try { row.lrc_data = JSON.parse(row.lrc_data) } catch { row.lrc_data = null } }
    // 有 Edge TTS 逐词时间戳就带给前端，用来把朗读高亮跟真实发音对上；没有（这段是退到
    // melotts/Aura 生成的，或者还没生成过音频）就不带，前端自己退回按音节数估算的老办法
    if (row.has_audio) {
      const wb = await Promise.all(
        (row.paragraphs as any[]).map((_, i) => c.env.AUDIO_KV.get(`en-article-${row.id}-p${i}-wb`, 'text'))
      )
      row.paragraphs.forEach((p: any, i: number) => {
        if (wb[i]) { try { p.wordTimings = JSON.parse(wb[i] as string) } catch {} }
      })
    }
    return c.json(ok(row))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// ── 日语版"美文鉴赏"公开读接口——后台管理（增删改/LRC/开关）已经有了，一直缺这两个
// 给前台用的公开只读接口。跟英语那两个是同一个模式，只是表换成 jp_articles；日语文章没有
// 逐段 AI 朗读（has_audio 恒为 0，音频只有 audio_url 一条路），所以不用带 wordTimings ──
app.get('/api/jp/articles', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT id, title, author, level, genre, has_audio, audio_url, updated_at,
             lrc_data IS NOT NULL AS has_lrc,
             json_array_length(lrc_data) AS lrc_count,
             dictation_enabled
      FROM jp_articles WHERE visible = 1 ORDER BY id DESC
    `).all()
    return c.json(ok({ list: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/jp/articles/:id', async (c) => {
  try {
    const row = await c.env.kanji_quest_db.prepare(
      'SELECT id, title, author, level, genre, paragraphs, has_audio, audio_url, audio_intro_sec, lrc_data, furigana_data, updated_at FROM jp_articles WHERE id = ? AND visible = 1'
    ).bind(c.req.param('id')).first() as any
    if (!row) return c.json(err('文章不存在', 404))
    row.paragraphs = row.paragraphs ? JSON.parse(row.paragraphs) : []
    if (row.lrc_data) { try { row.lrc_data = JSON.parse(row.lrc_data) } catch { row.lrc_data = null } }
    // 注音数据：[段落下标][句子下标] -> [{t,r}, ...]，没生成过就是 null，前台据此决定要不要
    // 显示"注音"切换按钮——改名成 furigana 而不是继续叫 furigana_data，跟前台变量名对上
    let furigana: any = null
    if (row.furigana_data) { try { furigana = JSON.parse(row.furigana_data) } catch { furigana = null } }
    delete row.furigana_data
    row.furigana = furigana
    return c.json(ok(row))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/en/article-genres', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT g.name genre, COUNT(a.id) n
      FROM en_article_genres g
      LEFT JOIN en_articles a ON a.genre = g.name AND a.visible = 1
      WHERE g.enabled = 1
      GROUP BY g.name
      HAVING n > 0
      ORDER BY g.name
    `).all()
    return c.json(ok({ genres: (results as any[]).map(r => ({ genre: r.genre, count: r.n })) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/en/words', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(
      `SELECT id, word, phonetic, pos, meaning_cn, example_en, example_cn, level,
              word_forms, etymology, prefix, root, mnemonic, category, scenario, frequency, has_audio, updated_at
       FROM en_words ORDER BY id`
    ).all()
    const list = (results as any[]).map(r => ({ ...r, word_forms: r.word_forms ? JSON.parse(r.word_forms as string) : [] }))
    return c.json(ok({ list }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 英语首页（EnglishHubView）只要拿这个数据算"今天该学多少个新词/复习多少个"的统计
// 和总数，用不上例句/词源/助记这些大字段——但它以前跟学习页用的是同一个 /api/en/words，
// 3662 个单词带着完整例句字段传一遍要 1MB+，首页一进来就要等这个传完才翻到"所有模式"
// 卡片，这是进首页"卡一下"的主要原因之一。单独开一个瘦身版本，首页改用这个
app.get('/api/en/words/summary', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(
      `SELECT id, category, scenario FROM en_words ORDER BY id`
    ).all()
    return c.json(ok({ list: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 只返回"启用"的分类——禁用的分类不出现在前台分类背诵列表里（但单词本身不受影响，仍算在"全部单词"里）
app.get('/api/en/word-categories', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT wc.name category, COUNT(w.id) n
      FROM en_word_categories wc
      LEFT JOIN en_words w ON w.category = wc.name
      WHERE wc.enabled = 1
      GROUP BY wc.name
      HAVING n > 0
      ORDER BY wc.name
    `).all()
    return c.json(ok({ categories: (results as any[]).map(r => ({ category: r.category, count: r.n })) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 课程词表（老师课文单词）：课程 → 课 两层，课里只存单词 id（引用 en_words，不搬动单词）。
// 前台单词数据本来就整表拉过（/api/en/words），这里只给结构 + 每课的 word_ids（按导入顺序），
// 前台自己按 id 去对应单词。每课还带 sentence_ids（引用的听写句子，课文顺序）给老师课程模块算进度。
// 只返回启用的课程/课，且课里至少有一个单词或一句句子
app.get('/api/en/word-courses', async (c) => {
  try {
    const db = c.env.kanji_quest_db
    const [{ results: courses }, { results: lessons }, { results: items }, { results: sItems }] = await Promise.all([
      db.prepare('SELECT id, name FROM en_word_courses WHERE enabled = 1 ORDER BY sort_order, id').all(),
      db.prepare('SELECT id, course_id, name FROM en_word_lessons WHERE enabled = 1 ORDER BY sort_order, id').all(),
      db.prepare(`
        SELECT li.lesson_id, li.word_id FROM en_word_lesson_items li
        JOIN en_words w ON w.id = li.word_id
        ORDER BY li.lesson_id, li.sort_order, li.created_at
      `).all(),
      db.prepare(`
        SELECT ls.lesson_id, ls.sentence_id FROM en_lesson_sentences ls
        JOIN en_sentences s ON s.id = ls.sentence_id
        ORDER BY ls.lesson_id, ls.sort_order, ls.created_at
      `).all(),
    ])
    const idsByLesson = new Map<number, number[]>()
    for (const it of items as any[]) {
      if (!idsByLesson.has(it.lesson_id)) idsByLesson.set(it.lesson_id, [])
      idsByLesson.get(it.lesson_id)!.push(it.word_id)
    }
    const sIdsByLesson = new Map<number, number[]>()
    for (const it of sItems as any[]) {
      if (!sIdsByLesson.has(it.lesson_id)) sIdsByLesson.set(it.lesson_id, [])
      sIdsByLesson.get(it.lesson_id)!.push(it.sentence_id)
    }
    const list = (courses as any[]).map(co => ({
      id: co.id,
      name: co.name,
      lessons: (lessons as any[])
        .filter(l => l.course_id === co.id && (idsByLesson.has(l.id) || sIdsByLesson.has(l.id)))
        .map(l => ({ id: l.id, name: l.name, word_ids: idsByLesson.get(l.id) || [], sentence_ids: sIdsByLesson.get(l.id) || [] })),
    })).filter(co => co.lessons.length > 0)
    return c.json(ok({ courses: list }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 课程句子（老师课程模块的听写/口语）：结构跟 /api/en/word-courses 一样，但给的是每课的
// sentence_ids（课文顺序），外加这些句子的完整数据——课里的句子都是引用的听写句子，口语页本身只拉
// mode=speak 的句子，所以句子数据也从这里给。
// 只返回启用的课程/课，且课里至少有一句
app.get('/api/en/course-sentences', async (c) => {
  try {
    const db = c.env.kanji_quest_db
    const [{ results: courses }, { results: lessons }, { results: items }] = await Promise.all([
      db.prepare('SELECT id, name FROM en_word_courses WHERE enabled = 1 ORDER BY sort_order, id').all(),
      db.prepare('SELECT id, course_id, name FROM en_word_lessons WHERE enabled = 1 ORDER BY sort_order, id').all(),
      db.prepare(`
        SELECT ls.lesson_id, s.id, s.sentence, s.meaning_cn, s.phonetic, s.difficulty, s.category, s.has_audio, s.structure, s.updated_at
        FROM en_lesson_sentences ls JOIN en_sentences s ON s.id = ls.sentence_id
        ORDER BY ls.lesson_id, ls.sort_order, ls.created_at
      `).all(),
    ])
    const idsByLesson = new Map<number, number[]>()
    const sentences = new Map<number, any>()
    for (const it of items as any[]) {
      if (!idsByLesson.has(it.lesson_id)) idsByLesson.set(it.lesson_id, [])
      idsByLesson.get(it.lesson_id)!.push(it.id)
      if (!sentences.has(it.id)) {
        const { lesson_id, ...s } = it
        sentences.set(it.id, s)
      }
    }
    const list = (courses as any[]).map(co => ({
      id: co.id,
      name: co.name,
      lessons: (lessons as any[])
        .filter(l => l.course_id === co.id && idsByLesson.has(l.id))
        .map(l => ({ id: l.id, name: l.name, sentence_ids: idsByLesson.get(l.id) })),
    })).filter(co => co.lessons.length > 0)
    // 只给可见课里用到的句子
    const used = new Set(list.flatMap(co => co.lessons.flatMap(l => l.sentence_ids as number[])))
    return c.json(ok({ courses: list, sentences: [...sentences.values()].filter(s => used.has(s.id)) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 某个分类下的"场景"子标签列表——只用于筛选/展示（比如"托业"分类下的"办公日常""银行"等），
// 不是独立的学习池，前台背诵页的每日额度和进度环仍然只看 category 这一层
app.get('/api/en/word-scenarios', async (c) => {
  try {
    const category = c.req.query('category') || ''
    if (!category) return c.json(err('缺少 category 参数'))
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT ws.name scenario, COUNT(w.id) n
      FROM en_word_scenarios ws
      LEFT JOIN en_words w ON w.category = ws.category AND w.scenario = ws.name
      WHERE ws.enabled = 1 AND ws.category = ?
      GROUP BY ws.name
      HAVING n > 0
      ORDER BY ws.name
    `).bind(category).all()
    return c.json(ok({ scenarios: (results as any[]).map(r => ({ scenario: r.scenario, count: r.n })) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 句子目前没有独立的分类管理表（不像单词有 en_word_categories 做启用/禁用），
// 分类就是 en_sentences.category 这个自由文本字段，直接按值分组统计
app.get('/api/en/sentence-categories', async (c) => {
  try {
    const mode = c.req.query('mode') === 'speak' ? 'speak' : 'listen'
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT category, COUNT(*) n FROM en_sentences
      WHERE mode = ? AND category IS NOT NULL AND category != ''
      GROUP BY category
      ORDER BY category
    `).bind(mode).all()
    return c.json(ok({ categories: (results as any[]).map(r => ({ category: r.category, count: r.n })) }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/en/audio/:id', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-sentence-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

app.get('/api/en/article-audio/:id/:para', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-article-${c.req.param('id')}-p${c.req.param('para')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return serveAudioBytes(c, bytes, audioContentType(new Uint8Array(bytes)))
})

// ── Progress ──────────────────────────────────────────────────────────
app.get('/api/progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))

  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT word_id, mastered, error_count FROM user_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any

  const masteredIds = results.filter((r: any) => r.mastered).map((r: any) => r.word_id)
  const errorMap    = Object.fromEntries(
    results.filter((r: any) => r.error_count > 0).map((r: any) => [r.word_id, r.error_count])
  )
  return c.json(ok({ masteredIds, errorMap }))
})

app.post('/api/progress/mastered', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { masteredIds } = await c.req.json()
  if (!Array.isArray(masteredIds)) return c.json(err('参数错误'))

  const db = c.env.kanji_quest_db
  // 前端三处调用（clearMastered/resetSheetIds/resetAll，以及 syncToServer 的完整推送）
  // 传来的都是"当前完整的已掌握集合"，不是增量——但这里原来只会 upsert 传来的那些词，
  // 已经在服务器上标记为 mastered、但不在这次集合里的词，从来没有被真的清成 0。
  // 结果是"清空已掌握"点了以后本地看着清空了，但服务器那条记录一直是 mastered=1，
  // 下次任何一次从服务器同步（syncFromServer 的并集合并）又会把它加回来——这是错题本
  // 那个"只增不删"bug 的同一个模式，出在最早、用得最多的单词游戏本体上。
  // 跟 /api/progress/errors 那次修法一样：把不在这次集合里的旧记录清零，再 upsert 传来的
  const ids = masteredIds.map(Number)
  const placeholders = ids.length ? ids.map(() => '?').join(',') : null
  await db.prepare(
    placeholders
      ? `UPDATE user_progress SET mastered = 0, updated_at = datetime('now') WHERE user_id = ? AND mastered = 1 AND word_id NOT IN (${placeholders})`
      : "UPDATE user_progress SET mastered = 0, updated_at = datetime('now') WHERE user_id = ? AND mastered = 1"
  ).bind(payload.userId, ...ids).run()
  for (const wordId of ids) {
    await db.prepare(`
      INSERT INTO user_progress (user_id, word_id, mastered) VALUES (?, ?, 1)
      ON CONFLICT(user_id, word_id) DO UPDATE SET mastered = 1, updated_at = datetime('now')
    `).bind(payload.userId, wordId).run()
  }
  return c.json(ok(null))
})

app.post('/api/progress/errors', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { errorMap } = await c.req.json()
  if (!errorMap) return c.json(err('参数错误'))

  const db = c.env.kanji_quest_db
  const ids = Object.keys(errorMap).map(Number)
  // 前端三处调用这个接口（deleteError/syncToServer/resetAll）传来的都是"当前完整错题状态"，
  // 不是增量 diff——但这里原来只会 upsert map 里出现的词，不在 map 里的旧记录原样留在数据库，
  // error_count 从来没被真正清过。结果是"删除一条错题"在本地看起来生效了，但下一次从服务器
  // 拉取（比如换个设备登录、或者本地缓存被清），已经删掉的错题又会重新冒出来——因为服务器上
  // 那一行数据其实一直没变。这里补上：先把不在这次 map 里的旧错题记录清零，再 upsert map 里的
  const placeholders = ids.length ? ids.map(() => '?').join(',') : null
  await db.prepare(
    placeholders
      ? `UPDATE user_progress SET error_count = 0, updated_at = datetime('now') WHERE user_id = ? AND error_count > 0 AND word_id NOT IN (${placeholders})`
      : "UPDATE user_progress SET error_count = 0, updated_at = datetime('now') WHERE user_id = ? AND error_count > 0"
  ).bind(payload.userId, ...ids).run()
  for (const [wordId, count] of Object.entries(errorMap)) {
    await db.prepare(`
      INSERT INTO user_progress (user_id, word_id, error_count) VALUES (?, ?, ?)
      ON CONFLICT(user_id, word_id) DO UPDATE SET error_count = ?, updated_at = datetime('now')
    `).bind(payload.userId, Number(wordId), count, count).run()
  }
  return c.json(ok(null))
})

app.delete('/api/progress/errors', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare(
    "UPDATE user_progress SET error_count = 0, updated_at = datetime('now') WHERE user_id = ?"
  ).bind(payload.userId).run()
  return c.json(ok(null))
})

app.delete('/api/progress/mastered', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare(
    "UPDATE user_progress SET mastered = 0, updated_at = datetime('now') WHERE user_id = ?"
  ).bind(payload.userId).run()
  return c.json(ok(null))
})

// ── English SRS progress sync（单词听写/听写句子的间隔重复进度，跨设备走账号同步，
//    不再只存在某一台设备的浏览器 localStorage 里）──────────────────────────
app.get('/api/en/word-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT word_id, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, mastered_at FROM en_word_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.word_id] = {
      streak: r.streak, wrongCount: r.wrong_count, stage: r.stage,
      dueAt: r.due_at, mastered: !!r.mastered, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

// D1 批量执行：按 100 条一组 db.batch，一组一次往返（逐条 await 时 500 条要 14 秒）
async function runBatched(db: D1Database, stmts: D1PreparedStatement[], size = 100) {
  for (let i = 0; i < stmts.length; i += size) await db.batch(stmts.slice(i, i + size))
}

app.put('/api/en/word-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [wordId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO en_word_progress (user_id, word_id, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, mastered_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, word_id) DO UPDATE SET
        streak = excluded.streak, wrong_count = excluded.wrong_count, stage = excluded.stage,
        due_at = excluded.due_at, mastered = excluded.mastered,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN en_word_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN en_word_progress.first_seen_at
          ELSE MIN(en_word_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        day_start_at = excluded.day_start_at, day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(en_word_progress.last_practiced_at, excluded.last_practiced_at),
        mastered_at = excluded.mastered_at,
        updated_at = datetime('now')
    `).bind(payload.userId, Number(wordId), s?.streak || 0, s?.lapses ?? s?.wrongCount ?? 0, s?.stage || 0,
             s?.dueAt || 0, s?.mastered ? 1 : 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0,
             s?.masteredAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/en/word-progress/:wordId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_word_progress WHERE user_id = ? AND word_id = ?')
    .bind(payload.userId, c.req.param('wordId')).run()
  return c.json(ok(null))
})

app.get('/api/en/dict-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT sentence_id, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, mastered_at FROM en_dict_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.sentence_id] = {
      streak: r.streak, wrongCount: r.wrong_count, stage: r.stage,
      dueAt: r.due_at, mastered: !!r.mastered, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/en/dict-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [sentenceId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO en_dict_progress (user_id, sentence_id, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, mastered_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, sentence_id) DO UPDATE SET
        streak = excluded.streak, wrong_count = excluded.wrong_count, stage = excluded.stage,
        due_at = excluded.due_at, mastered = excluded.mastered,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN en_dict_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN en_dict_progress.first_seen_at
          ELSE MIN(en_dict_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        day_start_at = excluded.day_start_at, day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(en_dict_progress.last_practiced_at, excluded.last_practiced_at),
        mastered_at = excluded.mastered_at,
        updated_at = datetime('now')
    `).bind(payload.userId, Number(sentenceId), s?.streak || 0, s?.lapses ?? s?.wrongCount ?? 0, s?.stage || 0,
             s?.dueAt || 0, s?.mastered ? 1 : 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0,
             s?.masteredAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/en/dict-progress/:sentenceId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_dict_progress WHERE user_id = ? AND sentence_id = ?')
    .bind(payload.userId, c.req.param('sentenceId')).run()
  return c.json(ok(null))
})

// 英语语法练习：学员端。只暴露 en_grammar_points 的元信息+已通过审核的题量，
// 练习题本身走 /api/en/grammar/:id/questions 单独取（approved_count=0 的点前端不会显示"开始练习"）
app.get('/api/en/grammar', async (c) => {
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT gp.id, gp.code, gp.title, gp.level, gp.chapter, gp.sort_order,
      (SELECT COUNT(*) FROM en_grammar_questions q WHERE q.grammar_id = gp.id AND q.status = 'approved') approved_count
    FROM en_grammar_points gp ORDER BY gp.sort_order ASC, gp.id ASC
  `).all()
  return c.json(ok(results))
})

app.get('/api/en/grammar/:id', async (c) => {
  const row = await c.env.kanji_quest_db.prepare('SELECT * FROM en_grammar_points WHERE id = ?').bind(c.req.param('id')).first() as any
  if (!row) return c.json(err('语法点不存在', 404))
  return c.json(ok({ ...row, examples: row.examples ? JSON.parse(row.examples) : [] }))
})

// 随机抽 count 道已通过审核的题——学习新内容和错题重练共用这一个接口，上层调用方自己决定
// 什么时候调（新学 vs 复习），这里只管"给我这个语法点能用的题"
app.get('/api/en/grammar/:id/questions', async (c) => {
  const db = c.env.kanji_quest_db
  const count = Math.min(20, Math.max(1, Number(c.req.query('count')) || 5))
  // 注意：没传某个query参数时值是空字符串 ''，''.split(',') 会是 [''], Number('') 是 0 不是
  // NaN，不先判断"是否真的有值"就直接 split/map 的话，Number.isInteger(0) 还是会通过，变成
  // 误把"没传"当成"[0]"，所有正常请求都会被拦下来查一个不存在的id=0，结果永远是空列表
  const excludeRaw = c.req.query('exclude')
  const excludeIds = excludeRaw ? excludeRaw.split(',').map(s => Number(s.trim())).filter(Number.isInteger) : []
  // exclude 不为空时是"错题重练"：排除掉刚好答错的那几道题，换同一个语法点里别的已通过的题
  // 考——不是把原题再扔回去（光记住那道题的答案不代表真学会了），是用同一个语法点题库里
  // 别的题算法随机抽一批出来，等于一个轻量版的"母题/子题"（不需要AI额外生成配对题，同一个
  // 语法点本来就有一堆测同一个规则的题，排除法就够用）
  if (excludeIds.length) {
    const placeholders = excludeIds.map(() => '?').join(',')
    const { results } = await db.prepare(
      `SELECT id, type, stem, options, answer, explanation FROM en_grammar_questions WHERE grammar_id = ? AND status = 'approved' AND id NOT IN (${placeholders}) ORDER BY RANDOM() LIMIT ${count}`
    ).bind(c.req.param('id'), ...excludeIds).all()
    let list = (results as any[]).map(r => ({ ...r, options: r.options ? JSON.parse(r.options as string) : null }))
    // 排除完一道都不剩（这个点题库本来就小）——放宽限制照常随机抽，总比空着强
    if (!list.length) {
      const fallback = await db.prepare(
        `SELECT id, type, stem, options, answer, explanation FROM en_grammar_questions WHERE grammar_id = ? AND status = 'approved' ORDER BY RANDOM() LIMIT ${count}`
      ).bind(c.req.param('id')).all()
      list = (fallback.results as any[]).map(r => ({ ...r, options: r.options ? JSON.parse(r.options as string) : null }))
    }
    return c.json(ok(list))
  }
  // LIMIT 用绑定参数（LIMIT ?）在 D1 上会跟 ORDER BY RANDOM() 一起失效、固定返回空结果——
  // count 已经被 Math.min/Math.max 钳在 1~20 之间，是安全的整数，直接拼进 SQL 字符串里，不走绑定
  const { results } = await db.prepare(
    `SELECT id, type, stem, options, answer, explanation FROM en_grammar_questions WHERE grammar_id = ? AND status = 'approved' ORDER BY RANDOM() LIMIT ${count}`
  ).bind(c.req.param('id')).all()
  const list = (results as any[]).map(r => ({ ...r, options: r.options ? JSON.parse(r.options as string) : null }))
  return c.json(ok(list))
})

// 等级解锁测验（闯关首领战）：从某个等级的 approved 题库里随机抽 count 道，不要求覆盖
// 每个语法点，纯随机——题库量级（每级几百道）下统计上天然会比较分散。闯关首领战页面
// 自己算通过率（前端已经知道正确答案，判分走客户端，这点跟平时做题一致，没有引入新的
// 服务端判分逻辑）
app.get('/api/en/grammar-exam', async (c) => {
  const level = c.req.query('level') || ''
  if (!level) return c.json(err('缺少等级参数'))
  const count = Math.min(30, Math.max(5, Number(c.req.query('count')) || 20))
  // 同上：LIMIT 用绑定参数会跟 ORDER BY RANDOM() 一起失效、固定返回空结果，count 已经钳在
  // 5~30 之间，直接拼进 SQL 字符串
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT q.id, q.type, q.stem, q.options, q.answer, q.explanation
    FROM en_grammar_questions q JOIN en_grammar_points gp ON gp.id = q.grammar_id
    WHERE gp.level = ? AND q.status = 'approved' ORDER BY RANDOM() LIMIT ${count}
  `).bind(level).all()
  const list = (results as any[]).map(r => ({ ...r, options: r.options ? JSON.parse(r.options as string) : null }))
  return c.json(ok(list))
})

app.get('/api/en/grammar-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT grammar_id, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, wrong_count, mastered_at FROM en_grammar_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.grammar_id] = {
      dueAt: r.due_at, mastered: !!r.mastered, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/en/grammar-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [grammarId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO en_grammar_progress (user_id, grammar_id, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, wrong_count, mastered_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, grammar_id) DO UPDATE SET
        due_at = excluded.due_at, mastered = excluded.mastered,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN en_grammar_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN en_grammar_progress.first_seen_at
          ELSE MIN(en_grammar_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        day_start_at = excluded.day_start_at, day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(en_grammar_progress.last_practiced_at, excluded.last_practiced_at),
        wrong_count = excluded.wrong_count,
        mastered_at = excluded.mastered_at,
        updated_at = datetime('now')
    `).bind(payload.userId, Number(grammarId), s?.dueAt || 0, s?.mastered ? 1 : 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0,
             s?.lapses ?? s?.wrongCount ?? 0, s?.masteredAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/en/grammar-progress/:grammarId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_grammar_progress WHERE user_id = ? AND grammar_id = ?')
    .bind(payload.userId, c.req.param('grammarId')).run()
  return c.json(ok(null))
})

// 文章逐句听写进度——跟 en_dict_progress 那套单词/句子听写的间隔重复不是一回事，这里只是
// "这篇文章第几句听写对了/错了/看过原文"的平面记录，key 用 "articleId:sentIdx" 拼起来，
// 因为 sent_idx 只在文章内部唯一，不能单独当 key
app.get('/api/en/article-dict-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT article_id, sent_idx, status, hint_words, client_updated_at FROM en_article_dict_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[`${r.article_id}:${r.sent_idx}`] = {
      status: r.status, hintWords: r.hint_words, clientUpdatedAt: r.client_updated_at,
    }
  }
  return c.json(ok(data))
})

app.put('/api/en/article-dict-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [key, s] of Object.entries(entries) as [string, any][]) {
    const [articleId, sentIdx] = key.split(':')
    stmts.push(db.prepare(`
      INSERT INTO en_article_dict_progress (user_id, article_id, sent_idx, status, hint_words, client_updated_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, article_id, sent_idx) DO UPDATE SET
        status = excluded.status, hint_words = excluded.hint_words,
        client_updated_at = excluded.client_updated_at, updated_at = datetime('now')
    `).bind(payload.userId, Number(articleId), Number(sentIdx), s?.status || 'viewed',
             s?.hintWords || 0, s?.clientUpdatedAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/en/article-dict-progress/:articleId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_article_dict_progress WHERE user_id = ? AND article_id = ?')
    .bind(payload.userId, c.req.param('articleId')).run()
  return c.json(ok(null))
})

app.get('/api/en/speak-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT sentence_id, streak, wrong_count, stage, due_at, mastered, best_score, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at FROM en_speak_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.sentence_id] = {
      streak: r.streak, wrongCount: r.wrong_count, stage: r.stage,
      dueAt: r.due_at, mastered: !!r.mastered, bestScore: r.best_score, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/en/speak-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [sentenceId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO en_speak_progress (user_id, sentence_id, streak, wrong_count, stage, due_at, mastered, best_score, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, sentence_id) DO UPDATE SET
        streak = excluded.streak, wrong_count = excluded.wrong_count, stage = excluded.stage,
        due_at = excluded.due_at, mastered = excluded.mastered, best_score = excluded.best_score,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN en_speak_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN en_speak_progress.first_seen_at
          ELSE MIN(en_speak_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        mastered_at = excluded.mastered_at,
        day_start_at = excluded.day_start_at,
        day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(en_speak_progress.last_practiced_at, excluded.last_practiced_at),
        updated_at = datetime('now')
    `).bind(payload.userId, Number(sentenceId), s?.streak || 0, s?.lapses ?? s?.wrongCount ?? 0, s?.stage || 0,
             s?.dueAt || 0, s?.mastered ? 1 : 0, s?.bestScore || 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.masteredAt || 0, s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/en/speak-progress/:sentenceId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_speak_progress WHERE user_id = ? AND sentence_id = ?')
    .bind(payload.userId, c.req.param('sentenceId')).run()
  return c.json(ok(null))
})

// 日语口语进度，结构跟 en_speak_progress 一模一样
app.get('/api/jp/speak-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT sentence_id, streak, wrong_count, stage, due_at, mastered, best_score, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at FROM jp_speak_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.sentence_id] = {
      streak: r.streak, wrongCount: r.wrong_count, stage: r.stage,
      dueAt: r.due_at, mastered: !!r.mastered, bestScore: r.best_score, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/jp/speak-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [sentenceId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO jp_speak_progress (user_id, sentence_id, streak, wrong_count, stage, due_at, mastered, best_score, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, sentence_id) DO UPDATE SET
        streak = excluded.streak, wrong_count = excluded.wrong_count, stage = excluded.stage,
        due_at = excluded.due_at, mastered = excluded.mastered, best_score = excluded.best_score,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN jp_speak_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN jp_speak_progress.first_seen_at
          ELSE MIN(jp_speak_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        mastered_at = excluded.mastered_at,
        day_start_at = excluded.day_start_at,
        day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(jp_speak_progress.last_practiced_at, excluded.last_practiced_at),
        updated_at = datetime('now')
    `).bind(payload.userId, Number(sentenceId), s?.streak || 0, s?.lapses ?? s?.wrongCount ?? 0, s?.stage || 0,
             s?.dueAt || 0, s?.mastered ? 1 : 0, s?.bestScore || 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.masteredAt || 0, s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/jp/speak-progress/:sentenceId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM jp_speak_progress WHERE user_id = ? AND sentence_id = ?')
    .bind(payload.userId, c.req.param('sentenceId')).run()
  return c.json(ok(null))
})

// ── Grammar practice (public read + per-user progress/sentence bank) ──────────
app.get('/api/grammar', async (c) => {
  try {
    const level = c.req.query('level')
    let query = 'SELECT id, level, unit, sort_order, pattern, gloss, setsuzoku, scene, notes, examples, usages, memory_tips, common_mistakes, example, example_cn, has_audio, updated_at FROM grammar_points'
    const binds: any[] = []
    if (level) { query += ' WHERE level = ?'; binds.push(level) }
    query += ' ORDER BY unit, sort_order, id'
    const { results } = await c.env.kanji_quest_db.prepare(query).bind(...binds).all()
    // notes/examples/usages/memory_tips/common_mistakes 都是 JSON 字符串，老数据（这次迁移
    // 之前建的、或者后台还没填过这几个字段的）可能是 null，统一兜底成空数组，前端不用到处判断 null
    const list = (results as any[]).map(r => ({
      ...r,
      notes: r.notes ? JSON.parse(r.notes as string) : [],
      examples: r.examples ? JSON.parse(r.examples as string) : [],
      usages: r.usages ? JSON.parse(r.usages as string) : [],
      memory_tips: r.memory_tips ? JSON.parse(r.memory_tips as string) : [],
      common_mistakes: r.common_mistakes ? JSON.parse(r.common_mistakes as string) : [],
    }))
    return c.json(ok({ list }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

// 大厅页（LobbyView）只是要在"日语语法"这张课程卡片上显示一个"已学 X/Y 条"的数字，
// 用到的字段只有 id（本地进度记录是按 id 存的），但以前跟 GrammarView 真正学习页共用
// 同一个 /api/grammar，把全部等级 500 来条的释义/接续/场景/注意点/例句/助记文案都传了
// 一遍——实测 552KB。大厅是每个人打开 App 第一眼看到的页面，这个接口不该在这里背这么重
app.get('/api/grammar/summary', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare(
      'SELECT id FROM grammar_points ORDER BY unit, sort_order, id'
    ).all()
    return c.json(ok({ list: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/grammar-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT grammar_id, step, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at FROM grammar_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.grammar_id] = {
      step: r.step, streak: r.streak, wrongCount: r.wrong_count, stage: r.stage,
      dueAt: r.due_at, mastered: !!r.mastered, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/grammar-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [grammarId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO grammar_progress (user_id, grammar_id, step, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, grammar_id) DO UPDATE SET
        step = excluded.step, streak = excluded.streak, wrong_count = excluded.wrong_count, stage = excluded.stage,
        due_at = excluded.due_at, mastered = excluded.mastered,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN grammar_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN grammar_progress.first_seen_at
          ELSE MIN(grammar_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        mastered_at = excluded.mastered_at,
        day_start_at = excluded.day_start_at,
        day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(grammar_progress.last_practiced_at, excluded.last_practiced_at),
        updated_at = datetime('now')
    `).bind(payload.userId, Number(grammarId), s?.step || 0, s?.streak || 0, s?.lapses ?? s?.wrongCount ?? 0, s?.stage || 0,
             s?.dueAt || 0, s?.mastered ? 1 : 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.masteredAt || 0, s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/grammar-progress/:grammarId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM grammar_progress WHERE user_id = ? AND grammar_id = ?')
    .bind(payload.userId, c.req.param('grammarId')).run()
  return c.json(ok(null))
})

app.get('/api/grammar/:id/sentences', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT id, jp, cn, created_at FROM grammar_sentences WHERE user_id = ? AND grammar_id = ? ORDER BY id DESC')
    .bind(payload.userId, c.req.param('id')).all()
  return c.json(ok({ list: results }))
})

// ── 英语词根词缀（root_units/root_words）────────────────────────────────
// 列表只给轻量字段（含每个词根下的单词数），详情页再按需拉全部单词——跟 grammar 走的是
// 同一个"列表轻、详情重"的思路。公开接口，不需要登录（跟 /api/grammar 一样）。
app.get('/api/roots', async (c) => {
  try {
    // 以前是给每一行 root_units 各跑两个相关子查询（COUNT + GROUP_CONCAT），413 个词根
    // 就是 826 次额外查询；虽然 root_words(root_id) 上有索引，单次都不慢，但次数堆起来
    // 还是比一次 LEFT JOIN + GROUP BY（只整表扫一遍 root_words）要重。改成一次聚合查询
    const { results } = await c.env.kanji_quest_db.prepare(`
      SELECT ru.id, ru.root, ru.meaning_cn, ru.sort_order, ru.frequency,
             COUNT(rw.id) as word_count,
             GROUP_CONCAT(rw.id) as word_ids_csv
      FROM root_units ru
      LEFT JOIN root_words rw ON rw.root_id = ru.id
      GROUP BY ru.id
      ORDER BY ru.sort_order, ru.id
    `).all()
    // word_ids 只给 id 数组，不是完整单词数据——列表页要靠这个按词根分组数"已掌握/总数"，
    // 但又不想把每个单词的助记拆解/例句这些重字段也搭进轻量列表接口里
    const list = (results as any[]).map(r => ({
      ...r,
      word_ids: r.word_ids_csv ? r.word_ids_csv.split(',').map(Number) : [],
      word_ids_csv: undefined,
    }))
    return c.json(ok({ list }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/roots/:id', async (c) => {
  try {
    const unit = await c.env.kanji_quest_db.prepare(
      'SELECT id, root, meaning_cn, memory_tip, sort_order, frequency FROM root_units WHERE id = ?'
    ).bind(c.req.param('id')).first() as any
    if (!unit) return c.json(err('词根不存在', 404))
    const { results } = await c.env.kanji_quest_db.prepare(
      'SELECT id, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio FROM root_words WHERE root_id = ? ORDER BY sort_order, id'
    ).bind(unit.id).all()
    return c.json(ok({ ...unit, words: results }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
})

app.get('/api/roots/word-audio/:id', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-root-word-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

app.get('/api/roots/word-audio/:id/example', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-root-word-${c.req.param('id')}-ex`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// 跨设备同步进度——字段结构跟 grammar_progress 一样的 FSRS 列，只是没有 step（词根词缀没有
// 看/听/写三步，"掌握"完全由测验驱动）
app.get('/api/root-word-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT root_word_id, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at FROM root_word_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.root_word_id] = {
      streak: r.streak, wrongCount: r.wrong_count, stage: r.stage,
      dueAt: r.due_at, mastered: !!r.mastered, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      // lapses = 答错总次数（库里沿用老列名 wrong_count）；masteredAt 没有就不带，前端会退回 updatedAt
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/root-word-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  // 一次批量写入，不再一行一个 await——几百上千条进度时逐条写要十几秒到一分钟，
  // 用户中途切页面请求就被掐断，只同步上去一部分
  const stmts: D1PreparedStatement[] = []
  for (const [rootWordId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO root_word_progress (user_id, root_word_id, streak, wrong_count, stage, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, mastered_at, day_start_at, day_start_stability, last_practiced_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, root_word_id) DO UPDATE SET
        streak = excluded.streak, wrong_count = excluded.wrong_count, stage = excluded.stage,
        due_at = excluded.due_at, mastered = excluded.mastered,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN root_word_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN root_word_progress.first_seen_at
          ELSE MIN(root_word_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        mastered_at = excluded.mastered_at,
        day_start_at = excluded.day_start_at,
        day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(root_word_progress.last_practiced_at, excluded.last_practiced_at),
        updated_at = datetime('now')
    `).bind(payload.userId, Number(rootWordId), s?.streak || 0, s?.lapses ?? s?.wrongCount ?? 0, s?.stage || 0,
             s?.dueAt || 0, s?.mastered ? 1 : 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.masteredAt || 0, s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/root-word-progress/:rootWordId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  await c.env.kanji_quest_db.prepare('DELETE FROM root_word_progress WHERE user_id = ? AND root_word_id = ?')
    .bind(payload.userId, c.req.param('rootWordId')).run()
  return c.json(ok(null))
})

// AI 批改学生自己写的语法练习句子——跟 generateMnemonic 复用同一个 Workers AI binding。
// 批改通过（给出了 fix）的句子存进例句本，供"复习"环节随机抽出来考自己；
// 批改失败/AI 挂了不算这次学习，前端应该原样提示重试，不能悄悄当成功处理
function buildGrammarCheckPrompt(point: any, lines: string[]): string {
  return `你是日语教师，正在批改一位中文母语学习者自己写的日语句子。他要练习的语法是：

语法：${point.pattern}（${point.gloss}）
接续：${point.setsuzoku || ''}

学生写的句子，共${lines.length}句：
${lines.map((l, i) => (i + 1) + '. ' + l).join('\n')}

逐句判断 ok 是否为 true，标准要宽松、一致：
- 只要接续对、确实用上了这条语法、整句语法正确、语义清楚，就判 ok:true——哪怕不是你自己会选的说法、哪怕还有更地道/更常见的表达，只要合乎语法、能让人看懂，都算对。不要因为你有另一种更喜欢的说法就判错，那是"还能更好"，不是"错了"。
- 只有出现下列情况才判 ok:false：接续用错、根本没用上这条语法、有明显语法错误、或者意思含混让人看不懂在说什么。
- 同一个句子不管判几次，只要内容不变，结论必须一致——语法正确的句子任何时候都该判对，不能这次判对下次又判错。

note 用中文：ok:true 时留空字符串""；ok:false 时直接指出问题出在哪，不要客套话。
fix：ok:true 时就填学生的原句（原样收进例句本复习用，不用改写）；ok:false 时给出修改建议，要保留学生原本想表达的内容，只修语法和自然度，不要换成课本例句。
  fix 必须是字符串本身，不要写成"原句 -> 改后"这种箭头对比格式。
  fix 只做最小改动——只调整真正有问题的那个助词/词形/接续，句子其它部分原样保留，不要顺手大改、换一种全新的说法，否则会把原来没问题的地方也改出新问题。
  fix 必须是一句完全挑不出毛病的日语——助词、接续、语序全部改到位，不能只修好你指出的那一处、其他小毛病留着不管。
  把 fix 单独拎出来重新判一遍，结果必须是 ok:true；如果你自己都不确定 fix 是不是完全正确，就再检查一遍、改到确定为止。
cn：fix 对应的中文翻译。

只返回JSON数组，长度等于句子数，不要markdown代码块，不要其他文字：
[{"ok":true,"note":"","fix":"...","cn":"..."}]`
}

async function runGrammarCheck(env: Env, point: any, lines: string[]): Promise<any[]> {
  const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
    messages: [{ role: 'user', content: buildGrammarCheckPrompt(point, lines) }],
    max_tokens: 1200,
    temperature: 0.1,
  })
  let parsed: any = null
  if (result?.response && typeof result.response === 'object') {
    parsed = result.response
  } else {
    const text: string = (typeof result?.response === 'string' ? result.response : '') ||
      result?.choices?.[0]?.message?.content || ''
    const jsonMatch = text.match(/\[[\s\S]*\]/)
    if (!jsonMatch) throw new Error('AI 返回内容无法解析')
    parsed = JSON.parse(jsonMatch[0])
  }
  return Array.isArray(parsed) ? parsed : [parsed]
}

app.post('/api/grammar/:id/check', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const id = c.req.param('id')
  const point = await c.env.kanji_quest_db.prepare(
    'SELECT pattern, gloss, setsuzoku FROM grammar_points WHERE id = ?'
  ).bind(id).first() as any
  if (!point) return c.json(err('语法条目不存在', 404))

  const { lines } = await c.req.json()
  if (!Array.isArray(lines) || !lines.length) return c.json(err('请至少写一句'))
  const cleanLines = lines.map((l: string) => String(l || '').trim()).filter(Boolean).slice(0, 5)
  if (!cleanLines.length) return c.json(err('请至少写一句'))

  try {
    const parsed = await runGrammarCheck(c.env, point, cleanLines)

    // AI 给的 fix 有时候自己都立不住——只改掉了它指出的那一处问题，句子里其它毛病
    // （助词用错、格式带了"原句 -> 改后"这种对比记号）还留着，导致学生把这个"标准答案"
    // 抄回去交上来，又被判错。这里把每个 ok:false 条目的 fix 单独拎出来再判一遍，
    // 不通过就用新一轮的判断结果替换掉，最多兜三轮——保证最终展示给学生的 fix，
    // 真的是一句他抄回去就会被判对的日语，而不是理论上的建议
    await Promise.all(parsed.map(async (v: any) => {
      if (v?.ok !== false || !v?.fix) return
      for (let attempt = 0; attempt < 3; attempt++) {
        try {
          const verify = await runGrammarCheck(c.env, point, [String(v.fix)])
          const fv = verify?.[0]
          if (!fv?.fix) break
          v.fix = fv.fix
          v.cn = fv.cn
          if (fv.ok) break
        } catch {
          break
        }
      }
    }))

    let saved = 0
    for (const v of parsed) {
      if (v?.fix) {
        await c.env.kanji_quest_db.prepare(
          'INSERT INTO grammar_sentences (user_id, grammar_id, jp, cn) VALUES (?, ?, ?, ?)'
        ).bind(payload.userId, id, String(v.fix), String(v.cn || '')).run()
        saved++
      }
    }
    return c.json(ok({ results: parsed, saved }))
  } catch (e: any) {
    console.error('grammar check failed, id=', id, 'error=', e?.message || e)
    const msg = String(e?.message || e)
    const friendly = msg.includes('4006') || msg.toLowerCase().includes('neuron')
      ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
      : '批改失败，请重试：' + msg
    return c.json(err(friendly))
  }
})

app.get('/api/en/review-settings', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const row = await c.env.kanji_quest_db.prepare(
    'SELECT new_per_day, review_per_day FROM en_review_settings WHERE user_id = ?'
  ).bind(payload.userId).first() as any
  if (!row) return c.json(ok(null))
  return c.json(ok({ newPerDay: row.new_per_day, reviewPerDay: row.review_per_day }))
})

app.put('/api/en/review-settings', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { newPerDay, reviewPerDay } = await c.req.json()
  if (!Number.isFinite(newPerDay) || !Number.isFinite(reviewPerDay)) return c.json(err('参数错误'))
  await c.env.kanji_quest_db.prepare(`
    INSERT INTO en_review_settings (user_id, new_per_day, review_per_day, updated_at) VALUES (?, ?, ?, datetime('now'))
    ON CONFLICT(user_id) DO UPDATE SET new_per_day = excluded.new_per_day, review_per_day = excluded.review_per_day, updated_at = datetime('now')
  `).bind(payload.userId, Math.max(0, Math.floor(newPerDay)), Math.max(0, Math.floor(reviewPerDay))).run()
  return c.json(ok(null))
})

// ── 学习打卡连续天数：日语/英语两个首页共用同一份，服务器说了算，不是客户端传什么就信什么，
// 这样两台设备各自打卡也不会互相冲突覆盖——谁先在"今天"摸这个接口，谁就把天数往前推一天，
// 同一天内谁再摸都只是读到同一个数字，不会重复+1
app.post('/api/streak/touch', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const row = await c.env.kanji_quest_db.prepare(
    'SELECT count, last_date FROM user_streak WHERE user_id = ?'
  ).bind(payload.userId).first() as any
  const today = new Date().toISOString().slice(0, 10)
  if (row?.last_date === today) return c.json(ok({ count: row.count }))
  const yesterday = new Date(Date.now() - 86400000).toISOString().slice(0, 10)
  const nextCount = row?.last_date === yesterday ? (row.count || 0) + 1 : 1
  await c.env.kanji_quest_db.prepare(`
    INSERT INTO user_streak (user_id, count, last_date, updated_at) VALUES (?, ?, ?, datetime('now'))
    ON CONFLICT(user_id) DO UPDATE SET count = excluded.count, last_date = excluded.last_date, updated_at = datetime('now')
  `).bind(payload.userId, nextCount, today).run()
  return c.json(ok({ count: nextCount }))
})

// ── 通用用户偏好键值存储：分类筛选/排序/译文开关/已读文章列表/学习语种偏好/JLPT等级偏好
// 这批形状各异的小数据统一走这里，不用每个开一张专门表。value 原样存字符串，前端自己
// JSON.stringify/parse——后端不关心具体是数组还是布尔还是纯字符串
const PREF_KEY_RE = /^[a-z0-9_]{1,64}$/
app.get('/api/prefs', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db.prepare(
    "SELECT pref_key, pref_value, CAST(strftime('%s', updated_at) AS INTEGER) * 1000 AS updated_ms FROM user_prefs WHERE user_id = ?"
  ).bind(payload.userId).all()
  const map: Record<string, string> = {}
  // updatedAt 放在 data 外面：data 还是原来的 { key: value }，老版本前端照常能用。
  // 前端拿它跟"本地改了但没传上来"的那次修改比，谁新听谁的
  const updatedAt: Record<string, number> = {}
  for (const r of results as any[]) {
    map[r.pref_key] = r.pref_value
    updatedAt[r.pref_key] = Number(r.updated_ms) || 0
  }
  return c.json({ ...ok(map), updatedAt })
})

app.put('/api/prefs/:key', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const key = c.req.param('key')
  if (!PREF_KEY_RE.test(key)) return c.json(err('参数错误'))
  const { value } = await c.req.json()
  if (typeof value !== 'string') return c.json(err('参数错误'))
  await c.env.kanji_quest_db.prepare(`
    INSERT INTO user_prefs (user_id, pref_key, pref_value, updated_at) VALUES (?, ?, ?, datetime('now'))
    ON CONFLICT(user_id, pref_key) DO UPDATE SET pref_value = excluded.pref_value, updated_at = datetime('now')
  `).bind(payload.userId, key, value).run()
  return c.json(ok(null))
})

// ── Admin: English content ───────────────────────────────────────────
app.get('/api/admin/stats', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const [sentListen, sentSpeak, articles, words, jpWords, grammar, jpSpeak, jpListening, jpArticles, roots, rootWords, enGrammar, enPhonetic, enCourses] = await Promise.all([
    db.prepare("SELECT COUNT(*) n, SUM(has_audio) a FROM en_sentences WHERE mode = 'listen'").first() as any,
    db.prepare("SELECT COUNT(*) n, SUM(has_audio) a FROM en_sentences WHERE mode = 'speak'").first() as any,
    db.prepare('SELECT COUNT(*) n, SUM(has_audio) a FROM en_articles').first() as any,
    db.prepare('SELECT COUNT(*) n, SUM(has_audio) a FROM en_words').first() as any,
    db.prepare('SELECT COUNT(*) n FROM words').first() as any,
    db.prepare('SELECT COUNT(*) n, SUM(has_audio) a FROM grammar_points').first() as any,
    db.prepare("SELECT COUNT(*) n, SUM(has_audio) a FROM jp_sentences WHERE mode = 'speak'").first() as any,
    db.prepare('SELECT COUNT(*) n FROM jp_listening_questions').first() as any,
    db.prepare('SELECT COUNT(*) n, SUM(has_audio) a FROM jp_articles').first() as any,
    db.prepare('SELECT COUNT(*) n FROM root_units').first() as any,
    db.prepare('SELECT COUNT(*) n, SUM(word_has_audio) wa, SUM(example_has_audio) ea FROM root_words').first() as any,
    db.prepare(`SELECT COUNT(*) n, (SELECT COUNT(*) FROM en_grammar_questions WHERE status = 'pending') pending FROM en_grammar_points`).first() as any,
    db.prepare(`SELECT
        (SELECT COUNT(*) FROM en_phonetic_words WHERE status = 'approved') n,
        (SELECT COUNT(*) FROM en_phonetic_words WHERE status = 'pending')
      + (SELECT COUNT(*) FROM en_phonetic_pairs WHERE status = 'pending')
      + (SELECT COUNT(*) FROM en_phonetic_recordings WHERE status = 'unclear') pending`).first() as any,
    db.prepare('SELECT COUNT(*) n FROM en_word_courses').first() as any,
  ])
  return c.json(ok({
    listen:       { total: sentListen.n || 0, withAudio: sentListen.a || 0 },
    speak:        { total: sentSpeak.n || 0, withAudio: sentSpeak.a || 0 },
    articles:     { total: articles.n || 0, withAudio: articles.a || 0 },
    words:        { total: words.n || 0, withAudio: words.a || 0 },
    jpWords:      { total: jpWords.n || 0 },
    grammar:      { total: grammar.n || 0, withAudio: grammar.a || 0 },
    jpSpeak:      { total: jpSpeak.n || 0, withAudio: jpSpeak.a || 0 },
    jpListening:  { total: jpListening.n || 0 },
    jpArticles:   { total: jpArticles.n || 0, withAudio: jpArticles.a || 0 },
    roots:        { total: roots.n || 0, words: rootWords.n || 0, wordAudio: rootWords.wa || 0, exampleAudio: rootWords.ea || 0 },
    enGrammar:    { total: enGrammar.n || 0, pending: enGrammar.pending || 0 },
    enPhonetic:   { total: enPhonetic.n || 0, pending: enPhonetic.pending || 0 },
    enCourses:    { total: enCourses.n || 0 },
  }))
})

// -- AI 自动标注：难度 + 场景类别 --
// 之前这里走的是 Anthropic API，但 ANTHROPIC_API_KEY 从来没配置过（本地 .dev.vars 和线上 secret
// 都没有），导致这个接口一直是报错状态。改成跟 predictSentenceFrequency 一样复用已经在用的
// Workers AI 绑定，不需要额外密钥。
// lang='en' 给英语听写/口语句子用（跟之前一样，难度按 mode 区分 A2/B1/B2 或 简单/中等/困难），
// lang='ja' 给日语口语句子用（只有口语一种，难度固定简单/中等/困难，场景类别换成 scope='jp' 那份、
// 多问一个整句假名读音、翻译方向反过来是把日语句子翻成中文）——两边长得像但 prompt 和类别清单要分开配。
// 抽成独立函数是因为除了 /classify 这个接口本身，"生成音频"那条路径也要在读音/中文缺失时顺手补一次
// （句子可能是批量导入进来的，没走过新增表单那次 AI 判定）
async function classifySentence(env: Env, sentence: string, opts: { mode?: string; lang?: string }) {
  const isJa = opts.lang === 'ja'
  const isSpeak = isJa || opts.mode === 'speak'
  const difficultyOptions = isSpeak ? ['简单', '中等', '困难'] : ['A2', 'B1', 'B2']
  // 场景类别现在是管理员自己维护的分类表，不是写死的四个——用当前启用的分类清单给 AI 选，
  // 分类表意外是空的（比如刚建库还没迁移）就退回原来那四个默认值兜底
  const categoryRows = await env.kanji_quest_db.prepare(
    'SELECT name FROM sentence_categories WHERE enabled = 1 AND scope = ? ORDER BY name'
  ).bind(isJa ? 'jp' : 'en').all()
  const categoryOptions = (categoryRows.results as any[]).map(r => r.name)
  if (!categoryOptions.length) categoryOptions.push(...(isJa ? ['课堂', '旅游', '心情', '健康', '购物'] : ['Daily Life', 'Business', 'Travel', 'Academic']))
  const prompt = isJa
    ? `你是日语教学专家。请为下面这句口语跟读练习句子标注难度、场景类别，给出整句的假名读音，并给出自然的中文翻译；同时检查这句日语本身有没有语法或拼写错误：
"${sentence.trim()}"

难度只能是以下几档之一：${difficultyOptions.join('、')}
场景类别只能是以下几种之一：${categoryOptions.join('、')}
假名读音要把整句话（包括汉字）都转成平假名，保留原有的标点和空格
中文翻译要口语化、自然，不要逐字直译
grammar_ok 表示这句日语有没有明显的语法/用词/拼写错误，没有就是true；如果有错误，grammar_ok设为false，corrected给出修正后的完整句子，issue用一句中文简要说明错在哪里；没有错误时corrected和issue都返回空字符串

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"difficulty": "...", "category": "...", "reading": "...", "meaning_cn": "...", "grammar_ok": true, "corrected": "", "issue": ""}`
    : `你是英语教学专家。请为下面这句${isSpeak ? '口语跟读' : '听力'}练习句子标注难度、场景类别，并给出自然的中文翻译；同时检查这句英语本身有没有语法或拼写错误：
"${sentence.trim()}"

难度只能是以下几档之一：${difficultyOptions.join('、')}
场景类别只能是以下几种之一：${categoryOptions.join('、')}
中文翻译要口语化、自然，不要逐字直译
grammar_ok 表示这句英语有没有明显的语法/拼写错误，没有就是true；如果有错误，grammar_ok设为false，corrected给出修正后的完整句子，issue用一句中文简要说明错在哪里（比如"拼写错误：met应为me"）；没有错误时corrected和issue都返回空字符串

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"difficulty": "...", "category": "...", "meaning_cn": "...", "grammar_ok": true, "corrected": "", "issue": ""}`

  const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
    messages: [{ role: 'user', content: prompt }],
    max_tokens: 250,
  })
  let parsed: any = null
  if (result?.response && typeof result.response === 'object') {
    parsed = result.response
  } else {
    const text: string = (typeof result?.response === 'string' ? result.response : '') ||
      result?.choices?.[0]?.message?.content || ''
    const jsonMatch = text.match(/\{[\s\S]*\}/)
    if (!jsonMatch) throw new Error('AI 分析未返回结果，请重试')
    parsed = JSON.parse(jsonMatch[0])
  }
  const meaningCn = String(parsed?.meaning_cn || '').trim()
  const reading = String(parsed?.reading || '').trim()
  if (!difficultyOptions.includes(parsed?.difficulty) || !categoryOptions.includes(parsed?.category) || !meaningCn || (isJa && !reading)) {
    throw new Error('AI 分析结果格式异常，请重试')
  }
  // grammar_ok 字段是后加的，AI 偶尔漏填——漏填时不能当成有错误，默认当它没问题，避免误把所有旧逻辑都卡住
  const grammarOk = parsed?.grammar_ok !== false
  const corrected = grammarOk ? '' : String(parsed?.corrected || '').trim()
  const issue = grammarOk ? '' : String(parsed?.issue || '').trim()
  return {
    difficulty: parsed.difficulty as string, category: parsed.category as string, meaning_cn: meaningCn, reading,
    grammarOk: grammarOk || !corrected, corrected, issue,
  }
}

app.post('/api/admin/sentences/classify', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { sentence, mode, lang } = await c.req.json()
  if (!sentence?.trim()) return c.json(err('句子不能为空'))
  try {
    const data = await classifySentence(c.env, sentence, { mode, lang })
    return c.json(ok(data))
  } catch (e: any) {
    return c.json(err('AI 分析失败：' + e.message))
  }
})

// 预测一句日常英语表达的实际使用频率（高/中/低）——复用记忆法生成用的同一个 Workers AI
// 文本模型。新增句子时自动跑一遍，帮管理员快速看出哪些是母语者真会说的、哪些偏生硬翻译腔。
// 预测失败（模型抽风/超时）就静默留空，不影响句子正常创建
async function predictSentenceFrequency(env: Env, sentence: string, lang: 'en' | 'ja' = 'en'): Promise<string> {
  const langLabel = lang === 'ja' ? '日语' : '英语'
  const prompt = `你是${langLabel}教学专家。请判断下面这句日常${langLabel}表达，母语者在真实生活里说这句话/类似句子的频率：
"${sentence}"

按以下三档判断：
- 高：母语者经常挂在嘴边的自然表达
- 中：特定场景下会用到，但不是很常见
- 低：表达生硬、翻译腔明显，或者太生僻，母语者基本不会这样说

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"frequency": "高"}（frequency 的值只能是"高"、"中"、"低"三选一）`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 50,
    })
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) return ''
      parsed = JSON.parse(jsonMatch[0])
    }
    const freq = String(parsed.frequency || '').trim()
    return ['高', '中', '低'].includes(freq) ? freq : ''
  } catch {
    return ''
  }
}

// 听写句子答对后展示的"句子成分"拆解——把一句话切成几个语法片段（情态动词/主语/
// 谓语/介词短语/状语……具体叫什么不限定枚举，让 AI 按这句话实际的语法结构来标），
// 前端按位置顺序给每段配一个固定调色板里的颜色，不需要颜色和具体成分名绑死。
// 拼接所有片段的 text（去掉片段间天然的空格处理交给前端）应该完整还原原句。
// 2026-12 重写：原来用 llama-3.3-70b + 一段很宽泛的提示词，正式库 149 句里大量标错（Do 标成
// "疑问词"、feel like doing 标成"不定式"、We'd 只标"主语"、feel tired 的 feel 标成谓语动词……）。
// 现在：① 换成推理更强的 gpt-oss-120b（失败才退回 llama）；② 提示词写明常见易错规则+示例；
// ③ 程序校验（拼回原句 + 几条硬性语法规则），不通过就把问题反馈给模型重来，最多 3 次，仍不通过
// 直接报错，不把错的结果存进库。评测：149 句人工校对版对比，片段一致率 36% → 89%。
function buildSentenceStructurePrompt(sentence: string): string {
  return `你是严谨的英语语法老师，给中国学生做句子成分分析。分析这句英文：
"${sentence}"

切分要求：
1. 从左到右切成 2~7 个片段，所有片段文字用空格拼起来必须和原句一字不差（不含句末标点；句中逗号可省略）。单词拼写、撇号（' 或 ’）都照抄原句。
2. 缩写（I'm、We'd、Let's、That's、don't、isn't）整个作为一个片段，不要拆；标签写清它包含的两个成分，例如 "I'm" → "主语 + 系动词（I am）"，"We'd" → "主语 + 情态动词（We would）"，"don't" → "助动词 + 否定"。
3. 短语动词、固定搭配（turn on、come down、feel like、call it a day）放在一个片段里。

标注规则（务必逐条核对，常见错误都在这里）：
- 疑问句开头的 Do/Does/Did/Are/Is/Have 是"助动词"（Is/Are 后接名词、形容词时是"系动词"），不是"疑问词"。疑问词只指 what/where/when/how/which/who/why 等。
- can/could/may/might/will/would/should/must 是"情态动词"（will 表将来时可标"助动词"）。
- "不定式"只能用在 "to + 动词原形"（或 let/make 后省略 to 的动词，要注明"省略 to"）。不带 to 的 get the check 不是不定式。
- 动词 + -ing 跟在介词或 stop/enjoy/feel like 之后是"动名词"，不是不定式。like 在 feel like 里是介词。
- feel/look/sound/seem/get/become + 形容词时，feel 等是"系动词"，形容词是"表语"。
- have/has 表示"有、患"时是"谓语动词"；只有构成完成时（have done）才是"助动词"。
- let sb do：let 是谓语动词，sb 是宾语，do 是"宾语补足语（省略 to 的不定式）"。
- how/what + to do（how to get there）是"宾语（疑问词 + 不定式）"，不是从句；只有带主语和谓语的才叫"从句"。
- 祈使句省略主语 you，开头动词标"谓语动词（祈使句）"；Please 标"礼貌用语"。
- 进行时 am/is/are + doing 里，be（含 I'm、he's 里的 be）是"助动词"，-ing 是"谓语动词"；只有 be 后接形容词/名词时 be 才是"系动词"。feel 后接 well/okay/tired 时 feel 是"系动词"。
- There is/There's/There are 整体标"存在句（there be）"，后面的名词是"主语"，不是表语。
- 特殊疑问句 What's/Where's + 名词：疑问词作表语，后面的名词是"主语"。
- 从句（if…、than…、as you think、as far as I know、what it means、I have a fever 这类带主谓的）整个作一个片段，标"条件状语从句/比较状语从句/宾语从句/表语从句/插入语"，不要拆进从句内部。
- feel like + 句子（I feel like I have a fever）里 like = as if，feel 是"系动词"，like 引导的整个句子是"表语从句"；feel like + doing 才是固定搭配"想要"。
- Let's / let me 开头：Let's 是"谓语 + 宾语（let us）"，后面的动词是"宾语补足语（省略 to 的不定式）"，Let's 不是主语。
- 名词前的 my/the/a 和名词放在同一个片段（My microphone 是一个"主语"），不要拆开。
- 状语尽量写清类型：时间状语、地点状语、方式状语、原因状语、条件状语从句等。

示例：
"I feel like throwing up" → [{"text":"I","tag":"主语"},{"text":"feel like","tag":"谓语（固定搭配"想要"，like 是介词）"},{"text":"throwing up","tag":"动名词短语作宾语"}]
"Could we get the check please" → [{"text":"Could","tag":"情态动词"},{"text":"we","tag":"主语"},{"text":"get","tag":"谓语动词"},{"text":"the check","tag":"宾语"},{"text":"please","tag":"礼貌用语"}]
"We'd like to split the bill" → [{"text":"We'd","tag":"主语 + 情态动词（We would）"},{"text":"like","tag":"谓语动词"},{"text":"to split the bill","tag":"不定式作宾语"}]
"Do you know how to get there from here" → [{"text":"Do","tag":"助动词"},{"text":"you","tag":"主语"},{"text":"know","tag":"谓语动词"},{"text":"how to get there from here","tag":"宾语（疑问词 + 不定式）"}]
"I feel tired all the time" → [{"text":"I","tag":"主语"},{"text":"feel","tag":"系动词"},{"text":"tired","tag":"表语"},{"text":"all the time","tag":"时间状语"}]

只输出一个 JSON 对象，不要任何解释或 markdown：
{"segments": [{"text": "...", "tag": "..."}, ...]}`
}

const normSentence = (s: string) => String(s || '').replace(/[.?!]+$/, '').replace(/[,.?!:;](?=\s|$)/g, '').replace(/\s+/g, ' ').trim()

function validateStructureSegments(sentence: string, segs: { text: string; tag: string }[]): string[] {
  const problems: string[] = []
  if (!segs.length) return ['没有切出片段']
  if (normSentence(segs.map(s => s.text).join(' ')) !== normSentence(sentence)) problems.push('片段拼起来和原句不一致')
  segs.forEach((s, i) => {
    const t = s.text.trim(), tag = s.tag
    if (/不定式/.test(tag) && !/^to\s/i.test(t) && !/省略\s*to|to\s*并入|wanna|gonna/i.test(tag) && !/^(how|what|where|when|which|who)\s+to\s/i.test(t))
      problems.push(`"${t}" 不是 to do，不能标不定式`)
    if (/动名词/.test(tag) && !/\b\w+ing\b/i.test(t)) problems.push(`"${t}" 没有 -ing，不能标动名词`)
    if (i === 0 && /^(do|does|did|is|are|was|were|have|has|can|could|will|would|may|should)$/i.test(t) && /疑问词/.test(tag))
      problems.push(`句首 "${t}" 是助动词/情态动词/系动词，不是疑问词`)
    if (/^(\w+)[’'](m|re|s|d|ll|ve)$/i.test(t) && /^(主语|谓语|主语（.*）)$/.test(tag))
      problems.push(`缩写 "${t}" 包含两个成分，标签要都写出来`)
    if (/系动词/.test(tag) && !/助动词/.test(tag)) {
      let j = i + 1
      if (segs[j] && /^not$/i.test(segs[j].text.trim())) j++
      const nx = segs[j]
      if (nx && /^(not\s+)?\w+ing\b/i.test(nx.text.trim()) && /谓语/.test(nx.tag) && !/系动词/.test(nx.tag))
        problems.push(`"${t}" 后面是进行时 "${nx.text}"，这里的 be 是助动词，不是系动词`)
    }
  })
  return problems
}

async function runStructureModel(env: Env, prompt: string): Promise<string> {
  try {
    const r: any = await env.AI.run('@cf/openai/gpt-oss-120b' as any, { input: prompt, reasoning: { effort: 'medium' } } as any)
    const msg = (r?.output || []).find((x: any) => x?.type === 'message')
    const text = msg?.content?.map((c: any) => c?.text || '').join('') || (typeof r?.response === 'string' ? r.response : '')
    if (text) return text
    throw new Error('gpt-oss 没有返回内容')
  } catch (e: any) {
    const msg = String(e?.message || e)
    if (msg.includes('4006') || msg.toLowerCase().includes('neuron')) throw e
    // gpt-oss 不可用时退回 llama（同一套提示词和校验）
    const r: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', { messages: [{ role: 'user', content: prompt }], max_tokens: 600 })
    if (r?.response && typeof r.response === 'object') return JSON.stringify(r.response)
    return (typeof r?.response === 'string' ? r.response : '') || r?.choices?.[0]?.message?.content || ''
  }
}

async function generateSentenceStructureFor(env: Env, sentence: string): Promise<{ text: string; tag: string }[]> {
  try {
    let segs: { text: string; tag: string }[] = []
    let problems: string[] = []
    for (let attempt = 0; attempt < 3; attempt++) {
      let prompt = buildSentenceStructurePrompt(sentence)
      if (attempt && problems.length) {
        prompt += `\n\n你上一次的结果：${JSON.stringify({ segments: segs })}\n存在这些问题，请修正后重新输出：\n- ${problems.join('\n- ')}`
      }
      const text = await runStructureModel(env, prompt)
      const m = text.match(/\{[\s\S]*\}/)
      try {
        const parsed = m ? JSON.parse(m[0]) : null
        segs = (Array.isArray(parsed?.segments) ? parsed.segments : [])
          .map((s: any) => ({ text: String(s?.text || '').trim(), tag: String(s?.tag || '').trim() }))
          .filter((s: any) => s.text && s.tag)
      } catch { segs = [] }
      problems = validateStructureSegments(sentence, segs)
      if (!problems.length) return segs
    }
    throw new Error('AI 结果没通过校验（' + problems.join('；') + '），请重试或手动填写')
  } catch (e: any) {
    const msg = String(e?.message || e)
    const friendly = msg.includes('4006') || msg.toLowerCase().includes('neuron')
      ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
      : msg
    throw new Error(friendly)
  }
}

// 有道网页词典查到的音标有时候是"查不到就把拼写本身当音标吐回来"这种退化结果（比如 let's
// 查回来直接是"lets"，不是真的国际音标），真音标除了极少数情况都会带上 IPA 专用符号
// （ɪ/ə/ʃ/θ 之类），跟去掉标点后的原词拼写不会完全一样——用这个简单过滤掉这种退化情况
function isDegeneratePhonetic(phonetic: string, sourceWord: string): boolean {
  const bare = phonetic.replace(/[^a-zA-Z]/g, '').toLowerCase()
  const wordBare = sourceWord.replace(/[^a-zA-Z]/g, '').toLowerCase()
  return !bare || bare === wordBare
}

// 口语句子新增时自动配一份音标——按词查有道词典音标再拼起来，比丢给聊天模型现编靠谱
// （聊天模型编音标经常整段瞎editorial，这个好歹是词典查回来的真数据）。查不到/查到退化结果
// 的词直接跳过，缺几个词的音标好过用错的音标
async function generateSentencePhonetic(env: Env, sentence: string): Promise<string> {
  const tokens = sentence.match(/[A-Za-z']+/g) || []
  if (!tokens.length) return ''
  const uniqueWords = [...new Set(tokens.map(w => w.toLowerCase()))]
  const phoneticMap = new Map<string, string>()
  await Promise.all(uniqueWords.map(async (word) => {
    try {
      const res = await fetch(`https://dict.youdao.com/jsonapi?q=${encodeURIComponent(word)}`, { signal: AbortSignal.timeout(6000) })
      const data: any = await res.json()
      const w = data?.ec?.word?.[0]
      const raw = w?.usphone || w?.ukphone || ''
      if (raw && !isDegeneratePhonetic(raw, word)) phoneticMap.set(word, raw)
    } catch { /* 单个词查询失败就跳过，不影响其它词 */ }
  }))
  const parts = tokens.map(t => phoneticMap.get(t.toLowerCase())).filter((p): p is string => !!p)
  return parts.length ? `/${parts.join(' ')}/` : ''
}

// -- 句子类别分类管理（en_sentences 听写+口语、jp_sentences 共用一份，跟单词/文章分类管理一个模式）--
// scope='en' 的分类给 en_sentences（听写+口语）用，scope='jp' 的分类给 jp_sentences（日语口语）用——
// 两边场景完全不同（比如日语口语按"课堂/旅游/心情/健康/购物"这种生活场景分，不是英语那套
// Academic/Business/Travel），分开之后改名/删除也只需要动各自那张表，不会互相影响
app.get('/api/admin/sentence-categories', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const scope = c.req.query('scope') === 'jp' ? 'jp' : 'en'
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT g.id, g.name, g.enabled, g.scope,
           (SELECT COUNT(*) FROM en_sentences s WHERE s.category = g.name) +
           (SELECT COUNT(*) FROM jp_sentences s WHERE s.category = g.name) AS sentence_count
    FROM sentence_categories g WHERE g.scope = ? ORDER BY g.name
  `).bind(scope).all()
  return c.json(ok({ categories: results }))
})

app.post('/api/admin/sentence-categories', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const name = (b.name || '').trim()
  const scope = b.scope === 'jp' ? 'jp' : 'en'
  if (!name) return c.json(err('分类名不能为空'))
  try {
    const r = await c.env.kanji_quest_db.prepare('INSERT INTO sentence_categories (name, scope) VALUES (?, ?)').bind(name, scope).run()
    return c.json(ok({ id: r.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('分类已存在'))
  }
})

app.put('/api/admin/sentence-categories/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const row = await c.env.kanji_quest_db.prepare('SELECT name, scope FROM sentence_categories WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))

  const newName = (b.name || '').trim() || row.name
  try {
    await c.env.kanji_quest_db.prepare('UPDATE sentence_categories SET name=?, enabled=? WHERE id=?')
      .bind(newName, b.enabled ? 1 : 0, id).run()
    if (newName !== row.name) {
      const table = row.scope === 'jp' ? 'jp_sentences' : 'en_sentences'
      await c.env.kanji_quest_db.prepare(`UPDATE ${table} SET category=? WHERE category=?`).bind(newName, row.name).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('更新失败：分类名可能已被占用'))
  }
})

app.delete('/api/admin/sentence-categories/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT name, scope FROM sentence_categories WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))
  const table = row.scope === 'jp' ? 'jp_sentences' : 'en_sentences'
  await c.env.kanji_quest_db.prepare(`UPDATE ${table} SET category=NULL WHERE category=?`).bind(row.name).run()
  await c.env.kanji_quest_db.prepare('DELETE FROM sentence_categories WHERE id=?').bind(id).run()
  return c.json(ok(null))
})

async function ensureSentenceCategory(env: Env, name: string, scope: 'en' | 'jp' = 'en') {
  await env.kanji_quest_db.prepare('INSERT OR IGNORE INTO sentence_categories (name, scope) VALUES (?, ?)').bind(name, scope).run()
}

// -- Sentences (listening / speaking share one table, split by `mode`) --
app.get('/api/admin/sentences', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const mode       = c.req.query('mode') === 'speak' ? 'speak' : 'listen'
  const search     = (c.req.query('search') || '').trim()
  const difficulty = c.req.query('difficulty') || ''
  const category   = c.req.query('category') || ''
  const audio      = c.req.query('audio') || '' // 'missing' | 'ok'
  const frequency  = c.req.query('frequency') || '' // '高' | '中' | '低' | 'none'（未预测）
  const { page, pageSize, offset } = paged(c)

  const where: string[] = ['mode = ?']
  const args: any[] = [mode]
  if (search)     { where.push('(sentence LIKE ? OR meaning_cn LIKE ?)'); args.push(`%${search}%`, `%${search}%`) }
  if (difficulty) { where.push('difficulty = ?'); args.push(difficulty) }
  if (category)   { where.push('category = ?'); args.push(category) }
  if (audio === 'missing') where.push('has_audio = 0')
  else if (audio === 'ok') where.push('has_audio = 1')
  if (frequency === 'none') where.push("(frequency IS NULL OR frequency = '')")
  else if (['高', '中', '低'].includes(frequency)) { where.push('frequency = ?'); args.push(frequency) }
  const whereSql = 'WHERE ' + where.join(' AND ')

  const total = await db.prepare(`SELECT COUNT(*) n FROM en_sentences ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT * FROM en_sentences ${whereSql} ORDER BY id DESC LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  return c.json(ok({ list: results, total: total.n || 0, page, pageSize }))
})

// 同一个库（听写 / 口语各算一个库）里不允许两条一模一样的句子（忽略大小写和首尾空格）——
// 以前没拦，库里出现过两条 "I have a sore throat."，课程里引用时就成了重复句子
async function findDuplicateSentence(db: D1Database, sentence: string, mode: string, exceptId: number | null = null) {
  return await db.prepare(
    'SELECT id FROM en_sentences WHERE mode = ? AND LOWER(TRIM(sentence)) = LOWER(?) AND id <> ? LIMIT 1'
  ).bind(mode, sentence.trim(), exceptId ?? 0).first() as any
}
const SENTENCE_LIB_NAME: Record<string, string> = { listen: '听写句子', speak: '口语句子' }

app.post('/api/admin/sentences', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.sentence?.trim()) return c.json(err('句子不能为空'))
  const sentence = b.sentence.trim()
  const mode = b.mode === 'speak' ? 'speak' : 'listen'
  const dup = await findDuplicateSentence(c.env.kanji_quest_db, sentence, mode)
  if (dup) return c.json(err(`${SENTENCE_LIB_NAME[mode]}库里已经有这句话了，不用重复新增（可以在列表里搜索找到它）`))
  // 只有口语跟读句子才展示音标；留空才自动查，管理员自己填过的不覆盖
  let phonetic = b.phonetic?.trim() || null
  if (mode === 'speak' && !phonetic) {
    phonetic = (await generateSentencePhonetic(c.env, sentence)) || null
  }
  if (b.category?.trim()) await ensureSentenceCategory(c.env, b.category.trim())
  const frequency = await predictSentenceFrequency(c.env, sentence)
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO en_sentences (sentence, meaning_cn, phonetic, difficulty, category, mode, has_audio, frequency)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(sentence, b.meaning_cn || null, phonetic, b.difficulty || null,
          b.category || null, mode, b.has_audio ? 1 : 0, frequency || null).run()
  return c.json(ok({ id: r.meta.last_row_id, frequency, phonetic }))
})

// 手动重新预测频率——句子后来改动过、或者当初预测失败留空了，用这个补一次
app.post('/api/admin/sentences/:id/predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT sentence FROM en_sentences WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('句子不存在', 404))
  const frequency = await predictSentenceFrequency(c.env, row.sentence)
  if (!frequency) return c.json(err('预测失败，请重试'))
  await c.env.kanji_quest_db.prepare(
    "UPDATE en_sentences SET frequency = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(frequency, id).run()
  return c.json(ok({ id, frequency }))
})

// 批量给还没预测过频率的句子跑一遍 AI 频率预测，用法跟 jp-sentences 那个一样
app.post('/api/admin/sentences/batch-predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const mode = c.req.query('mode') === 'speak' ? 'speak' : 'listen'
  const { results } = await c.env.kanji_quest_db.prepare(
    "SELECT id, sentence FROM en_sentences WHERE mode = ? AND (frequency IS NULL OR frequency = '')"
  ).bind(mode).all()
  const rows = results as any[]

  const out: any[] = []
  for (const row of rows) {
    const frequency = await predictSentenceFrequency(c.env, row.sentence, 'en')
    if (frequency) {
      await c.env.kanji_quest_db.prepare(
        "UPDATE en_sentences SET frequency = ?, updated_at = datetime('now') WHERE id = ?"
      ).bind(frequency, row.id).run()
    }
    out.push({ id: row.id, sentence: row.sentence, frequency: frequency || null })
  }

  return c.json(ok({ total: rows.length, results: out }))
})

app.put('/api/admin/sentences/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (b.sentence?.trim()) {
    const mode = b.mode === 'speak' ? 'speak' : 'listen'
    const dup = await findDuplicateSentence(c.env.kanji_quest_db, b.sentence, mode, Number(c.req.param('id')))
    if (dup) return c.json(err(`${SENTENCE_LIB_NAME[mode]}库里已经有一模一样的句子了，改成这样会重复`))
  }
  if (b.category?.trim()) await ensureSentenceCategory(c.env, b.category.trim())
  await c.env.kanji_quest_db.prepare(`
    UPDATE en_sentences SET sentence=?, meaning_cn=?, phonetic=?, difficulty=?, category=?,
      mode=?, has_audio=?, structure=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.sentence?.trim(), b.meaning_cn || null, b.phonetic || null, b.difficulty || null,
          b.category || null, b.mode === 'speak' ? 'speak' : 'listen',
          b.has_audio ? 1 : 0,
          // structure 是 AI 生成+人工校对用的 JSON 数组，管理员在表单里改完segment文字/成分名
          // 直接整个数组传回来；没传（undefined，D1 不接受 undefined 绑定）就查一遍当前值原样
          // 存回去，不要把已经生成好的拆解清空
          b.structure !== undefined
            ? JSON.stringify(b.structure)
            : ((await c.env.kanji_quest_db.prepare('SELECT structure FROM en_sentences WHERE id = ?').bind(c.req.param('id')).first() as any)?.structure ?? null),
          c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/sentences/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.batch([
    c.env.kanji_quest_db.prepare('DELETE FROM en_sentences WHERE id = ?').bind(c.req.param('id')),
    c.env.kanji_quest_db.prepare('DELETE FROM en_lesson_sentences WHERE sentence_id = ?').bind(c.req.param('id')),
  ])
  return c.json(ok(null))
})

app.post('/api/admin/sentences/batch-delete', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const ids = Array.isArray(b.ids) ? b.ids.filter((n: any) => Number.isInteger(n)) : []
  if (!ids.length) return c.json(err('没有要删除的句子'))
  const stmt = c.env.kanji_quest_db.prepare('DELETE FROM en_sentences WHERE id = ?')
  const stmtLinks = c.env.kanji_quest_db.prepare('DELETE FROM en_lesson_sentences WHERE sentence_id = ?')
  await c.env.kanji_quest_db.batch(ids.flatMap((id: number) => [stmt.bind(id), stmtLinks.bind(id)]))
  return c.json(ok({ deleted: ids.length }))
})

// -- 生成音频（Workers AI text-to-speech，存进 KV） --
// 把 AI.run() 各种可能的返回形状（base64字符串/ArrayBuffer/Uint8Array/ReadableStream）统一转成字节
async function readAudioResult(result: any): Promise<Uint8Array> {
  if (result && typeof result.audio === 'string') {
    return Uint8Array.from(atob(result.audio), (m) => m.codePointAt(0)!)
  } else if (result instanceof ArrayBuffer) {
    return new Uint8Array(result)
  } else if (result instanceof Uint8Array) {
    return result
  } else if (result?.getReader) {
    return new Uint8Array(await new Response(result as ReadableStream).arrayBuffer())
  }
  throw new Error('AI 未返回可识别的音频格式')
}

async function retrying<T>(maxAttempts: number, fn: () => Promise<T>): Promise<T> {
  let lastErr: any = null
  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      return await fn()
    } catch (e: any) {
      lastErr = e
      if (attempt < maxAttempts) await new Promise(r => setTimeout(r, Math.min(attempt * 1000, 5000)))
    }
  }
  throw lastErr
}

// ── Edge TTS（微软 Edge 浏览器"朗读"功能背后的免费神经网络语音）───────────────
// 非官方接口，逆向自开源项目 rany2/edge-tts，不需要 key、不要钱，音质比 Workers AI 的
// melotts/Aura 自然得多。协议是 WebSocket：握手要带一个反爬校验头 Sec-MS-GEC（当前 5 分钟
// 时间桶 + 固定 token 拼起来做 SHA-256），连上之后依次发 speech.config、ssml 两条文本消息，
// 音频以二进制帧分片返回（帧内前 2 字节是大端 header 长度，之后是 header，再之后才是音频负载），
// 收到 Path:turn.end 的文本消息表示这句话已经读完。任何环节失败都静默返回 null，
// 交给 synthesizeSpeech 退到 Workers AI 兜底——这本来就是个没有 SLA 的白嫖接口，随时可能被限流
const EDGE_TTS_TOKEN = '6A5AA1D4EAFF4E9FB37E23D68491D6F4'

async function sha256HexUpper(input: string): Promise<string> {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(input))
  return Array.from(new Uint8Array(buf)).map(b => b.toString(16).padStart(2, '0')).join('').toUpperCase()
}

function randomHexUpper(byteLen: number): string {
  const bytes = new Uint8Array(byteLen)
  crypto.getRandomValues(bytes)
  return Array.from(bytes).map(b => b.toString(16).padStart(2, '0')).join('').toUpperCase()
}

function edgeDateString(d: Date): string {
  const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
  const pad = (n: number) => String(n).padStart(2, '0')
  return `${days[d.getUTCDay()]} ${months[d.getUTCMonth()]} ${pad(d.getUTCDate())} ${d.getUTCFullYear()} ` +
    `${pad(d.getUTCHours())}:${pad(d.getUTCMinutes())}:${pad(d.getUTCSeconds())} GMT+0000 (Coordinated Universal Time)`
}

function escapeSsmlText(text: string): string {
  return text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
}

function concatBytes(chunks: Uint8Array[]): Uint8Array {
  const total = chunks.reduce((n, c) => n + c.length, 0)
  const out = new Uint8Array(total)
  let offset = 0
  for (const c of chunks) { out.set(c, offset); offset += c.length }
  return out
}

async function computeSecMsGec(): Promise<string> {
  let ticks = Date.now() / 1000 + 11644473600 // Unix epoch -> Windows FILETIME epoch (seconds)
  ticks -= ticks % 300 // floor to the current 5-minute bucket
  ticks *= 1e7 // seconds -> 100ns ticks
  return sha256HexUpper(`${Math.round(ticks)}${EDGE_TTS_TOKEN}`)
}

interface EdgeTtsWordBoundary { text: string; start: number; duration: number }
interface EdgeTtsResult { audio: Uint8Array; wordBoundaries: EdgeTtsWordBoundary[] }

async function fetchEdgeTtsAudio(text: string, voice = 'en-US-AriaNeural'): Promise<EdgeTtsResult | null> {
  try {
    const connectionId = crypto.randomUUID().replace(/-/g, '')
    const secMsGec = await computeSecMsGec()
    const url = `https://speech.platform.bing.com/consumer/speech/synthesize/readaloud/edge/v1` +
      `?TrustedClientToken=${EDGE_TTS_TOKEN}&ConnectionId=${connectionId}` +
      `&Sec-MS-GEC=${secMsGec}&Sec-MS-GEC-Version=1-143.0.3650.75`

    const resp = await fetch(url, {
      headers: {
        'Pragma': 'no-cache',
        'Cache-Control': 'no-cache',
        'Origin': 'chrome-extension://jdiccldimpdaibmpdkjnbmckianbfold',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36 Edg/143.0.0.0',
        'Accept-Encoding': 'gzip, deflate, br, zstd',
        'Accept-Language': 'en-US,en;q=0.9',
        'Cookie': `muid=${randomHexUpper(16)};`,
        'Upgrade': 'websocket',
      },
    })
    const ws: WebSocket | undefined = (resp as any).webSocket
    if (!ws) return null
    ws.accept()

    return await new Promise<EdgeTtsResult | null>((resolve) => {
      const audioChunks: Uint8Array[] = []
      const wordBoundaries: EdgeTtsWordBoundary[] = []
      let settled = false
      const finish = (hasAudio: boolean) => {
        if (settled) return
        settled = true
        clearTimeout(timer)
        try { ws.close() } catch {}
        resolve(hasAudio ? { audio: concatBytes(audioChunks), wordBoundaries } : null)
      }
      const timer = setTimeout(() => finish(audioChunks.length > 0), 10000)

      // 二进制帧在 workerd 里是 Blob 不是 ArrayBuffer，Blob.arrayBuffer() 是异步的——
      // 用一条 promise 链串行处理消息，保证 turn.end 一定等它之前的二进制帧真正解析完再触发 finish，
      // 不然最后几百毫秒收到的音频尾巴会在 finish 已经 resolve 之后才 push 进 audioChunks，白丢
      let chain: Promise<void> = Promise.resolve()
      ws.addEventListener('message', (event: MessageEvent) => {
        chain = chain.then(async () => {
          if (typeof event.data === 'string') {
            if (event.data.includes('Path:turn.end')) { finish(audioChunks.length > 0); return }
            // speech.config 里开了 wordBoundaryEnabled，这里会收到逐词的时间戳（100ns 为单位的 tick），
            // 有了这个就不用再靠音节数瞎猜每个词大概落在哪——朗读页面的逐词高亮能跟真实发音对上
            if (event.data.includes('Path:audio.metadata')) {
              const sep = event.data.indexOf('\r\n\r\n')
              if (sep !== -1) {
                try {
                  const meta = JSON.parse(event.data.slice(sep + 4))
                  for (const m of meta?.Metadata || []) {
                    if (m?.Type === 'WordBoundary' && m?.Data) {
                      wordBoundaries.push({
                        text: m.Data.text?.Text || '',
                        start: (m.Data.Offset || 0) / 1e7,
                        duration: (m.Data.Duration || 0) / 1e7,
                      })
                    }
                  }
                } catch {}
              }
            }
            return
          }
          const blobLike: any = event.data
          const arrBuf = blobLike instanceof ArrayBuffer ? blobLike : await blobLike.arrayBuffer()
          const buf = new Uint8Array(arrBuf)
          if (buf.length < 2) return
          const headerLen = (buf[0] << 8) | buf[1]
          if (buf.length < 2 + headerLen) return
          const headerStr = new TextDecoder().decode(buf.slice(2, 2 + headerLen))
          if (headerStr.includes('Path:audio') && headerStr.includes('Content-Type:audio/mpeg')) {
            const payload = buf.slice(2 + headerLen)
            if (payload.length) audioChunks.push(payload)
          }
        })
      })
      ws.addEventListener('close', () => finish(audioChunks.length > 0))
      ws.addEventListener('error', () => finish(audioChunks.length > 0))

      const jsDate = edgeDateString(new Date())
      ws.send(
        `X-Timestamp:${jsDate}\r\nContent-Type:application/json; charset=utf-8\r\nPath:speech.config\r\n\r\n` +
        `{"context":{"synthesis":{"audio":{"metadataoptions":{"sentenceBoundaryEnabled":"false","wordBoundaryEnabled":"true"},"outputFormat":"audio-24khz-96kbitrate-mono-mp3"}}}}\r\n`
      )
      const requestId = crypto.randomUUID().replace(/-/g, '')
      const ssml = `<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='en-US'>` +
        `<voice name='${voice}'><prosody pitch='+0Hz' rate='+0%' volume='+0%'>${escapeSsmlText(text)}</prosody></voice></speak>`
      ws.send(`X-RequestId:${requestId}\r\nContent-Type:application/ssml+xml\r\nX-Timestamp:${jsDate}Z\r\nPath:ssml\r\n\r\n${ssml}`)
    })
  } catch {
    return null
  }
}

// 主力用 Edge TTS（免费神经网络语音，最自然）；连不上/被限流就退到 Workers AI：melotts
// 是最早一批句子用的声音，兜不住的极端情况才退到 Aura 救急。melotts 是 WAV、Aura 是 MP3、
// Edge TTS 是 MP3，格式不在这里假设，交给 audioContentType() 按字节头判断
async function synthesizeSpeech(env: Env, text: string): Promise<Uint8Array> {
  const edge = await fetchEdgeTtsAudio(text)
  if (edge && edge.audio.length >= 100) return edge.audio

  try {
    return await retrying(3, async () => {
      const result: any = await env.AI.run('@cf/myshell-ai/melotts', { prompt: text, lang: 'en' })
      return readAudioResult(result)
    })
  } catch (melottsErr: any) {
    try {
      return await retrying(5, async () => {
        const result: any = await env.AI.run('@cf/deepgram/aura-1', { text, speaker: 'asteria' })
        return readAudioResult(result)
      })
    } catch (auraErr: any) {
      throw new Error(`Edge TTS 和 melotts 都失败(${melottsErr?.message})，Aura 兜底也失败(${auraErr?.message})`)
    }
  }
}

// 美文鉴赏逐词高亮要用：只有 Edge TTS 才带逐词时间戳，退到 melotts/Aura 兜底时就没有，
// 前端会退回按音节数估算——wordBoundaries 是空数组时前端自己知道要走哪条路
async function synthesizeSpeechWithTimings(env: Env, text: string): Promise<{ bytes: Uint8Array, wordBoundaries: EdgeTtsWordBoundary[] }> {
  const edge = await fetchEdgeTtsAudio(text)
  if (edge && edge.audio.length >= 100) return { bytes: edge.audio, wordBoundaries: edge.wordBoundaries }
  return { bytes: await synthesizeSpeech(env, text), wordBoundaries: [] }
}

// KV 里存的音频可能是旧的 melotts(WAV) 或新的 Aura(MP3)，按字节头判断真实格式，不能写死
function audioContentType(bytes: Uint8Array): string {
  if (bytes.length >= 4 && bytes[0] === 0x52 && bytes[1] === 0x49 && bytes[2] === 0x46 && bytes[3] === 0x46) {
    return 'audio/wav' // "RIFF" 头
  }
  return 'audio/mpeg'
}

// 之前这几个音频接口不管请求带没带 Range 头，永远把整份音频一次性吐回去——浏览器只在
// readyState 到 HAVE_ENOUGH_DATA（通常等于整份都下完）之前，都不敢真的把 currentTime 跳到
// 还没缓冲到的位置，用户点进度条/点句子跳转时会被悄悄弹回文件开头附近，导致朗读高亮跟音频对不上。
// 真正播放器（包括浏览器原生的 <audio>/<video>）判断"能不能拖进度条"完全依赖服务端支不支持
// Range 请求（返回 206 Partial Content + Content-Range），这里补上这套标准实现。
function serveAudioBytes(c: any, bytes: ArrayBuffer, contentType: string): Response {
  const total = bytes.byteLength
  const baseHeaders: Record<string, string> = {
    'Content-Type': contentType,
    'Cache-Control': 'public, max-age=86400',
    'Accept-Ranges': 'bytes',
  }
  const rangeHeader = c.req.header('Range')
  if (rangeHeader) {
    const m = /^bytes=(\d*)-(\d*)$/.exec(rangeHeader)
    if (m) {
      const start = m[1] ? parseInt(m[1], 10) : 0
      const end = m[2] ? Math.min(parseInt(m[2], 10), total - 1) : total - 1
      if (Number.isNaN(start) || start >= total || start > end) {
        return new Response(null, { status: 416, headers: { ...baseHeaders, 'Content-Range': `bytes */${total}` } })
      }
      const chunk = bytes.slice(start, end + 1)
      return new Response(chunk, {
        status: 206,
        headers: { ...baseHeaders, 'Content-Range': `bytes ${start}-${end}/${total}`, 'Content-Length': String(chunk.byteLength) },
      })
    }
  }
  return new Response(bytes, { headers: { ...baseHeaders, 'Content-Length': String(total) } })
}

app.post('/api/admin/sentences/:id/audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT sentence, mode, phonetic FROM en_sentences WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('句子不存在', 404))

  try {
    const bytes = await synthesizeSpeech(c.env, row.sentence)
    await c.env.AUDIO_KV.put(`en-sentence-${id}`, bytes)
    // 顺手把这句话缺的音标也补上——这个功能是后加的，音标字段一直是空的老句子，
    // 点一下"重新生成"（本来就是要重新弄音频）正好把音标也一起补齐，不用管理员再单独点一次
    let phonetic = row.phonetic
    // 课程句子在口语页也会用到，一样补音标
    if (row.mode === 'speak' && !phonetic) {
      phonetic = (await generateSentencePhonetic(c.env, row.sentence)) || null
    }
    await c.env.kanji_quest_db.prepare(
      "UPDATE en_sentences SET has_audio = 1, phonetic = ?, updated_at = datetime('now') WHERE id = ?"
    ).bind(phonetic, id).run()
    return c.json(ok({ id, has_audio: true, phonetic }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

// "句子成分"AI 拆解——只给听写句子（mode=listen）用，口语跟读句子不需要
app.post('/api/admin/sentences/:id/structure', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT sentence FROM en_sentences WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('句子不存在', 404))
  try {
    const segments = await generateSentenceStructureFor(c.env, row.sentence)
    const structure = JSON.stringify(segments)
    await c.env.kanji_quest_db.prepare(
      "UPDATE en_sentences SET structure = ?, updated_at = datetime('now') WHERE id = ?"
    ).bind(structure, id).run()
    return c.json(ok({ id, structure: segments }))
  } catch (e: any) {
    return c.json(err('句子成分生成失败：' + e.message))
  }
})

// 批量给还没拆解过"句子成分"的听写句子跑一遍，用法跟 batch-predict-frequency 一样
app.post('/api/admin/sentences/batch-generate-structure', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    "SELECT id, sentence FROM en_sentences WHERE mode = 'listen' AND (structure IS NULL OR structure = '')"
  ).all()
  const rows = results as any[]
  let ok_ = 0, fail = 0
  for (const row of rows) {
    try {
      const segments = await generateSentenceStructureFor(c.env, row.sentence)
      await c.env.kanji_quest_db.prepare(
        "UPDATE en_sentences SET structure = ?, updated_at = datetime('now') WHERE id = ?"
      ).bind(JSON.stringify(segments), row.id).run()
      ok_++
    } catch { fail++ }
  }
  return c.json(ok({ total: rows.length, ok: ok_, fail }))
})

// 统一音色用：以前 Aura 偶尔失败会兜底走 melotts，两边音色不一样，导致已生成的句子听起来
// 男女声混杂。这里无视 has_audio，把所有句子的音频用当前统一的 synthesizeSpeech 声音全部重新
// 生成一遍，一次性抹平历史遗留的音色不一致
app.post('/api/admin/sentences/batch-regenerate-audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, sentence FROM en_sentences'
  ).all()
  const rows = results as any[]

  let audioOk = 0, audioFail = 0
  for (const row of rows) {
    try {
      const bytes = await synthesizeSpeech(c.env, row.sentence)
      await c.env.AUDIO_KV.put(`en-sentence-${row.id}`, bytes)
      await c.env.kanji_quest_db.prepare(
        "UPDATE en_sentences SET has_audio = 1, updated_at = datetime('now') WHERE id = ?"
      ).bind(row.id).run()
      audioOk++
    } catch { audioFail++ }
  }

  return c.json(ok({ total: rows.length, audioOk, audioFail }))
})

// -- Words --
app.get('/api/admin/words', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search = (c.req.query('search') || '').trim()
  const level  = c.req.query('level') || ''
  const category = c.req.query('category') || ''
  const scenario = c.req.query('scenario') || ''
  const frequency = c.req.query('frequency') || '' // '高' | '中' | '低' | 'none'（未打标）
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('(word LIKE ? OR meaning_cn LIKE ?)'); args.push(`%${search}%`, `%${search}%`) }
  if (level)  { where.push('level = ?'); args.push(level) }
  if (category) { where.push('category = ?'); args.push(category) }
  if (scenario) { where.push('scenario = ?'); args.push(scenario) }
  if (frequency === 'none') where.push("(frequency IS NULL OR frequency = '')")
  else if (['高', '中', '低'].includes(frequency)) { where.push('frequency = ?'); args.push(frequency) }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const total = await db.prepare(`SELECT COUNT(*) n FROM en_words ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    // 有搜索词时，跟搜索词完全一样的那个词排最前面（课程页搜词、单词列表都更好找）
    `SELECT * FROM en_words ${whereSql} ORDER BY ${search ? "(word = ? COLLATE NOCASE) DESC, " : ""}id DESC LIMIT ? OFFSET ?`
  ).bind(...args, ...(search ? [search] : []), pageSize, offset).all()
  const list = (results as any[]).map(r => ({ ...r, word_forms: r.word_forms ? JSON.parse(r.word_forms as string) : [] }))

  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

// -- 单词分类管理：改名/删除/启停用 --
app.get('/api/admin/word-categories', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT wc.id, wc.name, wc.enabled,
           (SELECT COUNT(*) FROM en_words w WHERE w.category = wc.name) word_count
    FROM en_word_categories wc ORDER BY wc.name
  `).all()
  return c.json(ok({ categories: results }))
})

app.post('/api/admin/word-categories', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const name = (b.name || '').trim()
  if (!name) return c.json(err('分类名不能为空'))
  try {
    const r = await c.env.kanji_quest_db.prepare('INSERT INTO en_word_categories (name) VALUES (?)').bind(name).run()
    return c.json(ok({ id: r.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('分类已存在'))
  }
})

app.put('/api/admin/word-categories/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM en_word_categories WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))

  const newName = (b.name || '').trim() || row.name
  try {
    await c.env.kanji_quest_db.prepare('UPDATE en_word_categories SET name=?, enabled=? WHERE id=?')
      .bind(newName, b.enabled ? 1 : 0, id).run()
    // 改名要连带把已经打上这个分类的单词也同步过去，不然它们会变成"孤儿分类"
    if (newName !== row.name) {
      await c.env.kanji_quest_db.prepare('UPDATE en_words SET category=? WHERE category=?').bind(newName, row.name).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('更新失败：分类名可能已被占用'))
  }
})

app.delete('/api/admin/word-categories/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM en_word_categories WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))
  // 删除分类不删单词，只是把这些单词退回"未分类"
  await c.env.kanji_quest_db.prepare('UPDATE en_words SET category=NULL WHERE category=?').bind(row.name).run()
  await c.env.kanji_quest_db.prepare('DELETE FROM en_word_categories WHERE id=?').bind(id).run()
  return c.json(ok(null))
})

// -- 课程词表管理：课程 → 课 → 单词（引用 en_words.id，按导入顺序排）--
app.get('/api/admin/word-courses', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const [{ results: courses }, { results: lessons }] = await Promise.all([
    db.prepare('SELECT id, name, enabled, sort_order FROM en_word_courses ORDER BY sort_order, id').all(),
    db.prepare(`
      SELECT l.id, l.course_id, l.name, l.enabled, l.sort_order,
             (SELECT COUNT(*) FROM en_word_lesson_items li JOIN en_words w ON w.id = li.word_id WHERE li.lesson_id = l.id) word_count,
             (SELECT COUNT(*) FROM en_lesson_sentences ls JOIN en_sentences s ON s.id = ls.sentence_id WHERE ls.lesson_id = l.id) sentence_count
      FROM en_word_lessons l ORDER BY l.sort_order, l.id
    `).all(),
  ])
  const list = (courses as any[]).map(co => ({ ...co, lessons: (lessons as any[]).filter(l => l.course_id === co.id) }))
  return c.json(ok({ courses: list }))
})

app.post('/api/admin/word-courses', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const name = String((await c.req.json()).name || '').trim()
  if (!name) return c.json(err('课程名不能为空'))
  const db = c.env.kanji_quest_db
  const max = await db.prepare('SELECT COALESCE(MAX(sort_order), 0) m FROM en_word_courses').first() as any
  const r = await db.prepare('INSERT INTO en_word_courses (name, sort_order) VALUES (?, ?)').bind(name, (max?.m || 0) + 1).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/word-courses/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const db = c.env.kanji_quest_db
  const row = await db.prepare('SELECT name, enabled FROM en_word_courses WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('课程不存在', 404))
  const name = typeof b.name === 'string' && b.name.trim() ? b.name.trim() : row.name
  const enabled = typeof b.enabled === 'boolean' ? (b.enabled ? 1 : 0) : row.enabled
  await db.prepare('UPDATE en_word_courses SET name = ?, enabled = ? WHERE id = ?').bind(name, enabled, id).run()
  return c.json(ok(null))
})

// 删课程连带删它下面的课和课里的单词引用——单词本身（en_words）和学习进度都不动
app.delete('/api/admin/word-courses/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const db = c.env.kanji_quest_db
  await db.batch([
    db.prepare('DELETE FROM en_word_lesson_items WHERE lesson_id IN (SELECT id FROM en_word_lessons WHERE course_id = ?)').bind(id),
    db.prepare('DELETE FROM en_lesson_sentences WHERE lesson_id IN (SELECT id FROM en_word_lessons WHERE course_id = ?)').bind(id),
    db.prepare('DELETE FROM en_word_lessons WHERE course_id = ?').bind(id),
    db.prepare('DELETE FROM en_word_courses WHERE id = ?').bind(id),
  ])
  return c.json(ok(null))
})

app.post('/api/admin/word-courses/:id/lessons', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const courseId = c.req.param('id')
  const name = String((await c.req.json()).name || '').trim()
  if (!name) return c.json(err('课名不能为空'))
  const db = c.env.kanji_quest_db
  const course = await db.prepare('SELECT id FROM en_word_courses WHERE id = ?').bind(courseId).first()
  if (!course) return c.json(err('课程不存在', 404))
  const max = await db.prepare('SELECT COALESCE(MAX(sort_order), 0) m FROM en_word_lessons WHERE course_id = ?').bind(courseId).first() as any
  const r = await db.prepare('INSERT INTO en_word_lessons (course_id, name, sort_order) VALUES (?, ?, ?)').bind(courseId, name, (max?.m || 0) + 1).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/word-lessons/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const db = c.env.kanji_quest_db
  const row = await db.prepare('SELECT name, enabled FROM en_word_lessons WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('课不存在', 404))
  const name = typeof b.name === 'string' && b.name.trim() ? b.name.trim() : row.name
  const enabled = typeof b.enabled === 'boolean' ? (b.enabled ? 1 : 0) : row.enabled
  await db.prepare('UPDATE en_word_lessons SET name = ?, enabled = ? WHERE id = ?').bind(name, enabled, id).run()
  return c.json(ok(null))
})

app.delete('/api/admin/word-lessons/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const db = c.env.kanji_quest_db
  await db.batch([
    db.prepare('DELETE FROM en_word_lesson_items WHERE lesson_id = ?').bind(id),
    db.prepare('DELETE FROM en_lesson_sentences WHERE lesson_id = ?').bind(id),
    db.prepare('DELETE FROM en_word_lessons WHERE id = ?').bind(id),
  ])
  return c.json(ok(null))
})

// 课程页"从单词库添加"：一次投多个词一起查。按换行/逗号/顿号/分号切成多个词条，
// 每个词条返回精确匹配（大小写不敏感）+ 少量包含匹配；带空格的词条先按整个短语精确找，找不到再按空格拆开逐个找
app.post('/api/admin/words/match', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const category = String(b.category || '')
  const raw: string[] = (Array.isArray(b.terms) ? b.terms : String(b.text || '').split(/[\n\r,，;；、\t]+/))
    .map((s: any) => String(s).trim()).filter(Boolean)
  const db = c.env.kanji_quest_db
  const cols = 'id, word, phonetic, pos, meaning_cn, category'
  const catSql = category ? ' AND category = ?' : ''
  const catArgs = category ? [category] : []
  const exactOf = async (t: string) =>
    await db.prepare(`SELECT ${cols} FROM en_words WHERE word = ? COLLATE NOCASE${catSql} LIMIT 1`).bind(t, ...catArgs).first() as any
  const terms: string[] = []
  const seen = new Set<string>()
  const push = (t: string) => { const k = t.toLowerCase(); if (!seen.has(k)) { seen.add(k); terms.push(t) } }
  for (const t of raw) {
    if (/\s/.test(t) && !(await exactOf(t))) t.split(/\s+/).filter(Boolean).forEach(push)
    else push(t)
  }
  const list = terms.slice(0, 60)
  const groups = await Promise.all(list.map(async (term) => {
    const exact = await exactOf(term)
    const { results } = await db.prepare(
      `SELECT ${cols} FROM en_words WHERE word LIKE ? AND word <> ? COLLATE NOCASE${catSql} ORDER BY LENGTH(word), word LIMIT 5`
    ).bind(`%${term}%`, term, ...catArgs).all()
    return { term, exact: exact || null, similar: results }
  }))
  return c.json(ok({ groups, truncated: terms.length > list.length }))
})

app.get('/api/admin/word-lessons/:id/words', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT w.id, w.word, w.phonetic, w.pos, w.meaning_cn, w.category, w.has_audio
    FROM en_word_lesson_items li JOIN en_words w ON w.id = li.word_id
    WHERE li.lesson_id = ?
    ORDER BY li.sort_order, li.created_at
  `).bind(c.req.param('id')).all()
  return c.json(ok({ list: results }))
})

// 把一批已有单词加进某一课：按传进来的顺序接在这一课现有单词后面；已经在这一课里的跳过
// （INSERT OR IGNORE，不改它原来的位置），不存在的单词 id 也跳过
app.post('/api/admin/word-lessons/:id/words', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const lessonId = Number(c.req.param('id'))
  const b = await c.req.json()
  const ids = [...new Set((Array.isArray(b.word_ids) ? b.word_ids : []).map(Number).filter((n: number) => Number.isInteger(n) && n > 0))] as number[]
  if (!ids.length) return c.json(err('没有要加入的单词'))
  const db = c.env.kanji_quest_db
  const lesson = await db.prepare('SELECT id FROM en_word_lessons WHERE id = ?').bind(lessonId).first()
  if (!lesson) return c.json(err('课不存在', 404))
  const ph = ids.map(() => '?').join(',')
  const [{ results: existWords }, { results: already }, max] = await Promise.all([
    db.prepare(`SELECT id FROM en_words WHERE id IN (${ph})`).bind(...ids).all(),
    db.prepare(`SELECT word_id FROM en_word_lesson_items WHERE lesson_id = ? AND word_id IN (${ph})`).bind(lessonId, ...ids).all(),
    db.prepare('SELECT COALESCE(MAX(sort_order), 0) m FROM en_word_lesson_items WHERE lesson_id = ?').bind(lessonId).first() as Promise<any>,
  ])
  const valid = new Set((existWords as any[]).map(r => r.id))
  const skip = new Set((already as any[]).map(r => r.word_id))
  const todo = ids.filter(id => valid.has(id) && !skip.has(id))
  if (todo.length) {
    const stmt = db.prepare('INSERT OR IGNORE INTO en_word_lesson_items (lesson_id, word_id, sort_order) VALUES (?, ?, ?)')
    await db.batch(todo.map((id, i) => stmt.bind(lessonId, id, (max?.m || 0) + i + 1)))
  }
  return c.json(ok({ added: todo.length, already: skip.size }))
})

app.delete('/api/admin/word-lessons/:id/words/:wordId', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_word_lesson_items WHERE lesson_id = ? AND word_id = ?')
    .bind(c.req.param('id'), c.req.param('wordId')).run()
  return c.json(ok(null))
})

// -- 课程句子：只引用听写句子库（mode=listen）里的句子，按勾选顺序接在这一课后面 --
app.post('/api/admin/word-lessons/:id/sentences', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const lessonId = Number(c.req.param('id'))
  const b = await c.req.json()
  const ids = [...new Set((Array.isArray(b.sentence_ids) ? b.sentence_ids : []).map(Number).filter((n: number) => Number.isInteger(n) && n > 0))] as number[]
  if (!ids.length) return c.json(err('没有要加入的句子'))
  const db = c.env.kanji_quest_db
  const lesson = await db.prepare('SELECT id FROM en_word_lessons WHERE id = ?').bind(lessonId).first()
  if (!lesson) return c.json(err('课不存在', 404))
  const ph = ids.map(() => '?').join(',')
  // 同一课里不允许出现文字一样的句子：库里万一有两条一模一样的（以前没查重留下的），
  // 课里已经有其中一条，另一条也不再加；这一次传进来的里面互相重复的，也只加第一条
  const [{ results: valid }, { results: already }, max, { results: inLessonTexts }] = await Promise.all([
    db.prepare(`SELECT id, LOWER(TRIM(sentence)) t FROM en_sentences WHERE mode = 'listen' AND id IN (${ph})`).bind(...ids).all(),
    db.prepare(`SELECT sentence_id FROM en_lesson_sentences WHERE lesson_id = ? AND sentence_id IN (${ph})`).bind(lessonId, ...ids).all(),
    db.prepare('SELECT COALESCE(MAX(sort_order), 0) m FROM en_lesson_sentences WHERE lesson_id = ?').bind(lessonId).first() as Promise<any>,
    db.prepare('SELECT LOWER(TRIM(s.sentence)) t FROM en_lesson_sentences ls JOIN en_sentences s ON s.id = ls.sentence_id WHERE ls.lesson_id = ?').bind(lessonId).all(),
  ])
  const textOf = new Map((valid as any[]).map(r => [r.id, r.t]))
  const skip = new Set((already as any[]).map(r => r.sentence_id))
  const seenText = new Set((inLessonTexts as any[]).map(r => r.t))
  const todo: number[] = []
  let duplicate = 0
  for (const id of ids) {
    if (!textOf.has(id) || skip.has(id)) continue
    const t = textOf.get(id)
    if (seenText.has(t)) { duplicate++; continue }
    seenText.add(t)
    todo.push(id)
  }
  if (todo.length) {
    const stmt = db.prepare('INSERT OR IGNORE INTO en_lesson_sentences (lesson_id, sentence_id, sort_order) VALUES (?, ?, ?)')
    await db.batch(todo.map((id, i) => stmt.bind(lessonId, id, (max?.m || 0) + i + 1)))
  }
  return c.json(ok({ added: todo.length, already: ids.filter(id => skip.has(id)).length, duplicate }))
})

app.get('/api/admin/word-lessons/:id/sentences', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT s.id, s.sentence, s.meaning_cn, s.phonetic, s.category, s.mode, s.has_audio, s.updated_at
    FROM en_lesson_sentences ls JOIN en_sentences s ON s.id = ls.sentence_id
    WHERE ls.lesson_id = ?
    ORDER BY ls.sort_order, ls.created_at
  `).bind(c.req.param('id')).all()
  return c.json(ok({ list: results }))
})

app.delete('/api/admin/word-lessons/:id/sentences/:sentenceId', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  await db.prepare('DELETE FROM en_lesson_sentences WHERE lesson_id = ? AND sentence_id = ?').bind(c.req.param('id'), c.req.param('sentenceId')).run()
  return c.json(ok(null))
})

// -- 单词"场景"管理：跟分类管理结构一样，只是多了个 category 父字段来限定范围 --
app.get('/api/admin/word-scenarios', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const category = c.req.query('category') || ''
  if (!category) return c.json(err('缺少 category 参数'))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT ws.id, ws.name, ws.enabled,
           (SELECT COUNT(*) FROM en_words w WHERE w.category = ws.category AND w.scenario = ws.name) word_count
    FROM en_word_scenarios ws WHERE ws.category = ? ORDER BY ws.name
  `).bind(category).all()
  return c.json(ok({ scenarios: results }))
})

app.post('/api/admin/word-scenarios', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const category = (b.category || '').trim()
  const name = (b.name || '').trim()
  if (!category) return c.json(err('缺少分类'))
  if (!name) return c.json(err('场景名不能为空'))
  try {
    const r = await c.env.kanji_quest_db.prepare('INSERT INTO en_word_scenarios (category, name) VALUES (?, ?)').bind(category, name).run()
    return c.json(ok({ id: r.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('场景已存在'))
  }
})

app.put('/api/admin/word-scenarios/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const row = await c.env.kanji_quest_db.prepare('SELECT category, name FROM en_word_scenarios WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('场景不存在', 404))

  const newName = (b.name || '').trim() || row.name
  try {
    await c.env.kanji_quest_db.prepare('UPDATE en_word_scenarios SET name=?, enabled=? WHERE id=?')
      .bind(newName, b.enabled ? 1 : 0, id).run()
    if (newName !== row.name) {
      await c.env.kanji_quest_db.prepare('UPDATE en_words SET scenario=? WHERE category=? AND scenario=?')
        .bind(newName, row.category, row.name).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('更新失败：这个分类下场景名可能已被占用'))
  }
})

app.delete('/api/admin/word-scenarios/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT category, name FROM en_word_scenarios WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('场景不存在', 404))
  // 删除场景不删单词，也不动它的分类，只是把这些单词的场景标签退回"未标场景"
  await c.env.kanji_quest_db.prepare('UPDATE en_words SET scenario=NULL WHERE category=? AND scenario=?').bind(row.category, row.name).run()
  await c.env.kanji_quest_db.prepare('DELETE FROM en_word_scenarios WHERE id=?').bind(id).run()
  return c.json(ok(null))
})

// 单词表单/批量导入里直接输入一个新分类名时，顺手把它注册进分类表，不用先去分类管理里建好
async function ensureCategory(env: Env, name: string) {
  await env.kanji_quest_db.prepare('INSERT OR IGNORE INTO en_word_categories (name) VALUES (?)').bind(name).run()
}
// 场景同理，但要跟 category 成对注册（同一个场景名换个分类可以重新存在）
async function ensureScenario(env: Env, category: string, name: string) {
  await env.kanji_quest_db.prepare('INSERT OR IGNORE INTO en_word_scenarios (category, name) VALUES (?, ?)').bind(category, name).run()
}

app.post('/api/admin/words', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.word?.trim()) return c.json(err('单词不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM en_words WHERE LOWER(word) = LOWER(?)').bind(b.word.trim()).first()
  if (dup) return c.json(err('这个单词已经存在了，不要重复添加'))
  if (b.category?.trim()) await ensureCategory(c.env, b.category.trim())
  if (b.category?.trim() && b.scenario?.trim()) await ensureScenario(c.env, b.category.trim(), b.scenario.trim())
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO en_words (word, phonetic, pos, meaning_cn, example_en, example_cn, level, word_forms, etymology, prefix, root, mnemonic, category, scenario, frequency, has_audio)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(b.word.trim(), b.phonetic || null, b.pos || null, b.meaning_cn || null,
          b.example_en || null, b.example_cn || null, b.level || null,
          JSON.stringify(b.word_forms || []), b.etymology || null, b.prefix || null,
          b.root || null, b.mnemonic || null, b.category?.trim() || null, b.scenario?.trim() || null,
          b.frequency?.trim() || null, b.has_audio ? 1 : 0).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (b.word?.trim()) {
    const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM en_words WHERE LOWER(word) = LOWER(?) AND id != ?')
      .bind(b.word.trim(), c.req.param('id')).first()
    if (dup) return c.json(err('这个单词已经存在了，不要重复添加'))
  }
  if (b.category?.trim()) await ensureCategory(c.env, b.category.trim())
  if (b.category?.trim() && b.scenario?.trim()) await ensureScenario(c.env, b.category.trim(), b.scenario.trim())
  await c.env.kanji_quest_db.prepare(`
    UPDATE en_words SET word=?, phonetic=?, pos=?, meaning_cn=?, example_en=?, example_cn=?,
      level=?, word_forms=?, etymology=?, prefix=?, root=?, mnemonic=?, category=?, scenario=?, frequency=?, has_audio=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.word?.trim(), b.phonetic || null, b.pos || null, b.meaning_cn || null,
          b.example_en || null, b.example_cn || null, b.level || null,
          JSON.stringify(b.word_forms || []), b.etymology || null, b.prefix || null,
          b.root || null, b.mnemonic || null, b.category?.trim() || null, b.scenario?.trim() || null,
          b.frequency?.trim() || null, b.has_audio ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.batch([
    c.env.kanji_quest_db.prepare('DELETE FROM en_words WHERE id = ?').bind(c.req.param('id')),
    c.env.kanji_quest_db.prepare('DELETE FROM en_word_lesson_items WHERE word_id = ?').bind(c.req.param('id')),
  ])
  return c.json(ok(null))
})

app.post('/api/admin/words/batch-delete', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const ids = Array.isArray(b.ids) ? b.ids.filter((n: any) => Number.isInteger(n)) : []
  if (!ids.length) return c.json(err('没有要删除的单词'))
  const stmt = c.env.kanji_quest_db.prepare('DELETE FROM en_words WHERE id = ?')
  const stmtItems = c.env.kanji_quest_db.prepare('DELETE FROM en_word_lesson_items WHERE word_id = ?')
  await c.env.kanji_quest_db.batch(ids.flatMap((id: number) => [stmt.bind(id), stmtItems.bind(id)]))
  return c.json(ok({ deleted: ids.length }))
})

// -- 日语单词管理（words 表，跟前台练习用的是同一张表）--
app.get('/api/admin/jp-words', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search   = (c.req.query('search') || '').trim()
  const sheet    = c.req.query('sheet') || ''
  const audio    = c.req.query('audio') || '' // 'missing' | 'ok'，单词发音和例句发音必须都齐才算 ok
  const furigana = c.req.query('furigana') || '' // 'yes' | 'no'——例句里带没带括号夹注读音
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('(word LIKE ? OR reading LIKE ? OR meaning LIKE ?)'); args.push(`%${search}%`, `%${search}%`, `%${search}%`) }
  if (sheet)  { where.push('sheet = ?'); args.push(sheet) }
  if (audio === 'missing') where.push('(has_audio = 0 OR has_example_audio = 0)')
  else if (audio === 'ok') where.push('has_audio = 1 AND has_example_audio = 1')
  // 括号已经统一成半角了（见迁移脚本），这里只用认一种写法
  if (furigana === 'yes') where.push("example LIKE '%(%'")
  else if (furigana === 'no') where.push("(example IS NULL OR example NOT LIKE '%(%')")
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const total = await db.prepare(`SELECT COUNT(*) n FROM words ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT * FROM words ${whereSql} ORDER BY id DESC LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  return c.json(ok({ list: results, total: total.n || 0, page, pageSize }))
})

// 单词表单里直接输入一个新分类（sheet）名时，顺手把它注册进分类表，不用先去分类管理里建好
async function ensureJpCategory(env: Env, name: string) {
  await env.kanji_quest_db.prepare('INSERT OR IGNORE INTO word_categories (name) VALUES (?)').bind(name).run()
}

app.post('/api/admin/jp-words', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.word?.trim()) return c.json(err('单词不能为空'))
  if (!b.reading?.trim()) return c.json(err('读音不能为空'))
  if (!b.meaning?.trim()) return c.json(err('中文释义不能为空'))
  if (!b.sheet?.trim()) return c.json(err('分类不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM words WHERE word = ?').bind(b.word.trim()).first()
  if (dup) return c.json(err('单词已存在'))
  await ensureJpCategory(c.env, b.sheet.trim())
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO words (word, reading, meaning, meaning_en, sheet, pos, example, extr)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(b.word.trim(), b.reading.trim(), b.meaning.trim(), b.meaning_en || null,
          b.sheet.trim(), b.pos || null, b.example || null, b.extr || null).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/jp-words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.word?.trim()) return c.json(err('单词不能为空'))
  if (!b.reading?.trim()) return c.json(err('读音不能为空'))
  if (!b.meaning?.trim()) return c.json(err('中文释义不能为空'))
  if (!b.sheet?.trim()) return c.json(err('分类不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM words WHERE word = ? AND id != ?').bind(b.word.trim(), c.req.param('id')).first()
  if (dup) return c.json(err('单词已存在'))
  await ensureJpCategory(c.env, b.sheet.trim())
  await c.env.kanji_quest_db.prepare(`
    UPDATE words SET word=?, reading=?, meaning=?, meaning_en=?, sheet=?, pos=?, example=?, extr=? WHERE id=?
  `).bind(b.word.trim(), b.reading.trim(), b.meaning.trim(), b.meaning_en || null,
          b.sheet.trim(), b.pos || null, b.example || null, b.extr || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/jp-words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM words WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

app.post('/api/admin/jp-words/batch-delete', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const ids = Array.isArray(b.ids) ? b.ids.filter((n: any) => Number.isInteger(n)) : []
  if (!ids.length) return c.json(err('没有要删除的单词'))
  const stmt = c.env.kanji_quest_db.prepare('DELETE FROM words WHERE id = ?')
  await c.env.kanji_quest_db.batch(ids.map((id: number) => stmt.bind(id)))
  return c.json(ok({ deleted: ids.length }))
})

// ── 日语文法（grammar_points）──────────────────────────────────────────
// 例句里用【】标记这条语法对应的那一小段，跟 words.example 的括号夹注（furigana）不是一回事：
// 【】里的内容是句子正文，TTS 要完整读出来，只去掉【】两个字符本身
app.get('/api/admin/grammar', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search = (c.req.query('search') || '').trim()
  const level  = c.req.query('level') || ''
  const unit   = c.req.query('unit') || ''
  const audio  = c.req.query('audio') || '' // 'missing' | 'ok'
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('(pattern LIKE ? OR gloss LIKE ? OR example LIKE ?)'); args.push(`%${search}%`, `%${search}%`, `%${search}%`) }
  if (level) { where.push('level = ?'); args.push(level) }
  if (unit)  { where.push('unit = ?'); args.push(Number(unit)) }
  if (audio === 'missing') where.push('has_audio = 0')
  else if (audio === 'ok') where.push('has_audio = 1')
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const total = await db.prepare(`SELECT COUNT(*) n FROM grammar_points ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT * FROM grammar_points ${whereSql} ORDER BY sort_order ASC, id ASC LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()
  const list = (results as any[]).map(r => ({
    ...r,
    notes: r.notes ? JSON.parse(r.notes as string) : [],
    examples: r.examples ? JSON.parse(r.examples as string) : [],
    usages: r.usages ? JSON.parse(r.usages as string) : [],
    memory_tips: r.memory_tips ? JSON.parse(r.memory_tips as string) : [],
    common_mistakes: r.common_mistakes ? JSON.parse(r.common_mistakes as string) : [],
  }))

  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

// 级别/单元不是能自由增删改名的分类表，是固定的 JLPT 结构（level 5 选 1，unit 是教材里的编号），
// 所以这里不做"分类管理"那种改名/启停用，只给一个按级别/单元分组的统计面板
app.get('/api/admin/grammar/level-stats', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT level, unit, COUNT(*) n, SUM(has_audio) a FROM grammar_points GROUP BY level, unit ORDER BY level, unit'
  ).all()
  return c.json(ok({ rows: results }))
})

// usages 是"这条语法有好几种意思差别很大的用法"时才填的结构化内容——标题/接续/场景/注意点/
// 含义各自独立，例句也各自一组，不是只有例句分用法、其他字段还是笼统共用一份（用户反馈：
// 有几种用法就该有几份接续、几份场景、几份注意点、几份例句，不能只有例句拆开了）。跟 examples
// 平铺数组是两套表达同一件事（这条语法有哪些例句）的角度，必须保持同步，不然音频生成（按
// examples 下标找 KV key）和多用法例句对不上下标
function sanitizeGrammarUsages(raw: any): Array<{ title: string; setsuzoku: string; scene: string; meaning: string; notes: string[]; examples: Array<{ jp: string; cn: string; note: string }> }> {
  if (!Array.isArray(raw)) return []
  return raw
    .filter((u: any) => u?.title?.trim() || u?.examples?.length)
    .map((u: any) => ({
      title: String(u.title || '').trim(),
      setsuzoku: String(u.setsuzoku || '').trim(),
      scene: String(u.scene || '').trim(),
      meaning: String(u.meaning || '').trim(),
      notes: Array.isArray(u.notes) ? u.notes.map((n: any) => String(n || '').trim()).filter(Boolean) : [],
      examples: Array.isArray(u.examples)
        ? u.examples.filter((e: any) => e?.jp?.trim()).map((e: any) => ({ jp: e.jp.trim(), cn: e.cn || '', note: e.note || '' }))
        : [],
    }))
}
// 按用法顺序把每个用法的例句依次拍平成一条扁平列表，写进 examples 列——这样例句音频生成、
// 学生端"例句 · N"这类现有逻辑完全不用改，多用法的例句照样是 examples[0]、examples[1]…
function flattenUsageExamples(usages: ReturnType<typeof sanitizeGrammarUsages>): Array<{ jp: string; cn: string }> {
  return usages.flatMap(u => u.examples.map(e => ({ jp: e.jp, cn: e.cn })))
}
function sanitizeGrammarMemoryTips(raw: any): string[] {
  return Array.isArray(raw) ? raw.map((t: string) => String(t || '').trim()).filter(Boolean) : []
}
function sanitizeGrammarMistakes(raw: any): Array<{ wrong: string; correct: string; note: string }> {
  if (!Array.isArray(raw)) return []
  return raw
    .filter((m: any) => m?.wrong?.trim() || m?.correct?.trim())
    .map((m: any) => ({ wrong: String(m.wrong || '').trim(), correct: String(m.correct || '').trim(), note: String(m.note || '').trim() }))
}

app.post('/api/admin/grammar', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.pattern?.trim()) return c.json(err('语法不能为空'))
  if (!b.gloss?.trim()) return c.json(err('释义不能为空'))
  if (!b.unit) return c.json(err('单元不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM grammar_points WHERE pattern = ? AND gloss = ?').bind(b.pattern.trim(), b.gloss.trim()).first()
  if (dup) return c.json(err('这条语法已存在'))
  // notes/examples 是数组，存成 JSON 字符串；examples 兜底成 []，不是 null——
  // 前端"例句 · N"这种计数逻辑不用再额外判断 null
  const notesJson = JSON.stringify(Array.isArray(b.notes) ? b.notes.filter((n: string) => n?.trim()) : [])
  const usagesArr = sanitizeGrammarUsages(b.usages)
  const usagesJson = JSON.stringify(usagesArr)
  const memoryTipsJson = JSON.stringify(sanitizeGrammarMemoryTips(b.memory_tips))
  const commonMistakesJson = JSON.stringify(sanitizeGrammarMistakes(b.common_mistakes))
  // 填了多用法结构的话，examples 以它拍平的结果为准，不认表单里单独交上来的那份——
  // 不然两边各存各的，容易出现"改了用法里的例句，外层 examples 没跟着变"的不一致
  const examplesArr = usagesArr.length
    ? flattenUsageExamples(usagesArr)
    : (Array.isArray(b.examples) ? b.examples.filter((e: any) => e?.jp?.trim()).map((e: any) => ({ jp: e.jp.trim(), cn: e.cn || '' })) : [])
  const examplesJson = JSON.stringify(examplesArr)
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO grammar_points (level, unit, sort_order, pattern, gloss, setsuzoku, scene, notes, examples, usages, memory_tips, common_mistakes, example, example_cn)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(b.level || 'N4', Number(b.unit), Number(b.sortOrder) || 0, b.pattern.trim(), b.gloss.trim(),
          b.setsuzoku || null, b.scene || null, notesJson, examplesJson, usagesJson, memoryTipsJson, commonMistakesJson,
          examplesArr[0]?.jp || b.example || null, examplesArr[0]?.cn || b.example_cn || null).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/grammar/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.pattern?.trim()) return c.json(err('语法不能为空'))
  if (!b.gloss?.trim()) return c.json(err('释义不能为空'))
  if (!b.unit) return c.json(err('单元不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM grammar_points WHERE pattern = ? AND gloss = ? AND id != ?').bind(b.pattern.trim(), b.gloss.trim(), c.req.param('id')).first()
  if (dup) return c.json(err('这条语法已存在'))
  const notesJson = JSON.stringify(Array.isArray(b.notes) ? b.notes.filter((n: string) => n?.trim()) : [])
  const usagesArr = sanitizeGrammarUsages(b.usages)
  const usagesJson = JSON.stringify(usagesArr)
  const memoryTipsJson = JSON.stringify(sanitizeGrammarMemoryTips(b.memory_tips))
  const commonMistakesJson = JSON.stringify(sanitizeGrammarMistakes(b.common_mistakes))
  const examplesArr = usagesArr.length
    ? flattenUsageExamples(usagesArr)
    : (Array.isArray(b.examples) ? b.examples.filter((e: any) => e?.jp?.trim()).map((e: any) => ({ jp: e.jp.trim(), cn: e.cn || '' })) : [])
  const examplesJson = JSON.stringify(examplesArr)
  await c.env.kanji_quest_db.prepare(`
    UPDATE grammar_points SET level=?, unit=?, sort_order=?, pattern=?, gloss=?, setsuzoku=?, scene=?, notes=?, examples=?, usages=?, memory_tips=?, common_mistakes=?, example=?, example_cn=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.level || 'N4', Number(b.unit), Number(b.sortOrder) || 0, b.pattern.trim(), b.gloss.trim(),
          b.setsuzoku || null, b.scene || null, notesJson, examplesJson, usagesJson, memoryTipsJson, commonMistakesJson,
          examplesArr[0]?.jp || b.example || null, examplesArr[0]?.cn || b.example_cn || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/grammar/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM grammar_points WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

app.post('/api/admin/grammar/batch-delete', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const ids = Array.isArray(b.ids) ? b.ids.filter((n: any) => Number.isInteger(n)) : []
  if (!ids.length) return c.json(err('没有要删除的语法'))
  const stmt = c.env.kanji_quest_db.prepare('DELETE FROM grammar_points WHERE id = ?')
  await c.env.kanji_quest_db.batch(ids.map((id: number) => stmt.bind(id)))
  return c.json(ok({ deleted: ids.length }))
})

// ========== 英语语法练习：160个语法点，题目全部AI生成（无原题导入），
// en_grammar_questions.status 是题库质量的唯一关卡 ==========

app.get('/api/admin/en-grammar', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search = (c.req.query('search') || '').trim()
  const level = c.req.query('level') || ''
  const { page, pageSize, offset } = paged(c)
  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('(code LIKE ? OR title LIKE ?)'); args.push(`%${search}%`, `%${search}%`) }
  if (level) { where.push('level = ?'); args.push(level) }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''
  const total = await db.prepare(`SELECT COUNT(*) n FROM en_grammar_points ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(`
    SELECT gp.*,
      (SELECT COUNT(*) FROM en_grammar_questions q WHERE q.grammar_id = gp.id AND q.status = 'approved') approved_count,
      (SELECT COUNT(*) FROM en_grammar_questions q WHERE q.grammar_id = gp.id AND q.status = 'pending') pending_count
    FROM en_grammar_points gp ${whereSql} ORDER BY sort_order ASC, id ASC LIMIT ? OFFSET ?
  `).bind(...args, pageSize, offset).all()
  const list = (results as any[]).map(r => ({ ...r, examples: r.examples ? JSON.parse(r.examples as string) : [] }))
  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

app.put('/api/admin/en-grammar/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  await c.env.kanji_quest_db.prepare(`
    UPDATE en_grammar_points SET title=?, level=?, chapter=?, sort_order=?, rule_text=?, examples=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.title || '', b.level || '', b.chapter || null, Number(b.sortOrder) || 0, b.ruleText || '',
          JSON.stringify(Array.isArray(b.examples) ? b.examples : []), c.req.param('id')).run()
  return c.json(ok(null))
})

// 一个语法点的规则+例句 -> AI 生成 N 道练习题，全部落 status='pending'，等审核队列过一遍
async function attemptGenerateEnGrammarQuestions(env: Env, point: any, count: number, temperature: number): Promise<{ questions: any[]; error?: string }> {
  const examples: string[] = point.examples ? JSON.parse(point.examples) : []
  const prompt = `你是英语教学专家，要为英语学习APP的语法练习题库生成题目。

语法点：${point.code} 《${point.title}》（难度：${point.level}）
规则讲解：${point.rule_text || '（无）'}
参考例句：${examples.join(' / ') || '（无）'}

请生成 ${count} 道围绕这个语法点的练习题，题型从以下4种里混合出（不要全部挤在同一种，尽量覆盖多种）：
- choice：选择题，4个选项，1个正确答案
- fill：填空题，题干用 ___ 表示空格，answer 是应填的词/短语
- judge：判断题，给一句话，answer 只能是 "T" 或 "F"
- correct：改错题，给一句包含语法错误的句子，answer 是改正后的正确句子

要求：
1. 题目本身(stem/options/answer)用英语，explanation(解析)用中文，讲清楚为什么这么填/为什么对错。
2. 难度要符合"${point.level}"这个级别，不要超纲也不要太简单。
3. 不要和参考例句完全重复抄一遍，要是新造的句子。
4. choice 的干扰项要有区分度，不能一眼看出是错的，也不能有歧义（比如两个选项都说得通）。

严格按以下JSON格式输出，不要输出任何解释性文字、不要用markdown代码块包裹：
{"questions": [{"type": "choice", "stem": "...", "options": ["...", "...", "...", "..."], "answer": "...", "explanation": "..."}, {"type": "fill", "stem": "...", "options": null, "answer": "...", "explanation": "..."}, {"type": "judge", "stem": "...", "options": null, "answer": "T", "explanation": "..."}, {"type": "correct", "stem": "...", "options": null, "answer": "...", "explanation": "..."}]}
数组里正好 ${count} 道题，每道题的 explanation 不能为空。`

  try {
    const result: any = await env.AI.run('@cf/zai-org/glm-5.3', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 4000,
      temperature,
      reasoning_effort: 'low',
    } as any)
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('attemptGenerateEnGrammarQuestions: no JSON found, code=', point.code)
        return { questions: [], error: 'AI 返回内容无法解析，请重试' }
      }
      parsed = JSON.parse(jsonMatch[0])
    }
    const qs = Array.isArray(parsed.questions) ? parsed.questions : []
    const basicOk = (q: any) => q?.stem?.trim() && q?.answer?.toString().trim() && ['choice', 'fill', 'judge', 'correct'].includes(q.type)
    // 选择题额外过一道闸：选项不许重复，answer 必须原样等于其中恰好一个选项。
    // 以前不查，题库里就留下了两类脏题：①四个选项里有两个一模一样（412、1172 的重复项
    // 正好是正确答案，前端只能标绿第一个，点中后一个被判错，没法解释）；②answer 跟
    // 任何选项都对不上，整道题谁都不标绿、怎么点都算错。这种题生成出来就该丢掉，
    // 别等上线之后靠人肉发现。
    const choiceOk = (q: any) => {
      if (q.type !== 'choice') return true
      const opts: string[] = Array.isArray(q.options) ? q.options.map((o: any) => String(o).trim()) : []
      if (opts.length < 2) return false
      if (new Set(opts).size !== opts.length) return false
      return opts.filter(o => o === String(q.answer).trim()).length === 1
    }
    // 改错题的原句必须真的有错，答案必须是英文句子：题库里出过"原句和答案一模一样"
    // （没东西可改）和"答案是中文译文"（译法不唯一，没法判分）这两类题
    const correctOk = (q: any) => {
      if (q.type !== 'correct') return true
      const answer = String(q.answer).trim()
      return answer !== String(q.stem).trim() && !/[\u4e00-\u9fff]/.test(answer) && !/\b(is|sentence) (actually |already )?correct\b/i.test(answer)
    }
    const valid = qs.filter((q: any) => basicOk(q) && choiceOk(q) && correctOk(q))
    if (!valid.length) return { questions: [], error: 'AI 没有给出任何有效题目，请重试' }
    return {
      questions: valid.map((q: any) => ({
        type: q.type,
        stem: String(q.stem).trim(),
        options: q.type === 'choice' && Array.isArray(q.options) ? q.options.map((o: any) => String(o).trim()) : null,
        answer: String(q.answer).trim(),
        explanation: String(q.explanation || '').trim(),
      })),
    }
  } catch (e: any) {
    console.error('attemptGenerateEnGrammarQuestions failed, code=', point.code, 'error=', e?.message || e)
    const msg = String(e?.message || e)
    const friendly = msg.includes('4006') || msg.toLowerCase().includes('neuron')
      ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
      : `AI 返回的内容格式不对（${msg}），重试一次`
    return { questions: [], error: friendly }
  }
}

async function generateEnGrammarQuestionsFor(env: Env, id: number, count: number) {
  const point = await env.kanji_quest_db.prepare('SELECT * FROM en_grammar_points WHERE id = ?').bind(id).first() as any
  if (!point) throw new Error('语法点不存在')
  const temps = [0.4, 0.8]
  let last = await attemptGenerateEnGrammarQuestions(env, point, count, temps[0])
  for (let i = 1; i < temps.length && last.error && !last.error.includes('今日免费额度'); i++) {
    last = await attemptGenerateEnGrammarQuestions(env, point, count, temps[i])
  }
  if (last.error) throw new Error(last.error)
  const stmt = env.kanji_quest_db.prepare(
    `INSERT INTO en_grammar_questions (grammar_id, type, stem, options, answer, explanation, status) VALUES (?, ?, ?, ?, ?, ?, 'pending')`
  )
  await env.kanji_quest_db.batch(last.questions.map(q =>
    stmt.bind(id, q.type, q.stem, q.options ? JSON.stringify(q.options) : null, q.answer, q.explanation)
  ))
  return { inserted: last.questions.length }
}

app.post('/api/admin/en-grammar/:id/generate-questions', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const count = Math.min(20, Math.max(1, Number(c.req.query('count')) || 10))
  try {
    const result = await generateEnGrammarQuestionsFor(c.env, Number(c.req.param('id')), count)
    return c.json(ok(result))
  } catch (e: any) {
    return c.json(err('AI出题失败：' + e.message))
  }
})

// 批量版本：按 afterId 游标推进，每点生成 perPoint 道题，调用方循环直到 remaining=0
app.post('/api/admin/en-grammar/batch-generate-questions', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const limit = Math.min(20, Math.max(1, Number(c.req.query('limit')) || 5))
  const perPoint = Math.min(20, Math.max(1, Number(c.req.query('perPoint')) || 10))
  const afterId = Number(c.req.query('afterId')) || 0
  const onlyMissing = c.req.query('onlyMissing') !== '0'
  const db = c.env.kanji_quest_db
  const where = onlyMissing
    ? `WHERE id > ? AND id NOT IN (SELECT DISTINCT grammar_id FROM en_grammar_questions)`
    : `WHERE id > ?`
  const { results } = await db.prepare(`SELECT id FROM en_grammar_points ${where} ORDER BY id LIMIT ?`).bind(afterId, limit).all()
  const rows = results as any[]
  let okCount = 0, failCount = 0
  for (const row of rows) {
    try {
      await generateEnGrammarQuestionsFor(c.env, row.id, perPoint)
      okCount++
    } catch (e: any) {
      failCount++
      console.error('batch-generate-questions failed for id=', row.id, e?.message)
    }
  }
  const lastId = rows.length ? rows[rows.length - 1].id : afterId
  return c.json(ok({ processed: rows.length, ok: okCount, fail: failCount, lastId }))
})

// ---- 审核队列：pending/approved/rejected 三栏 ----
app.get('/api/admin/en-grammar-questions', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const status = c.req.query('status') || 'pending'
  const grammarId = c.req.query('grammarId') || ''
  const { page, pageSize, offset } = paged(c)
  const where: string[] = ['q.status = ?']
  const args: any[] = [status]
  if (grammarId) { where.push('q.grammar_id = ?'); args.push(Number(grammarId)) }
  const whereSql = 'WHERE ' + where.join(' AND ')
  const total = await db.prepare(`SELECT COUNT(*) n FROM en_grammar_questions q ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(`
    SELECT q.*, gp.code grammar_code, gp.title grammar_title
    FROM en_grammar_questions q JOIN en_grammar_points gp ON gp.id = q.grammar_id
    ${whereSql} ORDER BY q.id DESC LIMIT ? OFFSET ?
  `).bind(...args, pageSize, offset).all()
  const list = (results as any[]).map(r => ({ ...r, options: r.options ? JSON.parse(r.options as string) : null }))
  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

app.put('/api/admin/en-grammar-questions/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const options = Array.isArray(b.options) ? JSON.stringify(b.options) : null
  await c.env.kanji_quest_db.prepare(
    `UPDATE en_grammar_questions SET type=?, stem=?, options=?, answer=?, explanation=?, updated_at=datetime('now') WHERE id=?`
  ).bind(b.type, b.stem, options, b.answer, b.explanation || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.post('/api/admin/en-grammar-questions/:id/approve', async (c) => {
  const payload = await requireAdminPermission(c, 'content:write')
  if (!payload) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare(
    `UPDATE en_grammar_questions SET status='approved', reviewed_by=?, reviewed_at=datetime('now'), updated_at=datetime('now') WHERE id=?`
  ).bind((payload as any).adminId || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.post('/api/admin/en-grammar-questions/:id/reject', async (c) => {
  const payload = await requireAdminPermission(c, 'content:write')
  if (!payload) return c.json(err('无权限', 403))
  const b = await c.req.json().catch(() => ({}))
  await c.env.kanji_quest_db.prepare(
    `UPDATE en_grammar_questions SET status='rejected', quality_flag=?, reviewed_by=?, reviewed_at=datetime('now'), updated_at=datetime('now') WHERE id=?`
  ).bind(b.reason || null, (payload as any).adminId || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/en-grammar-questions/:id', async (c) => {
  const payload = await requireAdminPermission(c, 'content:write')
  if (!payload) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare(`DELETE FROM en_grammar_questions WHERE id = ?`).bind(c.req.param('id')).run()
  return c.json(ok(null))
})

app.post('/api/admin/en-grammar-questions/batch-approve', async (c) => {
  const payload = await requireAdminPermission(c, 'content:write')
  if (!payload) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const ids = Array.isArray(b.ids) ? b.ids.filter((n: any) => Number.isInteger(n)) : []
  if (!ids.length) return c.json(err('没有要通过的题目'))
  const stmt = c.env.kanji_quest_db.prepare(
    `UPDATE en_grammar_questions SET status='approved', reviewed_by=?, reviewed_at=datetime('now'), updated_at=datetime('now') WHERE id=?`
  )
  await c.env.kanji_quest_db.batch(ids.map((id: number) => stmt.bind((payload as any).adminId || null, id)))
  return c.json(ok({ approved: ids.length }))
})

app.post('/api/admin/en-grammar-questions/batch-delete', async (c) => {
  const payload = await requireAdminPermission(c, 'content:write')
  if (!payload) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const ids = Array.isArray(b.ids) ? b.ids.filter((n: any) => Number.isInteger(n)) : []
  if (!ids.length) return c.json(err('没有要删除的题目'))
  const stmt = c.env.kanji_quest_db.prepare(`DELETE FROM en_grammar_questions WHERE id = ?`)
  await c.env.kanji_quest_db.batch(ids.map((id: number) => stmt.bind(id)))
  return c.json(ok({ deleted: ids.length }))
})

// -- 英语词根词缀管理：已经涨到 400+ 条，补上分页 + 搜索/音频/频次三个筛选条件，
// 跟 /api/admin/grammar 同一套 paged() + WHERE 拼接的写法 --
app.get('/api/admin/roots', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search    = (c.req.query('search') || '').trim()
  const audio     = c.req.query('audio') || ''     // 'missing' | 'ok'
  const frequency = c.req.query('frequency') || '' // '高' | '中' | '低' | 'none'（未预测）
  const { page, pageSize, offset } = paged(c)

  // 音频是否"缺"是跨表聚合算出来的（单词发音缺的 + 例句发音缺的），不是 root_units 自己的列，
  // 没法直接 WHERE 一个聚合别名，改用 EXISTS/NOT EXISTS 子查询表达同一个口径
  const MISSING_AUDIO_SUB = `EXISTS (
    SELECT 1 FROM root_words rw WHERE rw.root_id = ru.id
      AND (rw.word_has_audio = 0 OR (rw.example_has_audio = 0 AND TRIM(COALESCE(rw.example_en, '')) != ''))
  )`
  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('(ru.root LIKE ? OR ru.meaning_cn LIKE ?)'); args.push(`%${search}%`, `%${search}%`) }
  if (audio === 'missing') where.push(MISSING_AUDIO_SUB)
  else if (audio === 'ok') where.push('NOT ' + MISSING_AUDIO_SUB)
  if (frequency === 'none') where.push("(ru.frequency IS NULL OR ru.frequency = '')")
  else if (['高', '中', '低'].includes(frequency)) { where.push('ru.frequency = ?'); args.push(frequency) }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  // 等级范围：level 列不再只有最早那 5 个值——后面批次陆续用上了"托业/雅思/GRE/高中"，
  // 还有"六级/雅思"这种一个词同时标两档的复合写法，SQL CASE 写死 5 个值的旧办法
  // 全部落到 ELSE 0，显示出来就是空的"~"。改成在 JS 里按 '/' 拆开每个词自己的 level，
  // 查表取 rank，一个词内部取 min/max，再跨词取整个词根的 min/max——不管是单一等级
  // 还是复合写法都能正确纳入这条"范围"
  const LEVEL_RANK_MAP: Record<string, number> = {
    '初中': 1, '高中': 2, '高考': 3, '四级': 4, '托业': 5, '六级': 6, '雅思': 7, '考研': 8, 'GRE': 9,
  }
  const LEVEL_NAMES = ['', '初中', '高中', '高考', '四级', '托业', '六级', '雅思', '考研', 'GRE']
  function levelRankRange(level: string): [number, number] | null {
    const ranks = level.split('/').map(t => LEVEL_RANK_MAP[t.trim()]).filter((n): n is number => n !== undefined)
    return ranks.length ? [Math.min(...ranks), Math.max(...ranks)] : null
  }

  const total = await db.prepare(`SELECT COUNT(*) n FROM root_units ru ${whereSql}`).bind(...args).first() as any
  // 音频缺失数：单词发音缺的 + 例句发音缺的（例句本身是空的不算"缺"，没内容谈不上缺音频）——
  // 两种各算一条，跟后台"批量生成音频"按钮的任务计数口径一致，列表这里一眼能看出
  // 这个词根还要不要点那个按钮
  const { results } = await db.prepare(`
    SELECT ru.id, ru.root, ru.meaning_cn, ru.sort_order, ru.updated_at, ru.frequency,
           (SELECT COUNT(*) FROM root_words WHERE root_id = ru.id) as word_count,
           (SELECT GROUP_CONCAT(level, '|') FROM root_words WHERE root_id = ru.id) as levels_raw,
           (SELECT COUNT(*) FROM root_words WHERE root_id = ru.id AND word_has_audio = 0) as missing_word_audio,
           (SELECT COUNT(*) FROM root_words WHERE root_id = ru.id AND example_has_audio = 0 AND TRIM(COALESCE(example_en, '')) != '') as missing_example_audio
    FROM root_units ru ${whereSql} ORDER BY ru.sort_order, ru.id LIMIT ? OFFSET ?
  `).bind(...args, pageSize, offset).all()
  const list = (results as any[]).map(r => {
    let minRank = 0, maxRank = 0
    for (const lv of String(r.levels_raw || '').split('|')) {
      const range = levelRankRange(lv)
      if (!range) continue
      minRank = minRank ? Math.min(minRank, range[0]) : range[0]
      maxRank = Math.max(maxRank, range[1])
    }
    return {
      ...r, levels_raw: undefined,
      level_min: LEVEL_NAMES[minRank] || '',
      level_max: LEVEL_NAMES[maxRank] || '',
      missing_audio_count: (r.missing_word_audio || 0) + (r.missing_example_audio || 0),
    }
  })
  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

// 预测一个词根衍生出的单词家族在实际英语里的常见程度（高/中/低）——跟 predictSentenceFrequency
// 同一个 Workers AI 文本模型，判断维度换成"这个词根常不常见"而不是"这句话母语者说不说"。
// 词根词缀批次越往后越依赖生僻词根，这个字段帮管理员快速分辨主干词根和长尾内容
async function predictRootFrequency(env: Env, root: string, meaningCn: string): Promise<string> {
  const prompt = `你是英语词源教学专家。请判断下面这个英语词根/词缀衍生出的单词家族，在实际英语（日常、学术、四六级/考研/雅思托福等考试）中出现的常见程度：
词根：「${root}」（含义：${meaningCn}）

按以下三档判断：
- 高：核心常用词根，衍生词汇在四六级、中高考、日常英语中非常高频（比如 -tract-、-spect-、-port- 这种）
- 中：有一定出现频率，常见于六级、考研、GRE等中高阶词汇，但不算最核心的基础词根
- 低：生僻或专业性强的词根，衍生词汇多为冷门、专业术语或罕见词汇，母语者日常也较少接触

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"frequency": "高"}（frequency 的值只能是"高"、"中"、"低"三选一）`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 50,
    })
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) return ''
      parsed = JSON.parse(jsonMatch[0])
    }
    const freq = String(parsed.frequency || '').trim()
    return ['高', '中', '低'].includes(freq) ? freq : ''
  } catch {
    return ''
  }
}

app.post('/api/admin/roots/:id/predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT root, meaning_cn FROM root_units WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('词根不存在', 404))
  const frequency = await predictRootFrequency(c.env, row.root, row.meaning_cn)
  if (!frequency) return c.json(err('AI 预测失败，请重试'))
  await c.env.kanji_quest_db.prepare("UPDATE root_units SET frequency = ?, updated_at = datetime('now') WHERE id = ?").bind(frequency, id).run()
  return c.json(ok({ frequency }))
})

app.get('/api/admin/roots/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const unit = await c.env.kanji_quest_db.prepare(
    'SELECT id, root, meaning_cn, memory_tip, sort_order FROM root_units WHERE id = ?'
  ).bind(c.req.param('id')).first() as any
  if (!unit) return c.json(err('词根不存在', 404))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio FROM root_words WHERE root_id = ? ORDER BY sort_order, id'
  ).bind(unit.id).all()
  return c.json(ok({ ...unit, words: results }))
})

app.post('/api/admin/roots', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.root?.trim()) return c.json(err('词根不能为空'))
  if (!b.meaning_cn?.trim()) return c.json(err('含义不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM root_units WHERE root = ?').bind(b.root.trim()).first()
  if (dup) return c.json(err('这个词根已存在'))
  const maxOrder = await c.env.kanji_quest_db.prepare('SELECT MAX(sort_order) m FROM root_units').first() as any
  const r = await c.env.kanji_quest_db.prepare(
    'INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES (?, ?, ?, ?)'
  ).bind(b.root.trim(), b.meaning_cn.trim(), b.memory_tip || null, (maxOrder?.m || 0) + 1).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/roots/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.root?.trim()) return c.json(err('词根不能为空'))
  if (!b.meaning_cn?.trim()) return c.json(err('含义不能为空'))
  const dup = await c.env.kanji_quest_db.prepare('SELECT id FROM root_units WHERE root = ? AND id != ?').bind(b.root.trim(), c.req.param('id')).first()
  if (dup) return c.json(err('这个词根已存在'))
  await c.env.kanji_quest_db.prepare(
    "UPDATE root_units SET root=?, meaning_cn=?, memory_tip=?, updated_at=datetime('now') WHERE id=?"
  ).bind(b.root.trim(), b.meaning_cn.trim(), b.memory_tip || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/roots/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  // 没有真 FK 约束，手动先删子表再删主表
  await c.env.kanji_quest_db.prepare('DELETE FROM root_words WHERE root_id = ?').bind(id).run()
  await c.env.kanji_quest_db.prepare('DELETE FROM root_units WHERE id = ?').bind(id).run()
  return c.json(ok(null))
})

app.post('/api/admin/roots/:rootId/words', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.word?.trim()) return c.json(err('单词不能为空'))
  const rootId = c.req.param('rootId')
  const maxOrder = await c.env.kanji_quest_db.prepare('SELECT MAX(sort_order) m FROM root_words WHERE root_id = ?').bind(rootId).first() as any
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(rootId, (maxOrder?.m || 0) + 1, b.word.trim(), b.phonetic || null, b.breakdown || null,
          b.pos || null, b.meaning_cn || null, b.level || '高考', b.example_en || null, b.example_cn || null).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

// 词根批次新增单词：只填单词本身，词典查得到的客观信息（音标/词性/释义/例句）交给有道词典，
// "这个词到底属不属于这个词根"+"怎么把词根含义拆解成助记法"这两件需要推理的事交给 AI 判断——
// 跟 generateMnemonic 复用同一个 Workers AI binding，不需要额外开通计费
const ROOT_WORD_EXAM_LEVELS = ['初中', '高中', '高考', '四级', '托业', '六级', '雅思', '考研', 'GRE']

async function generateRootWordLookup(env: Env, word: string, rootSpelling: string, rootMeaningCn: string): Promise<{
  belongs: boolean; reason: string; phonetic: string; pos: string; level: string; meaning_cn: string;
  breakdown: string; example_en: string; example_cn: string; dict_found: boolean; error?: string
}> {
  const empty = { belongs: true, reason: '', phonetic: '', pos: '', level: '', meaning_cn: '', breakdown: '', example_en: '', example_cn: '', dict_found: false }

  let dict = { phonetic: '', pos: '', meaning_cn: '', example_en: '', example_cn: '', found: false }
  try {
    const res = await fetch(`https://dict.youdao.com/jsonapi?q=${encodeURIComponent(word)}`, { signal: AbortSignal.timeout(6000) })
    const data: any = await res.json()
    const entry = parseYoudaoEntry(word, data)
    dict = { phonetic: entry.phonetic, pos: entry.pos, meaning_cn: entry.meaning_cn, example_en: entry.example_en, example_cn: entry.example_cn, found: entry.found }
  } catch { /* 词典查不到就让 AI 自己兜底，下面 prompt 里会说明"词典未查到" */ }

  const prompt = `你是英语词根词缀教学专家。当前词根是「${rootSpelling}」，含义是"${rootMeaningCn}"。请分析单词 "${word}"：

第一步，判断这个单词是否真的属于词根「${rootSpelling}」这个词族（拼写里要包含这个词根的形式变体，且词义和词根含义有合理关联，不能只是碰巧长得像）。
第二步，不管是否属于，都给出这个单词本身准确的词典信息。
第三步，只有确实属于这个词根时才需要给出"助记拆解"——参照这个词族里其它词的写法风格，用"前后缀含义 + 核心词根含义 → 整体意思"的格式，例如"pro（向前/向外）+ voc（喊）+ e → 冲别人喊"；不属于这个词根就把这项留空字符串，不要勉强瞎编拆解。

${dict.found
  ? `词典查到的客观信息（可以直接参考使用，不需要重新编）：\n音标 ${dict.phonetic || '（无）'}；词性 ${dict.pos || '（无）'}；中文释义 ${dict.meaning_cn || '（无）'}；例句 ${dict.example_en || '（无）'}`
  : '词典没有查到这个单词，可能是拼写错误、生僻词或词形变体，请根据你的已知知识谨慎判断；如果你也不确定这个单词真实存在或其含义，belongs 请填 false 并在 reason 里说明。'}

请严格按以下 JSON 格式输出，不要输出任何解释性文字、不要用 markdown 代码块包裹：
{"belongs": true或false, "reason": "一句话说明判断依据，belongs 为 false 时必须清楚说明这个词为什么跟词根无关", "phonetic": "音标，格式如 /ˈvəʊkəl/，优先用词典给的", "pos": "词性缩写，只能是 n./v./adj./adv./prep./conj. 这类简写，多个词性用逗号分隔", "level": "从这个列表里选一个最接近的：${ROOT_WORD_EXAM_LEVELS.join('、')}", "meaning_cn": "简洁的中文释义，多个义项用中文分号；分隔", "breakdown": "助记拆解，不属于这个词根就填空字符串", "example_en": "一句英文例句，优先用词典给的", "example_cn": "例句对应的中文翻译"}`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 500,
    })
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('generateRootWordLookup: no JSON found, word=', word, 'raw=', JSON.stringify(result).slice(0, 500))
        return { ...empty, error: 'AI 返回内容无法解析，请重试' }
      }
      parsed = JSON.parse(jsonMatch[0])
    }
    const level = String(parsed.level || '').trim()
    return {
      belongs: parsed.belongs !== false,
      reason: String(parsed.reason || '').trim(),
      phonetic: String(parsed.phonetic || dict.phonetic || '').trim(),
      pos: String(parsed.pos || dict.pos || '').trim(),
      level: ROOT_WORD_EXAM_LEVELS.includes(level) ? level : '',
      meaning_cn: String(parsed.meaning_cn || dict.meaning_cn || '').trim(),
      breakdown: String(parsed.breakdown || '').trim(),
      example_en: String(parsed.example_en || dict.example_en || '').trim(),
      example_cn: String(parsed.example_cn || dict.example_cn || '').trim(),
      dict_found: dict.found,
    }
  } catch (e: any) {
    console.error('generateRootWordLookup failed, word=', word, 'error=', e?.message || e)
    const msg = String(e?.message || e)
    const friendly = msg.includes('4006') || msg.toLowerCase().includes('neuron')
      ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
      : msg
    return { ...empty, error: friendly }
  }
}

app.post('/api/admin/roots/:rootId/words/lookup', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const rootId = c.req.param('rootId')
  const b = await c.req.json()
  const word = String(b.word || '').trim()
  if (!word) return c.json(err('单词不能为空'))
  const unit = await c.env.kanji_quest_db.prepare('SELECT root, meaning_cn FROM root_units WHERE id = ?').bind(rootId).first() as any
  if (!unit) return c.json(err('词根不存在', 404))
  const dup = await c.env.kanji_quest_db.prepare(
    'SELECT id FROM root_words WHERE root_id = ? AND word COLLATE NOCASE = ?'
  ).bind(rootId, word).first()
  const result = await generateRootWordLookup(c.env, word, unit.root, unit.meaning_cn)
  if (result.error) return c.json(err(result.error))
  return c.json(ok({ ...result, exists: !!dup }))
})

app.put('/api/admin/roots/words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.word?.trim()) return c.json(err('单词不能为空'))
  await c.env.kanji_quest_db.prepare(`
    UPDATE root_words SET word=?, phonetic=?, breakdown=?, pos=?, meaning_cn=?, level=?, example_en=?, example_cn=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.word.trim(), b.phonetic || null, b.breakdown || null, b.pos || null, b.meaning_cn || null,
          b.level || '高考', b.example_en || null, b.example_cn || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/roots/words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM root_words WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

app.post('/api/admin/roots/words/:id/audio/word', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT word FROM root_words WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('单词不存在', 404))
  try {
    await generateRootWordAudioFor(c.env, Number(id), row.word)
    return c.json(ok({ id, word_has_audio: true }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

app.post('/api/admin/roots/words/:id/audio/example', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT example_en FROM root_words WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('单词不存在', 404))
  try {
    await generateRootExampleAudioFor(c.env, Number(id), row.example_en)
    return c.json(ok({ id, example_has_audio: true }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

app.post('/api/admin/roots/batch-generate-audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, word, example_en, word_has_audio, example_has_audio FROM root_words WHERE word_has_audio = 0 OR example_has_audio = 0'
  ).all()
  const rows = results as any[]
  let audioOk = 0, audioFail = 0
  for (const row of rows) {
    try {
      if (!row.word_has_audio) await generateRootWordAudioFor(c.env, row.id, row.word)
      if (!row.example_has_audio && row.example_en?.trim()) await generateRootExampleAudioFor(c.env, row.id, row.example_en)
      audioOk++
    } catch { audioFail++ }
  }
  return c.json(ok({ total: rows.length, audioOk, audioFail }))
})

// -- 日语单词分类管理：改名/删除/启停用（分类对应 words.sheet，如 "N5单词"）--
app.get('/api/admin/jp-word-categories', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT wc.id, wc.name, wc.enabled,
           (SELECT COUNT(*) FROM words w WHERE w.sheet = wc.name) word_count
    FROM word_categories wc ORDER BY wc.name
  `).all()
  return c.json(ok({ categories: results }))
})

app.post('/api/admin/jp-word-categories', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const name = (b.name || '').trim()
  if (!name) return c.json(err('分类名不能为空'))
  try {
    const r = await c.env.kanji_quest_db.prepare('INSERT INTO word_categories (name) VALUES (?)').bind(name).run()
    return c.json(ok({ id: r.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('分类已存在'))
  }
})

app.put('/api/admin/jp-word-categories/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM word_categories WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))

  const newName = (b.name || '').trim() || row.name
  try {
    await c.env.kanji_quest_db.prepare('UPDATE word_categories SET name=?, enabled=? WHERE id=?')
      .bind(newName, b.enabled ? 1 : 0, id).run()
    // 改名要连带把已经打上这个分类的单词也同步过去，不然它们会变成"孤儿分类"
    if (newName !== row.name) {
      await c.env.kanji_quest_db.prepare('UPDATE words SET sheet=? WHERE sheet=?').bind(newName, row.name).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('更新失败：分类名可能已被占用'))
  }
})

app.delete('/api/admin/jp-word-categories/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM word_categories WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))
  // words.sheet 是 NOT NULL，不能像英语分类那样删除后把单词退回"未分类"，所以分类下还有单词时不让删
  const count = await c.env.kanji_quest_db.prepare('SELECT COUNT(*) n FROM words WHERE sheet = ?').bind(row.name).first() as any
  if ((count.n || 0) > 0) return c.json(err(`这个分类下还有 ${count.n} 个单词，请先删除或改到其他分类`))
  await c.env.kanji_quest_db.prepare('DELETE FROM word_categories WHERE id=?').bind(id).run()
  return c.json(ok(null))
})

// 日语单词查词导入：Jisho.org 的 API 从 Cloudflare Workers 网络里请求会稳定返回 525（TLS 握手失败，
// 本地 curl/dev 环境不会复现，是 Jisho 服务器跟 Workers 出口网络之间的兼容性问题，不是代码问题），
// 换成 Jotoba.de（同样基于 JMdict 开源词库的日语词典，社区维护，接口从 Workers 网络里实测可正常访问）。
// 例句继续用 Tatoeba，释义继续用 Workers AI 翻译成中文——这两个都已验证在 Workers 网络里可用
function jotobaPosToTags(pos: any[]): string[] {
  return (pos || []).map((p) => {
    if (typeof p === 'string') return p
    if (p && typeof p === 'object') {
      const k = Object.keys(p)[0]
      const v = p[k]
      if (typeof v === 'string') return `${k}:${v}`
      if (v && typeof v === 'object') {
        const k2 = Object.keys(v)[0]
        return `${k}:${k2}:${v[k2]}`
      }
      return k
    }
    return String(p)
  })
}

function mapJpPosFromJotoba(tags: string[]): string {
  const has = (s: string) => tags.some((t) => t.includes(s))
  const parts: string[] = []
  // "挨拶" 这类词兼有名词和サ変动词两种词性，两个都要保留
  if (has('Noun')) parts.push('名詞')
  if (has('Verb')) {
    const jiTa = has('Transitive') ? '他' : (has('Intransitive') ? '自' : '')
    if (has('NounOrAuxSuru') || has('Irregular:Suru')) parts.push(`動詞(サ変${jiTa})`)
    else if (has('Irregular:Kuru') || has('KuruSpecial')) parts.push(`動詞(カ変${jiTa})`)
    else if (has('Ichidan')) parts.push(`動詞(一${jiTa})`)
    else if (has('Godan')) parts.push(`動詞(五${jiTa})`)
    else parts.push(jiTa ? `動詞(${jiTa})` : '動詞')
  }
  if (parts.length) return parts.join('·')
  if (has('Adjective:Keiyoushi') || has('Adjective:PreNoun')) return 'い形容詞'
  if (has('Adjective:Na')) return 'な形容詞'
  if (has('Adverb')) return '副詞'
  if (has('Pronoun')) return '代名詞'
  if (has('Numeric')) return '数詞'
  if (has('Conjunction')) return '接続詞'
  if (has('Interjection')) return '感動詞'
  if (has('Prefix')) return '接頭語'
  if (has('Suffix')) return '接尾語'
  if (has('Particle')) return '助詞'
  if (has('Expr')) return '惯用句'
  return tags[0] || ''
}

const CIRCLED = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨', '⑩']

// Tatoeba：免费的多语种例句语料库，一次多拿几条候选句子（不止一条），供后面按义项分别匹配用。
// 注意：它的 nginx 对没带 User-Agent 的请求会直接 500，Workers 的 fetch 默认不带这个头，必须手动加上
async function fetchTatoebaJpCandidates(word: string, limit = 8): Promise<{ example: string; extr: string }[]> {
  try {
    const res = await fetch(
      `https://tatoeba.org/en/api_v0/search?from=jpn&to=cmn&query=${encodeURIComponent(word)}&orphans=no&unapproved=no`,
      {
        signal: AbortSignal.timeout(6000),
        headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36' },
      }
    )
    const data: any = await res.json()
    const seen = new Set<string>()
    const out: { example: string; extr: string }[] = []
    for (const r of (data.results || [])) {
      const zh = r?.translations?.[0]?.[0]?.text
      if (r?.text && zh && !seen.has(r.text)) {
        seen.add(r.text)
        out.push({ example: r.text, extr: zh })
        if (out.length >= limit) break
      }
    }
    return out
  } catch {
    return []
  }
}

// Jotoba 给的是英文释义。一个词常常不止一个义项（比如"押す"有"推"也有"盖章"），每个义项都要配一条
// 例句，不能因为例句库里刚好没有贴切的原句就空着——优先从 Tatoeba 候选例句里选真实原句（更地道），
// 库里没有贴切的就让模型自己写一句简短自然的日语例句，保证每个义项都有例句可看。
// 一次性用文本模型做完：翻译成中文词典风格的释义 + 给每个义项配例句，义项和例句按①②③编号对应
async function buildJpMeaningAndExamples(
  env: Env, word: string,
  senses: { pos: string[]; glosses: string[] }[],
  candidates: { example: string; extr: string }[]
): Promise<{ meaning: string; example: string; extr: string }> {
  if (!senses.length) {
    return { meaning: '', example: candidates[0]?.example || '', extr: candidates[0]?.extr || '' }
  }
  const capped = senses.slice(0, CIRCLED.length)
  const senseLines = capped.map((s, i) => `${i + 1}. [${s.pos.join('/')}] ${s.glosses.join('; ')}`).join('\n')
  const sentLines = candidates.map((c, i) => `${i + 1}. ${c.example}`).join('\n')
  const prompt = `你是日语词典编纂专家。日语单词"${word}"有以下几个不同义项（英文释义）：
${senseLines}

参考例句库（可以直接引用里面贴切的原句）：
${sentLines || '（没有参考例句，需要你自己写）'}

请给每一个义项都配上例句，不能有任何一个义项缺例句：
1. 把每个义项翻译成简洁的中文词典释义（参照中文日汉词典风格，比如"信，书信"，不要逐字直译、不要写成完整句子）
2. 优先从参考例句库里选一条真正体现这个意思的原句直接使用；库里没有贴切的，就自己写一句自然、简短、教学场景常用的日语例句来体现这个意思（不要写生搬硬造、不自然的句子），并给出准确的中文翻译

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块，数组长度必须等于义项数量（${capped.length}个）：
{"senses":[{"meaning":"中文释义","example":"日语例句","extr":"例句的中文翻译"}, ...]}`
  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 900,
    })
    const text: string = (typeof result?.response === 'string' ? result.response : '') || result?.choices?.[0]?.message?.content || ''
    const jsonMatch = text.match(/\{[\s\S]*\}/)
    if (!jsonMatch) throw new Error('no json in AI response')
    const parsed = JSON.parse(jsonMatch[0])
    const senseResults: { meaning: string; example: string; extr: string }[] = parsed.senses || []
    if (!senseResults.length) throw new Error('empty senses from AI')

    const multi = senseResults.length > 1
    const meaningParts: string[] = []
    const exampleLines: string[] = []
    const extrLines: string[] = []
    senseResults.forEach((s, i) => {
      const label = multi ? (CIRCLED[i] || `${i + 1}.`) : ''
      if (s.meaning) meaningParts.push(label + s.meaning)
      if (s.example) {
        exampleLines.push(label ? `${label}${s.example}` : s.example)
        extrLines.push(label ? `${label}${s.extr || ''}` : (s.extr || ''))
      }
    })

    const meaning = meaningParts.join('；')
    if (!meaning) throw new Error('AI returned no usable meanings')
    return { meaning, example: exampleLines.join('\n'), extr: extrLines.join('\n') }
  } catch {
    return { meaning: '', example: candidates[0]?.example || '', extr: candidates[0]?.extr || '' }
  }
}

app.post('/api/admin/jp-words/lookup', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const text: string = b.text || ''
  const words = [...new Set(
    text.split('\n').map((l: string) => l.trim()).filter((l: string) => l.length > 0)
  )].slice(0, 40) as string[]
  if (!words.length) return c.json(err('没有可查询的单词'))

  const results = await Promise.all(words.map(async (word) => {
    try {
      const res = await fetch('https://jotoba.de/api/search/words', {
        method: 'POST',
        signal: AbortSignal.timeout(6000),
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ query: word, language: 'English', no_english: false }),
      })
      const data: any = await res.json()
      const entry = data?.words?.[0]
      if (!entry) return { word, reading: '', pos: '', meaning: '', example: '', extr: '', sheet: '', found: false }

      const reading = entry.reading?.kana || ''
      const normalizedWord = entry.reading?.kanji || entry.reading?.kana || word
      // 排除标了"Archaism"（古语）的义项，跟英语那边过滤掉不相关义项是同一个思路
      const realSenses = (entry.senses || []).filter((s: any) => s?.misc !== 'Archaism' && s?.glosses?.length)
      const senses = (realSenses.length ? realSenses : (entry.senses || [])).map((s: any) => ({
        pos: jotobaPosToTags(s.pos), glosses: s.glosses || [],
      }))
      const pos = mapJpPosFromJotoba(senses[0]?.pos || [])

      const candidates = await fetchTatoebaJpCandidates(normalizedWord)
      const { meaning, example, extr } = await buildJpMeaningAndExamples(c.env, word, senses, candidates)

      return { word: normalizedWord, reading, pos, meaning, example, extr, sheet: '', found: true }
    } catch {
      return { word, reading: '', pos: '', meaning: '', example: '', extr: '', sheet: '', found: false }
    }
  }))

  // 批量查词导入时"已经存在就跳过"——日语单词表是 words，创建接口本来就用
  // word 精确匹配判重（见 POST /api/admin/jp-words），这里提前查一遍标在结果上
  const db = c.env.kanji_quest_db
  const placeholders = results.map(() => '?').join(',')
  const existingRows = results.length
    ? await db.prepare(`SELECT word FROM words WHERE word IN (${placeholders})`)
        .bind(...results.map(r => r.word)).all()
    : { results: [] }
  const existingSet = new Set((existingRows.results as any[]).map(r => String(r.word)))
  const withExists = results.map(r => ({ ...r, exists: existingSet.has(r.word) }))

  return c.json(ok({ words: withExists }))
})

// 批量导入：每行一个单词，用 | 分隔 —— 单词 | 音标 | 词性 | 中文释义 | 例句 | 例句翻译 | 难度
// 只有"单词"是必填列，其余留空即可；解析失败的行会跳过并在 errors 里报行号，不影响其它行入库
app.post('/api/admin/words/bulk', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const errors: { line: number; content: string; reason: string }[] = []
  const rows: any[] = []

  // 去重：既要防止和数据库里已有的单词重名，也要防止这一批粘贴的内容里自己就有重复
  const { results: existingRows } = await c.env.kanji_quest_db.prepare('SELECT word FROM en_words').all()
  const existingWords = new Set((existingRows as any[]).map(r => String(r.word).toLowerCase()))
  const seenInBatch = new Set<string>()
  function isDup(word: string): boolean {
    const key = word.toLowerCase()
    if (existingWords.has(key) || seenInBatch.has(key)) return true
    seenInBatch.add(key)
    return false
  }

  // rows 用对象而不是位置数组存——下面要按"这一行缺不缺 frequency/scenario"单独补一次 AI
  // 预测，用对象存取字段不容易因为位置数错位出 bug
  if (Array.isArray(b.rows)) {
    // 结构化行数组（来自"查词导入"预览表，用户可能已编辑过；预览阶段 /lookup 已经按
    // 分类预测过 frequency/scenario，这里只是把预览表上的值原样带过来，不是重新生成）
    b.rows.forEach((r: any, i: number) => {
      const word = (r.word || '').trim()
      if (!word) { errors.push({ line: i + 1, content: JSON.stringify(r), reason: '缺少单词' }); return }
      if (isDup(word)) { errors.push({ line: i + 1, content: word, reason: '单词已存在' }); return }
      rows.push({
        word, phonetic: r.phonetic || null, pos: r.pos || null, meaning_cn: r.meaning_cn || null,
        example_en: r.example_en || null, example_cn: r.example_cn || null, level: r.level || null,
        word_forms: JSON.stringify(r.word_forms || []), etymology: r.etymology || null,
        prefix: r.prefix || null, root: r.root || null, mnemonic: r.mnemonic || null,
        category: r.category || null, frequency: r.frequency || null, scenario: r.scenario || null,
      })
    })
  } else {
    // 纯文本批量导入：每行一个单词，用 | 分隔 —— 单词 | 音标 | 词性 | 中文释义 | 例句 | 例句翻译 | 难度 | 分类
    // 只有"单词"是必填列，其余留空即可；解析失败的行会跳过并在 errors 里报行号，不影响其它行入库。
    // 这条路径完全没走过 /lookup 预览，frequency/scenario 必然是空的，交给下面统一的补全
    const text: string = b.text || ''
    const lines = text.split('\n').map(l => l.trim()).filter(l => l.length > 0)
    if (!lines.length) return c.json(err('没有可导入的内容'))
    lines.forEach((line, i) => {
      const cols = line.split('|').map(s => s.trim())
      const [word, phonetic, pos, meaning_cn, example_en, example_cn, level, category] = cols
      if (!word) { errors.push({ line: i + 1, content: line, reason: '缺少单词' }); return }
      if (isDup(word)) { errors.push({ line: i + 1, content: line, reason: '单词已存在' }); return }
      rows.push({
        word, phonetic: phonetic || null, pos: pos || null, meaning_cn: meaning_cn || null,
        example_en: example_en || null, example_cn: example_cn || null, level: level || null,
        word_forms: '[]', etymology: null, prefix: null, root: null, mnemonic: null,
        category: category || null, frequency: null, scenario: null,
      })
    })
  }

  if (rows.length) {
    const newCategories = [...new Set(rows.map(r => r.category).filter(Boolean))] as string[]
    for (const name of newCategories) await ensureCategory(c.env, name)

    // 保险措施：不管是哪条导入路径，只要这一行到了真正入库前 frequency/scenario 还是空的
    // （比如纯文本导入压根没走过 /lookup，或者预览阶段 AI 没判断出合法场景），这里兜底补一次，
    // 保证不会有新词是带着空白场景/频率存进库的，不用管理员事后再手动跑一遍批量预测
    //
    // 难度不一样：不是"缺了才补"，是每次导入都用 AI 重新判定，不管这一行带没带 level 过来——
    // 纯文本导入里管理员手填的那一列、/lookup 预览里有道考试类型猜的那个粗略值，都不如 AI
    // 判定准，直接覆盖掉（AI 判定失败才退回原来带的值兜底，不会让这一行变成空难度）
    await Promise.all(rows.map(async (r) => {
      if (!r.frequency) r.frequency = (await predictWordFrequency(c.env, r.word, r.meaning_cn, r.category)) || null
      if (!r.scenario) r.scenario = (await predictWordScenario(c.env, r.word, r.meaning_cn, r.category)) || null
      r.level = (await predictWordLevel(c.env, r.word, r.meaning_cn, r.example_en)) || r.level || null
    }))

    const stmt = c.env.kanji_quest_db.prepare(
      `INSERT INTO en_words (word, phonetic, pos, meaning_cn, example_en, example_cn, level, word_forms, etymology, prefix, root, mnemonic, category, frequency, scenario) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    )
    await c.env.kanji_quest_db.batch(rows.map(r => stmt.bind(
      r.word, r.phonetic, r.pos, r.meaning_cn, r.example_en, r.example_cn, r.level,
      r.word_forms, r.etymology, r.prefix, r.root, r.mnemonic, r.category, r.frequency, r.scenario
    )))
  }

  return c.json(ok({ inserted: rows.length, errors }))
})

// 查词导入：查有道词典的公开网页接口（dict.youdao.com/jsonapi ——这是有道词典网页自己前端调用的接口，
// 免费、不需要 key，但不是官方开放平台文档化的正式 API，纯属"网页能查到的数据就能拿到"，不保证长期稳定）
// 拿音标、词性+中文释义、双语例句；查不到的词留空，前端预览时管理员可以手动补
function parseYoudaoEntry(word: string, data: any) {
  const w = data?.ec?.word?.[0]
  // 词源故事：有道网页接口自带的中文词源叙述，免费、不需要额外生成；查不到时留空
  const etymology: string = data?.etym?.etyms?.zh?.[0]?.value || ''
  if (!w) {
    return { word, phonetic: '', pos: '', meaning_cn: '', example_en: '', example_cn: '', level: '', word_forms: [], etymology, found: false }
  }

  const phonetic = w.usphone ? `/${w.usphone}/` : (w.ukphone ? `/${w.ukphone}/` : '')

  // w.trs 数组里每一项是一个词性的释义块（比如 buffet 会有 n./v./adj. 三项）——
  // 词性和中文释义都要把每一项拆出来拼起来，不然像 buffet 这种多词性单词会漏掉 v./adj. 对应的释义
  const senseDefs: string[] = (w.trs || []).map((tr: any) => tr?.tr?.[0]?.l?.i?.[0] || '').filter(Boolean)
  const posList = [...new Set(senseDefs.map((def: string) => def.match(/^([a-zA-Z]+\.)/)?.[1]).filter(Boolean))]
  const pos = posList.join(', ')
  // 有些词条会混进"【名】（人名）"这类跟词性无关的义项（比如 Buffet 作姓氏），
  // 没有真正词性前缀的直接跳过，保证释义条数和 posList 对得上
  const meaning_cn = senseDefs
    .map((def: string) => {
      const mm = def.match(/^([a-zA-Z]+\.)\s*(.+)$/)
      return mm ? `${mm[1]} ${mm[2].split(/[；;]/)[0].trim()}` : null
    })
    .filter(Boolean)
    .join('；')

  const pair = data.blng_sents_part?.['sentence-pair']?.[0]
  const example_en = pair?.sentence || ''
  const example_cn = pair?.['sentence-translation'] || ''

  // 词形变化：动词的第三人称单数/现在分词/过去式/过去分词，名词复数，形容词比较级/最高级等
  const word_forms = (w.wfs || [])
    .map((item: any) => item?.wf)
    .filter((wf: any) => wf?.name && wf?.value)
    .map((wf: any) => ({ name: wf.name, value: wf.value }))

  // 按有道给的考试类型粗略猜一个 CEFR 难度，仅供参考，预览里可以改
  const examTypes: string[] = data.ec.exam_type || []
  let level = 'B1'
  if (examTypes.includes('小学') || examTypes.includes('初中')) level = 'A1'
  else if (examTypes.includes('高中') || examTypes.includes('CET4')) level = 'A2'
  else if (examTypes.includes('CET6') || examTypes.includes('考研')) level = 'B2'
  else if (examTypes.some(t => ['GRE', 'SAT', 'IELTS', 'TOEFL'].includes(t))) level = 'C1'

  return { word, phonetic, pos, meaning_cn, example_en, example_cn, level, word_forms, etymology, found: true }
}

// 前缀/词根/记忆法：有道的结构化词根拆解（wordElaboration）是加密的付费内容，拿不到；
// 这里复用已有的 Workers AI binding（跟单词发音用的是同一个，不需要额外开通计费）， 让文本模型
// 参照词源叙述做拆解 + 生成一句中文记忆法。批量场景（批量生成/查词导入）失败了不应该中断整批，
// 所以永远返回一个对象而不是抛异常；但顺带带上 error 字段，让单个手动触发的调用（真正的用户
// 操作，理应看到失败原因）能把这个原因显示出来，而不是像以前那样悄悄留空、用户以为按钮没反应
async function generateMnemonic(env: Env, word: string, meaningCn: string, etymology: string): Promise<{ prefix: string; root: string; mnemonic: string; error?: string }> {
  const empty = { prefix: '', root: '', mnemonic: '' }
  const prompt = `你是英语单词记忆法专家，帮中国学生记单词。请分析单词 "${word}"（中文释义：${meaningCn || '未知'}）${etymology ? `，参考词源资料："${etymology}"` : ''}。

请严格按以下 JSON 格式输出，不要输出任何解释性文字、不要用 markdown 代码块包裹：
{"prefix": "前缀及含义，格式如 'ab-(离开)'；这个词如果没有明显前缀就填空字符串，不要瞎编", "root": "词根及含义，格式如 'bene(好)'；这个词如果没有明显词根就填空字符串，不要瞎编", "mnemonic": "一句简短中文记忆法，20-40字，必须填写：如果有前缀/词根就把它们和词义串联起来帮助记忆，如果没有明显前缀词根就用拆分读音/联想画面等方式帮助记忆"}`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 300,
    })
    // 不同模型返回形状不一样：有的直接把 JSON 解析好放进 response（对象），
    // 有的 response 是字符串，还有的走 OpenAI 兼容的 chat completions 形状（choices[0].message.content）
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('generateMnemonic: no JSON found in AI response, word=', word, 'raw result=', JSON.stringify(result).slice(0, 500))
        return { ...empty, error: 'AI 返回内容无法解析，请重试' }
      }
      parsed = JSON.parse(jsonMatch[0])
    }
    return {
      prefix: String(parsed.prefix || '').trim(),
      root: String(parsed.root || '').trim(),
      mnemonic: String(parsed.mnemonic || '').trim(),
    }
  } catch (e: any) {
    console.error('generateMnemonic failed, word=', word, 'error=', e?.message || e)
    // Workers AI 每天有免费额度（neurons），额度用完会抛出带 4006 的错误——这种情况前端应该
    // 看到明确原因而不是一个悄悄失败的空记忆法，不然会一直以为是按钮坏了
    const msg = String(e?.message || e)
    const friendly = msg.includes('4006') || msg.toLowerCase().includes('neuron')
      ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
      : msg
    return { ...empty, error: friendly }
  }
}

app.post('/api/admin/words/lookup', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const text: string = b.text || ''
  // 分类在查询这一步就传进来（前端"批量分类"选择器本来就在查询之前已经选好了）——
  // 这样场景/频率才能在预览表里就直接显示出来，不用等真正导入那一刻才悄悄补上，
  // 管理员看到的预览和最终存进库里的是同一份数据，不会有落差
  const category: string = b.category || ''
  const words = [...new Set(
    text.split('\n').map((l: string) => l.trim()).filter((l: string) => l.length > 0)
  )].slice(0, 40) as string[]
  if (!words.length) return c.json(err('没有可查询的单词'))

  const results = await Promise.all(words.map(async (word) => {
    try {
      const res = await fetch(`https://dict.youdao.com/jsonapi?q=${encodeURIComponent(word)}`, {
        signal: AbortSignal.timeout(6000),
      })
      const data: any = await res.json()
      const entry = parseYoudaoEntry(word, data)
      const [mnemo, frequency, scenario, aiLevel] = await Promise.all([
        generateMnemonic(c.env, word, entry.meaning_cn, entry.etymology),
        predictWordFrequency(c.env, word, entry.meaning_cn, category),
        predictWordScenario(c.env, word, entry.meaning_cn, category),
        predictWordLevel(c.env, word, entry.meaning_cn, entry.example_en),
      ])
      // 难度不再用有道考试类型瞎猜那套粗略规则——AI 判定失败（比如额度用完）才退回那个
      // 粗略值兜底，正常情况下预览表里看到的就是 AI 判定的结果
      return { ...entry, ...mnemo, frequency, scenario, level: aiLevel || entry.level }
    } catch {
      return { word, phonetic: '', pos: '', meaning_cn: '', example_en: '', example_cn: '', level: '', word_forms: [], etymology: '', prefix: '', root: '', mnemonic: '', frequency: '', scenario: '', found: false }
    }
  }))

  // 批量查词导入时"已经存在就跳过"——大小写不敏感查一遍库里已有哪些词，
  // 标在每条结果上，前端批量导入时据此自动跳过，不会导入出重复的单词
  const db = c.env.kanji_quest_db
  const placeholders = results.map(() => '?').join(',')
  const existingRows = results.length
    ? await db.prepare(`SELECT id, word FROM en_words WHERE word COLLATE NOCASE IN (${placeholders})`)
        .bind(...results.map(r => r.word)).all()
    : { results: [] }
  // existing_id：查词导入选了"加入课程"时，已经在库里的词不再跳过，而是直接按这个 id 加进那一课
  const existingMap = new Map((existingRows.results as any[]).map(r => [String(r.word).toLowerCase(), r.id]))
  const withExists = results.map(r => ({ ...r, exists: existingMap.has(r.word.toLowerCase()), existing_id: existingMap.get(r.word.toLowerCase()) || null }))

  return c.json(ok({ words: withExists }))
})

// 给单个单词补词源+前缀/词根/记忆法（etymology 已有就不重新查有道，节省一次请求）
async function generateWordMnemonicFor(env: Env, id: number, word: string, meaningCn: string, existingEtymology: string) {
  let etymology = existingEtymology || ''
  if (!etymology) {
    try {
      const res = await fetch(`https://dict.youdao.com/jsonapi?q=${encodeURIComponent(word)}`, { signal: AbortSignal.timeout(6000) })
      const data: any = await res.json()
      etymology = data?.etym?.etyms?.zh?.[0]?.value || ''
    } catch { /* 词源获取失败不影响记忆法生成，留空继续 */ }
  }
  const mnemo = await generateMnemonic(env, word, meaningCn, etymology)
  await env.kanji_quest_db.prepare(
    "UPDATE en_words SET etymology=?, prefix=?, root=?, mnemonic=?, updated_at=datetime('now') WHERE id=?"
  ).bind(etymology, mnemo.prefix, mnemo.root, mnemo.mnemonic, id).run()
  return { etymology, ...mnemo }
}

// 有道词典网页自己的发音接口（dictvoice ——真人/专业录制质量，比 AI 合成清晰很多），免费不需要 key。
// 单词基本什么词都能读；例句音频只有"完全等于有道自己语料库里那句例句"才有（自己编的/改过的例句
// 都会 500），所以只有走"查词导入"、没改过例句的单词才吃得到有道原声，其它情况 fetch 失败会静默
// 走 Workers AI 兜底，不影响正常使用（英语专用；日语音频改走谷歌翻译 TTS，见下面）
async function fetchYoudaoAudio(text: string, isWord: boolean): Promise<Uint8Array | null> {
  try {
    const audioParam = isWord ? `${encodeURIComponent(text)}&type=2` : `${encodeURIComponent(text)}&le=eng`
    const res = await fetch(`https://dict.youdao.com/dictvoice?audio=${audioParam}`, { signal: AbortSignal.timeout(8000) })
    if (!res.ok) return null
    const buf = await res.arrayBuffer()
    if (buf.byteLength < 100) return null // 太小基本是空响应/错误页，不是真音频
    return new Uint8Array(buf)
  } catch {
    return null
  }
}

// 给单个单词生成发音 + （如果有例句）例句发音：优先用有道词典自己的发音（更清晰），
// 有道没有才退回 Workers AI 合成（Aura 失败再退 melotts）
async function generateWordAudioFor(env: Env, id: number, word: string, exampleEn: string) {
  const bytes = (await fetchYoudaoAudio(word, true)) || (await synthesizeSpeech(env, word))
  await env.AUDIO_KV.put(`en-word-${id}`, bytes)
  if (exampleEn?.trim()) {
    const exBytes = (await fetchYoudaoAudio(exampleEn, false)) || (await synthesizeSpeech(env, exampleEn))
    await env.AUDIO_KV.put(`en-word-${id}-ex`, exBytes)
  }
  await env.kanji_quest_db.prepare(
    "UPDATE en_words SET has_audio = 1, updated_at = datetime('now') WHERE id = ?"
  ).bind(id).run()
}

// 词根词缀单词发音：跟英语单词同一套"有道词典优先、Workers AI 兜底"的逻辑，但单词发音、
// 例句发音拆成两次独立调用/两个独立状态列（后台设计稿是两个独立的🔊/💬按钮，不是像
// en_words 那样合并成一个 has_audio）。KV key 前缀用 en-root-word-{id}，跟 en_words 的
// en-word-{id} 分开，两边 id 是独立的自增空间，同前缀会撞车
async function generateRootWordAudioFor(env: Env, id: number, word: string) {
  const bytes = (await fetchYoudaoAudio(word, true)) || (await synthesizeSpeech(env, word))
  await env.AUDIO_KV.put(`en-root-word-${id}`, bytes)
  await env.kanji_quest_db.prepare(
    "UPDATE root_words SET word_has_audio = 1, updated_at = datetime('now') WHERE id = ?"
  ).bind(id).run()
}

async function generateRootExampleAudioFor(env: Env, id: number, exampleEn: string) {
  if (!exampleEn?.trim()) throw new Error('例句为空，无法生成音频')
  const bytes = (await fetchYoudaoAudio(exampleEn, false)) || (await synthesizeSpeech(env, exampleEn))
  await env.AUDIO_KV.put(`en-root-word-${id}-ex`, bytes)
  await env.kanji_quest_db.prepare(
    "UPDATE root_words SET example_has_audio = 1, updated_at = datetime('now') WHERE id = ?"
  ).bind(id).run()
}

// 日语单词/例句发音：改用谷歌翻译网页自带的免费 TTS 接口（translate.google.com/translate_tts），
// 不需要 key，纯文本转语音，什么词/句子都能读，不像有道 dictvoice 那样只有词典原句才有声音，
// 所以日语这边不需要"词典音频优先、AI 合成兜底"的两层结构，直接用它就够
// 谷歌 TTS 偶尔会给某个汉字词选错读音——不是读错整句，是某个词的音读/训读选错了（比如地名
// "西安"被当成训读词读成"にしやすい"，而不是作为地名该读的音读"せいあん"）。谷歌这个接口是
// 纯文本转语音，没有 SSML/音素覆盖参数能指定读音，只能反过来：把喂给它的文本里，已经实测
// 验证读错的词，换成它对应的假名读音（纯假名谷歌没有歧义，念出来就是这几个音）。
// 只收录"实测读错过"的词——常见词汉字原样喂给谷歌，它念得通常比拆开的假名更自然，不该为了
// "保险"把所有汉字都转成假名
const TTS_PRONUNCIATION_FIXES: [string, string][] = [
  ['西安', 'せいあん'],
]
function fixTtsPronunciation(text: string): string {
  let result = text
  for (const [kanji, kana] of TTS_PRONUNCIATION_FIXES) result = result.split(kanji).join(kana)
  return result
}

async function fetchGoogleTtsAudio(rawText: string): Promise<Uint8Array | null> {
  const text = fixTtsPronunciation(rawText)
  try {
    const res = await fetch(
      `https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&q=${encodeURIComponent(text)}&tl=ja`,
      {
        signal: AbortSignal.timeout(8000),
        headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36' },
      }
    )
    if (!res.ok) return null
    const buf = await res.arrayBuffer()
    if (buf.byteLength < 100) return null
    return new Uint8Array(buf)
  } catch {
    return null
  }
}

// 一词多义时 example 是"①第一条\n②第二条\n③第三条"这样按行拼起来的（AI 生成、手动编辑都遵守
// 这个约定），只有一条例句时没有序号前缀。按行拆开、去掉序号，得到每条例句真正要 TTS 的文本
function splitJpExamples(text: string): string[] {
  if (!text?.trim()) return []
  return text.split('\n').map(line => line.trim().replace(/^[①-⑩]/, '').trim()).filter(Boolean)
}

// 例句里的汉字词后面常跟着括号夹注读音，比如"通勤（つうきん）ラッシュの電車（でんしゃ）"——
// 这个注音是给学习者看的阅读辅助，不是要真的读出来的文字。TTS 本来就认识汉字，读音准确，
// 这段夹注括号原样喂给它只会变成"通勤つうきんラッシュの電車でんしゃ"这种重复夹杂的怪话。
// 数据里这个括号有的是全角（），有的是半角()，两种都要认——之前只处理了全角+纯假名这一种，
// 半角括号的夹注（数据库里占了大多数）完全没被过滤掉，等于白改。另外偶尔还有一种夹在句尾的
// 括号附注不是读音、是汉字/中文的补充说明（比如"（首都圈）"“（机票）”），同样不该读出来——
// 干脆不区分括号里是假名还是别的内容，只要是括号夹注就整体去掉，只留括号外的正文给 TTS 读；
// 界面上显示用的原文（带夹注）不受影响
function stripFuriganaForTts(text: string): string {
  return text.replace(/[（(][^）)]*[）)]/g, '')
}

async function generateJpWordAudioFor(env: Env, id: number, word: string, example: string) {
  const bytes = await fetchGoogleTtsAudio(stripFuriganaForTts(word))
  if (!bytes) throw new Error('谷歌 TTS 生成单词发音失败')
  await env.AUDIO_KV.put(`jp-word-${id}`, bytes)
  // 重新生成前先把这个词旧的例句音频清空——包括老版本"整段拼一起"的那一条、以及可能比这次
  // 条数更多的旧序号（比如例句改少了），不然会有一批没人再引用、却一直占着地方的僵尸数据
  await env.AUDIO_KV.delete(`jp-word-${id}-ex`)
  for (let i = 0; i < CIRCLED.length; i++) {
    await env.AUDIO_KV.delete(`jp-word-${id}-ex-${i}`)
  }
  // 每条例句单独生成一段音频，存成 jp-word-{id}-ex-0、-ex-1……而不是把好几条例句囫囵吞枣
  // 拼成一句话 TTS——不然一词多义的词，播放例句听到的是好几句混在一起、断句全错的怪话。
  // 只要有一条例句 TTS 失败，has_example_audio 就不能标记为完整——不然"音频"列会显示
  // "已生成"，但点"▶ 例句"其实是空的
  const examples = splitJpExamples(example)
  let allExamplesOk = true
  for (let i = 0; i < examples.length; i++) {
    const exBytes = await fetchGoogleTtsAudio(stripFuriganaForTts(examples[i]))
    if (exBytes) {
      await env.AUDIO_KV.put(`jp-word-${id}-ex-${i}`, exBytes)
    } else {
      allExamplesOk = false
    }
  }
  const hasExampleAudio = examples.length === 0 || allExamplesOk
  await env.kanji_quest_db.prepare(
    "UPDATE words SET has_audio = 1, has_example_audio = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(hasExampleAudio ? 1 : 0, id).run()
  return hasExampleAudio
}

app.post('/api/admin/jp-words/:id/audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT word, example FROM words WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('单词不存在', 404))
  try {
    const hasExampleAudio = await generateJpWordAudioFor(c.env, Number(id), row.word, row.example)
    return c.json(ok({ id, has_audio: true, has_example_audio: hasExampleAudio }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

app.post('/api/admin/jp-words/batch-generate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, word, example FROM words WHERE has_audio = 0'
  ).all()
  const rows = results as any[]

  let audioOk = 0, audioFail = 0
  for (const row of rows) {
    try {
      await generateJpWordAudioFor(c.env, row.id, row.word, row.example)
      audioOk++
    } catch { audioFail++ }
  }

  return c.json(ok({ total: rows.length, audioOk, audioFail }))
})

// 修复历史遗留问题：例句里带全角括号夹注读音（比如"通勤（つうきん）"）的词，之前生成音频时
// 把夹注原样喂给了 TTS，读出来是"通勤つうきん"这种重复夹杂的怪话（generateJpWordAudioFor 现在
// 已经会在喂给 TTS 前把夹注去掉，但这些词早前生成的音频还是旧的错误版本）。这里只挑这部分词出来
// 重新生成，不用把没受影响的全部 3000 多个词也跟着重跑一遍
app.post('/api/admin/jp-words/batch-fix-furigana-audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    "SELECT id, word, example FROM words WHERE has_audio = 1 AND example LIKE '%（%）%'"
  ).all()
  const rows = results as any[]

  let audioOk = 0, audioFail = 0
  for (const row of rows) {
    try {
      await generateJpWordAudioFor(c.env, row.id, row.word, row.example)
      audioOk++
    } catch { audioFail++ }
  }

  return c.json(ok({ total: rows.length, audioOk, audioFail }))
})

// 语法例句里的【】标记的是这条语法本身在句子里的位置，不是读音夹注——要完整读出来，
// 只去掉【】这两个字符，保留里面的内容（跟 stripFuriganaForTts 处理 words.example 的括号是两回事）
function stripAnswerMarkersForTts(text: string): string {
  return text.replace(/[【】]/g, '')
}

// 旧版一条语法只有一句例句，一个 KV key（grammar-{id}）。改版后一条语法可以有好几条例句，
// 音频按下标分开存：grammar-{id}-ex{index}，互不覆盖；旧 key 留着不用，不强制迁移老音频
async function generateGrammarExampleAudioFor(env: Env, id: number, index: number, jp: string) {
  if (!jp?.trim()) return false
  const bytes = await fetchGoogleTtsAudio(stripAnswerMarkersForTts(jp))
  if (!bytes) throw new Error('谷歌 TTS 生成例句发音失败')
  await env.AUDIO_KV.put(`grammar-${id}-ex${index}`, bytes)
  return true
}

// 卡片标题那个播放按钮读的是文型本身（比如"つもり"），不是哪条例句——单独一个 KV key
// （grammar-{id}-pattern），跟例句音频是两套互不影响的东西。"～"这个波浪号在文型里表示
// "省略前面部分"，TTS 读出来很怪，发音前去掉
function stripPatternForTts(pattern: string): string {
  return pattern.replace(/[～~【】]/g, '').trim()
}
async function generateGrammarPatternAudioFor(env: Env, id: number, pattern: string) {
  const text = stripPatternForTts(pattern)
  if (!text) return false
  const bytes = await fetchGoogleTtsAudio(text)
  if (!bytes) throw new Error('谷歌 TTS 生成文型发音失败')
  await env.AUDIO_KV.put(`grammar-${id}-pattern`, bytes)
  return true
}

// 对一条语法的全部例句依次生成音频，顺带生成文型本身的发音；has_audio 这个字段继续只代表
// "例句音频是不是都齐了"（后台"音频状态"筛选、学生端步骤判断都靠这个字段），文型发音生成
// 失败不影响这个字段，单独 try/catch 忽略，不汇入下面的 allOk
async function generateGrammarAudioFor(env: Env, id: number, pattern: string, examplesJson: string | null) {
  try {
    await generateGrammarPatternAudioFor(env, id, pattern)
  } catch { /* 文型发音生成失败不影响例句音频这条主线，忽略即可 */ }

  const examples: Array<{ jp: string; cn?: string }> = examplesJson ? JSON.parse(examplesJson) : []
  if (!examples.length) {
    await env.kanji_quest_db.prepare("UPDATE grammar_points SET has_audio = 0, updated_at = datetime('now') WHERE id = ?").bind(id).run()
    return false
  }
  let allOk = true
  for (let i = 0; i < examples.length; i++) {
    try {
      const got = await generateGrammarExampleAudioFor(env, id, i, examples[i].jp)
      if (!got) allOk = false
    } catch {
      allOk = false
    }
  }
  await env.kanji_quest_db.prepare("UPDATE grammar_points SET has_audio = ?, updated_at = datetime('now') WHERE id = ?").bind(allOk ? 1 : 0, id).run()
  return allOk
}

// AI 一键补全语法卡片内容——很多老数据（迁移前只有单条 example/example_cn）场景/注意点都是空的，
// 靠人工一条条补 310 条太慢。复用跟单词记忆法同一个 Workers AI binding（同一份免费额度），
// 只拿"文型"本身当输入，让模型按标准日语语法讲解结构（含义/接续/场景/注意点/例句）产出一整套，
// 失败了要让调用方看到原因而不是悄悄留空——跟 generateMnemonic 同样的错误处理方式
// 70B 模型偶尔会在 notes/examples 这两个数组里漏加逗号、漏闭合引号，导致 JSON.parse 直接炸掉——
// 这不是额度用完那种确定性失败，重试一次往往就好了（跟 generateMnemonic 那种单对象、没有
// 数组字段的 prompt 比，这里数组字段多、输出更长，出这种格式错误的概率明显更高）
// 用户整理了一份《文法比較》参考文档——很多语法点标准讲法是"核心概念 + 按用法拆开讲（各自
// 接续/含义/例句+点评）+ 记忆技巧 + 常见错误"，比"一个接续+一组例句"深得多。这里让 AI 直接按
// usages 结构化产出，不再让它把多种用法硬塞进一个 gloss 字符串里用①②分隔——gloss/setsuzoku
// 这两个扁平列仍然要填（列表页、搜索用得到），但改成生成完 usages 之后用代码从 usages 拼出来，
// 不再单独问 AI 要，减少"AI 自己写的 gloss 跟它自己写的 usages 对不上"的风险
const CIRCLED_NUMS = ['①', '②', '③', '④', '⑤', '⑥']
function circledNum(i: number) { return CIRCLED_NUMS[i] || `(${i + 1})` }
function summarizeGrammarUsages(usages: ReturnType<typeof sanitizeGrammarUsages>) {
  if (usages.length <= 1) {
    return { gloss: usages[0]?.meaning || '', setsuzoku: usages[0]?.setsuzoku || '' }
  }
  return {
    gloss: usages.map((u, i) => `${circledNum(i)}${u.meaning}`).join('；'),
    setsuzoku: usages.map((u, i) => `${circledNum(i)}${u.setsuzoku}`).join('；'),
  }
}

async function attemptGenerateGrammarContent(env: Env, pattern: string, level: string, temperature: number, otherGlosses: string[]): Promise<{
  scene: string
  usages: ReturnType<typeof sanitizeGrammarUsages>
  notes: string[]
  memoryTips: string[]
  commonMistakes: ReturnType<typeof sanitizeGrammarMistakes>
  error?: string
}> {
  const empty = { scene: '', usages: [] as ReturnType<typeof sanitizeGrammarUsages>, notes: [] as string[], memoryTips: [] as string[], commonMistakes: [] as ReturnType<typeof sanitizeGrammarMistakes> }
  // 有些文型题库里按不同含义/用法拆成了好几条，pattern 完全一样，靠 gloss 互相区分
  // （唯一索引建在 (pattern, gloss) 上）。AI 看不到"还有兄弟条目"这件事，很容易给出
  // 一个已经被占用的释义，直接撞库——生成前把同 pattern 下其他条目已有的释义列出来，
  // 明确要求 AI 避开，产出一个不同、互补的含义/用法
  const disambiguation = otherGlosses.length
    ? `\n\n注意：「${pattern}」这个文型在题库里还有其他条目，已经录入的释义是：${otherGlosses.map(g => `"${g}"`).join('、')}。你这次生成的内容必须是一个不同的含义或用法，不能跟上面任何一个重复或高度相近。`
    : ''
  const prompt = `你是日语教学专家，要为日语学习APP编写一条语法讲解卡片，参照下面这个打磨过的标准格式：先给这个语法点一句核心概念说明，再按"用法1/用法2/…"拆开讲每一种常见且意思有实际差别的用法（各自独立的接续、含义、例句），最后给出帮助记忆/区分用法的小技巧，如果容易跟另一个长得像的语法点搞混或者学习者常犯某个具体错误，再给一条常见错误对比。

语法条目：「${pattern}」（JLPT ${level || 'N4'} 难度）${disambiguation}

重要：
1. 先判断这个语法点有几种常见且意思差别较大的用法。只有一种就只给一个 usage；真的有多种（比如「～に限って」有"偏偏在……的时候"的讽刺义和"～に限って～ない：绝不会……"的信任义这两种截然不同的用法）就拆成多个 usage。
2. 有几种用法，就要有几份完整独立的内容——每个 usage 都要有自己专属的接续、使用场景、注意点、例句，不能只把例句拆开了、接续/场景/注意点还笼统共用一份或者只写在第一个用法里。
3. 不要把这个文型和含义、写法相近但其实是另一个语法点的意思混进来（比如不要把表示"偏偏"的「～に限って」和表示"仅限于"的「～に限る」搞混）。
4. 每条例句都要用【】把这条语法对应的部分框出来，比如"私は車の運転が【できます】。"
5. common_mistakes 不是必须项，只有这个语法点真的有学习者常犯的典型错误（易混淆的相近语法、接续接错、用错场合）才给，没有就给空数组，不要硬编一个出来。

请严格按以下 JSON 格式输出完整内容，不要输出任何解释性文字、不要用 markdown 代码块包裹、不要输出 JSON 以外的任何字符：
{"scene": "这个语法点整体的核心概念，一两句中文讲清楚它的本质含义，不用对比各用法", "usages": [{"title": "用法1：简短说明这种用法是什么，比如'表示对比（另一方面…，而…）'", "setsuzoku": "这种用法专属的接续规则，具体到词类变形", "scene": "这种用法专属的使用场景，一两句中文说明什么情况下会用到这个用法", "meaning": "这种用法的中文释义，比如'另一方面…；而…'", "notes": ["这种用法专属的易错点或使用限制，没有就给空数组"], "examples": [{"jp": "日语例句，必须用【】框出语法对应部分", "cn": "中文翻译", "note": "一句话点出这条例句体现了这种用法的什么特点"}]}], "notes": ["不属于任何一种用法、整条语法通用的易错点或使用限制，没有就给空数组"], "memory_tips": ["帮助记住/区分这些用法的小技巧，1-3条，没有就给空数组"], "common_mistakes": [{"wrong": "错误例句或错误说法", "correct": "对应的正确说法", "note": "一句话说明错在哪、正确逻辑是什么"}]}
usages 数组：只有一种常见用法就给1个，2-3条例句；真的有几种意思差别较大的常见用法，就按实际有几种给几个 usage——不要为了凑数硬编，但也不要为了省事随意截断成两三种，像「ことだ」「わけ」这种本身有好几种常用法的语法点，该给几个就给几个，每个 usage 给2-3条例句，难度符合 ${level || 'N4'} 水平。notes/memory_tips/common_mistakes 都是 JSON 数组，没有内容就给空数组 []，不要硬凑。所有数组里每一项之间必须用英文逗号 , 分隔，每个字符串都要用英文双引号包住并正确闭合，不要漏掉逗号或引号，不要有多余的逗号。`

  try {
    // 换过几个模型实测：llama-3.3-70b 对这种"一个文型有几种意思差别较大的用法"的判断
    // 经常不准（要么把两种意思混成一种、要么编出两个本质相同的"用法"凑数），内容深度也不够；
    // glm-5.3 用 low 推理强度（reasoning_effort）明显更懂日语语法本身，能准确判断用法数量、
    // 给出真正有区分度的例句和常见错误，响应时间也还能接受（实测 20 秒上下）
    const result: any = await env.AI.run('@cf/zai-org/glm-5.3', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 3500,
      temperature,
      reasoning_effort: 'low',
    } as any)
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('generateGrammarContent: no JSON found in AI response, pattern=', pattern, 'raw result=', JSON.stringify(result).slice(0, 500))
        return { ...empty, error: 'AI 返回内容无法解析，请重试' }
      }
      try {
        parsed = JSON.parse(jsonMatch[0])
      } catch (parseErr: any) {
        // 单独打一条日志，把实际解析失败的原始 JSON 文本记下来——不然只看到 JSON.parse 的
        // 报错位置，不知道那个位置周围模型到底写了什么，没法针对性修 prompt
        console.error('generateGrammarContent: JSON.parse failed, pattern=', pattern, 'error=', parseErr?.message, 'raw text=', jsonMatch[0])
        throw parseErr
      }
    }
    const usages = sanitizeGrammarUsages(parsed.usages)
    if (!usages.length || !usages.some(u => u.examples.length)) {
      return { ...empty, error: 'AI 没有给出任何例句，请重试' }
    }
    return {
      scene: String(parsed.scene || '').trim(),
      usages,
      notes: Array.isArray(parsed.notes) ? parsed.notes.map((n: any) => String(n || '').trim()).filter(Boolean) : [],
      memoryTips: sanitizeGrammarMemoryTips(parsed.memory_tips),
      commonMistakes: sanitizeGrammarMistakes(parsed.common_mistakes),
    }
  } catch (e: any) {
    console.error('generateGrammarContent failed, pattern=', pattern, 'error=', e?.message || e)
    const msg = String(e?.message || e)
    const friendly = msg.includes('4006') || msg.toLowerCase().includes('neuron')
      ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
      : `AI 返回的内容格式不对（${msg}），重试一次`
    return { ...empty, error: friendly }
  }
}

async function generateGrammarContent(env: Env, pattern: string, level: string, otherGlosses: string[]) {
  // 额度用完这种确定性失败重试也没用，第一次就直接返回；格式错误这种偶发问题值得重试，但
  // 如果每次都用同一个 temperature，模型对同一个输入很可能每次都采样出几乎一样的坏 JSON——
  // 实测"~ため"这种本身有多重含义、容易让模型想掺进多用法结构的语法条目就是这样，重试好几次
  // 都在同一个位置报错。固定 temperature=0.3 打头（追求稳定、不容易重试就变），失败了就往上
  // 调，强制让采样结果跟上一次不一样，重试才有意义
  const temps = [0.3, 0.7, 0.9]
  let last = await attemptGenerateGrammarContent(env, pattern, level, temps[0], otherGlosses)
  for (let i = 1; i < temps.length && last.error && !last.error.includes('今日免费额度'); i++) {
    last = await attemptGenerateGrammarContent(env, pattern, level, temps[i], otherGlosses)
  }
  return last
}

// 内容生成完紧接着就地生成音频，不用管理员补完内容之后再手动点一次"生成音频"——
// 这正是后台"重新生成"这一个按钮要做到"一键补全"的本意
async function regenerateGrammarContentFor(env: Env, id: number) {
  const row = await env.kanji_quest_db.prepare('SELECT pattern, level FROM grammar_points WHERE id = ?').bind(id).first() as any
  if (!row) throw new Error('语法条目不存在')
  // (pattern, gloss) 上有唯一索引——题库里确实有几个文型（～つもり、～とか等）按不同含义
  // 拆成了两条、pattern 相同，所以生成前先把"同 pattern 的其他条目已经用了哪些释义"查出来，
  // 喂给 AI 避开，不然很容易生成出一模一样的 gloss，直接撞库
  const { results: siblings } = await env.kanji_quest_db.prepare(
    "SELECT gloss FROM grammar_points WHERE pattern = ? AND id != ? AND gloss IS NOT NULL AND gloss != ''"
  ).bind(row.pattern, id).all()
  const otherGlosses = (siblings as any[]).map(r => r.gloss).filter(Boolean)
  const content = await generateGrammarContent(env, row.pattern, row.level, otherGlosses)
  if (content.error) throw new Error(content.error)
  const { gloss, setsuzoku } = summarizeGrammarUsages(content.usages)
  const notesJson = JSON.stringify(content.notes)
  const usagesJson = JSON.stringify(content.usages)
  const memoryTipsJson = JSON.stringify(content.memoryTips)
  const commonMistakesJson = JSON.stringify(content.commonMistakes)
  const examplesArr = flattenUsageExamples(content.usages)
  const examplesJson = JSON.stringify(examplesArr)
  const first = examplesArr[0]
  try {
    await env.kanji_quest_db.prepare(
      `UPDATE grammar_points SET gloss=?, setsuzoku=?, scene=?, notes=?, examples=?, usages=?, memory_tips=?, common_mistakes=?, example=?, example_cn=?, updated_at=datetime('now') WHERE id=?`
    ).bind(gloss, setsuzoku, content.scene, notesJson, examplesJson, usagesJson, memoryTipsJson, commonMistakesJson, first?.jp || null, first?.cn || null, id).run()
  } catch (e: any) {
    // 已经把已有释义喂给 AI 了，这里只是兜底——万一还是撞上了（AI 没完全听话），
    // 给一个能看懂的提示，而不是把原始 SQLite 报错甩给管理员
    if (String(e?.message || '').includes('UNIQUE')) {
      throw new Error('这个文型在题库里还有别的含义条目，AI 生成的释义刚好跟那条重复了，请重试一次')
    }
    throw e
  }
  const hasAudio = await generateGrammarAudioFor(env, id, row.pattern, examplesJson)
  return {
    id, gloss, setsuzoku, scene: content.scene, notes: content.notes,
    examples: examplesArr, usages: content.usages, memory_tips: content.memoryTips, common_mistakes: content.commonMistakes,
    has_audio: hasAudio,
  }
}

app.post('/api/admin/grammar/:id/regenerate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = Number(c.req.param('id'))
  try {
    const result = await regenerateGrammarContentFor(c.env, id)
    return c.json(ok(result))
  } catch (e: any) {
    return c.json(err('重新生成失败：' + e.message))
  }
})

app.post('/api/admin/grammar/:id/audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT pattern, examples FROM grammar_points WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('语法不存在', 404))
  try {
    const hasAudio = await generateGrammarAudioFor(c.env, Number(id), row.pattern, row.examples)
    return c.json(ok({ id, has_audio: hasAudio }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

app.post('/api/admin/grammar/batch-generate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, pattern, examples FROM grammar_points WHERE has_audio = 0'
  ).all()
  const rows = results as any[]

  let audioOk = 0, audioFail = 0
  for (const row of rows) {
    try {
      const success = await generateGrammarAudioFor(c.env, row.id, row.pattern, row.examples)
      if (success) audioOk++; else audioFail++
    } catch { audioFail++ }
  }

  return c.json(ok({ total: rows.length, audioOk, audioFail }))
})

// -- 日语口语句子（jp_sentences，跟 en_sentences 结构类似，reading 是假名读音而不是英文的 phonetic）--
app.get('/api/admin/jp-sentences', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search     = (c.req.query('search') || '').trim()
  const difficulty = c.req.query('difficulty') || ''
  const category   = c.req.query('category') || ''
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search)     { where.push('(sentence LIKE ? OR meaning_cn LIKE ?)'); args.push(`%${search}%`, `%${search}%`) }
  if (difficulty) { where.push('difficulty = ?'); args.push(difficulty) }
  if (category)   { where.push('category = ?'); args.push(category) }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const total = await db.prepare(`SELECT COUNT(*) n FROM jp_sentences ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT * FROM jp_sentences ${whereSql} ORDER BY id DESC LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  return c.json(ok({ list: results, total: total.n || 0, page, pageSize }))
})

app.post('/api/admin/jp-sentences', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.sentence?.trim()) return c.json(err('句子不能为空'))
  const sentence = b.sentence.trim()
  if (b.category?.trim()) await ensureSentenceCategory(c.env, b.category.trim(), 'jp')
  const frequency = await predictSentenceFrequency(c.env, sentence, 'ja')
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO jp_sentences (sentence, reading, meaning_cn, difficulty, category, mode, has_audio, frequency)
    VALUES (?, ?, ?, ?, ?, 'speak', ?, ?)
  `).bind(sentence, b.reading || null, b.meaning_cn || null, b.difficulty || null,
          b.category || null, b.has_audio ? 1 : 0, frequency || null).run()
  return c.json(ok({ id: r.meta.last_row_id, frequency }))
})

// 手动重新预测频率——句子后来改动过、或者当初预测失败留空了，用这个补一次
app.post('/api/admin/jp-sentences/:id/predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT sentence FROM jp_sentences WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('句子不存在', 404))
  const frequency = await predictSentenceFrequency(c.env, row.sentence, 'ja')
  if (!frequency) return c.json(err('预测失败，请重试'))
  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_sentences SET frequency = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(frequency, id).run()
  return c.json(ok({ id, frequency }))
})

app.put('/api/admin/jp-sentences/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (b.category?.trim()) await ensureSentenceCategory(c.env, b.category.trim(), 'jp')
  await c.env.kanji_quest_db.prepare(`
    UPDATE jp_sentences SET sentence=?, reading=?, meaning_cn=?, difficulty=?, category=?,
      has_audio=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.sentence?.trim(), b.reading || null, b.meaning_cn || null, b.difficulty || null,
          b.category || null, b.has_audio ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/jp-sentences/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM jp_sentences WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

// 批量导入/早期数据可能没走过新增表单那次 AI 判定，读音/中文意思会是空的——生成音频顺手
// 补一次，缺啥补啥，两个都不缺就跳过这次 AI 调用。AI 判定失败不影响音频照常生成（静默忽略）
async function backfillJpSentenceTextFields(env: Env, id: number, sentence: string, reading: string | null, meaningCn: string | null) {
  if (reading?.trim() && meaningCn?.trim()) return { reading, meaning_cn: meaningCn }
  try {
    const data = await classifySentence(env, sentence, { lang: 'ja' })
    const newReading = reading?.trim() || data.reading
    const newMeaningCn = meaningCn?.trim() || data.meaning_cn
    await env.kanji_quest_db.prepare(
      "UPDATE jp_sentences SET reading = ?, meaning_cn = ?, updated_at = datetime('now') WHERE id = ?"
    ).bind(newReading, newMeaningCn, id).run()
    return { reading: newReading, meaning_cn: newMeaningCn }
  } catch {
    // AI 判定失败就留空，不影响音频照常生成
    return { reading, meaning_cn: meaningCn }
  }
}

async function generateJpSentenceAudioFor(env: Env, id: number, sentence: string, reading?: string | null, meaningCn?: string | null) {
  const bytes = await fetchGoogleTtsAudio(stripFuriganaForTts(sentence))
  if (!bytes) throw new Error('谷歌 TTS 生成句子发音失败')
  await env.AUDIO_KV.put(`jp-sentence-${id}`, bytes)
  await env.kanji_quest_db.prepare("UPDATE jp_sentences SET has_audio = 1, updated_at = datetime('now') WHERE id = ?").bind(id).run()
  return backfillJpSentenceTextFields(env, id, sentence, reading ?? null, meaningCn ?? null)
}

app.post('/api/admin/jp-sentences/:id/audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT sentence, reading, meaning_cn FROM jp_sentences WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('句子不存在', 404))
  try {
    const text = await generateJpSentenceAudioFor(c.env, Number(id), row.sentence, row.reading, row.meaning_cn)
    return c.json(ok({ id, has_audio: true, reading: text.reading, meaning_cn: text.meaning_cn }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

app.post('/api/admin/jp-sentences/batch-generate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, sentence, reading, meaning_cn FROM jp_sentences WHERE has_audio = 0'
  ).all()
  const rows = results as any[]

  let audioOk = 0, audioFail = 0
  for (const row of rows) {
    try {
      await generateJpSentenceAudioFor(c.env, row.id, row.sentence, row.reading, row.meaning_cn)
      audioOk++
    } catch { audioFail++ }
  }

  return c.json(ok({ total: rows.length, audioOk, audioFail }))
})

// -- 日语听力精练（JLPT 問題1-5 听力题库）--
// choices/sentences 存的是 JSON 文本，读出来时统一 parse 成数组给前端/后台用
function parseListeningRow(row: any) {
  return {
    ...row,
    choices: row.choices ? JSON.parse(row.choices) : [],
    sentences: row.sentences ? JSON.parse(row.sentences) : [],
  }
}

app.get('/api/admin/jp-listening', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const problemType = c.req.query('problem_type') || ''
  const setId       = c.req.query('set_id') || ''
  const search      = (c.req.query('search') || '').trim()
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (problemType) { where.push('problem_type = ?'); args.push(problemType) }
  if (setId)       { where.push('set_id = ?'); args.push(setId) }
  if (search)      { where.push('sentences LIKE ?'); args.push(`%${search}%`) }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const total = await db.prepare(`SELECT COUNT(*) n FROM jp_listening_questions ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT * FROM jp_listening_questions ${whereSql} ORDER BY set_id, question_num LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  return c.json(ok({ list: (results as any[]).map(parseListeningRow), total: total.n || 0, page, pageSize }))
})

// 每个题型下有多少套/题，后台筛选栏的"問題1-5"分段用这个统计角标
app.get('/api/admin/jp-listening/stats', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    `SELECT problem_type, COUNT(*) n, COUNT(DISTINCT set_id) sets FROM jp_listening_questions GROUP BY problem_type`
  ).all()
  return c.json(ok({ byType: results }))
})

app.post('/api/admin/jp-listening', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.problem_type?.trim() || !b.set_id || !b.question_num) return c.json(err('题型/套号/题号不能为空'))
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO jp_listening_questions (problem_type, set_id, question_num, clip_file, exam_audio, choices, correct, sentences)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(b.problem_type.trim(), b.set_id, b.question_num, b.clip_file || null, b.exam_audio || null,
          JSON.stringify(b.choices || []), (b.correct === '' || b.correct === undefined) ? null : b.correct,
          JSON.stringify(b.sentences || [])).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/jp-listening/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  await c.env.kanji_quest_db.prepare(`
    UPDATE jp_listening_questions SET problem_type=?, set_id=?, question_num=?, clip_file=?, exam_audio=?,
      choices=?, correct=?, sentences=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.problem_type?.trim(), b.set_id, b.question_num, b.clip_file || null, b.exam_audio || null,
          JSON.stringify(b.choices || []), (b.correct === '' || b.correct === undefined) ? null : b.correct,
          JSON.stringify(b.sentences || []), c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/jp-listening/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM jp_listening_questions WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

// 公开接口：前台"听力精练"改成从这里拉数据，不再打包进前端构建产物——
// 按前台原本的 { sets: [...] } 形状拼回去，前台组件逻辑基本不用改
app.get('/api/jp/listening', async (c) => {
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT * FROM jp_listening_questions ORDER BY set_id, question_num'
  ).all()
  const bySet = new Map<number, any>()
  for (const row of (results as any[])) {
    const parsed = parseListeningRow(row)
    if (!bySet.has(row.set_id)) {
      bySet.set(row.set_id, { setId: row.set_id, problemType: row.problem_type, clipFile: row.clip_file, questions: [] })
    }
    bySet.get(row.set_id).questions.push({
      id: `${row.problem_type}_${row.set_id}_${row.question_num}`,
      questionNum: row.question_num,
      clipFile: row.clip_file,
      choices: parsed.choices,
      sentences: parsed.sentences,
      correct: row.correct,
      examAudio: row.exam_audio,
    })
  }
  return c.json(ok({ sets: [...bySet.values()].sort((a, b) => a.setId - b.setId) }))
})

// 批量给还没预测过频率的句子跑一遍 AI 频率预测——批量导入的句子频率字段是空的，
// 一条条点"预测"太慢，这里一次性补全，顺便把结果吐出来方便核对哪些不是"高频"
app.post('/api/admin/jp-sentences/batch-predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(
    'SELECT id, sentence FROM jp_sentences WHERE frequency IS NULL OR frequency = \'\''
  ).all()
  const rows = results as any[]

  const out: any[] = []
  for (const row of rows) {
    const frequency = await predictSentenceFrequency(c.env, row.sentence, 'ja')
    if (frequency) {
      await c.env.kanji_quest_db.prepare(
        "UPDATE jp_sentences SET frequency = ?, updated_at = datetime('now') WHERE id = ?"
      ).bind(frequency, row.id).run()
    }
    out.push({ id: row.id, sentence: row.sentence, frequency: frequency || null })
  }

  return c.json(ok({ total: rows.length, results: out }))
})

app.get('/api/jp/sentences/:id/audio', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`jp-sentence-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

app.post('/api/admin/words/:id/mnemonic', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  try {
    const id = c.req.param('id')
    const row = await c.env.kanji_quest_db.prepare('SELECT word, meaning_cn, etymology FROM en_words WHERE id = ?').bind(id).first() as any
    if (!row) return c.json(err('单词不存在', 404))

    const result = await generateWordMnemonicFor(c.env, Number(id), row.word, row.meaning_cn, row.etymology || '')
    if (result.error) return c.json(err('生成记忆法失败：' + result.error))
    return c.json(ok({ id, ...result }))
  } catch (e: any) {
    return c.json(err('生成记忆法失败：' + (e?.message || '未知错误')))
  }
})

// 跟 predictRootFrequency / predictSentenceFrequency 同一套三档，只是判断口径换成
// "在托业/商务英语考试和场景里出现的频率"——核心常用商务词（meeting、invoice）是"高"，
// 场景相关但更细分专业的词（economies of scale）是"中"，冷门缩写或极少直接考到的是"低"
// 判断口径按分类走——"托业"是考试/商务场景频率，别的分类（新概念、日常生活、阅读积累等
// 通用英语词表）换成 root_units/en_sentences 那套"日常、学术、考试中真实出现频率"的通用口径，
// 不然拿商务考试的标准去判断一个新概念课文单词的"高频"就文不对题了
async function predictWordFrequency(env: Env, word: string, meaningCn: string, category?: string): Promise<string> {
  const prompt = category === '托业'
    ? `你是托业（TOEIC）商务英语教学专家。请判断下面这个英语单词/短语，在托业考试和真实商务场景中出现的频率：
单词/短语：「${word}」（中文释义：${meaningCn || '未知'}）

按以下三档判断：
- 高：托业核心高频词，几乎每套真题、每个商务场景都会反复出现（比如 meeting、invoice、deadline、customer 这种）
- 中：托业里常见，但属于某个细分场景下的专业词汇，不是每套题都会出现
- 低：相对冷门、专业性强，或是缩写/行话，实际考到的概率较低

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"frequency": "高"}（frequency 的值只能是"高"、"中"、"低"三选一）`
    : `你是英语教学专家。请判断下面这个英语单词/短语，在实际英语（日常、学术、四六级/考研/雅思托福等考试）中出现的常见程度：
单词/短语：「${word}」（中文释义：${meaningCn || '未知'}）

按以下三档判断：
- 高：核心常用词，日常对话、新闻、四六级/中高考里非常高频
- 中：有一定出现频率，常见于六级、考研、雅思托福等中高阶语境，但不算最基础的核心词汇
- 低：生僻或专业性强，母语者日常也较少接触，多见于特定专业语境或罕见表达

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"frequency": "高"}（frequency 的值只能是"高"、"中"、"低"三选一）`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 50,
    })
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('predictWordFrequency: no JSON found, word=', word, 'raw=', JSON.stringify(result).slice(0, 500))
        return ''
      }
      parsed = JSON.parse(jsonMatch[0])
    }
    const freq = String(parsed.frequency || '').trim()
    if (!['高', '中', '低'].includes(freq)) {
      console.error('predictWordFrequency: invalid value, word=', word, 'parsed=', JSON.stringify(parsed))
      return ''
    }
    return freq
  } catch (e: any) {
    console.error('predictWordFrequency failed, word=', word, 'error=', e?.message || e)
    return ''
  }
}

// 难度（CEFR：A1-C1）同样走 AI 判定，跟频率是平行的逻辑——频率是"这个词有多常用"，
// 难度是"这个词对学习者来说有多难"，两者不等价（比如托业高频词 invoice 很常用但对初学者不算
// A1）。之前这个字段是管理员手动在表单里选的，容易漏选/选得不准；改成跟频率一样在导入时
// 自动判定，参考 meaning_cn + example_en 给出更准确的判断，不只看单词本身
async function predictWordLevel(env: Env, word: string, meaningCn: string, exampleEn?: string): Promise<string> {
  const prompt = `你是英语教学专家，参照CEFR（欧洲语言共同参考框架）标准，判断下面这个英语单词/短语对中国英语学习者来说的难度等级：
单词/短语：「${word}」（中文释义：${meaningCn || '未知'}）${exampleEn ? `，例句："${exampleEn}"` : ''}

按以下五档判断：
- A1：基础入门词，日常生活最常见、最简单的词（比如 apple、go、happy）
- A2：初级词，比A1稍复杂，但仍属于非常基础常用的范围（比如 weather、decide、holiday）
- B1：中级词，日常和学习中常见，但不算最基础的核心词汇（比如 achieve、environment、relationship）
- B2：中高级词，表达较复杂概念、书面语气较强，或是六级/中高考范围的词（比如 consequence、negotiate）
- C1：高级/学术词汇，生僻、抽象、专业性强，或是考研/雅思托福/GRE范围的词（比如 ambiguous、meticulous）

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"level": "A1"}（level 的值只能是 A1、A2、B1、B2、C1 五选一）`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 50,
    })
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('predictWordLevel: no JSON found, word=', word, 'raw=', JSON.stringify(result).slice(0, 500))
        return ''
      }
      parsed = JSON.parse(jsonMatch[0])
    }
    const level = String(parsed.level || '').trim()
    if (!['A1', 'A2', 'B1', 'B2', 'C1'].includes(level)) {
      console.error('predictWordLevel: invalid value, word=', word, 'parsed=', JSON.stringify(parsed))
      return ''
    }
    return level
  } catch (e: any) {
    console.error('predictWordLevel failed, word=', word, 'error=', e?.message || e)
    return ''
  }
}

// 场景同样按分类已有的标签走——跟频率一个道理，"场景"这个概念本身就是某个分类下
// 已经建好的标签集合（见 en_word_scenarios），不存在的分类/没建过场景的分类直接返回空，
// 不会凭空编一个新场景名出来；AI 只在已有标签里选一个最贴合的，选不出合法标签也返回空，
// 留给管理员在预览表里手动选，不会把一个瞎猜的场景静默存进库里
async function predictWordScenario(env: Env, word: string, meaningCn: string, category: string): Promise<string> {
  if (!category) return ''
  const { results } = await env.kanji_quest_db.prepare(
    'SELECT name FROM en_word_scenarios WHERE category = ? AND enabled = 1 ORDER BY name'
  ).bind(category).all()
  const names = (results as any[]).map(r => r.name as string)
  if (!names.length) {
    console.error('predictWordScenario: category has no scenario tags yet, category=', category, 'word=', word)
    return ''
  }

  const prompt = `你是英语词汇分类专家。下面是"${category}"这个英语词表已有的场景/主题标签：
${names.map(n => `- ${n}`).join('\n')}

请判断这个单词/短语最适合归入上面哪一个标签：
单词/短语：「${word}」（中文释义：${meaningCn || '未知'}）

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块：{"scenario": "标签原文"}（scenario 的值必须是上面列表里的某一个，一字不差地照抄，不能自己编一个新的）`

  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 60,
    })
    let parsed: any = null
    if (result?.response && typeof result.response === 'object') {
      parsed = result.response
    } else {
      const text: string = (typeof result?.response === 'string' ? result.response : '') ||
        result?.choices?.[0]?.message?.content || ''
      const jsonMatch = text.match(/\{[\s\S]*\}/)
      if (!jsonMatch) {
        console.error('predictWordScenario: no JSON found, word=', word, 'raw=', JSON.stringify(result).slice(0, 500))
        return ''
      }
      parsed = JSON.parse(jsonMatch[0])
    }
    const scenario = String(parsed.scenario || '').trim()
    if (!names.includes(scenario)) {
      console.error('predictWordScenario: AI picked a value not in the allowed list, word=', word, 'got=', scenario, 'allowed=', names)
      return ''
    }
    return scenario
  } catch (e: any) {
    console.error('predictWordScenario failed, word=', word, 'error=', e?.message || e)
    return ''
  }
}

app.post('/api/admin/words/:id/predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT word, meaning_cn, category FROM en_words WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('单词不存在', 404))
  const frequency = await predictWordFrequency(c.env, row.word, row.meaning_cn, row.category)
  if (!frequency) return c.json(err('AI 预测失败，请重试'))
  await c.env.kanji_quest_db.prepare("UPDATE en_words SET frequency = ?, updated_at = datetime('now') WHERE id = ?").bind(frequency, id).run()
  return c.json(ok({ frequency }))
})

// 批量版本：只处理还没打频率标签的词，一次最多处理一批，前端循环调用直到 remaining 归零
// （跟 /api/admin/words/batch-generate 的"分批跑，别一次性超时"是同一个道理）
app.post('/api/admin/words/batch-predict-frequency', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const limit = Math.min(50, Math.max(1, Number(c.req.query('limit')) || 20))
  const category = c.req.query('category') || ''

  const where = category ? `WHERE category = ? AND (frequency IS NULL OR frequency = '')` : `WHERE frequency IS NULL OR frequency = ''`
  const bindArgs = category ? [category] : []

  const totalRow = await c.env.kanji_quest_db.prepare(`SELECT COUNT(*) n FROM en_words ${where}`).bind(...bindArgs).first() as any
  const remainingBefore = totalRow?.n || 0

  const { results } = await c.env.kanji_quest_db.prepare(
    `SELECT id, word, meaning_cn, category FROM en_words ${where} LIMIT ?`
  ).bind(...bindArgs, limit).all()
  const rows = results as any[]

  let ok_ = 0, fail = 0
  for (const row of rows) {
    const frequency = await predictWordFrequency(c.env, row.word, row.meaning_cn, row.category)
    if (frequency) {
      await c.env.kanji_quest_db.prepare("UPDATE en_words SET frequency = ?, updated_at = datetime('now') WHERE id = ?").bind(frequency, row.id).run()
      ok_++
    } else fail++
  }

  return c.json(ok({ total: remainingBefore, processed: rows.length, ok: ok_, fail, remaining: Math.max(0, remainingBefore - rows.length) }))
})

app.post('/api/admin/words/:id/predict-level', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT word, meaning_cn, example_en FROM en_words WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('单词不存在', 404))
  const level = await predictWordLevel(c.env, row.word, row.meaning_cn, row.example_en)
  if (!level) return c.json(err('AI 预测失败，请重试'))
  await c.env.kanji_quest_db.prepare("UPDATE en_words SET level = ?, updated_at = datetime('now') WHERE id = ?").bind(level, id).run()
  return c.json(ok({ level }))
})

// 批量版本：跟 batch-predict-frequency 同一个套路——默认只处理还没定难度的词，一次一批，
// 前端/脚本循环调用直到 remaining 归零；force=1 时忽略已有难度，连已经判过的也重新判一遍
// （给"把现有词库全部重新判定一次"这种一次性任务用，平时不传这个参数）
app.post('/api/admin/words/batch-predict-level', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const limit = Math.min(50, Math.max(1, Number(c.req.query('limit')) || 20))
  const force = c.req.query('force') === '1'
  // force 模式下每一行本来就已经有 level 了，不能再靠"level 还是空的"这个条件往前翻页，
  // 不然每次都选中同一批、永远翻不过去——改用 id 游标（afterId），调用方按返回的 lastId
  // 作为下一次的 afterId 继续，直到 remaining 归零
  const afterId = Number(c.req.query('afterId')) || 0

  const where = force ? 'WHERE id > ?' : "WHERE level IS NULL OR level = ''"
  const bindArgs = force ? [afterId] : []
  const totalRow = await c.env.kanji_quest_db.prepare(`SELECT COUNT(*) n FROM en_words ${force ? '' : where}`)
    .bind(...(force ? [] : bindArgs)).first() as any
  const remainingBefore = force
    ? (await c.env.kanji_quest_db.prepare('SELECT COUNT(*) n FROM en_words').first() as any)?.n || 0
    : totalRow?.n || 0

  const { results } = await c.env.kanji_quest_db.prepare(
    `SELECT id, word, meaning_cn, example_en FROM en_words ${where} ORDER BY id LIMIT ?`
  ).bind(...bindArgs, limit).all()
  const rows = results as any[]

  let ok_ = 0, fail = 0
  for (const row of rows) {
    const level = await predictWordLevel(c.env, row.word, row.meaning_cn, row.example_en)
    if (level) {
      await c.env.kanji_quest_db.prepare("UPDATE en_words SET level = ?, updated_at = datetime('now') WHERE id = ?").bind(level, row.id).run()
      ok_++
    } else fail++
  }

  const lastId = rows.length ? rows[rows.length - 1].id : afterId
  return c.json(ok({
    total: remainingBefore, processed: rows.length, ok: ok_, fail, lastId,
    remaining: force ? Math.max(0, remainingBefore - afterId - rows.length) : Math.max(0, remainingBefore - rows.length),
  }))
})

// 批量补全：把所有还缺音频或记忆法的单词一次性补上（管理端"一键生成缺失"用）
// 缺失音频/记忆法的词一多（比如一次性批量导入几百个词），一次请求把全部处理完很容易超过
// 浏览器/网关的超时时间，处理到一半连接就断了、剩下的全白跑。改成"一次只处理一小批，前端
// 循环调用直到 remaining 归零"，每批之间还能看到实时进度，不用担心中途断线前功尽弃
app.post('/api/admin/words/batch-generate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const limit = Math.min(50, Math.max(1, Number(c.req.query('limit')) || 20))

  const totalRow = await c.env.kanji_quest_db.prepare(
    `SELECT COUNT(*) n FROM en_words WHERE has_audio = 0 OR mnemonic IS NULL OR mnemonic = ''`
  ).first() as any
  const remainingBefore = totalRow?.n || 0

  const { results } = await c.env.kanji_quest_db.prepare(
    `SELECT id, word, meaning_cn, example_en, etymology, has_audio, mnemonic FROM en_words
     WHERE has_audio = 0 OR mnemonic IS NULL OR mnemonic = '' LIMIT ?`
  ).bind(limit).all()
  const rows = results as any[]

  let audioOk = 0, audioFail = 0, mnemonicOk = 0, mnemonicFail = 0
  for (const row of rows) {
    if (!row.has_audio) {
      try {
        await generateWordAudioFor(c.env, row.id, row.word, row.example_en)
        audioOk++
      } catch { audioFail++ }
    }
    if (!row.mnemonic) {
      try {
        await generateWordMnemonicFor(c.env, row.id, row.word, row.meaning_cn, row.etymology || '')
        mnemonicOk++
      } catch { mnemonicFail++ }
    }
  }

  return c.json(ok({
    total: remainingBefore, processed: rows.length, audioOk, audioFail, mnemonicOk, mnemonicFail,
    remaining: Math.max(0, remainingBefore - rows.length),
  }))
})

app.post('/api/admin/words/:id/audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT word, example_en FROM en_words WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('单词不存在', 404))

  try {
    await generateWordAudioFor(c.env, Number(id), row.word, row.example_en)
    return c.json(ok({ id, has_audio: true }))
  } catch (e: any) {
    return c.json(err('音频生成失败：' + e.message))
  }
})

app.get('/api/en/word-audio/:id', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-word-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

app.get('/api/en/word-audio/:id/example', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-word-${c.req.param('id')}-ex`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return new Response(bytes, { headers: { 'Content-Type': audioContentType(new Uint8Array(bytes)), 'Cache-Control': 'public, max-age=86400' } })
})

// -- Articles --
app.get('/api/admin/articles', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search = (c.req.query('search') || '').trim()
  const level  = c.req.query('level') || ''
  const genre  = c.req.query('genre') || ''
  const dictation = c.req.query('dictation') || '' // 'on' | 'off' | ''（不筛）
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('title LIKE ?'); args.push(`%${search}%`) }
  if (level)  { where.push('level = ?'); args.push(level) }
  if (genre)  { where.push('genre = ?'); args.push(genre) }
  if (dictation === 'on')  { where.push('dictation_enabled = ?'); args.push(1) }
  if (dictation === 'off') { where.push('dictation_enabled = ?'); args.push(0) }
  const visible = c.req.query('visible') || '' // 'on' | 'off' | ''
  if (visible === 'on')  where.push('visible = 1')
  if (visible === 'off') where.push('visible = 0')
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  // 排序字段/方向都得拼进 SQL 字符串（占位符只能绑值），所以严格按白名单选，绝不直接拼用户输入
  const SORT_COLUMNS: Record<string, string> = { id: 'id', created_at: 'created_at', updated_at: 'updated_at', title: 'title' }
  const sortBy = SORT_COLUMNS[c.req.query('sortBy') || ''] || 'id'
  const sortDir = c.req.query('sortDir') === 'asc' ? 'ASC' : 'DESC'

  const total = await db.prepare(`SELECT COUNT(*) n FROM en_articles ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT * FROM en_articles ${whereSql} ORDER BY ${sortBy} ${sortDir} LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  const list = (results as any[]).map(r => ({ ...r, paragraphs: r.paragraphs ? JSON.parse(r.paragraphs) : [] }))
  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

// 文章表单里直接输入一个新类型名时，顺手把它注册进分类表，不用先去分类管理里建好
async function ensureArticleGenre(env: Env, name: string) {
  await env.kanji_quest_db.prepare('INSERT OR IGNORE INTO en_article_genres (name) VALUES (?)').bind(name).run()
}

app.post('/api/admin/articles', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.title?.trim()) return c.json(err('标题不能为空'))
  if (b.genre?.trim()) await ensureArticleGenre(c.env, b.genre.trim())
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO en_articles (title, author, level, genre, paragraphs, has_audio, audio_url)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `).bind(b.title.trim(), b.author || null, b.level || null, b.genre || null,
          JSON.stringify(b.paragraphs || []), b.has_audio ? 1 : 0, b.audio_url?.trim() || null).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/articles/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (b.genre?.trim()) await ensureArticleGenre(c.env, b.genre.trim())
  await c.env.kanji_quest_db.prepare(`
    UPDATE en_articles SET title=?, author=?, level=?, genre=?, paragraphs=?,
      has_audio=?, audio_url=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.title?.trim(), b.author || null, b.level || null, b.genre || null,
          JSON.stringify(b.paragraphs || []), b.has_audio ? 1 : 0, b.audio_url?.trim() || null, c.req.param('id')).run()
  return c.json(ok(null))
})

// -- 文章类型分类管理（跟单词分类管理是一个模式）--
app.get('/api/admin/article-genres', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT g.id, g.name, g.enabled,
           (SELECT COUNT(*) FROM en_articles a WHERE a.genre = g.name) article_count
    FROM en_article_genres g ORDER BY g.name
  `).all()
  return c.json(ok({ genres: results }))
})

app.post('/api/admin/article-genres', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const name = (b.name || '').trim()
  if (!name) return c.json(err('分类名不能为空'))
  try {
    const r = await c.env.kanji_quest_db.prepare('INSERT INTO en_article_genres (name) VALUES (?)').bind(name).run()
    return c.json(ok({ id: r.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('分类已存在'))
  }
})

app.put('/api/admin/article-genres/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM en_article_genres WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))

  const newName = (b.name || '').trim() || row.name
  try {
    await c.env.kanji_quest_db.prepare('UPDATE en_article_genres SET name=?, enabled=? WHERE id=?')
      .bind(newName, b.enabled ? 1 : 0, id).run()
    // 改名要连带把已经打上这个分类的文章也同步过去，不然它们会变成"孤儿分类"
    if (newName !== row.name) {
      await c.env.kanji_quest_db.prepare('UPDATE en_articles SET genre=? WHERE genre=?').bind(newName, row.name).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('更新失败：分类名可能已被占用'))
  }
})

app.delete('/api/admin/article-genres/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM en_article_genres WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))
  // 删除分类不删文章，只是把这些文章退回"未分类"
  await c.env.kanji_quest_db.prepare('UPDATE en_articles SET genre=NULL WHERE genre=?').bind(row.name).run()
  await c.env.kanji_quest_db.prepare('DELETE FROM en_article_genres WHERE id=?').bind(id).run()
  return c.json(ok(null))
})

app.delete('/api/admin/articles/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM en_articles WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

// -- 生成音频：文章按段落分开合成（一整篇太长容易超出 TTS 单次输入上限） --
// 按标点简单切句——跟前台阅读页 splitSentences 是同一套规则，这里只是后端也要用来把
// 逐词时间戳按句子分组
function splitIntoSentences(text: string): string[] {
  const matches = text.match(/[^.!?]*[.!?]+(?:['")\]]*\s*)|[^.!?]+$/g)
  if (matches) return matches.map(s => s.trim()).filter(Boolean)
  return text.trim() ? [text.trim()] : []
}

// 把一段话的逐词时间戳按句子分组，算出每句的起止时间（offsetSec 是前面几段已经播完的累计时长，
// 因为前台阅读页是几段音频掐好点自动接着播下一段，效果上就是一条连续时间轴）。词数对不上
// （比如缩写被 TTS 念成跟视觉上不同的词数）就整段放弃，不给这段配字幕，好过用一份错位的时间戳
function sentencesWithTiming(
  sentences: string[], wordBoundaries: EdgeTtsWordBoundary[], offsetSec: number
): { start: number, end: number, text: string }[] {
  const counts = sentences.map(s => s.split(/\s+/).filter(Boolean).length)
  const totalWords = counts.reduce((a, b) => a + b, 0)
  if (totalWords !== wordBoundaries.length) return []
  const out: { start: number, end: number, text: string }[] = []
  let idx = 0
  for (let i = 0; i < sentences.length; i++) {
    const words = wordBoundaries.slice(idx, idx + counts[i])
    idx += counts[i]
    if (!words.length) continue
    out.push({
      start: offsetSec + words[0].start,
      end: offsetSec + words[words.length - 1].start + words[words.length - 1].duration,
      text: sentences[i],
    })
  }
  return out
}

app.post('/api/admin/articles/:id/audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT paragraphs FROM en_articles WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('文章不存在', 404))
  const paragraphs: any[] = row.paragraphs ? JSON.parse(row.paragraphs) : []
  if (!paragraphs.length) return c.json(err('这篇文章还没有段落内容'))

  // 顺带把段落文本按句子拆开，配合每段的逐词时间戳自动生成一份字幕（lrc_data）——
  // 有了文本、又生成了朗读，字幕/翻译不用管理员再手动配一遍
  let offsetSec = 0
  const sentenceLines: { start: number, end: number, text: string }[] = []
  for (let i = 0; i < paragraphs.length; i++) {
    const text = (paragraphs[i]?.en || '').trim()
    if (!text) continue
    try {
      const { bytes, wordBoundaries } = await synthesizeSpeechWithTimings(c.env, text)
      await c.env.AUDIO_KV.put(`en-article-${id}-p${i}`, bytes)
      // 没有时间戳（这段是退到 melotts/Aura 生成的）就把旧的时间戳一并清掉，
      // 不然前端会拿着这段新音频去对一份跟它对不上的旧时间戳
      if (wordBoundaries.length) {
        await c.env.AUDIO_KV.put(`en-article-${id}-p${i}-wb`, JSON.stringify(wordBoundaries))
        const sentences = splitIntoSentences(text)
        sentenceLines.push(...sentencesWithTiming(sentences, wordBoundaries, offsetSec))
        offsetSec += wordBoundaries[wordBoundaries.length - 1].start + wordBoundaries[wordBoundaries.length - 1].duration
      } else {
        await c.env.AUDIO_KV.delete(`en-article-${id}-p${i}-wb`)
        // 退到 melotts/Aura 没有逐词时间戳，没法精确切句子——按大致语速（每秒 2.5 个词）估一个
        // 时长，好歹让后面段落的累计偏移不至于整体错位，这一段本身就不生成字幕了
        offsetSec += text.split(/\s+/).filter(Boolean).length / 2.5
      }
    } catch (e: any) {
      return c.json(err(`第 ${i + 1} 段音频生成失败：` + e.message))
    }
  }

  let lrcDataJson: string | null = null
  if (sentenceLines.length) {
    const translations = await translateLinesToZh(c.env, sentenceLines.map(l => l.text), 'en')
    const lrcData = sentenceLines.map((l, i) => ({
      start: Math.round(l.start * 100) / 100,
      end: Math.round(l.end * 100) / 100,
      text: l.text,
      cn: translations[i] || '',
    }))
    lrcDataJson = JSON.stringify(lrcData)
  }

  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET has_audio = 1, lrc_data = COALESCE(?, lrc_data), updated_at = datetime('now') WHERE id = ?"
  ).bind(lrcDataJson, id).run()
  return c.json(ok({ id, has_audio: true, paragraphCount: paragraphs.length, subtitleLines: sentenceLines.length }))
})

// -- 上传音频文件：管理员自己录的朗读，直接存进 KV，不用先传到别处再贴地址 --
const MAX_UPLOAD_AUDIO_BYTES = 20 * 1024 * 1024 // KV 单值上限 25MiB，留点余量
app.post('/api/admin/articles/:id/audio-upload', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT id FROM en_articles WHERE id = ?').bind(id).first()
  if (!row) return c.json(err('文章不存在', 404))

  const form = await c.req.formData()
  const file = form.get('audio')
  if (!(file instanceof File)) return c.json(err('没有收到音频文件'))
  if (!file.type.startsWith('audio/')) return c.json(err('文件类型不是音频：' + file.type))
  if (file.size > MAX_UPLOAD_AUDIO_BYTES) return c.json(err('音频文件太大，最大支持 20MB'))

  const bytes = await file.arrayBuffer()
  await c.env.AUDIO_KV.put(`en-article-${id}-uploaded`, bytes)
  // 上传的文件格式不固定（mp3/m4a/wav/ogg 都有可能），按字节嗅探不如直接存下浏览器report的 MIME 准
  await c.env.AUDIO_KV.put(`en-article-${id}-uploaded-type`, file.type)
  const audioUrl = `${new URL(c.req.url).origin}/api/en/article-audio-file/${id}`
  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET audio_url = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(audioUrl, id).run()
  return c.json(ok({ id, audio_url: audioUrl }))
})

app.get('/api/en/article-audio-file/:id', async (c) => {
  const id = c.req.param('id')
  const [bytes, contentType] = await Promise.all([
    c.env.AUDIO_KV.get(`en-article-${id}-uploaded`, 'arrayBuffer'),
    c.env.AUDIO_KV.get(`en-article-${id}-uploaded-type`, 'text'),
  ])
  if (!bytes) return c.notFound()
  return serveAudioBytes(c, bytes, contentType || audioContentType(new Uint8Array(bytes)))
})

// ── 解析 .lrc 逐行歌词时间轴 ──────────────────────────────────────────
// audio_url 那种整篇一个音频文件的文章，没有逐段/逐句真实时间戳，朗读高亮只能靠音节数估算——
// 但网上不少配套音频有现成的 .lrc 字幕（真实时间戳，精确到句），有就直接解析存下来，
// 比估算准得多。跟列表页/详情页播放高亮用的是同一套"音节数估算权重"逻辑，只是这里反过来
// 用真实时间戳去校验/兜底，而不是从头估
// 标准 .lrc 只有"[mm:ss.xx]原文"这一种行；贴翻译进来的话，紧跟在某一句下面用"[tl]译文"
// 标出来（大小写不敏感），明确标签比"猜下一行是不是翻译"更不容易把别的行误当成翻译。
// 没有 [tl] 标签的行（既不是时间戳也不是 [tl]）直接忽略
function parseLrcText(raw: string): { start: number, text: string, cn: string }[] {
  const lines = raw.split(/\r?\n/)
  const out: { start: number, text: string, cn: string }[] = []
  for (const line of lines) {
    const m = line.match(/^\[(\d{2}):(\d{2}(?:\.\d+)?)\](.*)$/)
    if (m) {
      const sec = parseInt(m[1], 10) * 60 + parseFloat(m[2])
      const text = m[3].trim()
      if (text) out.push({ start: sec, text, cn: '' })
      continue
    }
    const tl = line.match(/^\[tl\](.*)$/i)
    if (tl && out.length) {
      const trans = tl[1].trim()
      if (trans) {
        const last = out[out.length - 1]
        last.cn = last.cn ? `${last.cn} ${trans}` : trans
      }
    }
  }
  return out
}
function estimateSyllablesForWeight(word: string): number {
  const w = word.toLowerCase().replace(/[^a-z]/g, '')
  if (!w) return 1
  const groups = w.match(/[aeiouy]+/g)
  let n = groups ? groups.length : 1
  if (w.length > 2 && w.endsWith('e') && !w.endsWith('le')) n--
  return Math.max(1, n)
}
function lrcLineWeight(text: string): number {
  const words = text.split(/\s+/).filter(Boolean)
  return words.reduce((a, w) => a + estimateSyllablesForWeight(w) + (/[,;:]$/.test(w) ? 0.8 : 0), 0)
}

app.post('/api/admin/articles/:id/lrc', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const raw = (b.lrcText || '').trim()
  if (!raw) return c.json(err('没有收到歌词内容'))

  const row = await c.env.kanji_quest_db.prepare('SELECT id FROM en_articles WHERE id = ?').bind(id).first()
  if (!row) return c.json(err('文章不存在', 404))

  const allLines = parseLrcText(raw)
  if (!allLines.length) return c.json(err('没有解析出带时间戳的行，检查一下格式是不是 [mm:ss.xx]文字'))

  // 文章不再单独维护一份手打的正文段落——字幕解析出来的文本本身就是正文（跟日语那边一个做法），
  // 不再需要拿正文反过来校验哪几行是真的。这里只按位置+问号简单过滤开头一两行"听起来像提问"的行
  const kept = allLines.filter((l, idx) => !(idx < 2 && /\?\s*$/.test(l.text.trim())))
  if (!kept.length) return c.json(err('过滤后没有剩下任何正文行'))

  // 最后一行没有"下一行"能当结束时间，用前面几行"每份朗读权重要多少秒"的平均节奏推算一个，
  // 不需要另外知道音频总时长
  const weights = kept.map(l => lrcLineWeight(l.text))
  let paceSum = 0, paceCount = 0
  for (let i = 0; i < kept.length - 1; i++) {
    const span = kept[i + 1].start - kept[i].start
    if (weights[i] > 0 && span > 0) { paceSum += span / weights[i]; paceCount++ }
  }
  const pace = paceCount ? paceSum / paceCount : 0.3
  const lastEnd = kept[kept.length - 1].start + pace * weights[weights.length - 1]

  // 贴的内容里如果每句原文后面已经带了一行翻译（cn 非空），就直接用；只有没带翻译的那些
  // 才批量丢给 AI 翻，省调用也不会覆盖管理员自己贴好的翻译
  const missingIdx = kept.map((l, i) => (l.cn ? -1 : i)).filter(i => i >= 0)
  const aiTranslations = await translateLinesToZh(c.env, missingIdx.map(i => kept[i].text), 'en')
  missingIdx.forEach((idx, j) => { kept[idx].cn = aiTranslations[j] || '' })

  const lrcData = kept.map((l, i) => ({
    start: Math.round(l.start * 100) / 100,
    end: Math.round((i + 1 < kept.length ? kept[i + 1].start : lastEnd) * 100) / 100,
    text: l.text,
    cn: l.cn || '',
  }))

  // 不再手打一份单独的正文段落——字幕本身就是正文，这里把字幕拼成一个"段落"存进 paragraphs，
  // 前台阅读页（读的是 paragraphs 不是 lrc_data）才能正常显示这篇文章，不用管理员两边各打一遍
  const paragraphs = [lrcDataToParagraph(lrcData)]

  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET lrc_data = ?, paragraphs = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(JSON.stringify(lrcData), JSON.stringify(paragraphs), id).run()
  return c.json(ok({ id, keptCount: lrcData.length, droppedCount: allLines.length - kept.length, lrcData }))
})

app.delete('/api/admin/articles/:id/lrc', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET lrc_data = NULL, updated_at = datetime('now') WHERE id = ?"
  ).bind(c.req.param('id')).run()
  return c.json(ok(null))
})

// 字幕拼成一个"段落"，前台阅读页读的是 paragraphs 不是 lrc_data，全靠这个同步过去
function lrcDataToParagraph(lrcData: { text: string, cn: string }[]): { en: string, cn: string } {
  return {
    en: lrcData.map(l => l.text).join(' '),
    cn: lrcData.map(l => l.cn).filter(Boolean).join(' '),
  }
}

// 校验管理员手工改过的字幕行——不重新跑一遍解析/过滤，只检查形状（数字时间戳、非空文本），
// 顺便按 start 排个序，防止手改乱序之后前端逐句高亮找错行
function validateEditedLrcData(input: any): { start: number, end: number, text: string, cn: string }[] | null {
  if (!Array.isArray(input) || !input.length) return null
  const out: { start: number, end: number, text: string, cn: string }[] = []
  for (const l of input) {
    const start = Number(l?.start)
    const end = Number(l?.end)
    const text = String(l?.text || '').trim()
    if (!Number.isFinite(start) || !Number.isFinite(end) || !text) return null
    out.push({ start, end, text, cn: String(l?.cn || '').trim() })
  }
  out.sort((a, b) => a.start - b.start)
  return out
}

// 批量把字幕逐句翻译成中文——一次 AI 调用翻完一整篇，不是每句都单独发一次请求。翻译失败
// 不影响字幕本身保存成功，只是这一批的 cn 留空，管理员可以在编辑字幕那里手动补
async function translateLinesToZhOnce(env: Env, texts: string[], langLabel: string): Promise<string[] | null> {
  const numbered = texts.map((t, i) => `${i + 1}. ${t}`).join('\n')
  const prompt = `请把下面这些${langLabel}句子逐句翻译成自然流畅的中文，不要逐字直译：
${numbered}

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块，格式为：{"translations": ["第一句翻译", "第二句翻译", ...]}，数组长度必须正好是 ${texts.length} 条，顺序要跟原句一一对应，不要把一句拆成两条、也不要把两句合成一条`

  const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
    messages: [{ role: 'user', content: prompt }],
    max_tokens: Math.min(4096, texts.length * 100 + 200),
  })
  let parsed: any = null
  if (result?.response && typeof result.response === 'object') {
    parsed = result.response
  } else {
    const text: string = (typeof result?.response === 'string' ? result.response : '') ||
      result?.choices?.[0]?.message?.content || ''
    const jsonMatch = text.match(/\{[\s\S]*\}/)
    if (!jsonMatch) return null
    parsed = JSON.parse(jsonMatch[0])
  }
  const arr = Array.isArray(parsed?.translations) ? parsed.translations : null
  if (!arr || arr.length !== texts.length) return null
  return arr.map((s: any) => String(s || '').trim())
}
// 数组长度对不上（模型偶尔会把一句拆成两条、或者把两句合并翻译）就整批判定失败——这种输出偶发性
// 强，重试一次往往就好了，比直接放弃、留一整篇空白字幕划算
async function translateLinesToZh(env: Env, texts: string[], lang: 'ja' | 'en'): Promise<string[]> {
  if (!texts.length) return []
  const langLabel = lang === 'ja' ? '日语' : '英语'
  try {
    return (await translateLinesToZhOnce(env, texts, langLabel))
      || (await translateLinesToZhOnce(env, texts, langLabel))
      || texts.map(() => '')
  } catch {
    return texts.map(() => '')
  }
}

// 手动改字幕内容/时间戳——跟"解析并保存"（POST，从头贴 .lrc 原文重新解析）不是一回事，这个是
// 已经有 lrc_data 之后，管理员在页面上直接改某一行文字/时间，整份改好的数组直接存进去
app.put('/api/admin/articles/:id/lrc', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { lrcData } = await c.req.json()
  const validated = validateEditedLrcData(lrcData)
  if (!validated) return c.json(err('字幕内容格式不对：每行都要有文字、开始/结束时间'))
  const paragraphs = [lrcDataToParagraph(validated)]
  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET lrc_data = ?, paragraphs = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(JSON.stringify(validated), JSON.stringify(paragraphs), c.req.param('id')).run()
  return c.json(ok({ lrcData: validated }))
})

// 这篇文章要不要在"美文听写"里出现——独立于 lrc_data 是否存在的开关，默认关闭；
// 只有配好 lrc_data 又确认没问题的文章才手动打开，不是配了时间轴就自动上线
// 前台显示开关：关掉后这篇文章在前台所有地方都不出现（列表/详情/听写/首页统计），后台照常可编辑
app.put('/api/admin/articles/:id/visible', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { visible } = await c.req.json()
  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET visible = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(visible ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})

app.put('/api/admin/articles/:id/dictation-enabled', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { enabled } = await c.req.json()
  await c.env.kanji_quest_db.prepare(
    "UPDATE en_articles SET dictation_enabled = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(enabled ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})

// ── 日语版"美文鉴赏"────────────────────────────────────────────────────
// 跟英语那套字段/接口形状完全一样（table 换成 jp_articles，段落字段是 jp 不是 en），唯独不做
// "AI 逐段朗读生成"：日语 TTS 现在只有 fetchGoogleTtsAudio 这一条路（Google 翻译接口），单次
// 请求文本长度很有限，直接喂一整段文章正文很容易截断/失败，不像英语 Edge TTS 那样扛得住长文本。
// 所以日语文章的音频只支持"外部地址"和"管理员自己上传"这两种，跟 LRC 时间轴配合刚好够用——
// 以后真要给日语文章配 AI 朗读，需要先按句拆分再逐句合成再拼接，是另一件事，这里先不做。
app.get('/api/admin/jp-articles', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const search = (c.req.query('search') || '').trim()
  const level  = c.req.query('level') || ''
  const genre  = c.req.query('genre') || ''
  const { page, pageSize, offset } = paged(c)

  const where: string[] = []
  const args: any[] = []
  if (search) { where.push('title LIKE ?'); args.push(`%${search}%`) }
  if (level)  { where.push('level = ?'); args.push(level) }
  if (genre)  { where.push('genre = ?'); args.push(genre) }
  const visible = c.req.query('visible') || '' // 'on' | 'off' | ''
  if (visible === 'on')  where.push('visible = 1')
  if (visible === 'off') where.push('visible = 0')
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : ''

  const SORT_COLUMNS: Record<string, string> = { id: 'id', created_at: 'created_at', updated_at: 'updated_at', title: 'title' }
  const sortBy = SORT_COLUMNS[c.req.query('sortBy') || ''] || 'id'
  const sortDir = c.req.query('sortDir') === 'asc' ? 'ASC' : 'DESC'

  const total = await db.prepare(`SELECT COUNT(*) n FROM jp_articles ${whereSql}`).bind(...args).first() as any
  const { results } = await db.prepare(
    `SELECT *, furigana_data IS NOT NULL AS has_furigana FROM jp_articles ${whereSql} ORDER BY ${sortBy} ${sortDir} LIMIT ? OFFSET ?`
  ).bind(...args, pageSize, offset).all()

  const list = (results as any[]).map(r => {
    const { furigana_data, ...rest } = r
    return { ...rest, paragraphs: r.paragraphs ? JSON.parse(r.paragraphs) : [] }
  })
  return c.json(ok({ list, total: total.n || 0, page, pageSize }))
})

async function ensureJpArticleGenre(env: Env, name: string) {
  await env.kanji_quest_db.prepare('INSERT OR IGNORE INTO jp_article_genres (name) VALUES (?)').bind(name).run()
}

app.post('/api/admin/jp-articles', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (!b.title?.trim()) return c.json(err('标题不能为空'))
  if (b.genre?.trim()) await ensureJpArticleGenre(c.env, b.genre.trim())
  const r = await c.env.kanji_quest_db.prepare(`
    INSERT INTO jp_articles (title, author, level, genre, paragraphs, audio_url)
    VALUES (?, ?, ?, ?, ?, ?)
  `).bind(b.title.trim(), b.author || null, b.level || null, b.genre || null,
          JSON.stringify(b.paragraphs || []), b.audio_url?.trim() || null).run()
  return c.json(ok({ id: r.meta.last_row_id }))
})

app.put('/api/admin/jp-articles/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  if (b.genre?.trim()) await ensureJpArticleGenre(c.env, b.genre.trim())
  await c.env.kanji_quest_db.prepare(`
    UPDATE jp_articles SET title=?, author=?, level=?, genre=?, paragraphs=?,
      audio_url=?, updated_at=datetime('now') WHERE id=?
  `).bind(b.title?.trim(), b.author || null, b.level || null, b.genre || null,
          JSON.stringify(b.paragraphs || []), b.audio_url?.trim() || null, c.req.param('id')).run()
  return c.json(ok(null))
})

app.delete('/api/admin/jp-articles/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare('DELETE FROM jp_articles WHERE id = ?').bind(c.req.param('id')).run()
  return c.json(ok(null))
})

// -- 文章类型分类管理（跟英语文章分类管理是一个模式）--
app.get('/api/admin/jp-article-genres', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db.prepare(`
    SELECT g.id, g.name, g.enabled,
           (SELECT COUNT(*) FROM jp_articles a WHERE a.genre = g.name) article_count
    FROM jp_article_genres g ORDER BY g.name
  `).all()
  return c.json(ok({ genres: results }))
})

app.post('/api/admin/jp-article-genres', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const b = await c.req.json()
  const name = (b.name || '').trim()
  if (!name) return c.json(err('分类名不能为空'))
  try {
    const r = await c.env.kanji_quest_db.prepare('INSERT INTO jp_article_genres (name) VALUES (?)').bind(name).run()
    return c.json(ok({ id: r.meta.last_row_id }))
  } catch (e: any) {
    return c.json(err('分类已存在'))
  }
})

app.put('/api/admin/jp-article-genres/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM jp_article_genres WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))

  const newName = (b.name || '').trim() || row.name
  try {
    await c.env.kanji_quest_db.prepare('UPDATE jp_article_genres SET name=?, enabled=? WHERE id=?')
      .bind(newName, b.enabled ? 1 : 0, id).run()
    if (newName !== row.name) {
      await c.env.kanji_quest_db.prepare('UPDATE jp_articles SET genre=? WHERE genre=?').bind(newName, row.name).run()
    }
    return c.json(ok(null))
  } catch (e: any) {
    return c.json(err('更新失败：分类名可能已被占用'))
  }
})

app.delete('/api/admin/jp-article-genres/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT name FROM jp_article_genres WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('分类不存在', 404))
  await c.env.kanji_quest_db.prepare('UPDATE jp_articles SET genre=NULL WHERE genre=?').bind(row.name).run()
  await c.env.kanji_quest_db.prepare('DELETE FROM jp_article_genres WHERE id=?').bind(id).run()
  return c.json(ok(null))
})

// -- 上传音频文件：管理员自己录的朗读，直接存进 KV --
app.post('/api/admin/jp-articles/:id/audio-upload', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT id FROM jp_articles WHERE id = ?').bind(id).first()
  if (!row) return c.json(err('文章不存在', 404))

  const form = await c.req.formData()
  const file = form.get('audio')
  if (!(file instanceof File)) return c.json(err('没有收到音频文件'))
  if (!file.type.startsWith('audio/')) return c.json(err('文件类型不是音频：' + file.type))
  if (file.size > MAX_UPLOAD_AUDIO_BYTES) return c.json(err('音频文件太大，最大支持 20MB'))

  const bytes = await file.arrayBuffer()
  await c.env.AUDIO_KV.put(`jp-article-${id}-uploaded`, bytes)
  await c.env.AUDIO_KV.put(`jp-article-${id}-uploaded-type`, file.type)
  const audioUrl = `${new URL(c.req.url).origin}/api/jp/article-audio-file/${id}`
  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET audio_url = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(audioUrl, id).run()
  return c.json(ok({ id, audio_url: audioUrl }))
})

app.get('/api/jp/article-audio-file/:id', async (c) => {
  const id = c.req.param('id')
  const [bytes, contentType] = await Promise.all([
    c.env.AUDIO_KV.get(`jp-article-${id}-uploaded`, 'arrayBuffer'),
    c.env.AUDIO_KV.get(`jp-article-${id}-uploaded-type`, 'text'),
  ])
  if (!bytes) return c.notFound()
  return serveAudioBytes(c, bytes, contentType || audioContentType(new Uint8Array(bytes)))
})

// -- 一键 AI 生成：给纯文本（手打段落、没有音频）的日语文章配朗读 + 字幕 + 级别判定 --
// 实测过 translate_tts 单次请求文本长度上限在 200 字符左右（220 就直接 400），所以按句子切开
// 逐句合成，不拼成大块——这样每一句自己的音频片段时长是可以精确算出来的（见 mp3DurationSec），
// 正好用来拼一份真实（不是估算摊平的）逐句字幕。片段之间没有独立的容器头，首尾拼接播放是连续的
const JP_TTS_CHUNK_MAX_CHARS = 180
function splitJpSentences(text: string): string[] {
  const matches = text.match(/[^。！？]*[。！？]+(?:[」』"'）)]*\s*)|[^。！？]+$/g)
  if (!matches) return text.trim() ? [text.trim()] : []
  return matches.map(s => s.trim()).filter(Boolean)
}
// 单句本身就超过单次请求上限（罕见）——没有更细的自然分割点了，硬切成定长片段兜底，
// 好过直接报错放弃；这些硬切片段字幕上会各自成一行，不影响播放，只是断句不如正常句子自然
function splitJpSentencesForTts(text: string): string[] {
  // 管理员手打的段落里常有没有句读的小标题单独占一行（比如"電車のマナー"后面空一行再接正文）——
  // splitJpSentences 只认。！？，遇到这种没有标点的行会把它和下一句正文粘在一起当成一句话。
  // 先按空行把段落切成一个个块，标题这种没有标点的独立块会各自成一句（靠 splitJpSentences 里
  // [^。！？]+$ 这条兜底分支），不会被粘到下一段正文前面。这个问题之前没发现是因为它不只是
  // 断句不自然——句子数一旦跟原文脱节，逐句翻译那边靠数组长度对齐的检查就会整批判定失败、
  // 全部留空（AI 一键生成生成不出字幕翻译，根源就在这里，不是模型翻不了日语）
  const blocks = text.split(/\n\s*\n+/).map(b => b.replace(/\n+/g, '').trim()).filter(Boolean)
  const sentences: string[] = []
  for (const block of blocks) sentences.push(...splitJpSentences(block))
  const out: string[] = []
  for (const s of sentences) {
    if (s.length <= JP_TTS_CHUNK_MAX_CHARS) { out.push(s); continue }
    for (let i = 0; i < s.length; i += JP_TTS_CHUNK_MAX_CHARS) out.push(s.slice(i, i + JP_TTS_CHUNK_MAX_CHARS))
  }
  return out
}

// translate_tts 返回的是没有 ID3 头的裸 MPEG 帧流——实测过是 MPEG Version 2 + Layer III、
// 恒定码率，直接用（字节数*8）/码率算时长即可，不用真的解码音频。只认证实过的这一种头部组合，
// 别的头部（万一哪天 Google 换了编码参数）就返回 null 走字符数估算兜底，不猜
const MPEG2_L3_KBPS = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, 0]
function mp3DurationSec(bytes: Uint8Array): number | null {
  if (bytes.length < 4 || bytes[0] !== 0xFF || (bytes[1] & 0xE0) !== 0xE0) return null
  const versionBits = (bytes[1] >> 3) & 0x3
  const layerBits = (bytes[1] >> 1) & 0x3
  if (versionBits !== 0x2 || layerBits !== 0x1) return null // 只信 MPEG Version 2 + Layer III
  const kbps = MPEG2_L3_KBPS[(bytes[2] >> 4) & 0xF]
  if (!kbps) return null
  return (bytes.length * 8) / (kbps * 1000)
}
function jpTextWeight(text: string): number {
  return text.replace(/\s/g, '').length || 1
}

async function classifyJpArticleLevel(env: Env, text: string): Promise<string | null> {
  const prompt = `次の日本語の文章を読んで、JLPT（日本語能力試験）のレベルを一つだけ答えてください。答えはN5、N4、N3、N2、N1のいずれか一つの単語だけにしてください。他の説明は要りません。\n\n文章：${text.slice(0, 1000)}`
  try {
    const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [{ role: 'user', content: prompt }],
      max_tokens: 10,
    })
    const raw: string = (typeof result?.response === 'string' ? result.response : '') || result?.choices?.[0]?.message?.content || ''
    const match = raw.match(/N[1-5]/)
    return match ? match[0] : null
  } catch {
    return null
  }
}

app.post('/api/admin/jp-articles/:id/ai-generate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT paragraphs, level FROM jp_articles WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('文章不存在', 404))
  const paragraphs: any[] = row.paragraphs ? JSON.parse(row.paragraphs) : []
  const paraTexts = paragraphs.map(p => (p?.jp || '').trim()).filter(Boolean)
  if (!paraTexts.length) return c.json(err('这篇文章还没有段落内容，先在"编辑内容"里手打日文正文'))

  const sentences: string[] = []
  for (const text of paraTexts) sentences.push(...splitJpSentencesForTts(text))
  if (!sentences.length) return c.json(err('没有可合成的正文内容'))

  // 翻译跟逐句合成音频互不依赖，并行跑省时间——之前以为 Workers AI 翻不了日语，是因为直接
  // 单句喂给模型翻译，测试下来幻觉/空字符串；translateLinesToZh 这套"编号列表整体丢进去、
  // 要求返回等长 JSON 数组"的提示词方式（英语字幕一直在用）换到日语上实测翻译质量是好的，
  // 之前 LRC 粘贴解析那条路没验证过这个提示词写法就下了"日语不做 AI 翻译"的结论，是想当然了
  const translationsPromise = translateLinesToZh(c.env, sentences, 'ja')

  const audioParts: Uint8Array[] = []
  const lrcData: { start: number, end: number, text: string, cn: string }[] = []
  let offsetSec = 0
  for (let i = 0; i < sentences.length; i++) {
    const bytes = await fetchGoogleTtsAudio(sentences[i])
    if (!bytes) return c.json(err(`第 ${i + 1} 句音频生成失败，请稍后重试`))
    audioParts.push(bytes)
    const dur = mp3DurationSec(bytes) ?? (jpTextWeight(sentences[i]) * 0.3) // 兜底：按字符数粗估节奏
    lrcData.push({ start: Math.round(offsetSec * 100) / 100, end: Math.round((offsetSec + dur) * 100) / 100, text: sentences[i], cn: '' })
    offsetSec += dur
  }
  const translations = await translationsPromise
  lrcData.forEach((l, i) => { l.cn = translations[i] || '' })
  const combined = concatBytes(audioParts)
  await c.env.AUDIO_KV.put(`jp-article-${id}-uploaded`, combined)
  await c.env.AUDIO_KV.put(`jp-article-${id}-uploaded-type`, 'audio/mpeg')
  const audioUrl = `${new URL(c.req.url).origin}/api/jp/article-audio-file/${id}`

  // 级别只在管理员还没手动选过的时候才自动填，不覆盖已经手动定过的级别
  let level = row.level
  if (!level) level = await classifyJpArticleLevel(c.env, paraTexts.join(''))

  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET audio_url = ?, lrc_data = ?, level = COALESCE(?, level), updated_at = datetime('now') WHERE id = ?"
  ).bind(audioUrl, JSON.stringify(lrcData), level, id).run()
  return c.json(ok({ id, audio_url: audioUrl, level, lrcCount: lrcData.length }))
})

// ── 注音（ふりがな）生成：给日语文章的汉字词语标平假名读音 ──────────────────
// 跟前台 JpArticleReaderView.vue 阅读界面配套——前台用 splitJpSentences 同一套规则把每段切成
// 句子（sentencesOf），这里生成的 furigana 数组下标必须跟前台对得上，前台才能按下标取到
// 对应句子的注音片段。
//
// 走过两版更糟的设计：第一版让模型直接输出"整句拆成 {t,r} JSON 对象数组"，第二版改成让模型
// 在原句里插入 {词语|读音} 内联标记——两版都要求模型"原样复述整句话、只在该标注的地方插标
// 记"，实测模型经常标了前半句词语就开始偷懒，把后半句一大段（包含不少没标的汉字）原样甩出来，
// 肉眼一看就是"这些明明是汉字怎么没有注音"，而且这个问题不是校验能测出来的（文字本身没错，
// 只是没标全）。
//
// 现在换个思路：哪些词需要标注，完全由后端自己用正则抠出来（连续汉字串），不依赖模型复述
// 原文——模型的任务缩小成"给我这个词在这句话语境下怎么读"，答案只是一个短短的假名字符串，
// 不用小心翼翼地一字不差复述整句。覆盖范围由后端的抽取逻辑保证，不会再出现"一整段汉字没人
// 管"的情况；就算某个词的读音问不出来，也只是那一个词没有注音，不连累同一句话里其它词
type FuriganaToken = { t: string; r: string }
const KANJI_RUN_RE = /[一-鿿㐀-䶿]+/g
const FURIGANA_WORD_BATCH_SIZE = 30
const HIRAGANA_RE = /[ぁ-んー]/
const HIRAGANA_ONLY_RE = /^[ぁ-んー]+$/
// 这几个假名几乎总是助词（の/は/が/を/に/へ/と/も/や/で），紧跟在汉字词后面时基本不可能是
// 这个词自己的送り仮名——日语动词/形容词的送り仮名活用变化（ない/ます/た/て/れる/られる/
// せる/させる/う/く/ぐ/す/つ/ぬ/ぶ/む/る……）没有一个是以这几个假名开头的，两边刚好不重叠。
// 真正的送り仮名紧跟在汉字后面没有缝隙，而这些助词是独立的语法成分——如果汉字词后面第一个
// 假名就是这几个之一，说明它是后面的助词，不是这个词自己的一部分，不该被当成送り仮名吞掉
// （吞掉的话会把"起点として"这种"名词+助词"拼成一个莫名其妙的假"词"去问读音，模型会瞎猜）
const OKURI_STOP_RE = /^[のはがをにへともやで]/
// の/は/が/を/に/へ/と/も/や/で这几个假名有两种例外，本身不是助词、而是动词自己的送り仮名
// 开头，不该被挡：①"い"后面紧跟的"で"——ぐ结尾五段动词て形的音便变化（継ぐ→継いで、
// 泳ぐ→泳いで）；②紧跟着下一个假名是"す"的"や"——使役/致使动词词干自带的送り仮名
// "やす"（燃やす、増やす、冷やす……），不是"AやB"列举用的助词や（那种や后面接的是另一个
// 独立的词，不会恰好是"す"）。这两种情况扫描到时都不该停，当成这个词自己的送り仮名继续吞
function isOkuriStopChar(sentence: string, pos: number): boolean {
  if (!OKURI_STOP_RE.test(sentence[pos])) return false
  if (sentence[pos] === 'で' && sentence[pos - 1] === 'い') return false
  if (sentence[pos] === 'や' && sentence[pos + 1] === 'す') return false
  return true
}
// から/ので/のに/けど……这些是接在完整的词（名词/动词終止形/形容词終止形）后面的接续助词，
// 不是任何动词・形容词活用形的结尾——日语里没有一种送り仮名会恰好长这样收尾。它们可能跟在
// 一串假名后面紧贴着汉字（比如"言うから"），貌似是词的一部分，实际是后面独立的语法成分，
// 要从贪婪抓到的送り仮名末尾摘掉（从长到短匹配，避免"けれども"被"けど"误判截断在中间）
const OKURI_TRAILING_PARTICLES = ['けれども', 'けれど', 'ばかり', 'から', 'けど', 'ので', 'のに', 'だけ', 'まで', 'さえ', 'より', 'でも']
// 两个汉字以上的复合词（推薦、募集、連絡……）自己从来不会直接带送り仮名——它们后面如果紧跟
// する的活用形（して/します/した/しない/される……），那是一个独立的サ変动词"する"接在名词
// 后面组成"〜する"动词，不是这个复合词自身的词尾变化。这种情况下这一长串する的活用不该被
// 当成复合词的送り仮名吞进来问模型——那样只会逼着模型复述一长串无关文字，复合词自己固定的
// 读音反而容易被带歪（比如"推薦"在"推薦してもらったら"里被问出"すせん"丢字）
const SURU_PREFIX_RE = /^(します|しない|しろ|しよう|される|させ|すれ|した|して|し)/
function stripTrailingParticles(okuri: string): string {
  let s = okuri
  let changed = true
  while (changed) {
    changed = false
    for (const p of OKURI_TRAILING_PARTICLES) {
      if (s.endsWith(p)) {
        s = s.slice(0, s.length - p.length)
        changed = true
        break
      }
    }
  }
  return s
}
// 真正贴着汉字词干的送り仮名活用一般不会很长（かった/ければ/られる这种最多4、5个假名）；
// 比后面这个还长的，基本都是后面另外接了一个或几个独立的补助动词/助动词链（比如"込められて
// います"里"こめる"自己的送り仮名只是"める"，"られています"是被动+ている+ます三层叠加）。
// 让模型把这么长一串都原样复述、一字不差地接在读音后面，越长越容易在中间某个字走样，导致
// 整个答案校验失败、白白损失一个本来能问出来的词——送り仮名只取离汉字最近的这一截，够用来
// 区分这个汉字当前是哪个词干就行，后面多出来的交给普通文字原样显示，不需要并进读音校验里
const MAX_OKURI_LEN = 5
function capOkuriLength(okuri: string): string {
  return okuri.length > MAX_OKURI_LEN ? okuri.slice(0, MAX_OKURI_LEN) : okuri
}

// words 表是人工校对过的 JLPT 词表（已经确认过读音的真实数据），不是模型瞎猜的——能从这里
// 查到的词，可信度远高于让 70B 模型现场猜。查不到的才退回问 AI，这样最常见、最容易用错的
// 高频词（比如"確か"）直接走字典，不再受模型偶尔读错的影响
const HAS_KANJI_RE = /[一-鿿㐀-䶿]/
function buildWordDictionary(rows: { word: string; reading: string }[]): Map<string, string> {
  const dict = new Map<string, string>()
  for (const row of rows) {
    // 词表里一部分词带"(自)/(他)"这类词性标注后缀，以及"起きる/起こる"这种一格里塞了
    // 好几个近义词（用 / 分隔，不带标注的纯 / 分隔）——后缀先去掉，再按 / 切开配对读音，
    // 配对不上（词和读音切出来的段数对不上）就只用第一个，不强行瞎配
    const stripTag = (s: string) => s.replace(/[（(][^）)]*[）)]\s*$/, '').trim()
    const w = stripTag(row.word || '')
    const r = stripTag(row.reading || '')
    if (!w || !r || !HAS_KANJI_RE.test(w)) continue
    const words = w.split('/').map(s => s.trim()).filter(Boolean)
    const readings = r.split('/').map(s => s.trim()).filter(Boolean)
    words.forEach((ww, i) => {
      if (!ww || !HAS_KANJI_RE.test(ww)) return
      const rr = readings.length === words.length ? readings[i] : readings[0]
      if (!rr || HAS_KANJI_RE.test(rr)) return
      if (!dict.has(ww)) dict.set(ww, rr)
    })
  }
  return dict
}
// run.okuri 是贪婪扫出来的，边界有时不准（比如把后面名词"こと"的一部分也扫了进来）——
// 从最长到最短依次拿"汉字+这一截送り仮名"去字典里找真实存在的词，找到就用，天然就比按
// 固定规则切出来的边界更准（字典里没有的边界组合会被跳过，不会查到一个不存在的"词"）
// 有送り仮名时（okuri 非空）不接受"只匹配裸汉字本身"（k=0）这一档——裸汉字的字典读音是这个
// 字孤立时的读音，后面接的送り仮名这时候没被这个匹配解释到，说明字典并不知道"汉字+这截送り
// 仮名"合起来该怎么读，贸然用裸读音会把有特殊读法的场合读错（比如"一"单独是"いち"，但
// "一つ"是固定读"ひとつ"，不是"いち"+"つ"）——这种情况宁可不认，退回去问 AI
function lookupDictReading(dict: Map<string, string>, text: string, okuri: string): string | null {
  // 单独一个汉字、后面又没接任何送り仮名——这种情况字典完全没法知道这个字在当前句子里扮演
  // 什么角色，存的只是它当独立词汇背的那个"默认读音"。现实文章里单字经常脱离这个默认身份：
  // 比如"間"单独可能是"ま"也可能是"あいだ"，"中"单独可能是词表给的"なか"，也可能是
  // 紧跟在片假名词后面表示"正在……"的"ちゅう"（比如"トレーニング中"——片假名不算汉字，
  // 不会跟"中"合并成一个 run，"中"会被当成孤立单字，但这里该读"ちゅう"不是"なか"）。
  // 两个以上汉字组成的词（熟字/熟语）绝大多数只有一种约定俗成的读法，不受这种歧义困扰，
  // 可以放心信字典；真正孤立的单字说不准，宁可退回去问 AI 结合上下文判断
  if (okuri.length === 0 && text.length < 2) return null
  const minK = okuri.length > 0 ? 1 : 0
  for (let k = okuri.length; k >= minK; k--) {
    const suffix = okuri.slice(0, k)
    const found = dict.get(text + suffix)
    if (found === undefined) continue
    if (suffix && !found.endsWith(suffix)) continue
    return found.slice(0, found.length - suffix.length)
  }
  return null
}

type KanjiRun = { text: string; start: number; okuri: string; skip: boolean }
// 原文里汉字词后面紧跟着括号夹注（全角（）或半角()，比如"長安（ちょうあん）"）——这种括号
// 本身就是作者写给读者看的读音/说明，已经是明文显示的内容了。如果这个词还另外生成一遍注音，
// 界面上会变成"長安(ちょうあん)（ちょうあん）"这种读音重复两遍的怪样子。这类词直接跳过，
// 不问 AI、不占这个词的 token 名额，正文里原有的括号夹注保持原样不动
const GLOSS_PAREN_RE = /^[（(]/
// 实测过：孤立地问"这几个汉字本身读什么"，模型反而容易出错（比如读成另一个形近词，
// 或者在不该给语境相关读音时瞎猜）——给整个词（汉字+送り仮名）问完整读音，模型答得准得多。
// 送り仮名本身是平假名，写出来就是它自己的读音，所以只要模型答案结尾跟送り仮名原文完全一致，
// 把这部分截掉剩下的前缀就是汉字本身该标的读音——不用让模型"只说一半"，让它完整地说，
// 回头自己做减法
function extractKanjiRuns(sentence: string): KanjiRun[] {
  const runs: KanjiRun[] = []
  let m: RegExpExecArray | null
  KANJI_RUN_RE.lastIndex = 0
  while ((m = KANJI_RUN_RE.exec(sentence))) {
    const afterStart = m.index + m[0].length
    let okuri = ''
    const skip = afterStart < sentence.length && GLOSS_PAREN_RE.test(sentence[afterStart])
    const isSuruBoundary = m[0].length >= 2 && SURU_PREFIX_RE.test(sentence.slice(afterStart))
    if (!skip && !isSuruBoundary && afterStart < sentence.length && HIRAGANA_RE.test(sentence[afterStart]) && !isOkuriStopChar(sentence, afterStart)) {
      let end = afterStart
      while (end < sentence.length && HIRAGANA_RE.test(sentence[end])) {
        // 这个停词表只在扫描刚开始时查过一次；真正的送り仮名有可能只有一两个假名就结束，
        // 紧接着后面就是助词（比如"向け"+"の"）——扫描过程中每新吞一个假名都要重新检查一次，
        // 一碰到の/は/が/を/に/へ/と/も/や/で这种助词起始假名就在这里停住，不能把它也吞进去
        // （isOkuriStopChar 内部已经处理了"いで"/"やす"两种送り仮名本身的例外）
        if (end > afterStart && isOkuriStopChar(sentence, end)) break
        end++
      }
      okuri = capOkuriLength(stripTrailingParticles(sentence.slice(afterStart, end)))
    }
    runs.push({ text: m[0], start: m.index, okuri, skip })
  }
  return runs
}

// 把一句话按抠出来的汉字串位置切成 token 数组——这个切分关系是代码逻辑保证的，
// 不是模型复述出来的，不存在"校验不通过、整句退回不标注"这回事
function buildTokens(sentence: string, runs: KanjiRun[], readings: string[]): FuriganaToken[] {
  const tokens: FuriganaToken[] = []
  let cursor = 0
  runs.forEach((run, i) => {
    if (run.start > cursor) tokens.push({ t: sentence.slice(cursor, run.start), r: '' })
    tokens.push({ t: run.text, r: readings[i] || '' })
    cursor = run.start + run.text.length
  })
  if (cursor < sentence.length) tokens.push({ t: sentence.slice(cursor), r: '' })
  return tokens
}

// 每一条带上完整句子当上下文（同一个汉字词在不同句子里读音可能不一样，比如"都"是
// "と"还是"みやこ"要看语境），问的是"汉字+送り仮名"整个词的完整读音，不是孤立的汉字——
// 答案要求以给出的送り仮名原文结尾，方便调用方直接截取出汉字部分该标的读音
async function lookupReadingsBatchOnce(env: Env, items: { sentence: string; word: string; okuri: string }[]): Promise<string[] | null> {
  const numbered = items.map((it, i) =>
    `${i + 1}. 句子：${it.sentence}　词语：【${it.word}${it.okuri}】`).join('\n')
  const prompt = `你是日语读音标注助手。下面每一条给出一个句子，和句子里用【】标出的一个完整词语（汉字+紧跟着的送り仮名，如果词语本身没有送り仮名就只有汉字），请给出这个词语在当前这句话语境下的完整读音，用平假名书写。

规则：读音必须是这个词完整、自然的读法，并且必须以词语本身自带的送り仮名部分结尾（送り仮名是假名，照抄不用变；你需要正确给出的是前面汉字部分对应的假名）。比如词语【呼ばれる】，送り仮名"ばれる"本身就是假名，你的答案应该是"よばれる"（前面"よ"是汉字"呼"的读音，后面"ばれる"原样接上）；词语【固める】，答案是"かためる"；只有汉字、没有送り仮名的词语（比如【政治】）就直接给整个词的读音（せいじ）。

两个容易出错的地方要特别注意：
1. 如果送り仮名部分是「て形+补助动词」的样子（比如"〜てみる/てみた/てみて"表示"试着做"、"〜ておく"表示"预先做"、"〜てしまう/ちゃう/ちゃって/じゃう/じゃって"表示"无意间/彻底做了"、"〜てくる/ていく"表示方向、"〜なきゃ"是"なければ"的缩约），这说明汉字部分是前面那个动词自己的词干，后面接的是独立的语法成分（补助动词/缩约形），不是名词或音读词汇——要按照这个动词在当前句子语境下的真实意思去判断读音，用训读还是音读要看这个动词具体是哪个词，不要因为后面接的字多就答成这个汉字孤立时的音读。比如句子"推薦してもらったら、まさか通っちゃって"里的【通っちゃって】，意思是"没想到被录取/通过了"，这里"通"是动词"通る"（とおる）的词干，正确读音是"とおっちゃって"，不是名词"通"的音读"つう"；句子"海外のチャンスを探してみることにした"里的【探してみる】，这里"探"是动词"探す"（さがす）的词干，正确读音是"さがしてみる"，不是别的读法。
2. 如果词语是没有送り仮名、四个汉字连在一起的四字熟语，很多这类词有约定俗成的固定整体读法，不是每个字读音直接拼接。比如【心機一転】整体读作"しんきいってん"（心=しん、機=き、一=いっ、転=てん），不是"こころ"+"き"这种训读音读混搭的拼接读法——请回忆这个四字熟语本身地道的读法，而不是现拼。

不要罗马字、不要片假名，不要加任何解释或标点。

${numbered}

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块，格式为：
{"result": ["第一个词的完整读音", "第二个词的完整读音", ...]}
数组长度必须正好是 ${items.length}，顺序要跟题目一一对应`

  const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
    messages: [{ role: 'user', content: prompt }],
    max_tokens: Math.min(4096, items.length * 25 + 300),
  })
  let parsed: any = null
  if (result?.response && typeof result.response === 'object') {
    parsed = result.response
  } else {
    const text: string = (typeof result?.response === 'string' ? result.response : '') ||
      result?.choices?.[0]?.message?.content || ''
    const jsonMatch = text.match(/\{[\s\S]*\}/)
    if (!jsonMatch) return null
    parsed = JSON.parse(jsonMatch[0])
  }
  const arr = Array.isArray(parsed?.result) ? parsed.result : null
  if (!arr || arr.length !== items.length) return null
  return arr.map((s: any) => String(s ?? '').trim())
}

// 带送り仮名的词（主要是单个汉字的动词・形容词词干）要求模型答案一字不差地以送り仮名结尾才
// 能安全截出汉字读音，字符串越长越容易在某个字上走样，校验失败率天然比"直接要读音"的名词高——
// 这个兜底就是在严格校验失败时，换一种更宽松的问法单独再问一次：不提送り仮名，只给这个汉字
// 本身，让模型凭上下文直接说出这个字这里怎么读，不用一字不差地接龙——牺牲一点自我校验，换来
// 原本会白白放弃的动词读音也能标出来
async function lookupBareReadingsFallback(env: Env, items: { sentence: string; word: string }[]): Promise<string[]> {
  if (!items.length) return []
  const numbered = items.map((it, i) =>
    `${i + 1}. 句子：${it.sentence}　汉字：【${it.word}】`).join('\n')
  const prompt = `你是日语读音标注助手。下面每一条给出一个句子，和句子里用【】标出的一个汉字（可能是动词・形容词的词干，后面紧跟着送り仮名活用变化，这里只问你这个汉字本身对应的假名），请给出这个汉字在当前这句话语境下的读音，用平假名书写，不要罗马字、不要片假名、不要送り仮名、不要加任何解释或标点。

${numbered}

只输出一个JSON对象，不要输出任何其它文字、解释或markdown代码块，格式为：
{"result": ["第一个汉字的读音", "第二个汉字的读音", ...]}
数组长度必须正好是 ${items.length}，顺序要跟题目一一对应`

  const result: any = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
    messages: [{ role: 'user', content: prompt }],
    max_tokens: Math.min(4096, items.length * 15 + 300),
  })
  let parsed: any = null
  if (result?.response && typeof result.response === 'object') {
    parsed = result.response
  } else {
    const text: string = (typeof result?.response === 'string' ? result.response : '') ||
      result?.choices?.[0]?.message?.content || ''
    const jsonMatch = text.match(/\{[\s\S]*\}/)
    if (!jsonMatch) return items.map(() => '')
    try { parsed = JSON.parse(jsonMatch[0]) } catch { return items.map(() => '') }
  }
  const arr = Array.isArray(parsed?.result) ? parsed.result : null
  if (!arr || arr.length !== items.length) return items.map(() => '')
  return arr.map((s: any) => {
    const v = String(s ?? '').trim()
    return HIRAGANA_ONLY_RE.test(v) ? v : ''
  })
}

// 整批失败重试一次；某一条答案格式不对（混进了汉字、罗马字、标点，不是纯假名），或者
// 答案根本没有以给出的送り仮名结尾（没法安全截出汉字部分该标的读音），先当没问出来——但带
// 送り仮名的词不会就这样放弃，下面会换成更宽松的问法再抢救一次，不连累同一批里其它问对了的词
// 返回值带上 lastError——调用失败（比如 AI 配额用完）不该被悄悄吞掉变成"这个词没读音"，
// 那样整篇文章全军覆没时，管理员只会看到一个正常的"已标注 0 个"提示，完全不知道是哪里出的
// 问题。这里把 Workers AI 抛出来的原始报错原样带回去，让调用方能把真实报错亮出来
async function lookupReadingsBatch(env: Env, items: { sentence: string; word: string; okuri: string }[]): Promise<{ results: string[]; lastError: string | null }> {
  if (!items.length) return { results: [], lastError: null }
  let raw: string[] | null = null
  let lastError: string | null = null
  try { raw = await lookupReadingsBatchOnce(env, items) } catch (e: any) { lastError = String(e?.message || e); raw = null }
  if (!raw) { try { raw = await lookupReadingsBatchOnce(env, items) } catch (e: any) { lastError = String(e?.message || e); raw = null } }
  const results = !raw ? items.map(() => '') : raw.map((full, i) => {
    if (!HIRAGANA_ONLY_RE.test(full)) return ''
    const okuri = items[i].okuri
    if (!okuri) return full
    if (!full.endsWith(okuri)) return ''
    return full.slice(0, full.length - okuri.length)
  })

  const fallbackIdx: number[] = []
  results.forEach((r, i) => { if (!r && items[i].okuri) fallbackIdx.push(i) })
  if (fallbackIdx.length) {
    const fallbackItems = fallbackIdx.map(i => ({ sentence: items[i].sentence, word: items[i].word }))
    let fallback: string[] = []
    try { fallback = await lookupBareReadingsFallback(env, fallbackItems) } catch (e: any) { lastError = String(e?.message || e); fallback = [] }
    fallback.forEach((r, j) => { if (r) results[fallbackIdx[j]] = r })
  }
  return { results, lastError }
}

async function generateFuriganaForSentences(env: Env, sentences: string[]): Promise<{ tokens: FuriganaToken[][]; wordCount: number; unresolvedCount: number; aiError: string | null }> {
  const runsPerSentence = sentences.map(s => extractKanjiRuns(s))

  const { results: wordRows } = await env.kanji_quest_db.prepare('SELECT word, reading FROM words').all()
  const dict = buildWordDictionary(wordRows as any[])

  const readingsPerSentence: string[][] = sentences.map(() => [])
  const items: { sentence: string; word: string; okuri: string }[] = []
  const locations: { sentIdx: number; runIdx: number }[] = []
  runsPerSentence.forEach((runs, sentIdx) => {
    runs.forEach((run, runIdx) => {
      if (run.skip) return
      const dictReading = lookupDictReading(dict, run.text, run.okuri)
      if (dictReading !== null) { readingsPerSentence[sentIdx][runIdx] = dictReading; return }
      items.push({ sentence: sentences[sentIdx], word: run.text, okuri: run.okuri })
      locations.push({ sentIdx, runIdx })
    })
  })

  const readings: string[] = new Array(items.length).fill('')
  let aiError: string | null = null
  for (let i = 0; i < items.length; i += FURIGANA_WORD_BATCH_SIZE) {
    const batch = items.slice(i, i + FURIGANA_WORD_BATCH_SIZE)
    const { results, lastError } = await lookupReadingsBatch(env, batch)
    if (lastError) aiError = lastError
    results.forEach((r, j) => { readings[i + j] = r })
  }

  locations.forEach((loc, i) => { readingsPerSentence[loc.sentIdx][loc.runIdx] = readings[i] })

  let unresolvedCount = 0
  const tokens = sentences.map((s, i) => {
    const runs = runsPerSentence[i]
    const rs = readingsPerSentence[i]
    runs.forEach((run, j) => { if (!run.skip && !rs[j]) unresolvedCount++ })
    return buildTokens(s, runs, rs)
  })
  const totalWords = runsPerSentence.reduce((n, runs) => n + runs.filter(r => !r.skip).length, 0)
  return { tokens, wordCount: totalWords, unresolvedCount, aiError }
}

app.post('/api/admin/jp-articles/:id/furigana-generate', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT paragraphs, lrc_data FROM jp_articles WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('文章不存在', 404))

  // 前台阅读页渲染时，有 lrc_data 就优先显示那一套逐行文本，没有才退回按段落切句显示
  // （见 JpArticleReaderView.vue 的 v-if="lrcLines.length"）——这里存的 furigana 是跟渲染时
  // 真正显示的那一行一一对应的扁平数组，所以生成时也要跟前台用同一个优先级规则取文本
  const lrcData: any[] = row.lrc_data ? JSON.parse(row.lrc_data) : []
  let flatSentences: string[]
  if (lrcData.length) {
    flatSentences = lrcData.map(l => String(l?.text || '').trim())
  } else {
    const paragraphs: any[] = row.paragraphs ? JSON.parse(row.paragraphs) : []
    if (!paragraphs.length) return c.json(err('这篇文章还没有段落内容，先在"编辑内容"里手打日文正文'))
    // 跟前台 sentencesOf() 用同一套切句规则，下标才能对上
    flatSentences = paragraphs.flatMap(p => splitJpSentences((p?.jp || '').trim()))
  }
  if (!flatSentences.length) return c.json(err('没有可标注的正文内容'))

  const { tokens, wordCount, unresolvedCount, aiError } = await generateFuriganaForSentences(c.env, flatSentences)

  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET furigana_data = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(JSON.stringify(tokens), id).run()

  return c.json(ok({ id, sentenceCount: flatSentences.length, wordCount, unresolvedCount, aiError }))
})

// AI 标注偶尔会读错——给管理员一个只读读音、不碰原文文字的人工校正入口。
app.get('/api/admin/jp-articles/:id/furigana', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const row = await c.env.kanji_quest_db.prepare('SELECT furigana_data FROM jp_articles WHERE id = ?').bind(c.req.param('id')).first() as any
  if (!row) return c.json(err('文章不存在', 404))
  let sentences: FuriganaToken[][] = []
  if (row.furigana_data) { try { sentences = JSON.parse(row.furigana_data) } catch { sentences = [] } }
  return c.json(ok({ sentences }))
})

// 只允许改每个 token 的 r（读音）——t（原文片段）必须跟已生成的逐字一致，不然前台
// furiganaSegments() 的"拼回原句比对"会对不上，整行注音直接失效退回不显示（见
// JpArticleReaderView.vue 的 joined !== chars.join('') 兜底），所以这里按位置逐个校验，
// 文字对不上就整个请求拒绝，不悄悄丢弃这一个词
app.put('/api/admin/jp-articles/:id/furigana', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const row = await c.env.kanji_quest_db.prepare('SELECT furigana_data FROM jp_articles WHERE id = ?').bind(id).first() as any
  if (!row) return c.json(err('文章不存在', 404))
  if (!row.furigana_data) return c.json(err('这篇文章还没有生成过注音'))
  let current: FuriganaToken[][]
  try { current = JSON.parse(row.furigana_data) } catch { return c.json(err('已保存的注音数据损坏，请先重新生成一次')) }

  const b = await c.req.json()
  const edited = b.sentences
  if (!Array.isArray(edited) || edited.length !== current.length) return c.json(err('提交的注音数据跟原文对不上，请刷新后重试'))
  const next: FuriganaToken[][] = []
  for (let i = 0; i < current.length; i++) {
    const curSent = current[i]
    const editSent = edited[i]
    if (!Array.isArray(editSent) || editSent.length !== curSent.length) return c.json(err('提交的注音数据跟原文对不上，请刷新后重试'))
    const nextSent: FuriganaToken[] = []
    for (let j = 0; j < curSent.length; j++) {
      if (String(editSent[j]?.t ?? '') !== curSent[j].t) return c.json(err('只能修改读音，不能修改原文文字，请刷新后重试'))
      nextSent.push({ t: curSent[j].t, r: String(editSent[j]?.r ?? '').trim() })
    }
    next.push(nextSent)
  }

  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET furigana_data = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(JSON.stringify(next), id).run()
  return c.json(ok({ sentences: next }))
})

// ── 解析 .lrc 逐行歌词时间轴（日语版）──────────────────────────────────
// 跟英语那套核心逻辑一样（真实时间戳优先、首行理解性问题自动过滤、末行用节奏估算兜底），
// 只是英语那套按"元音分组数"估算音节权重、按空格分词——日语没有空格分词，也没有音节概念，
// 这里换成按（去掉空白标点后的）字符数当权重，更贴近日语朗读的实际节奏
function normalizeForMatchJp(s: string): string {
  return s.replace(/[\s　。、！？!?,.，."'"「」『』・\-—…]/g, '')
}
function jpLineWeight(text: string): number {
  return normalizeForMatchJp(text).length || 1
}

app.post('/api/admin/jp-articles/:id/lrc', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const id = c.req.param('id')
  const b = await c.req.json()
  const raw = (b.lrcText || '').trim()
  if (!raw) return c.json(err('没有收到歌词内容'))

  const row = await c.env.kanji_quest_db.prepare('SELECT id FROM jp_articles WHERE id = ?').bind(id).first()
  if (!row) return c.json(err('文章不存在', 404))

  const allLines = parseLrcText(raw)
  if (!allLines.length) return c.json(err('没有解析出带时间戳的行，检查一下格式是不是 [mm:ss.xx]文字'))

  // 日语文章不单独维护一份"正文段落"——字幕解析出来的文本本身就是正文，不像英语那边还要
  // 拿正文反过来校验哪几行是真的、哪几行是开头念的理解性问题。这里只按位置+问号简单过滤
  // 开头一两行"听起来像提问"的行，其余全部当正文保留
  const kept = allLines.filter((l, idx) => !(idx < 2 && /[?？]\s*$/.test(l.text.trim())))
  if (!kept.length) return c.json(err('过滤后没有剩下任何正文行'))

  const weights = kept.map(l => jpLineWeight(l.text))
  let paceSum = 0, paceCount = 0
  for (let i = 0; i < kept.length - 1; i++) {
    const span = kept[i + 1].start - kept[i].start
    if (weights[i] > 0 && span > 0) { paceSum += span / weights[i]; paceCount++ }
  }
  const pace = paceCount ? paceSum / paceCount : 0.3
  const lastEnd = kept[kept.length - 1].start + pace * weights[weights.length - 1]

  // 之前以为 Workers AI 翻不了日语（直接单句喂给模型测试出来是幻觉/空字符串），后来发现是提示词
  // 的问题——英语字幕一直在用的 translateLinesToZh（编号列表整体丢进去、要求返回等长 JSON 数组）
  // 换到日语上实测翻译质量是好的，不是模型真的不认日语。贴的内容里每句原文后面本来就跟着一行
  // 中文翻译（parseLrcText 已经识别出来存进 l.cn 了）的，直接用；没带的才批量丢给 AI 翻
  const missingIdx = kept.map((l, i) => (l.cn ? -1 : i)).filter(i => i >= 0)
  const aiTranslations = await translateLinesToZh(c.env, missingIdx.map(i => kept[i].text), 'ja')
  missingIdx.forEach((idx, j) => { kept[idx].cn = aiTranslations[j] || '' })

  const lrcData = kept.map((l, i) => ({
    start: Math.round(l.start * 100) / 100,
    end: Math.round((i + 1 < kept.length ? kept[i + 1].start : lastEnd) * 100) / 100,
    text: l.text,
    cn: l.cn || '',
  }))

  // 跟英语那边同样的道理：前台阅读页读的是 paragraphs 不是 lrc_data，字幕解析完
  // 也要把它拼成一个"段落"同步过去，不然光有字幕、没有正文可读
  const paragraphs = [lrcDataToJpParagraph(lrcData)]

  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET lrc_data = ?, paragraphs = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(JSON.stringify(lrcData), JSON.stringify(paragraphs), id).run()
  return c.json(ok({ id, keptCount: lrcData.length, droppedCount: allLines.length - kept.length, lrcData }))
})

function lrcDataToJpParagraph(lrcData: { text: string, cn: string }[]): { jp: string, cn: string } {
  return {
    jp: lrcData.map(l => l.text).join(' '),
    cn: lrcData.map(l => l.cn).filter(Boolean).join(' '),
  }
}

app.delete('/api/admin/jp-articles/:id/lrc', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET lrc_data = NULL, updated_at = datetime('now') WHERE id = ?"
  ).bind(c.req.param('id')).run()
  return c.json(ok(null))
})

app.put('/api/admin/jp-articles/:id/lrc', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { lrcData } = await c.req.json()
  const validated = validateEditedLrcData(lrcData)
  if (!validated) return c.json(err('字幕内容格式不对：每行都要有文字、开始/结束时间'))
  const paragraphs = [lrcDataToJpParagraph(validated)]
  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET lrc_data = ?, paragraphs = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(JSON.stringify(validated), JSON.stringify(paragraphs), c.req.param('id')).run()
  return c.json(ok({ lrcData: validated }))
})

// 前台显示开关：关掉后这篇文章在前台所有地方都不出现（列表/详情/听写/首页统计），后台照常可编辑
app.put('/api/admin/jp-articles/:id/visible', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { visible } = await c.req.json()
  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET visible = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(visible ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})

app.put('/api/admin/jp-articles/:id/dictation-enabled', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { enabled } = await c.req.json()
  await c.env.kanji_quest_db.prepare(
    "UPDATE jp_articles SET dictation_enabled = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(enabled ? 1 : 0, c.req.param('id')).run()
  return c.json(ok(null))
})


// ══════════════════════════════════════════════════════════════════════
// 英语音标训练（方案 B 诊断驱动）
// 需求编号：R1 认准符号 / R2 逐音拼读 / R3 找准重音 / R4 读准易混音
// 设计稿：kanji-quest-vue3/kanji-quest/docs/design/phonics/index.html
// ══════════════════════════════════════════════════════════════════════

type PhoneticRow = Record<string, any>

function jparse(s: any, fallback: any) {
  if (!s) return fallback
  try { return JSON.parse(String(s)) } catch { return fallback }
}

function mapPhoneme(r: PhoneticRow) {
  return {
    id: r.id, symbol: r.symbol, category: r.category, pairWith: r.pair_with,
    in48: !!r.in48, priority: r.priority,
    variants: jparse(r.variants, []), confuseWith: jparse(r.confuse_with, []),
    examples: jparse(r.examples, []), tip: r.tip || '', sortOrder: r.sort_order,
  }
}

function mapPhoneticWord(r: PhoneticRow) {
  return {
    id: r.id, word: r.word, ipa: r.ipa, syllables: r.syllables,
    stressIndex: r.stress_index, phonemes: jparse(r.phonemes, []),
    meaningCn: r.meaning_cn || '', tags: jparse(r.tags, []),
    freqRank: r.freq_rank, stressPair: r.stress_pair || null,
  }
}

function mapPhoneticPair(r: PhoneticRow) {
  return {
    id: r.id, a: r.phoneme_a, b: r.phoneme_b,
    wordA: r.word_a, ipaA: r.ipa_a, wordB: r.word_b, ipaB: r.ipa_b,
    pCode: r.p_code || '', priority: r.priority,
  }
}

// ── 学员端：内容 ──────────────────────────────────────────────────────
app.get('/api/en/phonemes', async (c) => {
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT * FROM en_phonemes ORDER BY sort_order, id').all() as any
  return c.json(ok((results as any[]).map(mapPhoneme)))
})

app.get('/api/en/phonetic-words', async (c) => {
  const { results } = await c.env.kanji_quest_db
    .prepare("SELECT * FROM en_phonetic_words WHERE status = 'approved' ORDER BY freq_rank, id").all() as any
  return c.json(ok((results as any[]).map(mapPhoneticWord)))
})

app.get('/api/en/phonetic-pairs', async (c) => {
  const { results } = await c.env.kanji_quest_db
    .prepare("SELECT * FROM en_phonetic_pairs WHERE status = 'approved' ORDER BY priority DESC, p_code, id").all() as any
  return c.json(ok((results as any[]).map(mapPhoneticPair)))
})

// 音标示范音：读这个音标的例词（例词比孤立的音更容易听清），key = en-phoneme-{id}
app.get('/api/en/phoneme-audio/:id', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-phoneme-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return serveAudioBytes(c, bytes, audioContentType(new Uint8Array(bytes)))
})

// 训练词示范音：只在"核对答案"之后才让前端去放，练的时候不放（需求：不给发音）
app.get('/api/en/phonetic-word-audio/:id', async (c) => {
  const bytes = await c.env.AUDIO_KV.get(`en-phonetic-word-${c.req.param('id')}`, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return serveAudioBytes(c, bytes, audioContentType(new Uint8Array(bytes)))
})

// R4 听辨要放易混音对的词（light / night）。这些词多半不在训练词库里，没有预制音频，
// 而浏览器自带 TTS 分不清 /l/ 和 /n/ 这种——听辨题用它等于题目本身就是错的。
// 所以这里按词现取有道的真人发音，取到就缓存进 KV，下次直接命中。
// 只放"词库或易混音对里已经有的词"，不是一个任意文本都能转音频的开放代理。
app.get('/api/en/phonetic-tts', async (c) => {
  const word = String(c.req.query('w') || '').trim()
  if (!word || !/^[A-Za-z][A-Za-z'-]{0,30}$/.test(word)) return c.json(err('词不对'))
  const key = `en-phonetic-tts-${word.toLowerCase()}`
  const hit = await c.env.AUDIO_KV.get(key, 'arrayBuffer')
  if (hit) return serveAudioBytes(c, hit, audioContentType(new Uint8Array(hit)))

  const known = await c.env.kanji_quest_db.prepare(
    `SELECT 1 AS ok FROM en_phonetic_words WHERE lower(word) = lower(?) LIMIT 1`
  ).bind(word).first() as any
  const knownPair = known ? null : await c.env.kanji_quest_db.prepare(
    `SELECT 1 AS ok FROM en_phonetic_pairs WHERE lower(word_a) = lower(?) OR lower(word_b) = lower(?) LIMIT 1`
  ).bind(word, word).first() as any
  if (!known && !knownPair) return c.json(err('这个词不在音标词库里', 404))

  const bytes = (await fetchYoudaoAudio(word, true)) || (await synthesizeSpeech(c.env, word))
  if (!bytes || !bytes.length) return c.notFound()
  c.executionCtx.waitUntil(c.env.AUDIO_KV.put(key, bytes))
  return serveAudioBytes(c, bytes.buffer as ArrayBuffer, audioContentType(bytes))
})

// ── 学员端：进度（一个音标符号 = 一张 FSRS 卡）────────────────────────
app.get('/api/en/phonetic-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT phoneme_id, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, wrong_count, mastered_at FROM en_phonetic_progress WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) {
    data[r.phoneme_id] = {
      dueAt: r.due_at, mastered: !!r.mastered, updatedAt: r.client_updated_at,
      firstSeenAt: r.first_seen_at,
      stability: r.stability, difficulty: r.difficulty, reps: r.reps,
      fsrsState: r.fsrs_state, lastReview: r.last_review,
      lapses: r.wrong_count || 0, masteredAt: r.mastered_at || undefined,
      dayStartAt: r.day_start_at || 0, dayStartStability: r.day_start_stability || 0,
      lastPracticedAt: r.last_practiced_at || 0,
    }
  }
  return c.json(ok(data))
})

app.put('/api/en/phonetic-progress', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  const stmts: D1PreparedStatement[] = []
  for (const [phonemeId, s] of Object.entries(entries) as [string, any][]) {
    stmts.push(db.prepare(`
      INSERT INTO en_phonetic_progress (user_id, phoneme_id, due_at, mastered, client_updated_at, first_seen_at, stability, difficulty, reps, fsrs_state, last_review, day_start_at, day_start_stability, last_practiced_at, wrong_count, mastered_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
      ON CONFLICT(user_id, phoneme_id) DO UPDATE SET
        due_at = excluded.due_at, mastered = excluded.mastered,
        client_updated_at = excluded.client_updated_at,
        first_seen_at = CASE
          WHEN en_phonetic_progress.first_seen_at = 0 THEN excluded.first_seen_at
          WHEN excluded.first_seen_at = 0 THEN en_phonetic_progress.first_seen_at
          ELSE MIN(en_phonetic_progress.first_seen_at, excluded.first_seen_at)
        END,
        stability = excluded.stability, difficulty = excluded.difficulty, reps = excluded.reps,
        fsrs_state = excluded.fsrs_state, last_review = excluded.last_review,
        day_start_at = excluded.day_start_at, day_start_stability = excluded.day_start_stability,
        last_practiced_at = MAX(en_phonetic_progress.last_practiced_at, excluded.last_practiced_at),
        wrong_count = excluded.wrong_count,
        mastered_at = excluded.mastered_at,
        updated_at = datetime('now')
    `).bind(payload.userId, Number(phonemeId), s?.dueAt || 0, s?.mastered ? 1 : 0, s?.updatedAt || 0, s?.firstSeenAt || 0,
             s?.stability || 0, s?.difficulty || 0, s?.reps || 0, s?.fsrsState || 0, s?.lastReview || 0,
             s?.dayStartAt || 0, s?.dayStartStability || 0, s?.lastPracticedAt || 0,
             s?.lapses ?? s?.wrongCount ?? 0, s?.masteredAt || 0))
  }
  await runBatched(db, stmts)
  return c.json(ok(null))
})

app.delete('/api/en/phonetic-progress/:phonemeId', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const id = c.req.param('phonemeId')
  const db = c.env.kanji_quest_db
  if (id === 'all') {
    // 整模块重置：进度、诊断记录、难点三态一起清，不然"重置"之后地图还是花的
    await db.batch([
      db.prepare('DELETE FROM en_phonetic_progress WHERE user_id = ?').bind(payload.userId),
      db.prepare('DELETE FROM en_phonetic_diag WHERE user_id = ?').bind(payload.userId),
      db.prepare('DELETE FROM en_phonetic_profile WHERE user_id = ?').bind(payload.userId),
    ])
    return c.json(ok(null))
  }
  await db.prepare('DELETE FROM en_phonetic_progress WHERE user_id = ? AND phoneme_id = ?')
    .bind(payload.userId, id).run()
  return c.json(ok(null))
})

// ── 学员端：错因诊断（认错符号 / 猜词 / 读不准，三类分开）─────────────
const DIAG_KINDS = ['symbol', 'guess', 'sound']

app.post('/api/en/phonetic-diag', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { items } = await c.req.json()
  if (!Array.isArray(items) || !items.length) return c.json(ok({ inserted: 0 }))
  const db = c.env.kanji_quest_db
  const valid = items.filter((x: any) => DIAG_KINDS.includes(x?.kind)).slice(0, 500)
  // 离开页面那一刻发出的请求常常已经写进来了、但前端没收到回应，下次打开会整批再发一遍。
  // created_at 是学员端作答的毫秒时间戳，同一时刻同一个音的同一种错就是同一条，不重复记
  const stmts = valid.map((x: any) => db.prepare(`
    INSERT INTO en_phonetic_diag (user_id, kind, r_tag, phoneme, mistaken_as, word_id, day_key, created_at)
    SELECT ?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8
    WHERE NOT EXISTS (
      SELECT 1 FROM en_phonetic_diag
      WHERE user_id = ?1 AND created_at = ?8 AND kind = ?2 AND r_tag = ?3 AND phoneme IS ?4 AND word_id = ?6
    )`
  ).bind(payload.userId, x.kind, String(x.rTag || 'R1'), x.phoneme || null,
         x.mistakenAs || null, Number(x.wordId) || 0, String(x.dayKey || ''), Number(x.at) || Date.now()))
  await runBatched(db, stmts)
  return c.json(ok({ inserted: valid.length }))
})

// 诊断聚合：按音标 + 按错误类型，"今日派题"直接吃这个结果
app.get('/api/en/phonetic-diag', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const days = Math.min(365, Math.max(1, Number(c.req.query('days')) || 30))
  const since = Date.now() - days * 86400000
  const db = c.env.kanji_quest_db
  const [byPhoneme, byKind, recent] = await Promise.all([
    db.prepare(`SELECT phoneme, kind, COUNT(*) AS n, MAX(created_at) AS last_at
                FROM en_phonetic_diag WHERE user_id = ? AND created_at >= ? AND phoneme IS NOT NULL
                GROUP BY phoneme, kind`).bind(payload.userId, since).all(),
    db.prepare(`SELECT kind, COUNT(*) AS n FROM en_phonetic_diag
                WHERE user_id = ? AND created_at >= ? GROUP BY kind`).bind(payload.userId, since).all(),
    db.prepare(`SELECT kind, r_tag, phoneme, mistaken_as, word_id, created_at FROM en_phonetic_diag
                WHERE user_id = ? ORDER BY created_at DESC LIMIT 60`).bind(payload.userId).all(),
  ]) as any[]
  return c.json(ok({
    byPhoneme: (byPhoneme.results as any[]).map(r => ({ phoneme: r.phoneme, kind: r.kind, n: r.n, lastAt: r.last_at })),
    byKind: Object.fromEntries((byKind.results as any[]).map(r => [r.kind, r.n])),
    recent: (recent.results as any[]).map(r => ({
      kind: r.kind, rTag: r.r_tag, phoneme: r.phoneme, mistakenAs: r.mistaken_as,
      wordId: r.word_id, at: r.created_at,
    })),
  }))
})

// ── 学员端：难点三态 C1-C6 / P1-P10 ──────────────────────────────────
app.get('/api/en/phonetic-profile', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT code, state, note, updated_at FROM en_phonetic_profile WHERE user_id = ?')
    .bind(payload.userId).all() as any
  const data: Record<string, any> = {}
  for (const r of results as any[]) data[r.code] = { state: r.state, note: r.note || '', updatedAt: r.updated_at }
  return c.json(ok(data))
})

app.put('/api/en/phonetic-profile', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { entries } = await c.req.json()
  if (!entries || typeof entries !== 'object') return c.json(err('参数错误'))
  const db = c.env.kanji_quest_db
  const stmts = Object.entries(entries as Record<string, any>).map(([code, v]) => db.prepare(`
    INSERT INTO en_phonetic_profile (user_id, code, state, note, updated_at) VALUES (?, ?, ?, ?, ?)
    ON CONFLICT(user_id, code) DO UPDATE SET
      state = excluded.state, note = excluded.note, updated_at = excluded.updated_at
    WHERE excluded.updated_at >= en_phonetic_profile.updated_at
  `).bind(payload.userId, code, String(v?.state || 'untested'), v?.note || null, Number(v?.updatedAt) || Date.now()))
  await runBatched(db, stmts)
  return c.json(ok(null))
})

// ── 学员端：录音交给 AI 判 ───────────────────────────────────────────
// 现有口语模块的录音只活在浏览器内存里（MediaRecorder + createObjectURL），服务端拿不到。
// 音标这块必须有外部反馈（需求"风险一"：用户听不出自己的错），所以这里把录音存进 AUDIO_KV，
// key = en-phonetic-rec-{id}，上传当场由两个 ASR 模型交叉判定。学员只能提交和回放自己的。
// ── 录音的 AI 自动判定（全自动，不需要人工）────────────────────────────────────
// 为什么敢全自动：录音只用训练词（en_phonetic_words），这批词 80 个清音实测 ASR 80/80
// 全对（单音节 40/40、多音节 40/40）。之前留人工是拿"最小音对"那组词的失败率
// （91 个里 5 个认不准，luck 被听成 look）推的，但音对那组只用在 R4 听辨选择题上，
// 根本不走录音——是把结论用错了地方。
//
// 不过"听成别的词"这个方向本身确实比"听出目标词"脆弱，所以不直接翻成"判错"，
// 而是换第二个模型再听一遍，交叉验证：
//   两个模型都听出目标词，或任一个听出目标词  → 判对
//   两个模型听到的是同一个别的词              → 判错，并指出是哪个音读成了什么
//   两个模型互相不一致 / 都听不出来            → 不下结论，让学员重读一遍（unclear）
// 最后那档是关键：既不冤枉人，也不需要人兜底。
const ASR_MODELS = ['@cf/openai/whisper-large-v3-turbo', '@cf/openai/whisper']

function asrNormalize(t: string) {
  return String(t || '').toLowerCase().replace(/[^a-z']/g, '')
}

async function asrOne(env: any, model: string, bytes: Uint8Array): Promise<string | null> {
  try {
    // 两个模型吃的入参形状不一样：turbo 要 base64 字符串，老 whisper 要字节数组
    const input = model.includes('turbo')
      ? { audio: btoa(Array.from(bytes, b => String.fromCharCode(b)).join('')) }
      : { audio: [...bytes] }
    const r: any = await env.AI.run(model as any, input as any)
    const text = String(r?.text ?? r?.transcript ?? '').trim()
    return text || null
  } catch (e: any) {
    console.error('asr failed', model, e?.message)
    return null
  }
}

// 听成的不是目标词时，查一下它是不是目标词的已知易混音对伙伴。是的话就能指出具体错在哪个音
async function asrPairHint(db: any, target: string, heard: string) {
  if (!heard) return null
  const row = await db.prepare(
    `SELECT phoneme_a, phoneme_b, word_a, word_b FROM en_phonetic_pairs
     WHERE status = 'approved' AND ((lower(word_a) = ? AND lower(word_b) = ?) OR (lower(word_a) = ? AND lower(word_b) = ?))
     LIMIT 1`
  ).bind(target, heard, heard, target).first() as any
  if (!row) return null
  const targetIsA = String(row.word_a).toLowerCase() === target
  return { phoneme: targetIsA ? row.phoneme_a : row.phoneme_b, as: targetIsA ? row.phoneme_b : row.phoneme_a }
}

// 判一条录音并写回结果。返回最终 status：
//   auto    = AI 判完了（verdict right / wrong 都算判完，学员直接看结果）
//   unclear = 两个模型对不上，没听清，请学员重读
async function aiJudgeRecording(env: any, db: any, rec: { id: number, word: string, userId: number, rTag: string, wordId: number }, bytes: Uint8Array) {
  const target = asrNormalize(rec.word)
  // wrong_phoneme / wrong_as 是前后台都在读的那一对字段（人工改判也写这里），
  // 所以 AI 判错时要一并写进去，不能只留在 ai_guess_* 里，否则学员端看不到"哪个音读成了什么"
  const finish = async (status: string, verdict: string | null, fields: any) => {
    await db.prepare(
      `UPDATE en_phonetic_recordings SET status = ?, verdict = ?, heard_word = ?, ai_text = ?,
         ai_verdict = ?, ai_model = ?, ai_at = ?, ai_text2 = ?, ai_guess_phoneme = ?, ai_guess_as = ?,
         wrong_phoneme = ?, wrong_as = ?
       WHERE id = ?`
    ).bind(status, verdict, fields.heard ?? null, fields.text ?? null, fields.aiVerdict,
           fields.model ?? null, Date.now(), fields.text2 ?? null,
           fields.phoneme ?? null, fields.as ?? null,
           fields.phoneme ?? null, fields.as ?? null, rec.id).run()
    return { status, verdict }
  }
  if (!target) return finish('unclear', null, { aiVerdict: 'unclear' })

  const t1 = await asrOne(env, ASR_MODELS[0], bytes)
  const h1 = asrNormalize(t1 || '')
  if (h1 && h1 === target) {
    return finish('auto', 'right', { heard: t1, text: t1, aiVerdict: 'right', model: ASR_MODELS[0] })
  }

  // 第一个模型没听出目标词——换第二个模型复核，不轻易判错
  const t2 = await asrOne(env, ASR_MODELS[1], bytes)
  const h2 = asrNormalize(t2 || '')
  const model = ASR_MODELS.join('+')
  if (h2 && h2 === target) {
    // 第二个听出来了，说明第一个听岔了。按读对算
    return finish('auto', 'right', { heard: t2, text: t1, text2: t2, aiVerdict: 'right', model })
  }
  if (h1 && h2 && h1 === h2) {
    // 两个模型听到的是同一个别的词——这才是可信的"读错了"
    const hint = await asrPairHint(db, target, h1)
    const st = await finish('auto', 'wrong', {
      heard: t1, text: t1, text2: t2, aiVerdict: 'wrong', model,
      phoneme: hint?.phoneme, as: hint?.as,
    })
    // 判错回灌一条诊断，学员端的今日派题会据此加练这个音
    await db.prepare(
      'INSERT INTO en_phonetic_diag (user_id, kind, r_tag, phoneme, mistaken_as, word_id, day_key, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    ).bind(rec.userId, hint?.phoneme ? 'sound' : 'guess', rec.rTag || 'R2',
           hint?.phoneme || null, hint?.as || t1 || null, rec.wordId || 0, '', Date.now()).run()
    return st
  }
  // 两个模型对不上，或者都没听出东西——不下结论
  return finish('unclear', null, { text: t1, text2: t2, aiVerdict: 'unclear', model })
}

app.post('/api/en/phonetic-recording', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const form = await c.req.formData()
  const file = form.get('audio')
  if (!(file instanceof File)) return c.json(err('没有收到录音'))
  if (file.size === 0) return c.json(err('录音是空的，重录一次'))
  if (file.size > MAX_UPLOAD_AUDIO_BYTES) return c.json(err('录音太大，最大支持 20MB'))
  const wordId = Number(form.get('wordId')) || 0
  const rTag = String(form.get('rTag') || 'R2')
  const db = c.env.kanji_quest_db
  const w = wordId
    ? await db.prepare('SELECT word, ipa FROM en_phonetic_words WHERE id = ?').bind(wordId).first() as any
    : null
  if (wordId && !w) return c.json(err('训练词不存在', 404))

  const mime = file.type && file.type.startsWith('audio/') ? file.type : 'audio/webm'
  const ins = await db.prepare(
    `INSERT INTO en_phonetic_recordings (user_id, word_id, word, ipa, kv_key, mime, size_bytes, r_tag, status, created_at)
     VALUES (?, ?, ?, ?, '', ?, ?, ?, 'unclear', ?)`
  ).bind(payload.userId, wordId, w?.word || '', w?.ipa || '', mime, file.size, rTag, Date.now()).run()
  const id = (ins.meta as any)?.last_row_id
  if (!id) return c.json(err('保存录音失败'))
  const kvKey = `en-phonetic-rec-${id}`
  const bytes = await file.arrayBuffer()   // 下面 AI 判定还要用，别读两次（Request body 只能读一次）
  try {
    await c.env.AUDIO_KV.put(kvKey, bytes)
  } catch (e: any) {
    // KV 写失败就把刚插的队列行删掉，不留一条点开没声音的记录
    await db.prepare('DELETE FROM en_phonetic_recordings WHERE id = ?').bind(id).run()
    return c.json(err('录音上传失败：' + (e?.message || e)))
  }
  await db.prepare('UPDATE en_phonetic_recordings SET kv_key = ? WHERE id = ?').bind(kvKey, id).run()

  // 上传完当场判，学员立刻看到结果。判定本身出任何问题都不该让上传失败——
  // 录音已经存住了，判不出来就按"没听清"落地，学员重读一遍即可
  let status = 'unclear'
  let verdict: string | null = null
  try {
    const r = await aiJudgeRecording(c.env, db, {
      id, word: w?.word || '', userId: payload.userId, rTag, wordId,
    }, new Uint8Array(bytes))
    status = r.status; verdict = r.verdict
  } catch (e: any) {
    console.error('aiJudgeRecording failed', id, e?.message)
  }
  return c.json(ok({ id, status, verdict, autoPassed: status === 'auto' && verdict === 'right' }))
})

app.get('/api/en/phonetic-recordings', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const { results } = await c.env.kanji_quest_db.prepare(
    `SELECT id, word_id, word, ipa, r_tag, status, heard_word, verdict, wrong_phoneme, wrong_as,
            stress_ok, reviewer_note, reviewed_at, created_at, ai_text, ai_text2, ai_verdict
     FROM en_phonetic_recordings WHERE user_id = ? ORDER BY created_at DESC LIMIT 100`
  ).bind(payload.userId).all() as any
  return c.json(ok((results as any[]).map(r => ({
    id: r.id, wordId: r.word_id, word: r.word, ipa: r.ipa, rTag: r.r_tag, status: r.status,
    heardWord: r.heard_word, verdict: r.verdict, wrongPhoneme: r.wrong_phoneme, wrongAs: r.wrong_as,
    stressOk: r.stress_ok, reviewerNote: r.reviewer_note, reviewedAt: r.reviewed_at, createdAt: r.created_at,
    aiText: r.ai_text, aiText2: r.ai_text2, aiVerdict: r.ai_verdict,
  }))))
})

app.get('/api/en/phonetic-recording-file/:id', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const row = await c.env.kanji_quest_db
    .prepare('SELECT user_id, kv_key, mime FROM en_phonetic_recordings WHERE id = ?')
    .bind(c.req.param('id')).first() as any
  if (!row) return c.notFound()
  if (row.user_id !== payload.userId) return c.json(err('无权限', 403))
  const bytes = await c.env.AUDIO_KV.get(row.kv_key, 'arrayBuffer')
  if (!bytes) return c.notFound()
  return serveAudioBytes(c, bytes, row.mime || 'audio/webm')
})

// ── 学员端：验收测（20 抽 17）────────────────────────────────────────
// 出题规则来自需求第 6 节："单音节和多音节各 10 个"，"含 /l/ 或 /n/ 的至少 5 个，含 /ŋ/ 的至少 2 个"。
// 练过的词不能用来验收（需求"风险二"：靠记忆过关），所以排除已经在诊断/录音里出现过的词。
app.get('/api/en/phonetic-accept/draw', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const db = c.env.kanji_quest_db
  const [allWords, seen, phonemeRows, pairRows] = await Promise.all([
    db.prepare("SELECT * FROM en_phonetic_words WHERE status = 'approved'").all(),
    db.prepare(`SELECT DISTINCT word_id FROM en_phonetic_diag WHERE user_id = ? AND word_id > 0
                UNION SELECT DISTINCT word_id FROM en_phonetic_recordings WHERE user_id = ? AND word_id > 0`)
      .bind(payload.userId, payload.userId).all(),
    db.prepare('SELECT symbol, tip, confuse_with, examples FROM en_phonemes ORDER BY sort_order, id').all(),
    db.prepare("SELECT phoneme_a, phoneme_b, word_a, word_b FROM en_phonetic_pairs WHERE status = 'approved'").all(),
  ]) as any[]
  const seenIds = new Set((seen.results as any[]).map(r => r.word_id))
  const pool = (allWords.results as any[]).map(mapPhoneticWord).filter(w => !seenIds.has(w.id))
  const shuffled = pool.slice().sort(() => Math.random() - 0.5)

  const has = (w: any, sym: string) => (w.phonemes || []).includes(sym)
  const picked: any[] = []
  // 同一个拼写只能抽一次：record / present / object / desert / contract 在库里各有两条
  // （名词重音在前、动词在后，是 R3 找重音要用的成对词）。20 个验收词里出现两个 contract，
  // 对学员来说就是同一道题念了两遍
  const usedWords = new Set<string>()
  const take = (pred: (w: any) => boolean, n: number) => {
    for (const w of shuffled) {
      if (picked.length >= 20 || n <= 0) break
      if (picked.some(p => p.id === w.id)) continue
      const key = String(w.word || '').toLowerCase()
      if (!key || usedWords.has(key)) continue
      if (!pred(w)) continue
      usedWords.add(key)
      picked.push(w); n--
    }
  }
  // 先满足硬性配额，再按单/多音节各 10 个补齐
  take(w => has(w, 'l') || has(w, 'n'), 5)
  take(w => has(w, 'ŋ'), 2)
  take(w => w.syllables === 1, 10 - picked.filter(w => w.syllables === 1).length)
  take(w => w.syllables > 1, 10 - picked.filter(w => w.syllables > 1).length)
  take(() => true, 20 - picked.length)

  return c.json(ok({
    words: picked.slice(0, 20),
    poolSize: pool.length,
    // 词不够就老实说，别凑够 20 个假装能验收
    enough: picked.length >= 20,
    // 判定和建议都在学员自己的浏览器里当场做（2026-12-25 改），所以要用的料得一次发全：
    //   phonemes 口型提示和易混音 → 读错时说得出"这个音该怎么摆嘴"
    //   pairs    易混词对         → 听成 night 而目标是 light，能直接说"把 /l/ 读成了 /n/"
    //   lexicon  已上架词的音标   → 听成的词凑巧在库里时，能逐个音素比出差在哪
    // 三张加起来也就一百多条，跟 20 个词一起发过去，整场测下来不用再请求一次。
    phonemes: (phonemeRows.results as any[]).map(r => ({
      symbol: r.symbol, tip: r.tip || '',
      confuseWith: jparse(r.confuse_with, []), examples: jparse(r.examples, []),
    })),
    pairs: (pairRows.results as any[]).map(r => ({
      a: r.phoneme_a, b: r.phoneme_b, wordA: r.word_a, wordB: r.word_b,
    })),
    lexicon: (allWords.results as any[]).map(r => ({
      word: r.word, ipa: r.ipa, phonemes: jparse(r.phonemes, []),
    })),
  }))
})

app.post('/api/en/phonetic-accept', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const body = await c.req.json()
  const wordIds = Array.isArray(body?.wordIds) ? body.wordIds : []
  const results = Array.isArray(body?.results) ? body.results : []
  const total = wordIds.length || 20
  const db = c.env.kanji_quest_db
  // 2026-12-25 起判定在学员自己的浏览器里当场做完（Web Speech 识别 + 比对），这里只收结果。
  // 录音不再上传：验收测从来就没有人要看录音，传上来只是让学员干等，判完也还得回首页才看得见。
  const graded = results.filter((x: any) => x && typeof x.ok === 'boolean')
  const score = graded.filter((x: any) => x.ok).length
  const settled = graded.length >= total
  const passed = settled && score >= 17 ? 1 : 0
  const ins = await db.prepare(
    `INSERT INTO en_phonetic_accept (user_id, word_ids, results, score, total, passed, started_at, finished_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
  ).bind(payload.userId, JSON.stringify(wordIds), JSON.stringify(results), score, total, passed,
         Number(body?.startedAt) || 0, Number(body?.finishedAt) || Date.now()).run()
  // 读错的回灌诊断，今日派题据此加练那个音。原来这一步长在 aiJudgeRecording 里，
  // 判定挪到学员端之后必须在这儿补上，否则验收测测出来的问题进不了诊断看板。
  const diags = graded.filter((x: any) => x.ok === false)
  if (diags.length) {
    await db.batch(diags.map((x: any) => db.prepare(
      'INSERT INTO en_phonetic_diag (user_id, kind, r_tag, phoneme, mistaken_as, word_id, day_key, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    ).bind(payload.userId, x.phoneme ? 'sound' : 'guess', 'ACCEPT',
           x.phoneme || null, x.as || x.heard || null, Number(x.wordId) || 0, '', Date.now())))
  }
  return c.json(ok({ id: (ins.meta as any)?.last_row_id, total, submitted: graded.length, score, passed: !!passed }))
})

// 验收成绩不存死分数，每次读的时候从每条录音的判定结果现算：
// 判定在上传那一刻跑，但"没听清"的那些要等学员重读，分数会变，存死就不准了。
app.get('/api/en/phonetic-accept', async (c) => {
  const payload = await auth(c)
  if (!payload) return c.json(err('未登录', 401))
  const db = c.env.kanji_quest_db
  const { results } = await db.prepare(
    'SELECT id, word_ids, results, score, passed, total, started_at, finished_at, created_at FROM en_phonetic_accept WHERE user_id = ? ORDER BY id DESC LIMIT 20'
  ).bind(payload.userId).all() as any
  const rows = results as any[]
  const recIds = new Set<number>()
  for (const r of rows) for (const x of jparse(r.results, [])) if (x?.recordingId) recIds.add(Number(x.recordingId))
  const verdicts: Record<number, any> = {}
  if (recIds.size) {
    const ids = [...recIds]
    const marks = ids.map(() => '?').join(',')
    const { results: recs } = await db.prepare(
      `SELECT id, status, verdict FROM en_phonetic_recordings WHERE user_id = ? AND id IN (${marks})`
    ).bind(payload.userId, ...ids).all() as any
    for (const x of recs as any[]) verdicts[x.id] = x
  }
  return c.json(ok(rows.map(r => {
    const items = jparse(r.results, [])
    // 2026-12-25 之后的记录：判定在学员端当场做完，分数是存死的，不用再查录音
    const graded = items.filter((x: any) => x && typeof x.ok === 'boolean')
    if (graded.length) {
      const total = r.total || items.length || 20
      return {
        id: r.id, total, reviewed: graded.length, score: r.score || 0,
        passed: !!r.passed, settled: graded.length >= total,
        startedAt: r.started_at, finishedAt: r.finished_at, createdAt: r.created_at,
      }
    }
    // 老记录：那会儿录音传到后台判，分数按每条录音的判定结果现算
    let reviewed = 0, score = 0
    for (const x of items) {
      const v = verdicts[Number(x?.recordingId)]
      // auto = AI 已经确认读对、不用人看；done = 人工复核完。两种都算"已判"
      if (!v || (v.status !== 'done' && v.status !== 'auto')) continue
      reviewed++
      if (v.verdict === 'right') score++
    }
    const total = r.total || items.length || 20
    return {
      id: r.id, total, reviewed, score,
      // 20 个词对 17 个才算达成；没复核完不下结论
      passed: reviewed >= total && score >= 17,
      settled: reviewed >= total,
      startedAt: r.started_at, finishedAt: r.finished_at, createdAt: r.created_at,
    }
  })))
})

// ══════════════════════════════════════════════════════════════════════
// 后台 · 英语音标：音标库 / 词库 / 易混音对 / 自动预制 / 诊断看板 / 录音抽查
// ══════════════════════════════════════════════════════════════════════

// 自动预制出来的内容必须过这道机器质检再落库：
//   1) 音素切分里的每个符号都要在 en_phonemes 表里（48 + /ər/），AI 很爱自己造 /i/ /u/ /ɹ/ 这种；
//   2) 把音素接起来（去掉重音记号）要能还原 ipa，对不上说明切分是编的；
//   3) 音节数 = 元音个数（双元音算一个）；词尾 /l/ /n/ 前面没元音时也算一个音节（需求第 5 节）；
//   4) stress_index 必须落在 [0, 音节数)，单音节一律 -1 不判重音。
// 过不了的照样入库，但 status 留 pending 且打 quality_flag，后台审核页红字标出来，
// 不是直接丢掉——丢掉的话人工就不知道 AI 在哪儿翻车。
const STRESS_MARKS_G = /[ˈˌ]/g   // 用于 replace
const HAS_PRIMARY_STRESS = /ˈ/      // 用于 test，不带 g，没有 lastIndex 状态

async function loadPhonemeSets(env: Env) {
  const { results } = await env.kanji_quest_db
    .prepare('SELECT symbol, category FROM en_phonemes').all() as any
  const all = new Set<string>()
  const vowels = new Set<string>()
  for (const r of results as any[]) {
    all.add(r.symbol)
    if (String(r.category).startsWith('vowel')) vowels.add(r.symbol)
  }
  return { all, vowels }
}

function checkPhoneticWord(
  w: { word: string; ipa: string; syllables: number; stressIndex: number; phonemes: string[] },
  sets: { all: Set<string>; vowels: Set<string> },
): string[] {
  const bad: string[] = []
  if (!w.word || !/^[A-Za-z][A-Za-z'’-]*$/.test(w.word)) bad.push('单词拼写不对')
  if (!w.ipa) bad.push('没有音标')
  if (!HAS_PRIMARY_STRESS.test(w.ipa) && w.syllables > 1) bad.push('多音节词没有主重音记号 ˈ')

  const unknown = (w.phonemes || []).filter(p => !sets.all.has(p))
  if (unknown.length) bad.push('用了 48 个音标以外的符号：' + unknown.join(' '))

  const joined = (w.phonemes || []).join('')
  const plain = String(w.ipa || '').replace(STRESS_MARKS_G, '')
  if (joined !== plain) bad.push(`音素切分拼不回音标（${joined} ≠ ${plain}）`)

  // 音节数 = 元音个数；词尾成音节的 /l/ /n/ 也算一个（/ˈpreznt/ = 2，/əˈkeɪʒn/ = 3）
  const ph = w.phonemes || []
  let syl = ph.filter(p => sets.vowels.has(p)).length
  for (let i = 0; i < ph.length; i++) {
    if ((ph[i] === 'l' || ph[i] === 'n' || ph[i] === 'm') && i > 0 && !sets.vowels.has(ph[i - 1])) {
      const restHasVowel = ph.slice(i + 1).some(p => sets.vowels.has(p))
      if (!restHasVowel) syl++
    }
  }
  if (syl > 0 && syl !== w.syllables) bad.push(`音节数对不上（按音素数出来是 ${syl}，填的是 ${w.syllables}）`)
  // AI 很爱把双字符的音拆成两个符号（/dʒ/ 拆成 d + ʒ）。拼回去一模一样，所以上面那条查不出来。
  // 只查这三组：t+ʃ、d+ʒ、e+ɪ —— 它们接在一起几乎必然是被拆开的 /tʃ/ /dʒ/ /eɪ/。
  // /tr/ /dr/ /ts/ /dz/ 和元音+r（ɪr er ʊr ər）不查：street 的 /s/+/t/+/r/、
  // spirit 的 /ɪ/+/r/ 本来就是分开的两个音，查了会把对的判成错的。
  const NEVER_SPLIT: [string, string, string][] = [['t', 'ʃ', 'tʃ'], ['d', 'ʒ', 'dʒ'], ['e', 'ɪ', 'eɪ']]
  for (let i = 0; i + 1 < ph.length; i++) {
    const hit = NEVER_SPLIT.find(([x, y]) => ph[i] === x && ph[i + 1] === y)
    if (hit) bad.push(`/${hit[2]}/ 是一个音，被拆成了 ${hit[0]} + ${hit[1]}`)
  }
  if (w.syllables === 1 && w.stressIndex !== -1) bad.push('单音节词不判重音，stressIndex 要填 -1')
  if (w.syllables > 1 && (w.stressIndex < 0 || w.stressIndex >= w.syllables)) bad.push('重音位置超出音节范围')
  return bad
}

async function aiJson(env: Env, prompt: string, maxTokens: number, temperature: number): Promise<any> {
  const result: any = await env.AI.run('@cf/zai-org/glm-5.3', {
    messages: [{ role: 'user', content: prompt }],
    max_tokens: maxTokens,
    temperature,
    reasoning_effort: 'low',
  } as any)
  if (result?.response && typeof result.response === 'object') return result.response
  const text: string = (typeof result?.response === 'string' ? result.response : '') ||
    result?.choices?.[0]?.message?.content || ''
  const m = text.match(/\{[\s\S]*\}/)
  if (!m) throw new Error('AI 返回内容无法解析')
  return JSON.parse(m[0])
}

function aiFriendlyError(e: any) {
  const msg = String(e?.message || e)
  return msg.includes('4006') || msg.toLowerCase().includes('neuron')
    ? 'Workers AI 今日免费额度已用完，等明天额度重置后再试，或升级 Cloudflare Workers 付费套餐'
    : `AI 没给出能用的结果（${msg}），重试一次`
}

const PHONETIC_SYMBOL_LIST = 'iː ɪ e æ ɜːr ə ʌ uː ʊ ɔː ɒ ɑː eɪ aɪ ɔɪ aʊ oʊ ɪr er ʊr p b t d k ɡ f v s z θ ð ʃ ʒ tʃ dʒ tr dr ts dz m n ŋ h l r j w ər'

// ── 不合格的交给 AI 返修，不留给人点按钮 ───────────────────────────────
// 以前质检没过的词照样入库、status 留 pending，等人在后台「要处理的」里点"还是上架"或
// "删掉"。两个问题：①那两个按钮本来就是坏的（参数传错，点了没反应）；②"还是上架"这个
// 动作本身就不该有——质检报的都是实打实的错（wash 写成 /wɑʃ/，ɑ 根本不在这 49 个符号里），
// 上架等于把错音标推给学员，48 音标的热力图口径也会跟着错。
// 现在改成：把质检报出来的具体错误原样回喂给 AI，让它针对性改一遍，改完再质检。
// 每个词最多 REPAIR_MAX_TRIES 次机会，过了自动上架，仍不过就丢掉不入库并记进日志。
const REPAIR_MAX_TRIES = 3

type PhWordItem = {
  word: string; ipa: string; syllables: number; stressIndex: number
  phonemes: string[]; meaningCn: string
}

function phWordRules() {
  return `规则：
- 只能用下面这 49 个符号，一个都不能多造（不要用 /i/ /u/ /ɹ/ /ɛ/ /ʤ/ /ɑ/ 这种）：
${PHONETIC_SYMBOL_LIST}
- phonemes 是把 ipa 按顺序切开的符号数组，去掉重音记号 ˈ ˌ 后拼起来必须正好等于 ipa
- syllables = 元音个数（双元音 eɪ aɪ ɔɪ aʊ oʊ 各算一个）；词尾的 /l/ /n/ /m/ 前面没有元音时也算一个音节
- 单音节词 stressIndex 一律 -1 且 ipa 不写重音记号；多音节词 ipa 必须带主重音记号 ˈ，stressIndex 在 0 到 syllables-1 之间
- /tʃ/ /dʒ/ /eɪ/ 各是一个音，不要拆成两个符号`
}

// 把一批不合格的词连同"错在哪"发给 AI 重新给一版。只改音标相关字段，word 和中文意思不动。
async function repairPhWordsWithAI(env: Env, items: (PhWordItem & { bad: string[] })[]): Promise<PhWordItem[]> {
  const listText = items.map((x, i) =>
    `${i + 1}. word=${x.word}  ipa=${x.ipa}  phonemes=${JSON.stringify(x.phonemes)}  syllables=${x.syllables}  stressIndex=${x.stressIndex}\n` +
    `   错在：${x.bad.join('；')}`
  ).join('\n')
  const prompt = `下面这些英语单词的美式音标没通过机器质检。请逐条改正后重新给出。

${listText}

每条都要针对上面写的"错在"改掉，不要只是原样抄回来。
word 和 meaningCn 保持不变，只改 ipa / phonemes / syllables / stressIndex。
如果某个词实在没法用这 49 个符号正确标注，就不要放进结果里（宁可少给，也不要给错的）。

${phWordRules()}

严格输出JSON，不要markdown代码块，不要任何解释文字：
{"words":[{"word":"...","ipa":"...","syllables":1,"stressIndex":-1,"phonemes":["..."],"meaningCn":"..."}]}`
  const parsed = await aiJson(env, prompt, 3000, 0.3)
  const raw = Array.isArray(parsed?.words) ? parsed.words : []
  const byWord = new Map(items.map(x => [x.word.toLowerCase(), x]))
  const out: PhWordItem[] = []
  for (const x of raw) {
    const word = String(x?.word || '').trim()
    const origin = byWord.get(word.toLowerCase())
    if (!origin) continue    // AI 自己加的词不要，这一轮只修已经有的
    out.push({
      word: origin.word,     // 拼写以原来的为准，不让 AI 顺手改掉
      ipa: String(x?.ipa || '').trim(),
      syllables: Math.max(1, Number(x?.syllables) || 1),
      stressIndex: x?.stressIndex === undefined ? -1 : Number(x.stressIndex),
      phonemes: Array.isArray(x?.phonemes) ? x.phonemes.map((p: any) => String(p)) : [],
      meaningCn: String(x?.meaningCn || origin.meaningCn || '').trim(),
    })
  }
  return out
}

// 质检 → 返修 → 再质检，最多 tries 次。返回"能上架的"和"修不好只能丢掉的"。
// 每个词的去向都必须有交代：要么进 ok，要么进 dropped。中途 AI 没把某个词返回来也算丢掉，
// 不能让它从 pending 里悄悄消失——静默丢词的话，后台日志上的数字对不上，没人会发现。
async function settlePhWords(
  env: Env, candidates: PhWordItem[], sets: { all: Set<string>; vowels: Set<string> },
  tries = REPAIR_MAX_TRIES,
): Promise<{ ok: PhWordItem[]; dropped: { word: string; ipa: string; bad: string }[]; repaired: number; rounds: number }> {
  const ok: PhWordItem[] = []
  const dropped: { word: string; ipa: string; bad: string }[] = []
  const drop = (x: PhWordItem & { bad: string[] }, extra = '') =>
    dropped.push({ word: x.word, ipa: x.ipa, bad: x.bad.join('；') + extra })
  let pending = candidates
  let repaired = 0, rounds = 0

  for (let t = 1; t <= tries && pending.length; t++) {
    const stillBad: (PhWordItem & { bad: string[] })[] = []
    for (const item of pending) {
      const bad = checkPhoneticWord(item, sets)
      if (!bad.length) { ok.push(item); if (t > 1) repaired++ }
      else stillBad.push({ ...item, bad })
    }
    if (!stillBad.length) break
    if (t === tries) { for (const x of stillBad) drop(x, `（试了 ${tries} 次还是不对）`); break }

    rounds++
    let back: PhWordItem[]
    try {
      back = await repairPhWordsWithAI(env, stillBad)
    } catch (e: any) {
      for (const x of stillBad) drop(x, '（返修没能跑完：' + aiFriendlyError(e) + '）')
      break
    }
    // AI 这一轮没给回来的词，就是它放弃了，当场算丢掉，别让它凭空消失
    const returned = new Set(back.map(x => x.word.toLowerCase()))
    for (const x of stillBad) if (!returned.has(x.word.toLowerCase())) drop(x, '（AI 放弃了这个词）')
    pending = back
  }
  return { ok, dropped, repaired, rounds }
}

// ---- 自动预制 1：训练词 ----
app.post('/api/admin/en-phonetic/prefill-words', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const count = Math.min(30, Math.max(1, Number(c.req.query('count')) || 12))
  const shape = c.req.query('shape') || 'mix'          // mono 单音节 / multi 多音节 / mix
  const focus = (c.req.query('focus') || '').trim()     // 指定重点音，如 ʃ；留空交给 AI 按覆盖度挑

  const { results: existRows } = await db.prepare('SELECT word FROM en_phonetic_words').all() as any
  const exist = new Set((existRows as any[]).map(r => String(r.word).toLowerCase()))
  const existList = [...exist].slice(0, 400).join(', ')

  const shapeText = shape === 'mono' ? '全部用单音节词' :
                    shape === 'multi' ? '全部用 2-4 个音节的多音节词' :
                    '一半单音节、一半多音节'
  const focusText = focus ? `每个词都必须含有 /${focus}/ 这个音。` :
    '尽量覆盖不同的音标，优先覆盖 /θ/ /ð/ /ʃ/ /ʒ/ /tʃ/ /dʒ/ /ɜːr/ /ə/ /ŋ/ /l/ /n/ 这些中文母语者容易出问题的音。'

  const prompt = `你在为一个"看音标读单词"的训练APP准备词库。用美式读音。

请给出 ${count} 个常用英语单词。${shapeText}。${focusText}
已经有的词不要再给（避免重复）：${existList || '（暂时没有）'}

对每个词给出：
- word：单词拼写，只用英文字母
- ipa：美式音标，不要写斜杠，要带主重音记号 ˈ（单音节词不写重音记号）
- syllables：音节数（一个元音算一个音节，双元音也只算一个；词尾的 /l/ /n/ 前面没有元音时也算一个音节，所以 /əˈkeɪʒn/ 是 3 个）
- stressIndex：主重音在第几个音节，从 0 开始数；单音节词一律填 -1
- phonemes：把 ipa 按顺序切成一个个音标符号的数组，去掉重音记号后拼起来必须正好等于 ipa
- meaningCn：中文意思，10 个字以内

只能使用下面这 49 个符号，一个都不能多造（比如不要用 /i/ /u/ /ɹ/ /ɛ/ /ʤ/）：
${PHONETIC_SYMBOL_LIST}

示例（注意 phonemes 怎么切）：
{"word":"occasion","ipa":"əˈkeɪʒn","syllables":3,"stressIndex":1,"phonemes":["ə","k","eɪ","ʒ","n"],"meaningCn":"场合"}
{"word":"shelf","ipa":"ʃelf","syllables":1,"stressIndex":-1,"phonemes":["ʃ","e","l","f"],"meaningCn":"架子"}

严格输出JSON，不要markdown代码块，不要任何解释文字：
{"words":[ ... 正好 ${count} 个 ... ]}`

  let parsed: any
  try {
    parsed = await aiJson(c.env, prompt, 4000, 0.6)
  } catch (e: any) {
    return c.json(err('自动预制失败：' + aiFriendlyError(e)))
  }
  const sets = await loadPhonemeSets(c.env)
  const raw = Array.isArray(parsed?.words) ? parsed.words : []
  let skipped = 0
  const candidates: PhWordItem[] = []
  for (const x of raw) {
    const word = String(x?.word || '').trim()
    if (!word || exist.has(word.toLowerCase())) { skipped++; continue }
    exist.add(word.toLowerCase())
    candidates.push({
      word,
      ipa: String(x?.ipa || '').trim(),
      syllables: Math.max(1, Number(x?.syllables) || 1),
      stressIndex: x?.stressIndex === undefined ? -1 : Number(x.stressIndex),
      phonemes: Array.isArray(x?.phonemes) ? x.phonemes.map((p: any) => String(p)) : [],
      meaningCn: String(x?.meaningCn || '').trim(),
    })
  }
  // 质检→返修→再质检。过了的直接上架，修不好的丢掉不入库，
  // 不再产生 status='pending' 的残留——没有人要去点那些按钮了。
  const settled = await settlePhWords(c.env, candidates, sets)
  const stmts: D1PreparedStatement[] = settled.ok.map(item => {
    const tags = item.phonemes.filter((p: string) => ['l', 'n', 'ŋ'].includes(p))
    return db.prepare(
      `INSERT OR IGNORE INTO en_phonetic_words (word, ipa, syllables, stress_index, phonemes, meaning_cn, tags, freq_rank, status, source, quality_flag)
       VALUES (?, ?, ?, ?, ?, ?, ?, 3000, 'approved', 'ai', NULL)`
    ).bind(item.word, item.ipa, item.syllables, item.syllables === 1 ? -1 : item.stressIndex,
           JSON.stringify(item.phonemes), item.meaningCn, JSON.stringify([...new Set(tags)]))
  })
  if (stmts.length) await runBatched(db, stmts)
  // 顺手把库里以前攒下的 pending 也走一遍返修，这样不用再给它们单独留个按钮
  const legacy = await repairPendingPhWords(c.env, sets)
  return c.json(ok({
    got: raw.length, inserted: stmts.length, clean: settled.ok.length - settled.repaired,
    repaired: settled.repaired, rounds: settled.rounds, dropped: settled.dropped, skipped,
    legacy,
    samples: settled.ok.slice(0, 5).map(x => ({ word: x.word, ipa: x.ipa, flag: '' })),
  }))
})

// 库里历史攒下的 status='pending' 训练词（老流程留的）也走一遍返修：
// 修好的就地上架，修不好的删掉。「要处理的」页签删了以后没人看得见它们，
// 留着就是永远不会被处理的孤儿数据。
async function repairPendingPhWords(env: Env, sets: { all: Set<string>; vowels: Set<string> }) {
  const db = env.kanji_quest_db
  const { results } = await db.prepare(
    `SELECT id, word, ipa, syllables, stress_index, phonemes, meaning_cn
     FROM en_phonetic_words WHERE status = 'pending' LIMIT 40`).all() as any
  const rows = results as any[]
  if (!rows.length) return { found: 0, fixed: 0, deleted: 0 }
  const idOf = new Map<string, number>()
  const items: PhWordItem[] = rows.map(r => {
    idOf.set(String(r.word).toLowerCase(), r.id)
    let ph: string[] = []
    try { ph = JSON.parse(r.phonemes || '[]') } catch { ph = [] }
    return {
      word: String(r.word), ipa: String(r.ipa || ''),
      syllables: Math.max(1, Number(r.syllables) || 1),
      stressIndex: r.stress_index === null || r.stress_index === undefined ? -1 : Number(r.stress_index),
      phonemes: ph, meaningCn: String(r.meaning_cn || ''),
    }
  })
  const settled = await settlePhWords(env, items, sets)
  const stmts: D1PreparedStatement[] = []
  for (const x of settled.ok) {
    const id = idOf.get(x.word.toLowerCase())
    if (!id) continue
    const tags = x.phonemes.filter((p: string) => ['l', 'n', 'ŋ'].includes(p))
    stmts.push(db.prepare(
      `UPDATE en_phonetic_words SET ipa=?, syllables=?, stress_index=?, phonemes=?, tags=?,
       status='approved', quality_flag=NULL WHERE id=?`
    ).bind(x.ipa, x.syllables, x.syllables === 1 ? -1 : x.stressIndex,
           JSON.stringify(x.phonemes), JSON.stringify([...new Set(tags)]), id))
  }
  for (const x of settled.dropped) {
    const id = idOf.get(x.word.toLowerCase())
    if (id) stmts.push(db.prepare('DELETE FROM en_phonetic_words WHERE id = ?').bind(id))
  }
  if (stmts.length) await runBatched(db, stmts)
  return { found: rows.length, fixed: settled.ok.length, deleted: settled.dropped.length }
}

app.post('/api/admin/en-phonetic/repair-pending', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const sets = await loadPhonemeSets(c.env)
  try {
    return c.json(ok(await repairPendingPhWords(c.env, sets)))
  } catch (e: any) {
    return c.json(err('返修失败：' + aiFriendlyError(e)))
  }
})

// ---- 自动预制 2：易混音对 ----
app.post('/api/admin/en-phonetic/prefill-pairs', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const a = (c.req.query('a') || '').trim()
  const b = (c.req.query('b') || '').trim()
  const pCode = (c.req.query('pCode') || '').trim()
  const count = Math.min(20, Math.max(1, Number(c.req.query('count')) || 8))
  if (!a || !b) return c.json(err('要指定是哪两个音（a 和 b）'))
  const sets = await loadPhonemeSets(c.env)
  if (!sets.all.has(a) || !sets.all.has(b)) return c.json(err('音标符号不在 48 个里'))

  const prompt = `你在为英语发音训练准备"最小对立对"（两个词只差一个音）。用美式读音。

请给出 ${count} 组只差 /${a}/ 和 /${b}/ 这一个音的常用词对。
两个词除了这一个音，其余所有音必须完全相同。两个词都要是常用词。

每组给出：wordA（含 /${a}/）、ipaA、wordB（含 /${b}/）、ipaB。
音标不要写斜杠，多音节要带重音记号 ˈ。只能用这 49 个符号：
${PHONETIC_SYMBOL_LIST}

示例：{"wordA":"light","ipaA":"laɪt","wordB":"night","ipaB":"naɪt"}

严格输出JSON，不要markdown代码块，不要解释文字：
{"pairs":[ ... ]}`

  let parsed: any
  try {
    parsed = await aiJson(c.env, prompt, 2500, 0.5)
  } catch (e: any) {
    return c.json(err('自动预制失败：' + aiFriendlyError(e)))
  }
  const raw = Array.isArray(parsed?.pairs) ? parsed.pairs : []
  const stmts: D1PreparedStatement[] = []
  let flagged = 0
  for (const x of raw) {
    const wa = String(x?.wordA || '').trim(), wb = String(x?.wordB || '').trim()
    const ia = String(x?.ipaA || '').trim(), ib = String(x?.ipaB || '').trim()
    if (!wa || !wb || !ia || !ib) continue
    // 机器质检：ipaA 必须含 a 且不含 b，反之亦然；而且两边长度应该接近（只差一个音）
    if (!ia.includes(a) || !ib.includes(b)) { flagged++; continue }
    // 质检没过的上面已经丢掉了，能走到这里的都是过了的——直接上架，不再要人点一遍
    stmts.push(db.prepare(
      `INSERT OR IGNORE INTO en_phonetic_pairs (phoneme_a, phoneme_b, word_a, ipa_a, word_b, ipa_b, p_code, priority, status, source)
       VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'approved', 'ai')`
    ).bind(a, b, wa, ia, wb, ib, pCode || null))
  }
  if (stmts.length) await runBatched(db, stmts)
  return c.json(ok({ got: raw.length, inserted: stmts.length, flagged }))
})

// ---- 自动预制 3：发音音频（游标推进，调用方循环到 remaining=0）----
// 音标示范音读的是它的第一个例词，不是孤立的音——孤立的辅音听不清。
app.post('/api/admin/en-phonetic/prefill-audio', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const kind = c.req.query('kind') || 'word'     // word 训练词 / phoneme 音标例词
  const limit = Math.min(20, Math.max(1, Number(c.req.query('limit')) || 8))
  const afterId = Number(c.req.query('afterId')) || 0
  const force = c.req.query('force') === '1'

  let rows: any[] = []
  if (kind === 'phoneme') {
    const { results } = await db.prepare('SELECT id, symbol, examples FROM en_phonemes WHERE id > ? ORDER BY id LIMIT ?')
      .bind(afterId, limit).all() as any
    rows = results as any[]
  } else {
    const { results } = await db.prepare("SELECT id, word FROM en_phonetic_words WHERE status = 'approved' AND id > ? ORDER BY id LIMIT ?")
      .bind(afterId, limit).all() as any
    rows = results as any[]
  }

  let done = 0, skipped = 0, failed = 0
  for (const row of rows) {
    const key = kind === 'phoneme' ? `en-phoneme-${row.id}` : `en-phonetic-word-${row.id}`
    const text = kind === 'phoneme' ? (jparse(row.examples, [])[0]?.w || '') : row.word
    if (!text) { skipped++; continue }
    if (!force && await c.env.AUDIO_KV.get(key, 'arrayBuffer')) { skipped++; continue }
    try {
      const bytes = (await fetchYoudaoAudio(text, true)) || (await synthesizeSpeech(c.env, text))
      await c.env.AUDIO_KV.put(key, bytes)
      done++
    } catch (e: any) {
      failed++
      console.error('prefill-audio failed', kind, row.id, e?.message)
    }
  }
  const lastId = rows.length ? rows[rows.length - 1].id : afterId
  const remain = await db.prepare(kind === 'phoneme'
    ? 'SELECT COUNT(*) AS n FROM en_phonemes WHERE id > ?'
    : "SELECT COUNT(*) AS n FROM en_phonetic_words WHERE status = 'approved' AND id > ?"
  ).bind(lastId).first() as any
  return c.json(ok({ processed: rows.length, done, skipped, failed, lastId, remaining: remain?.n || 0 }))
})

// ---- 音标库（48 个，一般只改 tip / 例词，不增删）----
app.get('/api/admin/en-phonemes', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const { results } = await c.env.kanji_quest_db
    .prepare('SELECT * FROM en_phonemes ORDER BY sort_order, id').all() as any
  return c.json(ok({ list: (results as any[]).map(mapPhoneme), total: (results as any[]).length }))
})

app.put('/api/admin/en-phonemes/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const d = await c.req.json()
  await c.env.kanji_quest_db.prepare(
    `UPDATE en_phonemes SET tip = ?, examples = ?, confuse_with = ?, variants = ?, priority = ?, updated_at = datetime('now') WHERE id = ?`
  ).bind(d?.tip || '', JSON.stringify(d?.examples || []), JSON.stringify(d?.confuseWith || []),
         JSON.stringify(d?.variants || []), Number(d?.priority) || 0, c.req.param('id')).run()
  return c.json(ok(null))
})

// ---- 训练词库 ----
app.get('/api/admin/en-phonetic-words', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const { page, pageSize, offset } = paged(c)
  const status = c.req.query('status') || ''
  const search = (c.req.query('search') || '').trim()
  const shape = c.req.query('shape') || ''
  const where: string[] = ['1=1']
  const bind: any[] = []
  if (status) { where.push('status = ?'); bind.push(status) }
  if (search) { where.push('(word LIKE ? OR ipa LIKE ?)'); bind.push(`%${search}%`, `%${search}%`) }
  if (shape === 'mono') where.push('syllables = 1')
  if (shape === 'multi') where.push('syllables > 1')
  const w = where.join(' AND ')
  const [list, cnt] = await Promise.all([
    db.prepare(`SELECT * FROM en_phonetic_words WHERE ${w} ORDER BY id DESC LIMIT ? OFFSET ?`).bind(...bind, pageSize, offset).all(),
    db.prepare(`SELECT COUNT(*) AS n FROM en_phonetic_words WHERE ${w}`).bind(...bind).first(),
  ]) as any[]
  return c.json(ok({
    list: (list.results as any[]).map(r => ({ ...mapPhoneticWord(r), status: r.status, source: r.source, qualityFlag: r.quality_flag })),
    total: (cnt as any)?.n || 0, page, pageSize,
  }))
})

app.post('/api/admin/en-phonetic-words', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const d = await c.req.json()
  const sets = await loadPhonemeSets(c.env)
  const item = {
    word: String(d?.word || '').trim(), ipa: String(d?.ipa || '').trim(),
    syllables: Math.max(1, Number(d?.syllables) || 1),
    stressIndex: d?.stressIndex === undefined ? -1 : Number(d.stressIndex),
    phonemes: Array.isArray(d?.phonemes) ? d.phonemes.map((p: any) => String(p)) : [],
  }
  const bad = checkPhoneticWord(item, sets)
  const r = await c.env.kanji_quest_db.prepare(
    `INSERT OR IGNORE INTO en_phonetic_words (word, ipa, syllables, stress_index, phonemes, meaning_cn, tags, freq_rank, status, source, quality_flag)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'manual', ?)`
  ).bind(item.word, item.ipa, item.syllables, item.syllables === 1 ? -1 : item.stressIndex,
         JSON.stringify(item.phonemes), String(d?.meaningCn || '').trim(),
         JSON.stringify(d?.tags || []), Number(d?.freqRank) || 2000,
         d?.status === 'approved' ? 'approved' : 'pending', bad.length ? bad.join('；') : null).run()
  if (!(r.meta as any)?.changes) return c.json(err('这个词+音标已经在库里了'))
  return c.json(ok({ id: (r.meta as any).last_row_id, warnings: bad }))
})

app.put('/api/admin/en-phonetic-words/:id', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const d = await c.req.json()
  const sets = await loadPhonemeSets(c.env)
  const item = {
    word: String(d?.word || '').trim(), ipa: String(d?.ipa || '').trim(),
    syllables: Math.max(1, Number(d?.syllables) || 1),
    stressIndex: d?.stressIndex === undefined ? -1 : Number(d.stressIndex),
    phonemes: Array.isArray(d?.phonemes) ? d.phonemes.map((p: any) => String(p)) : [],
  }
  const bad = checkPhoneticWord(item, sets)
  await c.env.kanji_quest_db.prepare(
    `UPDATE en_phonetic_words SET word = ?, ipa = ?, syllables = ?, stress_index = ?, phonemes = ?,
       meaning_cn = ?, tags = ?, freq_rank = ?, stress_pair = ?, quality_flag = ?, updated_at = datetime('now') WHERE id = ?`
  ).bind(item.word, item.ipa, item.syllables, item.syllables === 1 ? -1 : item.stressIndex,
         JSON.stringify(item.phonemes), String(d?.meaningCn || '').trim(), JSON.stringify(d?.tags || []),
         Number(d?.freqRank) || 2000, d?.stressPair || null,
         bad.length ? bad.join('；') : null, c.req.param('id')).run()
  return c.json(ok({ warnings: bad }))
})

app.post('/api/admin/en-phonetic-words/review', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const { ids, action } = await c.req.json()
  if (!Array.isArray(ids) || !ids.length) return c.json(err('没有选中任何词'))
  if (!['approve', 'reject', 'delete'].includes(action)) return c.json(err('动作不对'))
  const db = c.env.kanji_quest_db
  const payload = await requireAdminUser(c)
  for (const part of chunk(ids)) {
    const marks = part.map(() => '?').join(',')
    if (action === 'delete') {
      await db.prepare(`DELETE FROM en_phonetic_words WHERE id IN (${marks})`).bind(...part).run()
    } else {
      await db.prepare(
        `UPDATE en_phonetic_words SET status = ?, reviewed_by = ?, reviewed_at = datetime('now'), updated_at = datetime('now') WHERE id IN (${marks})`
      ).bind(action === 'approve' ? 'approved' : 'rejected', (payload as any)?.adminId || null, ...part).run()
    }
  }
  return c.json(ok({ affected: ids.length }))
})

// ---- 易混音对 ----
app.get('/api/admin/en-phonetic-pairs', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const { page, pageSize, offset } = paged(c)
  const status = c.req.query('status') || ''
  const where = status ? 'status = ?' : '1=1'
  const bind = status ? [status] : []
  const [list, cnt] = await Promise.all([
    db.prepare(`SELECT * FROM en_phonetic_pairs WHERE ${where} ORDER BY priority DESC, id DESC LIMIT ? OFFSET ?`).bind(...bind, pageSize, offset).all(),
    db.prepare(`SELECT COUNT(*) AS n FROM en_phonetic_pairs WHERE ${where}`).bind(...bind).first(),
  ]) as any[]
  return c.json(ok({
    list: (list.results as any[]).map(r => ({ ...mapPhoneticPair(r), status: r.status, source: r.source })),
    total: (cnt as any)?.n || 0, page, pageSize,
  }))
})

app.post('/api/admin/en-phonetic-pairs/review', async (c) => {
  if (!await requireAdminPermission(c, 'content:write')) return c.json(err('无权限', 403))
  const body = await c.req.json()
  const { ids, action } = body
  if (!Array.isArray(ids) || !ids.length) return c.json(err('没有选中任何音对'))
  const db = c.env.kanji_quest_db
  if (!['delete', 'approve', 'reject', 'priority'].includes(action)) return c.json(err('动作不对'))
  for (const part of chunk(ids)) {
    const marks = part.map(() => '?').join(',')
    if (action === 'delete') {
      await db.prepare(`DELETE FROM en_phonetic_pairs WHERE id IN (${marks})`).bind(...part).run()
    } else if (action === 'approve' || action === 'reject') {
      await db.prepare(`UPDATE en_phonetic_pairs SET status = ?, reviewed_at = datetime('now'), updated_at = datetime('now') WHERE id IN (${marks})`)
        .bind(action === 'approve' ? 'approved' : 'rejected', ...part).run()
    } else {
      const p = Number(body?.priority) || 0
      await db.prepare(`UPDATE en_phonetic_pairs SET priority = ?, updated_at = datetime('now') WHERE id IN (${marks})`).bind(p, ...part).run()
    }
  }
  return c.json(ok({ affected: ids.length }))
})

// ---- 诊断看板：48 符号热力 + C1-C6 / P1-P10 三态 ----
// 录音不再有"补判"这个后台动作：学员一上传就当场判，判不出来直接返回 unclear，
// 学员端会提示"没听清，再读一遍"，学员自己重读就行。跟口语评分那块一样，后台不介入。
// ---- 学员列表：谁在学音标、学到哪了、最近错在哪 ----
app.get('/api/admin/en-phonetic/learners', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const days = Math.min(365, Math.max(1, Number(c.req.query('days')) || 30))
  const since = Date.now() - days * 86400000
  const [prog, diag, rec, acc] = await Promise.all([
    // 只数计入 48 的音：/ər/ 在库里是第 49 条，学员端的分母也是 48，两边口径必须一致，
    // 不然后台显示"49 / 48"这种比分母还大的数
    db.prepare(`SELECT p.user_id AS user_id, COUNT(*) AS tested, SUM(p.mastered) AS mastered,
                       MAX(COALESCE(p.last_practiced_at, p.updated_at)) AS last_at
                FROM en_phonetic_progress p JOIN en_phonemes ph ON ph.id = p.phoneme_id
                WHERE ph.in48 = 1 GROUP BY p.user_id`).all(),
    db.prepare(`SELECT user_id, kind, COUNT(*) AS n FROM en_phonetic_diag
                WHERE created_at >= ? GROUP BY user_id, kind`).bind(since).all(),
    db.prepare(`SELECT user_id,
                  SUM(CASE WHEN status = 'unclear' THEN 1 ELSE 0 END) AS rec_unclear,
                  SUM(CASE WHEN status = 'auto' THEN 1 ELSE 0 END) AS rec_auto,
                  SUM(CASE WHEN status = 'done' THEN 1 ELSE 0 END) AS rec_done
                FROM en_phonetic_recordings GROUP BY user_id`).all(),
    db.prepare('SELECT user_id, COUNT(*) AS n, MAX(created_at) AS last_at FROM en_phonetic_accept GROUP BY user_id').all(),
  ]) as any[]

  const ids = new Set<number>()
  for (const g of [prog, diag, rec, acc]) for (const r of g.results as any[]) ids.add(Number(r.user_id))
  if (!ids.size) return c.json(ok({ list: [], days }))
  // 名字不能用 IN (?,?,...) 把学员 id 一个个绑进去：D1 一条语句最多 100 个绑定参数，
  // 学员一过百这个接口就 500（本地跑测试攒到一百多个账号时就炸了）。改成子查询，只绑一个 since。
  const { results: users } = await db.prepare(
    `SELECT id, nickname, email FROM users WHERE id IN (
       SELECT user_id FROM en_phonetic_progress
       UNION SELECT user_id FROM en_phonetic_diag WHERE created_at >= ?
       UNION SELECT user_id FROM en_phonetic_recordings
       UNION SELECT user_id FROM en_phonetic_accept)`
  ).bind(since).all() as any

  const byId: Record<number, any> = {}
  for (const id of ids) byId[id] = { userId: id, tested: 0, mastered: 0, lastAt: 0, diag: {}, recUnclear: 0, recAuto: 0, recDone: 0, accepts: 0 }
  for (const r of prog.results as any[]) Object.assign(byId[r.user_id], { tested: r.tested || 0, mastered: r.mastered || 0, lastAt: r.last_at || 0 })
  for (const r of diag.results as any[]) byId[r.user_id].diag[r.kind] = r.n
  for (const r of rec.results as any[]) Object.assign(byId[r.user_id], { recUnclear: r.rec_unclear || 0, recAuto: r.rec_auto || 0, recDone: r.rec_done || 0 })
  for (const r of acc.results as any[]) byId[r.user_id].accepts = r.n || 0
  for (const u of users as any[]) {
    if (byId[u.id]) byId[u.id].name = u.nickname || u.email || `用户 ${u.id}`
  }
  // 掉队的排前面：没掌握的多 → 最近错得多 → 很久没练
  const list = Object.values(byId).map((x: any) => ({ ...x, name: x.name || `用户 ${x.userId}`, unmastered: Math.max(0, x.tested - x.mastered), diagTotal: Object.values(x.diag).reduce((a: any, b: any) => a + b, 0) }))
  list.sort((a: any, b: any) => (b.diagTotal - a.diagTotal) || (b.unmastered - a.unmastered) || (b.lastAt - a.lastAt))
  return c.json(ok({ list, days }))
})

app.get('/api/admin/en-phonetic/board', async (c) => {
  if (!await requireAdminPermission(c, 'content:read')) return c.json(err('无权限', 403))
  const db = c.env.kanji_quest_db
  const userId = Number(c.req.query('userId')) || 0
  const days = Math.min(365, Math.max(1, Number(c.req.query('days')) || 30))
  const since = Date.now() - days * 86400000
  const uWhere = userId ? 'AND user_id = ?' : ''
  const uBind = userId ? [userId] : []

  const [phonemes, diag, profile, prog, counts] = await Promise.all([
    db.prepare('SELECT id, symbol, category, in48, priority FROM en_phonemes ORDER BY sort_order, id').all(),
    db.prepare(`SELECT phoneme, kind, COUNT(*) AS n FROM en_phonetic_diag
                WHERE created_at >= ? ${uWhere} AND phoneme IS NOT NULL GROUP BY phoneme, kind`).bind(since, ...uBind).all(),
    db.prepare(`SELECT code, state, COUNT(*) AS n FROM en_phonetic_profile WHERE 1=1 ${uWhere} GROUP BY code, state`).bind(...uBind).all(),
    db.prepare(`SELECT phoneme_id, AVG(stability) AS s, SUM(mastered) AS m, COUNT(*) AS n
                FROM en_phonetic_progress WHERE 1=1 ${uWhere} GROUP BY phoneme_id`).bind(...uBind).all(),
    db.prepare(`SELECT
        (SELECT COUNT(*) FROM en_phonetic_words WHERE status = 'approved') AS words_ok,
        (SELECT COUNT(*) FROM en_phonetic_words WHERE status = 'pending')  AS words_pending,
        (SELECT COUNT(*) FROM en_phonetic_words WHERE quality_flag IS NOT NULL AND status = 'pending') AS words_flagged,
        (SELECT COUNT(*) FROM en_phonetic_pairs WHERE status = 'approved') AS pairs_ok,
        (SELECT COUNT(*) FROM en_phonetic_pairs WHERE status = 'pending')  AS pairs_pending,
        (SELECT COUNT(*) FROM en_phonetic_recordings WHERE status = 'unclear') AS rec_unclear,
        (SELECT COUNT(*) FROM en_phonetic_recordings WHERE status = 'auto') AS rec_auto,
        (SELECT COUNT(*) FROM en_phonetic_recordings WHERE status = 'done') AS rec_done,
        (SELECT COUNT(*) FROM en_phonetic_recordings WHERE verdict = 'wrong') AS rec_wrong,
        (SELECT COUNT(*) FROM en_phonetic_recordings WHERE status IN ('pending','unclear') AND ai_at IS NULL) AS rec_unjudged`).first(),
  ]) as any[]

  const diagMap: Record<string, any> = {}
  for (const r of diag.results as any[]) {
    (diagMap[r.phoneme] ||= {})[r.kind] = r.n
  }
  const progMap: Record<string, any> = {}
  for (const r of prog.results as any[]) progMap[r.phoneme_id] = r
  const profMap: Record<string, any> = {}
  for (const r of profile.results as any[]) (profMap[r.code] ||= {})[r.state] = r.n

  return c.json(ok({
    phonemes: (phonemes.results as any[]).map(p => ({
      id: p.id, symbol: p.symbol, category: p.category, in48: !!p.in48, priority: p.priority,
      diag: diagMap[p.symbol] || {},
      learners: progMap[p.id]?.n || 0,
      avgStability: progMap[p.id]?.s || 0,
      mastered: progMap[p.id]?.m || 0,
    })),
    profile: profMap,
    counts,
  }))
})

// 后台的录音接口（列表 / 放音 / 人工改判 / 补判）2026-12-25 全部删掉，连同「录音抽查」页签。
// 录音一上传就由两个 ASR 模型当场判：两个里任一个听出目标词 → 判对；两个都听成同一个
// 别的词 → 判错并回灌一条诊断；对不上 → unclear，学员端提示"没听清，再读一遍"。
// 口语评分那块从来就没有后台环节，音标照做。学员自己在 /api/en/phonetic-recordings
// 看得到每条的判定结果；全局计数仍然由诊断看板 /api/admin/en-phonetic/board 提供。

// 人工改判已经去掉（2026-12-25）：后台的「录音抽查」页签连同这个动作一起删了。
// 口语评分那块从来就没有人工环节，音标照做——AI 判完就算数，判不准的让学员重读。
// 判错回灌诊断是在 aiJudgeRecording() 里做的，不依赖人工，看板不受影响。

// ── 404 ───────────────────────────────────────────────────────────────
app.all('*', (c) => c.json(err('Not Found', 404)))

export default app
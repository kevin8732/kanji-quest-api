import { Hono } from 'hono'
import { cors } from 'hono/cors'
import { SignJWT, jwtVerify } from 'jose'

// ── Types ─────────────────────────────────────────────────────────────
interface Env {
  kanji_quest_db: D1Database
  JWT_SECRET: string
}

interface JwtPayload {
  userId: number
  username: string
}

const app = new Hono<{ Bindings: Env }>()

// ── CORS ──────────────────────────────────────────────────────────────
app.use('*', cors({
  origin: '*',
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization'],
}))

// ── Helpers ───────────────────────────────────────────────────────────
function ok(data: any) {
  return { code: 200, msg: 'success', data }
}
function err(msg: string, code = 400) {
  return { code, msg, data: null }
}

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
    if (!await verifyPassword(password, user.password)) return c.json(err('密码错误'))

    const ua = c.req.header('User-Agent') || ''
    await db.prepare('UPDATE users SET last_login_at = datetime(\'now\'), device_id = ?, user_agent = ? WHERE id = ?')
      .bind(deviceId || user.device_id, ua, user.id).run()

    const token = await signToken(c.env, { userId: user.id, username: user.username })
    return c.json(ok({
      token,
      user: { id: user.id, username: user.username, nickname: user.nickname, avatar: user.avatar,
              email: user.email, phone: user.phone, gender: user.gender, age: user.age }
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
                     email: user.email, phone: user.phone, gender: user.gender, age: user.age }))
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

// ── Words ─────────────────────────────────────────────────────────────
app.get('/api/words', async (c) => {
  try {
    const { results } = await c.env.kanji_quest_db.prepare('SELECT * FROM words ORDER BY sort_order, id').all()
    return c.json(ok({ words: results, total: results.length, version: 'v_' + results.length }))
  } catch (e: any) {
    return c.json(err('服务器错误：' + e.message))
  }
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
  for (const wordId of masteredIds) {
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

// ── 404 ───────────────────────────────────────────────────────────────
app.all('*', (c) => c.json(err('Not Found', 404)))

export default app
-- 功能模块开关——用户反馈"今日待办"/"所有模式"里的功能模块应该由后台统一控制显示，
-- 不是每个学员自己在前台设置（之前做了一版前台个人开关，被指出理解错了需求，撤掉重做）。
-- user_id=0 是"全局默认"这一档的约定值（不用 NULL，SQLite 的 UNIQUE 约束认为多个 NULL
-- 互不相等，没法保证"每个 module_key 只有一条全局默认"）；以后要是真要针对某个具体学员
-- 单独开放/关闭某个模块（用户提到"后续可能根据用户开放对应的功能模块"），往这张表插一条
-- user_id=该学员id 的覆盖记录就行，不用改表结构。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0042_module_access.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0042_module_access.sql
CREATE TABLE IF NOT EXISTS module_access (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  module_key  TEXT NOT NULL,
  user_id     INTEGER NOT NULL DEFAULT 0,
  enabled     INTEGER NOT NULL DEFAULT 1,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(module_key, user_id)
);

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '功能开关', 'menu', 'modules', 'modules', 'admins:manage', 4 FROM menus WHERE name = '系统管理' AND type = 'catalog';

-- 把已经有 admins:manage 权限的角色，自动授予这个新菜单（复用 schema.sql 里同样的映射语句）
INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT rp.role_id, m.id FROM role_permissions rp
JOIN permissions p ON p.id = rp.permission_id
JOIN menus m ON m.permission_key = p.key
WHERE m.path = 'modules';

-- 把固定角色（admin_users.role 字符串）升级成标准的账号/角色/权限三层模型：
-- 权限是固定能力清单，角色是权限的命名集合，账号只是被分配到某个角色。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0003_dynamic_rbac.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0003_dynamic_rbac.sql
-- 全新环境不需要跑这个文件，schema.sql 已经带上了这几张表和播种数据。

CREATE TABLE IF NOT EXISTS permissions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  key         TEXT NOT NULL UNIQUE,
  label       TEXT NOT NULL,
  description TEXT
);

CREATE TABLE IF NOT EXISTS roles (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  name       TEXT NOT NULL UNIQUE,
  is_system  INTEGER NOT NULL DEFAULT 0,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS role_permissions (
  role_id       INTEGER NOT NULL,
  permission_id INTEGER NOT NULL,
  PRIMARY KEY (role_id, permission_id)
);

INSERT OR IGNORE INTO permissions (key, label, description) VALUES
  ('content:read',    '查看内容',     '查看单词/句子/文章/日语单词/分类/统计'),
  ('content:write',   '编辑内容',     '增删改单词/句子/文章/日语单词/分类，AI 辅助生成，音频生成'),
  ('learners:read',   '查看学习者',   '查看学习者账号列表'),
  ('learners:write',  '管理学习者',   '封禁/解封学习者账号'),
  ('admins:manage',   '管理管理员',   '管理管理员账号、角色、权限分配');

INSERT OR IGNORE INTO roles (name, is_system) VALUES
  ('super_admin', 1), ('editor', 1), ('viewer', 1);

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p WHERE r.name = 'super_admin';

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'editor' AND p.key IN ('content:read', 'content:write', 'learners:read', 'learners:write');

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'viewer' AND p.key IN ('content:read', 'learners:read');

ALTER TABLE admin_users ADD COLUMN role_id INTEGER;

UPDATE admin_users
SET role_id = (SELECT id FROM roles WHERE roles.name = admin_users.role)
WHERE role_id IS NULL;

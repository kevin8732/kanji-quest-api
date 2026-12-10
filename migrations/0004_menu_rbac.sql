-- 把侧边栏菜单也变成数据库驱动的树（人人开源模式），账号支持多角色。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0004_menu_rbac.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0004_menu_rbac.sql
-- 全新环境不需要跑这个文件，schema.sql 已经带上了这几张表和播种/回填数据。

CREATE TABLE IF NOT EXISTS menus (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  parent_id      INTEGER NOT NULL DEFAULT 0,
  name           TEXT NOT NULL,
  type           TEXT NOT NULL,
  icon           TEXT,
  path           TEXT,
  permission_key TEXT,
  sort_order     INTEGER NOT NULL DEFAULT 0,
  hidden         INTEGER NOT NULL DEFAULT 0,
  created_at     TEXT DEFAULT (datetime('now')),
  UNIQUE(parent_id, name, type)
);

CREATE TABLE IF NOT EXISTS role_menus (
  role_id INTEGER NOT NULL,
  menu_id INTEGER NOT NULL,
  PRIMARY KEY (role_id, menu_id)
);

CREATE TABLE IF NOT EXISTS admin_user_roles (
  admin_user_id INTEGER NOT NULL,
  role_id       INTEGER NOT NULL,
  PRIMARY KEY (admin_user_id, role_id)
);

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order) VALUES
  (0, '总览', 'catalog', NULL, NULL, NULL, 1),
  (0, '英语内容', 'catalog', NULL, NULL, NULL, 2),
  (0, '日语内容', 'catalog', NULL, NULL, NULL, 3),
  (0, '用户管理', 'catalog', NULL, NULL, NULL, 4),
  (0, '系统管理', 'catalog', NULL, NULL, NULL, 5);

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '概览', 'menu', 'dash', 'dash', 'content:read', 1 FROM menus WHERE name = '总览' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '单词', 'menu', 'book', 'vocab', 'content:read', 1 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '听写句子', 'menu', 'listen', 'listen', 'content:read', 2 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '口语句子', 'menu', 'speak', 'speak', 'content:read', 3 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '美文鉴赏', 'menu', 'read', 'read', 'content:read', 4 FROM menus WHERE name = '英语内容' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '单词', 'menu', 'book', 'jvocab', 'content:read', 1 FROM menus WHERE name = '日语内容' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '学习者账号', 'menu', 'learners', 'learners', 'learners:read', 1 FROM menus WHERE name = '用户管理' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '管理员管理', 'menu', 'admins', 'admins', 'admins:manage', 1 FROM menus WHERE name = '系统管理' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '角色权限', 'menu', 'roles', 'roles', 'admins:manage', 2 FROM menus WHERE name = '系统管理' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '菜单管理', 'menu', 'menu', 'menus', 'admins:manage', 3 FROM menus WHERE name = '系统管理' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order, hidden) VALUES
  (0, '编辑内容', 'button', NULL, NULL, 'content:write', 100, 1),
  (0, '管理学习者', 'button', NULL, NULL, 'learners:write', 101, 1);

-- 把每个系统角色原来勾的权限 key，映射到所有带这个 key 的菜单/按钮节点上
INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT rp.role_id, m.id FROM role_permissions rp
JOIN permissions p ON p.id = rp.permission_id
JOIN menus m ON m.permission_key = p.key;

-- 每个账号原来的单一角色变成它的第一个角色
INSERT OR IGNORE INTO admin_user_roles (admin_user_id, role_id)
SELECT id, role_id FROM admin_users WHERE role_id IS NOT NULL;

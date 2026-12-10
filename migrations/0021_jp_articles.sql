-- 日语版"美文鉴赏"：字段跟 en_articles 一个模式，paragraphs 存 [{jp, cn}]
CREATE TABLE IF NOT EXISTS jp_articles (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT NOT NULL,
  author      TEXT,
  level       TEXT,
  genre       TEXT,
  paragraphs  TEXT,
  has_audio   INTEGER DEFAULT 0,
  audio_url   TEXT,
  audio_intro_sec REAL DEFAULT 0,
  lrc_data    TEXT,
  dictation_enabled INTEGER DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS jp_article_genres (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now'))
);

INSERT OR IGNORE INTO jp_article_genres (name) VALUES ('短篇小说'), ('散文'), ('新闻');

-- 侧边栏"日语内容"目录下新增"美文鉴赏"导航项，跟英语那条一个权限标识
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '美文鉴赏', 'menu', 'read', 'jread', 'content:read', 2 FROM menus WHERE name = '日语内容' AND type = 'catalog';

-- 把这条新菜单同步给已经拥有 content:read 权限的角色（跟原来菜单迁移的回填规则一样）
INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT rp.role_id, m.id FROM role_permissions rp
JOIN permissions p ON p.id = rp.permission_id
JOIN menus m ON m.permission_key = p.key
WHERE m.path = 'jread';

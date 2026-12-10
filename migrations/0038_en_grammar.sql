-- 英语语法练习：160个语法点(G001-G160)，题目全部AI生成（不导入现成练习题），
-- 审核队列(en_grammar_questions.status)是题库质量的唯一关卡。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0038_en_grammar.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0038_en_grammar.sql

CREATE TABLE IF NOT EXISTS en_grammar_points (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  code          TEXT NOT NULL,
  title         TEXT NOT NULL,
  level         TEXT NOT NULL,
  chapter       TEXT,
  sort_order    INTEGER NOT NULL DEFAULT 0,
  rule_text     TEXT,
  examples      TEXT,
  source_file   TEXT,
  source_page   INTEGER,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_en_grammar_points_code ON en_grammar_points(code);
CREATE INDEX IF NOT EXISTS idx_en_grammar_points_level ON en_grammar_points(level);

CREATE TABLE IF NOT EXISTS en_grammar_questions (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  grammar_id    INTEGER NOT NULL,
  type          TEXT NOT NULL,
  stem          TEXT NOT NULL,
  options       TEXT,
  answer        TEXT NOT NULL,
  explanation   TEXT,
  status        TEXT NOT NULL DEFAULT 'pending',
  quality_flag  TEXT,
  reviewed_by   INTEGER,
  reviewed_at   TEXT,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_en_grammar_questions_grammar ON en_grammar_questions(grammar_id);
CREATE INDEX IF NOT EXISTS idx_en_grammar_questions_status ON en_grammar_questions(status);

CREATE TABLE IF NOT EXISTS en_grammar_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  grammar_id  INTEGER NOT NULL,
  due_at      INTEGER DEFAULT 0,
  mastered    INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at INTEGER DEFAULT 0,
  stability   REAL DEFAULT 0,
  difficulty  REAL DEFAULT 0,
  reps        INTEGER DEFAULT 0,
  fsrs_state  INTEGER DEFAULT 0,
  last_review INTEGER DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, grammar_id)
);
CREATE INDEX IF NOT EXISTS idx_en_grammar_progress_user ON en_grammar_progress(user_id);

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '英语语法', 'menu', 'grammar', 'en-grammar', 'content:read', 5 FROM menus WHERE name = '英语内容' AND type = 'catalog';

INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'en-grammar')
FROM role_menus rm
JOIN menus m ON m.id = rm.menu_id
WHERE m.permission_key = 'content:read' AND m.path != 'en-grammar';

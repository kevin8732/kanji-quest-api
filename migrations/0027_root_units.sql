-- 英语「词根词缀」：42个词根单元，每个词根下6-9个单词，跟 grammar_points 一样是
-- "内容表 + 独立进度表"结构，但没有 grammar 的看/听/写三步 state——"掌握"完全靠测验驱动
-- （答对/答错直接喂给前端 srsRecordAttempt，见 root_word_progress 只保留 SRS 语义的列）。
-- 单词发音、例句发音拆成两个独立状态/两个 KV key（跟 en_words 合并成一个 has_audio 不同），
-- 是照着已批准的后台设计稿的刻意选择——设计稿上是两个独立的🔊单词/💬例句按钮。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0027_root_units.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0027_root_units.sql

CREATE TABLE IF NOT EXISTS root_units (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  root          TEXT NOT NULL,             -- 如 "-voc-"，双拼写词根写成 "-scrib-/-script-"
  meaning_cn    TEXT NOT NULL,             -- 如 "喊叫"
  memory_tip    TEXT,                      -- 记忆小提示整段，最后一句是速记韵句；前端按中文
                                            -- 句末标点切分取最后一句加粗展示，不单独存字段
  sort_order    INTEGER NOT NULL DEFAULT 0,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_root_units_root ON root_units(root);

CREATE TABLE IF NOT EXISTS root_words (
  id                 INTEGER PRIMARY KEY AUTOINCREMENT,
  root_id            INTEGER NOT NULL,     -- 逻辑外键 -> root_units.id，本项目所有表都不用真正的
                                            -- SQL FK 约束，级联删除在路由代码里手动做
  sort_order         INTEGER NOT NULL DEFAULT 0,
  word               TEXT NOT NULL,
  phonetic           TEXT,                 -- IPA 音标
  breakdown          TEXT,                 -- 助记拆解，如 "pro（向前/向外）+ voc（喊）+ e → 冲别人喊"
  pos                TEXT,                 -- 词性，如 "v."
  meaning_cn         TEXT,
  level              TEXT NOT NULL DEFAULT '高考',  -- 初中/高考/四级/六级/考研（自由文本，前端下拉约束）
  example_en         TEXT,
  example_cn         TEXT,
  word_has_audio     INTEGER NOT NULL DEFAULT 0,
  example_has_audio  INTEGER NOT NULL DEFAULT 0,
  created_at         TEXT DEFAULT (datetime('now')),
  updated_at         TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_root_words_root ON root_words(root_id, sort_order);

-- 跨设备同步进度表，字段结构照抄 grammar_progress 的 FSRS 列（没有 step 列——词根词缀没有
-- 看/听/写三步）
CREATE TABLE IF NOT EXISTS root_word_progress (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id           INTEGER NOT NULL,
  root_word_id      INTEGER NOT NULL,
  streak            INTEGER DEFAULT 0,
  wrong_count       INTEGER DEFAULT 0,
  stage             INTEGER DEFAULT 0,
  due_at            INTEGER DEFAULT 0,
  mastered          INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at     INTEGER DEFAULT 0,
  stability         REAL DEFAULT 0,
  difficulty        REAL DEFAULT 0,
  reps              INTEGER DEFAULT 0,
  fsrs_state        INTEGER DEFAULT 0,
  last_review       INTEGER DEFAULT 0,
  updated_at        TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, root_word_id)
);
CREATE INDEX IF NOT EXISTS idx_root_word_progress_user ON root_word_progress(user_id);

-- 菜单：挂在"英语内容"目录下，跟"单词""美文鉴赏"平级
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '词根词缀', 'menu', 'roots', 'roots', 'content:read', 5 FROM menus WHERE name = '英语内容' AND type = 'catalog';

-- 新菜单节点默认没有任何角色勾选，会直接从侧边栏消失——"谁已经能看见别的 content:read 菜单，
-- 就自动把这条也加进去"，覆盖内置角色和自定义角色（跟 0008_grammar.sql 同样的道理）
INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'roots')
FROM role_menus rm
JOIN menus m ON m.id = rm.menu_id
WHERE m.permission_key = 'content:read' AND m.path != 'roots';

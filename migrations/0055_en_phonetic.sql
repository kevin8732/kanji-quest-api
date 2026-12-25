-- 英语音标训练（方案 B 诊断驱动）。设计稿：kanji-quest-vue3/kanji-quest/docs/design/phonics/index.html
-- 需求编号 R1 认准符号 / R2 逐音拼读 / R3 找准重音 / R4 读准易混音，表结构按这四项组织。
-- 关键取舍：
--   1) 三类错误分开记（en_phonetic_diag.kind = symbol 认错符号 / guess 猜词 / sound 读不准），
--      不混成一个"错了"——"今日派题"和后台诊断看板都从这张表聚合，混在一起就没法派题。
--   2) 进度按"音标符号"而不是"单词"记（en_phonetic_progress.phoneme_id），48 个符号就是 48 张 FSRS 卡。
--      FSRS 字段一次性写全（含 0051 补的 wrong_count / mastered_at / day_start_* / last_practiced_at），
--      不要再像 en_grammar_progress 那样分两次加。
--   3) 词库 / 易混音对都带 status 审核位，后台自动预制出来的先落 pending，人工抽检过了才给学员看。
--      这是内容质量的唯一关卡，跟 en_grammar_questions 同一套。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0055_en_phonetic.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0055_en_phonetic.sql

-- ---- 48 个音标（+ /ər/，不计入 48 但要认识）----
CREATE TABLE IF NOT EXISTS en_phonemes (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  symbol       TEXT NOT NULL,                      -- 不带斜杠，如 ʃ
  category     TEXT NOT NULL,                      -- vowel_mono 单元音 / vowel_di 双元音 / cons_pair 成对辅音 / cons_other 其他辅音
  pair_with    TEXT,                               -- 成对辅音的另一半 symbol
  in48         INTEGER NOT NULL DEFAULT 1,         -- /ər/ = 0
  priority     INTEGER NOT NULL DEFAULT 0,         -- 1 = 需求 C3 列出的"字母表以外的符号"，优先掌握
  variants     TEXT,                               -- JSON：其他字典的写法，要当成同一个音（C6）
  confuse_with TEXT,                               -- JSON：容易认成哪些音，R1 干扰项和诊断用
  examples     TEXT,                               -- JSON [{"w":"shelf","ipa":"ʃelf"}]
  tip          TEXT,                               -- 口型说明。不得用汉字注音（C4）
  sort_order   INTEGER NOT NULL DEFAULT 0,
  created_at   TEXT DEFAULT (datetime('now')),
  updated_at   TEXT DEFAULT (datetime('now'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_en_phonemes_symbol ON en_phonemes(symbol);
CREATE INDEX IF NOT EXISTS idx_en_phonemes_cat ON en_phonemes(category, sort_order);

-- ---- 训练词库（R2 拼读 / R3 重音 / 验收测的题源）----
CREATE TABLE IF NOT EXISTS en_phonetic_words (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  word         TEXT NOT NULL,
  ipa          TEXT NOT NULL,                      -- 不带斜杠，带重音记号，如 əˈkeɪʒn
  syllables    INTEGER NOT NULL DEFAULT 1,
  stress_index INTEGER NOT NULL DEFAULT -1,        -- 主重音在第几个音节（0 基）；单音节 = -1，不判重音
  phonemes     TEXT,                               -- JSON ["ə","k","eɪ","ʒ","n"]，按顺序切分
  meaning_cn   TEXT,
  tags         TEXT,                               -- JSON ["l","n","ŋ"]：含哪些重点音，选词细则用
  freq_rank    INTEGER NOT NULL DEFAULT 9999,      -- 越小越常用；验收要求"词够常见"
  stress_pair  TEXT,                               -- R3 同拼写两种读音：填对方的 ipa，如 record 的两条互指
  status       TEXT NOT NULL DEFAULT 'pending',    -- pending / approved / rejected
  source       TEXT NOT NULL DEFAULT 'ai',         -- seed 内置 / ai 自动预制 / manual 手工
  quality_flag TEXT,
  reviewed_by  INTEGER,
  reviewed_at  TEXT,
  created_at   TEXT DEFAULT (datetime('now')),
  updated_at   TEXT DEFAULT (datetime('now'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_en_phonetic_words_word_ipa ON en_phonetic_words(word, ipa);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_words_status ON en_phonetic_words(status);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_words_syl ON en_phonetic_words(syllables);

-- ---- R4 易混音对 ----
CREATE TABLE IF NOT EXISTS en_phonetic_pairs (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  phoneme_a    TEXT NOT NULL,
  phoneme_b    TEXT NOT NULL,
  word_a       TEXT NOT NULL,
  ipa_a        TEXT NOT NULL,
  word_b       TEXT NOT NULL,
  ipa_b        TEXT NOT NULL,
  p_code       TEXT,                               -- P1..P10，对应需求里的难点编号
  priority     INTEGER NOT NULL DEFAULT 0,         -- 1 = /l/ /n/ 必练；2 = /n/ /ŋ/ 必练；0 = 摸底发现才练
  status       TEXT NOT NULL DEFAULT 'pending',
  source       TEXT NOT NULL DEFAULT 'ai',
  reviewed_by  INTEGER,
  reviewed_at  TEXT,
  created_at   TEXT DEFAULT (datetime('now')),
  updated_at   TEXT DEFAULT (datetime('now'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_en_phonetic_pairs_uq ON en_phonetic_pairs(phoneme_a, phoneme_b, word_a, word_b);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_pairs_status ON en_phonetic_pairs(status, priority);

-- ---- 进度：一个音标符号 = 一张 FSRS 卡（R1）----
CREATE TABLE IF NOT EXISTS en_phonetic_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  phoneme_id  INTEGER NOT NULL,
  due_at      INTEGER NOT NULL DEFAULT 0,
  mastered    INTEGER NOT NULL DEFAULT 0,
  client_updated_at INTEGER NOT NULL DEFAULT 0,
  first_seen_at     INTEGER NOT NULL DEFAULT 0,
  stability   REAL    NOT NULL DEFAULT 0,
  difficulty  REAL    NOT NULL DEFAULT 0,
  reps        INTEGER NOT NULL DEFAULT 0,
  fsrs_state  INTEGER NOT NULL DEFAULT 0,
  last_review INTEGER NOT NULL DEFAULT 0,
  wrong_count INTEGER NOT NULL DEFAULT 0,
  mastered_at INTEGER NOT NULL DEFAULT 0,
  day_start_at        INTEGER NOT NULL DEFAULT 0,
  day_start_stability REAL    NOT NULL DEFAULT 0,
  last_practiced_at   INTEGER NOT NULL DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, phoneme_id)
);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_progress_user ON en_phonetic_progress(user_id);

-- ---- 错因诊断：认错符号 / 猜词 / 读不准，三类分开 ----
CREATE TABLE IF NOT EXISTS en_phonetic_diag (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  kind        TEXT NOT NULL,                       -- symbol 认错符号 / guess 猜词 / sound 读不准
  r_tag       TEXT NOT NULL DEFAULT 'R1',          -- R1..R4
  phoneme     TEXT,                                -- 出错的音（symbol）
  mistaken_as TEXT,                                -- 认成/读成了什么
  word_id     INTEGER NOT NULL DEFAULT 0,
  day_key     TEXT NOT NULL DEFAULT '',            -- YYYY-MM-DD（学员本地日），按天聚合用
  created_at  INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_diag_user ON en_phonetic_diag(user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_diag_ph ON en_phonetic_diag(user_id, phoneme);

-- ---- 难点三态：C1-C6 / P1-P10，摸底后标 untested / ok / issue ----
CREATE TABLE IF NOT EXISTS en_phonetic_profile (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL,
  code       TEXT NOT NULL,                        -- C1..C6 / P1..P10
  state      TEXT NOT NULL DEFAULT 'untested',     -- untested / ok / issue
  note       TEXT,
  updated_at INTEGER NOT NULL DEFAULT 0,
  UNIQUE(user_id, code)
);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_profile_user ON en_phonetic_profile(user_id);

-- ---- 录音盲听复核队列：复核人听的时候看不到音标和拼写 ----
CREATE TABLE IF NOT EXISTS en_phonetic_recordings (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  word_id     INTEGER NOT NULL DEFAULT 0,
  word        TEXT NOT NULL DEFAULT '',            -- 提交时就存好，复核台在"揭晓"前不下发
  ipa         TEXT NOT NULL DEFAULT '',
  kv_key      TEXT NOT NULL,                       -- AUDIO_KV 里的 key：en-phonetic-rec-{id}
  mime        TEXT NOT NULL DEFAULT 'audio/webm',
  size_bytes  INTEGER NOT NULL DEFAULT 0,
  r_tag       TEXT NOT NULL DEFAULT 'R2',
  status      TEXT NOT NULL DEFAULT 'pending',     -- pending / done
  heard_word  TEXT,                                -- 盲听写下的词
  verdict     TEXT,                                -- right / wrong
  wrong_phoneme TEXT,
  wrong_as    TEXT,
  stress_ok   INTEGER NOT NULL DEFAULT -1,         -- -1 不判（单音节）/ 0 错 / 1 对
  reviewer_note TEXT,
  reviewed_by INTEGER,
  reviewed_at TEXT,
  created_at  INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_rec_status ON en_phonetic_recordings(status, created_at);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_rec_user ON en_phonetic_recordings(user_id, created_at);

-- ---- 验收测：20 抽 17 ----
CREATE TABLE IF NOT EXISTS en_phonetic_accept (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  word_ids    TEXT NOT NULL DEFAULT '[]',
  results     TEXT NOT NULL DEFAULT '[]',
  score       INTEGER NOT NULL DEFAULT 0,
  total       INTEGER NOT NULL DEFAULT 20,
  passed      INTEGER NOT NULL DEFAULT 0,
  started_at  INTEGER NOT NULL DEFAULT 0,
  finished_at INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_en_phonetic_accept_user ON en_phonetic_accept(user_id, created_at);

-- ---- 后台菜单 ----
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '英语音标', 'menu', 'volume', 'en-phonetic', 'content:read', 6
FROM menus WHERE name = '英语内容' AND type = 'catalog';

INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'en-phonetic')
FROM role_menus rm JOIN menus m ON m.id = rm.menu_id
WHERE m.permission_key = 'content:read' AND m.path <> 'en-phonetic'
  AND (SELECT id FROM menus WHERE path = 'en-phonetic') IS NOT NULL;

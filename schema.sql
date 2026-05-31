-- 用户表
CREATE TABLE IF NOT EXISTS users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  username      TEXT NOT NULL UNIQUE,
  password      TEXT NOT NULL,
  nickname      TEXT,
  avatar        TEXT,
  gender        INTEGER,
  age           INTEGER,
  email         TEXT UNIQUE,
  phone         TEXT UNIQUE,
  device_id     TEXT,
  user_agent    TEXT,
  created_at    TEXT DEFAULT (datetime('now')),
  last_login_at TEXT
);

-- 词库表
CREATE TABLE IF NOT EXISTS words (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  word       TEXT NOT NULL,
  reading    TEXT NOT NULL,
  meaning    TEXT NOT NULL,
  meaning_en TEXT,
  sheet      TEXT NOT NULL,
  pos        TEXT,
  example    TEXT,
  extr       TEXT,
  sort_order INTEGER DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_words_sheet ON words(sheet);

-- 用户进度表
CREATE TABLE IF NOT EXISTS user_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  word_id     INTEGER NOT NULL,
  mastered    INTEGER DEFAULT 0,
  error_count INTEGER DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, word_id)
);

CREATE INDEX IF NOT EXISTS idx_progress_user ON user_progress(user_id);
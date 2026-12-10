-- 美文听写（文章逐句盲填）的进度表，跟 en_dict_progress（单词/句子间隔重复）语义不同，
-- 单独建一张，不复用。
CREATE TABLE IF NOT EXISTS en_article_dict_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  article_id  INTEGER NOT NULL,
  sent_idx    INTEGER NOT NULL,
  status      TEXT NOT NULL,
  hint_words  INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, article_id, sent_idx)
);
CREATE INDEX IF NOT EXISTS idx_en_article_dict_progress_user ON en_article_dict_progress(user_id, article_id);

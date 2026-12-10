-- 句子"类别"从写死的 Daily Life/Business/Travel/Academic 四个改成可管理的分类表，
-- en_sentences（听写+口语）和 jp_sentences 共用一份
CREATE TABLE IF NOT EXISTS sentence_categories (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now'))
);

-- 把已经在用的类别和原来预置的四个都注册进来，不然新建的管理表是空的，跟已有句子上显示的
-- 类别标签对不上
INSERT OR IGNORE INTO sentence_categories (name) SELECT DISTINCT category FROM en_sentences WHERE category IS NOT NULL AND TRIM(category) != '';
INSERT OR IGNORE INTO sentence_categories (name) SELECT DISTINCT category FROM jp_sentences WHERE category IS NOT NULL AND TRIM(category) != '';
INSERT OR IGNORE INTO sentence_categories (name) VALUES ('Daily Life'), ('Business'), ('Travel'), ('Academic');

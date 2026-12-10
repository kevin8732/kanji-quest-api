-- 文章"类型"分类管理表：从原来自由文本的 en_articles.genre 里抽出一张独立的分类表，
-- 跟单词分类管理（en_word_categories）一个模式，支持改名/启停用/统计每个分类下多少篇文章。
CREATE TABLE IF NOT EXISTS en_article_genres (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now'))
);

-- 把已经在用的类型和预置的几个常见类型都注册进来，不然新建的管理表是空的，
-- 跟已有文章上显示的分类标签对不上
INSERT OR IGNORE INTO en_article_genres (name) SELECT DISTINCT genre FROM en_articles WHERE genre IS NOT NULL AND TRIM(genre) != '';
INSERT OR IGNORE INTO en_article_genres (name) VALUES ('短篇小说'), ('散文'), ('新闻');

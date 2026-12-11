-- 美文"前台显示"开关：后台关掉后，这篇文章在前台（美文鉴赏/美文听写/首页统计）都不出现。
-- 默认 1，存量文章保持可见，不改变现状。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0045_article_visible.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0045_article_visible.sql
ALTER TABLE en_articles ADD COLUMN visible INTEGER NOT NULL DEFAULT 1;
ALTER TABLE jp_articles ADD COLUMN visible INTEGER NOT NULL DEFAULT 1;

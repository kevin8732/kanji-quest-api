-- 给已经部署过的 users 表补上 disabled 列（学习者账号封禁用）。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0002_users_disabled.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0002_users_disabled.sql
-- 全新环境不需要跑这个文件，schema.sql 里的 CREATE TABLE 已经带上这一列了。
ALTER TABLE users ADD COLUMN disabled INTEGER NOT NULL DEFAULT 0;

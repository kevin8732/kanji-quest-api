-- 给已经部署过的 admin_users 表补上 role/disabled 两列。
-- 本仓库没有迁移 runner，这个文件需要手动执行一次：
--   本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0001_admin_rbac.sql
--   远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0001_admin_rbac.sql
-- 全新环境不需要跑这个文件，schema.sql 里的 CREATE TABLE 已经带上这两列了。
ALTER TABLE admin_users ADD COLUMN role TEXT NOT NULL DEFAULT 'super_admin';
ALTER TABLE admin_users ADD COLUMN disabled INTEGER NOT NULL DEFAULT 0;

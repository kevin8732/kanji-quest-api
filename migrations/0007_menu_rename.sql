-- 侧边栏里"学习者账号"/"管理员管理"是仅有的两个 5 字菜单名，跟其余 2 字/4 字的长短不统一，
-- 改成 4 字对齐一下。schema.sql 的种子数据已经同步改了，这个文件是给已经跑过 0004 的库补一次改名。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0007_menu_rename.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0007_menu_rename.sql

UPDATE menus SET name = '学员账号' WHERE name = '学习者账号' AND type = 'menu';
UPDATE menus SET name = '账号管理' WHERE name = '管理员管理' AND type = 'menu';

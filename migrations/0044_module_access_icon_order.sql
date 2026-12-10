-- 功能开关：后台可以给每个学习模块换图标（存图标库里的 key，见 kanji-quest-vue3 src/utils/moduleIcons.js）
-- 和调整显示顺序（同一语种内按 sort_order 升序，没设置过的按代码默认顺序）
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0044_module_access_icon_order.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0044_module_access_icon_order.sql
ALTER TABLE module_access ADD COLUMN icon TEXT;
ALTER TABLE module_access ADD COLUMN sort_order INTEGER;

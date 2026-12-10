-- 给词根词缀表加一列"使用频率"（高/中/低，AI 预测，字段语义和用法跟听力/口语句子表的
-- frequency 列完全一致）。词根词缀已经涨到 400+ 条，早期批次都是四六级高频词根，越往后
-- 为了凑够编号越来越依赖生僻/专业词根，这一列配合后台新增的"频次"筛选，帮管理员一眼
-- 看出哪些词根是该优先精修的主干词根、哪些是可以放着不管的长尾内容。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0034_root_units_frequency.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0034_root_units_frequency.sql

ALTER TABLE root_units ADD COLUMN frequency TEXT;

-- 语法学习页重新设计：原来每条语法只有一个接续说明 + 单条例句，现在按标准语法讲解结构
-- 补上"使用场景""注意点""多条例句"。不删旧的 example/example_cn/has_audio 列（老数据、
-- 老的单条音频 KV key 都还在用这几列），新列是叠加上去的：
--   scene     TEXT  使用场景说明，纯文本
--   notes     TEXT  注意点，JSON 字符串数组，如 ["...", "..."]
--   examples  TEXT  例句，JSON 数组，每项 {jp, cn}；音频按下标单独生成/存储（grammar-{id}-ex{index}），
--                   跟旧的单条 example 音频（KV key: grammar-{id}）是两套互不影响的 key
--
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0031_grammar_rich_content.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0031_grammar_rich_content.sql

ALTER TABLE grammar_points ADD COLUMN scene TEXT;
ALTER TABLE grammar_points ADD COLUMN notes TEXT;
ALTER TABLE grammar_points ADD COLUMN examples TEXT;

-- 把旧的单条例句搬进新的例句数组里当第一条，不然这次改版一上线、旧的 310 条语法
-- 瞬间就变成"一条例句都没有"
UPDATE grammar_points
SET examples = json_array(json_object('jp', example, 'cn', COALESCE(example_cn, '')))
WHERE examples IS NULL AND example IS NOT NULL AND TRIM(example) != '';

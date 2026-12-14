-- 语法点编号改回原课程（英语的平行世界）的编号：
--   零基础单独编号 G001-G005（不动）；初级/中级/高级连续编号 G01-G160。
-- 0039 导入时把零基础和初级接着编成了 G006…，而且原课程里有几节没导入
-- （G39 前38课总结、G108-G111 从句综合2-5），所以偏移量不是固定的：
--   G006-G043 → G01-G38   （-5）
--   G044-G111 → G40-G107  （-4，跳过原 G39）
--   G112-G160 → 不变      （跳过原 G108-G111）
-- code 只是显示用的标签（排序用 sort_order，关联用 id），改它不影响进度和题目。
-- 先改成 T 前缀的临时值再换回 G，避免逐行更新时撞唯一索引；
-- 只在还是旧编号（G006 存在）时执行，重复跑不会二次偏移。
UPDATE en_grammar_points
SET code = 'T' || printf('%02d', CAST(substr(code, 2) AS INTEGER) - CASE WHEN CAST(substr(code, 2) AS INTEGER) <= 43 THEN 5 ELSE 4 END)
WHERE chapter <> '零基础'
  AND length(code) = 4
  AND CAST(substr(code, 2) AS INTEGER) BETWEEN 6 AND 111
  AND EXISTS (SELECT 1 FROM en_grammar_points WHERE code = 'G006' AND chapter = '初级');

UPDATE en_grammar_points SET code = 'G' || substr(code, 2) WHERE code LIKE 'T%';

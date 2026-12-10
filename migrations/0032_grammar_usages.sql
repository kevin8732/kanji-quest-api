-- 很多语法点本身就有好几种意思差别很大的用法（比如"～に限って"既有"偏偏在…的时候"的讽刺用法，
-- 也有"～に限って～ない：绝不会…"的信任用法），用户整理了一份《文法比較》参考文档，按
-- 核心概念→分用法讲解（各自接续/含义/例句+分析）→总结对比表→记忆技巧→常见错误 这个结构，
-- 比现在的"一条语法只有一个接续+一组例句"深得多。新增三列叠加承载这份深度，不动现有列：
--   usages          TEXT  JSON 数组，每项 {title, setsuzoku, meaning, examples:[{jp,cn,note}]}，
--                         对应文档里的"用法1/用法2..."分块；为空时前端按老的单一接续+例句展示
--   memory_tips     TEXT  JSON 字符串数组，对应"记忆技巧"/"总结与学习建议"
--   common_mistakes TEXT  JSON 数组，每项 {wrong, correct, note}，对应"常见错误与使用注意"
-- usages 非空时，后端把它的全部例句按顺序拍平写进已有的 examples 列（admin 保存时做，不是
-- 运行时现算）——这样例句音频生成（按 examples 数组下标找 KV key）完全不用改，多用法的每一条
-- 例句照样各自有自己的发音
ALTER TABLE grammar_points ADD COLUMN usages TEXT;
ALTER TABLE grammar_points ADD COLUMN memory_tips TEXT;
ALTER TABLE grammar_points ADD COLUMN common_mistakes TEXT;

-- 选择题里出现一模一样的重复选项（题库生成时留下的脏数据）。
-- 412 和 1172 重复的正好是「正确选项」：前端按下标判分，只会把第一个标绿，
-- 用户点中后面那个长得一模一样的选项会被判错，没法解释。
-- 2 和 1403 重复的是干扰项，不影响判分，但四选一实际只有三个不同选项。
-- 一并换成合理的干扰项。

-- 2 | Look! There are three ___ on the farm.  (答案 sheep)
--   第 4 个 sheeps 跟第 1 个重复 → 换成所有格 sheep's
UPDATE en_grammar_questions
SET options = '["sheeps","sheepes","sheep","sheep''s"]'
WHERE id = 2 AND answer = 'sheep';

-- 412 | Which sentence contains an object complement (宾补)?
--   第 4 句跟正确答案重复 → 换成定语从句句，并把解析补到第四句
UPDATE en_grammar_questions
SET options = '["I found the book interesting.","I found the book on the desk.","I found the book, a dictionary, useful.","I found the book that you lost."]',
    explanation = '"interesting" 是形容词，补充说明宾语 the book 的状态，不缩小宾语范围，是宾补。第二句是地点状语，第三句中 a dictionary 是 book 的同位语，第四句 that you lost 是修饰 book 的定语从句。'
WHERE id = 412 AND answer = 'I found the book interesting.';

-- 1172 | The Greens ___ this small town since they moved here twenty years ago.
--   5 个选项里第 5 个跟正确答案第 3 个重复 → 直接删掉，回到四选一
UPDATE en_grammar_questions
SET options = '["have been to","have gone to","have been in","have left"]'
WHERE id = 1172 AND answer = 'have been in';

-- 1403 | What the doctor advised him to do was ______ a complete rest for two weeks.
--   第 4 个 to taking 跟第 1 个重复 → 换成 to take（本题真正的典型干扰项：该省略 to）
--   解析里那句"注意选项中出现了重复的干扰项"是在描述这个数据错误，一并删掉
UPDATE en_grammar_questions
SET options = '["to taking","take","took","to take"]',
    explanation = '主语部分含有实义动词 do（本句为 do），作表语的不定式要省略 to，直接用动词原形 take。to take 保留了 to，不合这条规则；took 是过去式，不能作表语；to taking 结构本身就错，不定式不能用 to doing 形式。'
WHERE id = 1403 AND answer = 'take';

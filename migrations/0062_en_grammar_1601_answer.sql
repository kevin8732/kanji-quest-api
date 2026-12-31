-- 1601 的答案写成 "...so it needs cleaning / needs to be cleaned at once."，斜杠只隔开
-- 句子的后半截，机器分不出该从哪儿断，两种正确写法都会被判错。改成两句完整的。
UPDATE en_grammar_questions
SET answer = 'The floor is dirty, so it needs cleaning at once. / The floor is dirty, so it needs to be cleaned at once.',
    updated_at = datetime('now')
WHERE id = 1601 AND answer = 'The floor is dirty, so it needs cleaning / needs to be cleaned at once.';

-- 清理语法题库里题面本身不成立的题。每条都带旧值做条件，重复执行或题目已被人改过时不生效。

-- 1) 改错题的原句其实没有错 → 改成判断题（答案：对）
UPDATE en_grammar_questions SET type='judge', answer='T', updated_at=datetime('now'),
  explanation='这句是正确的：数词 three 作限定词，beautiful 和 old 作修饰词，pictures 是主体词，语序符合"限定词+修饰词+主体词"。'
WHERE id=58 AND type='correct';
UPDATE en_grammar_questions SET type='judge', answer='T', updated_at=datetime('now') WHERE id IN (508,509,1331) AND type='correct';
UPDATE en_grammar_questions SET type='judge', answer='T', updated_at=datetime('now'),
  explanation='这句是正确的：think 后面是 that 引导的宾语从句，从句的主语又是 what 引导的主语从句（what the boy in blue is wearing），谓语是 looks。that 和 what 各引导一个从句，可以连在一起；这里的 that 也可以省略。'
WHERE id=665 AND type='correct';
UPDATE en_grammar_questions SET type='judge', answer='T', updated_at=datetime('now'),
  explanation='这句是正确的：said 后面省略了引导宾语从句的 that，补全是 She said (that) what the man with glasses drives is a red car。what the man with glasses drives 是主语从句，作 is 的主语。'
WHERE id=669 AND type='correct';

-- 2) 原句本来就成立，但考点可以保留 → 换成真有错误的原句
UPDATE en_grammar_questions SET updated_at=datetime('now'),
  stem='As he is young, he has traveled to more than twenty countries. (提示：用 as 表示"虽然")',
  explanation='as 表示"虽然"时，必须把表语 young 提到句首构成倒装：Young as he is。原句 As he is young 没有倒装，意思变成"因为他年轻"，与后半句矛盾。',
  answer='Young as he is, he has traveled to more than twenty countries.'
WHERE id=1009 AND stem='Although he is young, he has traveled to more than twenty countries.';
UPDATE en_grammar_questions SET updated_at=datetime('now'),
  stem='The manager objected to the new employees to be promoted before finishing their training.',
  explanation='object to 中的 to 是介词，后面要接动名词，不能接不定式。the new employees 是动名词的逻辑主语，用普通格 employees 或所有格 employees'' 都可以，所以改为 the new employees (employees'') being promoted。'
WHERE id=1431 AND type='correct';
UPDATE en_grammar_questions SET updated_at=datetime('now'),
  stem='The photos taken by my father were lost, I miss them.',
  answer='The photos taken by my father were lost, and/so I miss them.',
  explanation='原句有两个谓语动词 were lost 和 miss，V=2，需要 V-1=1 个连接词，但原句只有逗号，一个连接词也没有，所以要补上 and 或 so。taken 是过去分词，属于非谓语，不参与计算。'
WHERE id=646 AND type='correct';

-- 3) 答案是中文译文，译法不唯一没法逐字判 → 改成选择题
UPDATE en_grammar_questions SET type='choice', updated_at=datetime('now'),
  stem='选出最恰当的译文："The girl who is singing in the next room is my sister."',
  options='["那个女孩在隔壁房间唱歌是我的姐姐。","那个在隔壁房间唱歌的女孩是我的姐姐。","我的姐姐是那个女孩在隔壁房间唱歌。","那个女孩是在隔壁房间唱歌的我的姐姐。"]'
WHERE id=556 AND type='correct';
UPDATE en_grammar_questions SET type='choice', updated_at=datetime('now'),
  stem='选出最恰当的译文："I bought a lot of books yesterday."',
  options='["我买了昨天很多书。","我买了很多书昨天。","我昨天买了很多书。","我买了很多昨天的书。"]',
  explanation='时间状语 yesterday 在英文中放句末，翻译成中文时应"往前挪"，放在动词"买了"之前。'
WHERE id=560 AND type='correct';

-- 4) 答案漏写了同样正确的写法
UPDATE en_grammar_questions SET updated_at=datetime('now'),
  answer='She was tired; however, she finished her homework. / She was tired. However, she finished her homework. / She was tired, but she finished her homework.'
WHERE id=449 AND answer='She was tired; however, she finished her homework.';
UPDATE en_grammar_questions SET answer='which / that', updated_at=datetime('now') WHERE id=607 AND answer='which';
UPDATE en_grammar_questions SET answer='who / whom / that (可省略)', updated_at=datetime('now') WHERE id=697 AND answer='who';
UPDATE en_grammar_questions SET answer='that (可省略)', updated_at=datetime('now') WHERE id=1106 AND answer='that';

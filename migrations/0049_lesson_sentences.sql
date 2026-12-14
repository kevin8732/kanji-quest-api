-- 课程句子：老师课文里的句子，跟课程单词（0048）共用同一套"课程 → 课"。一课里同时有单词和句子。
-- 跟单词一样只"引用"句子：只能从听写句子库（en_sentences, mode = 'listen'）里搜索勾选，
-- 课程里不新建句子；库里没有的先去"听写句子"新增。听写进度、口语进度各算各的，都按句子 id。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0049_lesson_sentences.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0049_lesson_sentences.sql

-- sort_order 保留课文里的顺序
CREATE TABLE IF NOT EXISTS en_lesson_sentences (
  lesson_id    INTEGER NOT NULL,
  sentence_id  INTEGER NOT NULL,
  sort_order   INTEGER NOT NULL DEFAULT 0,
  created_at   TEXT DEFAULT (datetime('now')),
  PRIMARY KEY (lesson_id, sentence_id)
);
CREATE INDEX IF NOT EXISTS idx_en_lesson_sentences_sentence ON en_lesson_sentences(sentence_id);

-- 菜单从"课程词表"改名"课程"——一课里现在既有单词也有句子
UPDATE menus SET name = '课程' WHERE path = 'courses';

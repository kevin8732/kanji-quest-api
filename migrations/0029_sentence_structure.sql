-- 听写句子"句子成分"：答对之后额外展示的语法结构拆解（情态动词/主语/谓语/介词短语等），
-- 存成 JSON 数组 [{text,tag}, ...]，跟 en_words.word_forms 是同一个"JSON文本列"的做法。
-- 只给 en_sentences（mode='listen'）用，口语跟读句子不需要。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0029_sentence_structure.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0029_sentence_structure.sql

ALTER TABLE en_sentences ADD COLUMN structure TEXT;

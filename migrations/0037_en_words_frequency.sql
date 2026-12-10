-- 给 en_words 加一个"考试/场景出现频率"字段，跟 root_units.frequency / en_sentences.frequency
-- 是同一套三档（高/中/低）。本次只给"托业"分类的1406个词打标——具体的高/中/低值
-- 由另一批 UPDATE 语句写入，这里只负责加列。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0037_en_words_frequency.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0037_en_words_frequency.sql

ALTER TABLE en_words ADD COLUMN frequency TEXT;

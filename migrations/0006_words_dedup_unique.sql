-- 日语单词表里同一个 word 出现在多个 JLPT 级别表(sheet)里，属于历次导入积累下来的重复数据，
-- 现在把 word 做成唯一：同名的保留"音频最完整、id 最小"的一条，其余删掉，再建唯一索引防止以后再重复。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0006_words_dedup_unique.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0006_words_dedup_unique.sql

DELETE FROM words
WHERE id IN (
  SELECT id FROM (
    SELECT id, ROW_NUMBER() OVER (
      PARTITION BY word ORDER BY (has_audio AND has_example_audio) DESC, id ASC
    ) AS rn
    FROM words
  ) WHERE rn > 1
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_words_word_unique ON words(word);

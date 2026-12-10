-- en_word_progress/en_dict_progress 从一开始就没存"这条记录第一次产生的时间"，前端一直在传
-- firstSeenAt 但被后端 INSERT 语句漏接、直接丢弃了，导致"今天新学 vs 复习"的当日统计算不准。
ALTER TABLE en_word_progress ADD COLUMN first_seen_at INTEGER DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN first_seen_at INTEGER DEFAULT 0;

-- 老数据回填一个"过去"的时间——不需要精确，只要不是"今天"就行，因为这些记录既然已经有进度，
-- 肯定不是今天才第一次见
UPDATE en_word_progress SET first_seen_at = strftime('%s', updated_at) * 1000 WHERE first_seen_at = 0;
UPDATE en_dict_progress SET first_seen_at = strftime('%s', updated_at) * 1000 WHERE first_seen_at = 0;

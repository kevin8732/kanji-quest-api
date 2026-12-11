-- 单词拼写 / 英语语法进度：跟 0046（听写句子）同样的三个字段——
-- day_start_at / day_start_stability：当天第一次作答前的稳定性快照，"快掌握 +N"只数今天才升进快掌握的
-- last_practiced_at：最近一次摸过（含提前练/自由练习答对），跨设备算"今天练过"
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0047_word_grammar_progress_day_start.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0047_word_grammar_progress_day_start.sql
ALTER TABLE en_word_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_word_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
ALTER TABLE en_word_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_grammar_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_grammar_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
ALTER TABLE en_grammar_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;

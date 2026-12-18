-- 同一天重复作答把难度刷上去的修复（2026-12-18）
--
-- 背景：答题页在答错时会把词/句塞回本次队列再考一遍（EnglishWordsView 的 requeueIfWrong，
-- 听写/口语/语法同理），而前端每一次作答都当成一次完整的 FSRS 复习写进度。FSRS 的前提是
-- 一张卡一天最多评一次分，于是同一个会话里错一次的净效果是：答错把难度 +1.5、稳定性打到
-- 地板，马上重答对又不触发"隔天答对才回落"的难度修正。攒几轮下来难度逼近 10、稳定性钉在
-- 0.001 天，这时候答对一次稳定性只从 0.001 涨到 0.018，等于没涨——"每天都在练、累计复习
-- 涨到几十次、永远掌握不了"。线上实测：单词 2017 条里 264 条复习过 5 次以上但稳定性不到
-- 半天，单句最高 reps 103。
--
-- 前端已改成"一天只记一次复习"（src/utils/srs.js 的 srsRecordAttempt），这条迁移只负责把
-- 已经被刷高的存量难度压回来。
--
-- 只动 difficulty，不动 stability/due_at/reps：
--   · 被刷高的是 difficulty，稳定性接近 0 只是它的后果——难度正常之后一两次复习就会自己涨
--     回来（模拟：难度压到 6 之后，按"每 4 次错 1 次"的节奏，从 11 次复习降到 7 次）。
--     凭空把 stability 抬上去等于替用户伪造"已经记住了 N 天"，没有依据。
--   · due_at 不动，避免一次性把几百个词冲进今天的复习队列。
--   · reps 是历史计数，真实值已经无法还原，保持原样（往后不会再虚涨）。
-- 压到 6 而不是 0052 用的 5：这些确实是答错过的难词，给一个略高于中间值的起点，比一刀切
-- 回中间值保守。difficulty 本来就 <=6 的不碰。
--
-- client_updated_at +1ms 让各设备下次同步时以服务器这份为准（不跨天，不影响"今天练过"判断）。
--
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0054_repair_same_day_difficulty_inflation.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0054_repair_same_day_difficulty_inflation.sql

UPDATE en_word_progress    SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;
UPDATE en_dict_progress    SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;
UPDATE en_speak_progress   SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;
UPDATE en_grammar_progress SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;
UPDATE root_word_progress  SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;
UPDATE grammar_progress    SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;
UPDATE jp_speak_progress   SET difficulty = 6, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE reps >= 5 AND stability < 14 AND difficulty > 6;

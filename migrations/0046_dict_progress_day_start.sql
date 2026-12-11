-- 听写句子"今天才升进快掌握"的判断需要当天第一次作答前的稳定性快照（前端 srs.js 的
-- dayStartAt/dayStartStability），要跟着进度一起跨设备同步，不然换台设备"快掌握 +N"就对不上
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0046_dict_progress_day_start.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0046_dict_progress_day_start.sql
ALTER TABLE en_dict_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
-- 最近一次"摸过"的时间（含提前练答对这种不改进度的作答）——"今天可学/今天练了 N 句"靠它，
-- 以前只存本机，换台设备就当没练过
ALTER TABLE en_dict_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;

-- 让所有 FSRS 进度表都能完整同步一条记录：以前各表缺的字段在跨设备同步时会丢——
--   wrong_count  ↔ 前端 lapses（答错总次数；以前 PUT 只认老字段名 wrongCount，FSRS 客户端从不设，
--                  永远写 0。英语语法"薄弱点"的正确率靠它算，换设备后都变成 100%）
--   mastered_at  ↔ masteredAt（"掌握于"、词根今日计划"今天刚掌握"判断要用）
--   day_start_at / day_start_stability / last_practiced_at（"快掌握 +N"、"今天练过"跨设备判断）
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0051_progress_sync_full_fields.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0051_progress_sync_full_fields.sql
ALTER TABLE en_word_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;

ALTER TABLE en_grammar_progress ADD COLUMN wrong_count INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_grammar_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;

ALTER TABLE en_speak_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;

ALTER TABLE jp_speak_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;

ALTER TABLE grammar_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;

ALTER TABLE root_word_progress ADD COLUMN mastered_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE root_word_progress ADD COLUMN day_start_at INTEGER NOT NULL DEFAULT 0;
ALTER TABLE root_word_progress ADD COLUMN day_start_stability REAL NOT NULL DEFAULT 0;
ALTER TABLE root_word_progress ADD COLUMN last_practiced_at INTEGER NOT NULL DEFAULT 0;

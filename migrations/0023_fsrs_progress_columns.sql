-- 前端把间隔重复算法核心换成 FSRS，5 张进度表都要能收新字段（老字段全部保留，过渡期新老
-- 前端都可能在跑）。en_speak_progress/jp_speak_progress/grammar_progress 这三张顺带补上
-- first_seen_at——上次加这一列时（en_word_progress/en_dict_progress）漏了这三张。

ALTER TABLE en_word_progress ADD COLUMN stability REAL DEFAULT 0;
ALTER TABLE en_word_progress ADD COLUMN difficulty REAL DEFAULT 0;
ALTER TABLE en_word_progress ADD COLUMN reps INTEGER DEFAULT 0;
ALTER TABLE en_word_progress ADD COLUMN fsrs_state INTEGER DEFAULT 0;
ALTER TABLE en_word_progress ADD COLUMN last_review INTEGER DEFAULT 0;

ALTER TABLE en_dict_progress ADD COLUMN stability REAL DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN difficulty REAL DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN reps INTEGER DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN fsrs_state INTEGER DEFAULT 0;
ALTER TABLE en_dict_progress ADD COLUMN last_review INTEGER DEFAULT 0;

ALTER TABLE en_speak_progress ADD COLUMN first_seen_at INTEGER DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN stability REAL DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN difficulty REAL DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN reps INTEGER DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN fsrs_state INTEGER DEFAULT 0;
ALTER TABLE en_speak_progress ADD COLUMN last_review INTEGER DEFAULT 0;

ALTER TABLE jp_speak_progress ADD COLUMN first_seen_at INTEGER DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN stability REAL DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN difficulty REAL DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN reps INTEGER DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN fsrs_state INTEGER DEFAULT 0;
ALTER TABLE jp_speak_progress ADD COLUMN last_review INTEGER DEFAULT 0;

ALTER TABLE grammar_progress ADD COLUMN first_seen_at INTEGER DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN stability REAL DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN difficulty REAL DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN reps INTEGER DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN fsrs_state INTEGER DEFAULT 0;
ALTER TABLE grammar_progress ADD COLUMN last_review INTEGER DEFAULT 0;

-- 老数据回填 first_seen_at（三张新补的表），逻辑跟上次 en_word_progress/en_dict_progress 一样：
-- 不需要精确，只要不是"今天"就行
UPDATE en_speak_progress SET first_seen_at = strftime('%s', updated_at) * 1000 WHERE first_seen_at = 0;
UPDATE jp_speak_progress SET first_seen_at = strftime('%s', updated_at) * 1000 WHERE first_seen_at = 0;
UPDATE grammar_progress SET first_seen_at = strftime('%s', updated_at) * 1000 WHERE first_seen_at = 0;

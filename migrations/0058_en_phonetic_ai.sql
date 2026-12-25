-- 英语音标：AI 自动判定录音 + AI 生成内容自动上架（2026-12-24）
--
-- 为什么是"AI 判对、拿不准交给人"而不是"AI 全判"：
-- 实测 Workers AI 的两个 whisper 模型（large-v3-turbo 和 openai/whisper）各自独立地
-- 把标准录音的 luck 听成 look——而 /ʌ/ 和 /ʊ/ 正是本模块要教的最小音对之一。也就是说
-- ASR 在"读错了"这个方向上会冤枉读对的学生，而且两个模型都错，没法靠互相印证救回来。
-- 但反方向是可靠的：ASR 听出的就是目标词时，学生确实读对了（80 个训练词清音实测 80/80）。
-- 所以规则是不对称的：听出目标词 → 自动判对放行；听出别的 → 不下结论，进人工队列。

ALTER TABLE en_phonetic_recordings ADD COLUMN ai_text TEXT;           -- ASR 转写出来的原文
ALTER TABLE en_phonetic_recordings ADD COLUMN ai_verdict TEXT;        -- right = AI 确认读对；unsure = AI 拿不准
ALTER TABLE en_phonetic_recordings ADD COLUMN ai_model TEXT;          -- 用的哪个模型，换模型后好回溯
ALTER TABLE en_phonetic_recordings ADD COLUMN ai_at INTEGER;          -- AI 判定时间
ALTER TABLE en_phonetic_recordings ADD COLUMN ai_guess_phoneme TEXT;  -- AI 猜的"读错的那个音"（听成已知音对伙伴时才有）
ALTER TABLE en_phonetic_recordings ADD COLUMN ai_guess_as TEXT;       -- AI 猜的"读成了什么音"

-- status 从此有三种：auto（AI 判对，不用人看）/ pending（AI 拿不准，等人工）/ done（人工复核完）
CREATE INDEX IF NOT EXISTS idx_en_ph_rec_status_created ON en_phonetic_recordings (status, created_at);
CREATE INDEX IF NOT EXISTS idx_en_ph_rec_user ON en_phonetic_recordings (user_id, created_at);

-- 学员列表要按 user 聚合进度，补个索引
CREATE INDEX IF NOT EXISTS idx_en_ph_prog_user ON en_phonetic_progress (user_id);
CREATE INDEX IF NOT EXISTS idx_en_ph_diag_user_created ON en_phonetic_diag (user_id, created_at);

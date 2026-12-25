-- 音标录音改成全自动判定，不再需要人工复核（2026-12-24，用户："口语练习就能直接 AI 判断了，
-- 为什么这里需要人工呢？不需要人工哦！"）
--
-- 之前留人工的理由站不住：那是拿"最小音对"那组词的 ASR 失败率（91 个里 5 个，
-- luck 被听成 look）推出来的，但音对那组只用在 R4 听辨选择题上，根本不走录音。
-- 录音只用训练词，训练词 80 个清音实测 ASR 80/80 全对。
--
-- 改成双模型交叉验证，全程不需要人：
--   任一模型听出目标词        → 判对（auto / right）
--   两个模型听到同一个别的词  → 判错（auto / wrong），并指出哪个音读成了什么
--   两个模型互相不一致        → 不下结论（unclear），让学员重读一遍
--
-- status 取值从此是：auto（判完）/ unclear（没听清，请重读）/ done（人工覆盖过，保留但不再要求）

ALTER TABLE en_phonetic_recordings ADD COLUMN ai_text2 TEXT;   -- 第二个模型听到的

-- 存量 pending 的记录：以前是"等人工"，现在没有人工了，统一标成"没听清、请重读"，
-- 让学员知道该怎么办，而不是无限期挂着
UPDATE en_phonetic_recordings SET status = 'unclear', ai_verdict = COALESCE(ai_verdict, 'unclear')
WHERE status = 'pending';

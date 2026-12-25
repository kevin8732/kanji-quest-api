-- 修三条音标数据错误（2026-12-24，线上出题暴露 + 新加的题面校验查出来的）
--
-- 1) /ʊr/ 的 confuse_with 里登记了它自己 ["ʊr","ɔː"]。R1 出题时干扰项直接取 confuse_with
--    指向的音标，结果同一个 /ʊr/ 被放进选项两次，两个选项的例词都是 tour，点哪个都判对。
--    改成 ["ʊ","ɜːr"]：/tʊr/ 听成 /tʊ/（丢掉卷舌的 r）和听成 /ɜːr/ 才是真实会犯的错。
-- 2) /j/ 的 confuse_with 指向 "i"，而 /i/ 不在这 49 个符号里（48 个 + /ər/），
--    map 查不到就静默丢掉这个干扰项，降级成随便补一个。改成 /dʒ/：
--    yes /jes/ 读成 /dʒes/ 是中文母语者的典型错误。
--
-- 出题那一侧也修了（makeR1 现在会排除"干扰项是自己"和"干扰项的例词含有目标音"），
-- 两边都修：数据错了出题逻辑要兜住，出题逻辑的约束也不该指望数据永远干净。

UPDATE en_phonemes SET confuse_with = '["ʊ","ɜːr"]', updated_at = strftime('%s','now') * 1000
WHERE symbol = 'ʊr';

UPDATE en_phonemes SET confuse_with = '["dʒ"]', updated_at = strftime('%s','now') * 1000
WHERE symbol = 'j';

-- 3) /v/ 的例词 very 音标写成 /ˈveri/，词尾用了 i——不在这 49 个符号里（48 + /ər/）。
--    音标例词这一批内容从来没跑过训练词那套机器质检，所以漏了。改成 /ˈverɪ/，
--    跟当初 lonely 改成 /ˈloʊnlɪ/ 是同一个处理。
--    现在 e2e/modules/phonetic.cjs 每跑一次都会把 49 个音标的例词全切一遍音素，
--    再有这种符号就会当场挂掉，不会再漏到线上。
UPDATE en_phonemes
SET examples = replace(examples, '"ipa": "ˈveri"', '"ipa": "ˈverɪ"'),
    updated_at = strftime('%s','now') * 1000
WHERE symbol = 'v';

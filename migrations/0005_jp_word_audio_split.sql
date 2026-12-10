-- 日语单词的"单词音频"和"例句音频"分开跟踪，不再用一个 has_audio 笼统代表两者都好了——
-- 以前例句 TTS 失败会被静默跳过，has_audio 却照样置 1，导致管理后台显示"已生成"但例句
-- 播放键其实是空的。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0005_jp_word_audio_split.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0005_jp_word_audio_split.sql
-- 全新环境不需要跑这个文件，schema.sql 已经带上了这一列。

ALTER TABLE words ADD COLUMN has_example_audio INTEGER DEFAULT 0;

-- 回填：没有例句的词不需要例句音频，直接算完整；有例句的词历史上没法从这里区分当时是否
-- 完整生成，按 has_audio 的老值做一次尽量合理的近似——真出现历史遗留的半成品，用后台新加的
-- "音频缺失"筛选把它们挑出来，点"重新生成"补一次就好了
UPDATE words SET has_example_audio = CASE
  WHEN example IS NULL OR TRIM(example) = '' THEN 1
  ELSE has_audio
END;

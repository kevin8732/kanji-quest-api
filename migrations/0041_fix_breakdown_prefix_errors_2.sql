-- 0035 之后又发现的 3 条同类"breakdown 前缀同化拼写对不上实际单词"问题，用户亲自在
-- 词根测验页截图发现的（appear 写成 "ad + pear"，但 appear 实际拼写是 ap-pear，
-- ad 在 p 前同化成了 ap）。全量重新扫了一遍 0035 那次脚本用的同化规律表（当时没覆盖
-- ad→ap、inter→intel、ad→a 这几种变体），只命中这 3 条，其余全库数据是干净的。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0041_fix_breakdown_prefix_errors_2.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0041_fix_breakdown_prefix_errors_2.sql
-- （这 3 条已经在生产环境里手动执行过了，这个文件只是补记录，保证 migrations 目录和
-- 生产数据保持一致，之后谁想从头建一份干净的库也能复现出同样的结果）

UPDATE root_words SET breakdown = 'ap (=ad 朝/向) + pear (=par 出现) → 显现出来' WHERE id = 798;
UPDATE root_words SET breakdown = 'intel (在中间) + lect (选/读) + ual (形容词) → 有选择阅读能力的' WHERE id = 188;
UPDATE root_words SET breakdown = 'a + vail (有用) → 起到作用' WHERE id = 397;

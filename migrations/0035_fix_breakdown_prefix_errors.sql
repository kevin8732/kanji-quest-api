-- 修复词根拆解（breakdown）里的拉丁语前缀同化错误——比如 "aspect" 实际拼写是
-- a+spect（ad- 在 sp 前同化脱落了 d），但之前写成了 "ad (朝向) + spect"，letter 对不上，
-- 容易让学生按着"ad"去数字母却发现单词里根本没有 d。这次是靠脚本全量扫描
-- "breakdown 第一个词素 vs 单词实际开头字母" 对不上的情况筛出来的，手动过滤掉了
-- "economical ← economy + ical" 这种合理的"基础词+后缀"写法（后缀构词导致词尾变化
-- 很正常，不是错误），只保留真正的前缀同化拼写错误。
-- 另外 -ambi- 词根第8个词 "ambuscade" 的词源整个编错了（ambuscade 实际来自
-- "bosco/boscage 树林"，跟 ambi- 毫无关系，是我当时编错的词源联想），直接换成
-- 真正属于 ambi- 词族的 "ambivert"（ambi 两者 + vert 转向 → 内外向混合型人格）。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0035_fix_breakdown_prefix_errors.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0035_fix_breakdown_prefix_errors.sql

UPDATE root_words SET breakdown = 'a (朝向) + spect (看) → 朝向某个方向的视角层面' WHERE id = 308;
UPDATE root_words SET breakdown = 'os (向外) + tens (伸展) + ible → 表面伸出来给人看的' WHERE id = 325;
UPDATE root_words SET breakdown = 'as (朝向) + sess (坐/评定税收原指坐在旁边审评) → 评估' WHERE id = 441;
UPDATE root_words SET breakdown = 'a (向) + string (收紧) + ent → 收敛紧缩的' WHERE id = 478;
UPDATE root_words SET breakdown = 'dif (不) + fid (信任) → 没有自信的' WHERE id = 504;
UPDATE root_words SET breakdown = 'dif (向四面八方) + fuse (流淌) → 四处扩散弥漫' WHERE id = 638;
UPDATE root_words SET breakdown = 'tra (跨越) + ject (投掷) + ory → 抛射出去的运动轨迹' WHERE id = 670;
UPDATE root_words SET breakdown = 'il (在内) + lus (戏弄/玩耍) + ion → 脑海里被戏弄出的假象' WHERE id = 685;
UPDATE root_words SET breakdown = 'al (向) + lud (玩耍/戏指) + e → 间接戏言提及' WHERE id = 688;
UPDATE root_words SET breakdown = 'sum (隐秘) + mon (提醒/召唤) → 悄悄命令出席' WHERE id = 737;
UPDATE root_words SET breakdown = 'naus (船) + ia (病) → 晕船引起恶心想吐' WHERE id = 753;
UPDATE root_words SET breakdown = 'an (向) + nounc (宣告) + e → 向大家正式宣告' WHERE id = 764;
UPDATE root_words SET breakdown = 'ap (向) + prov (检验合格) + e → 检验合格同意批准' WHERE id = 865;
UPDATE root_words SET breakdown = 'as (向) + sign (标记/指定) → 指定任务' WHERE id = 930;
UPDATE root_words SET breakdown = 'at (向/归为) + tribut (给予) + e → 把原因归给……' WHERE id = 1001;
UPDATE root_words SET breakdown = 'a (向) + ver (真实) → 断言确信为真' WHERE id = 1072;
UPDATE root_words SET breakdown = 'a (向) + vow (发誓) → 公开发誓承认' WHERE id = 1123;
UPDATE root_words SET breakdown = 'ab (使) + brev (短) + iate → 使变短缩写' WHERE id = 1178;
UPDATE root_words SET breakdown = 'suc (在下面) + ceed (走) → 紧随其后走下去/成功继承' WHERE id = 1205;
UPDATE root_words SET breakdown = 'ac (向) + claim (大声欢呼) → 喝彩表彰' WHERE id = 1223;
UPDATE root_words SET breakdown = 'ac (增加) + cret (增长) + ion → 积聚累积物' WHERE id = 1244;
UPDATE root_words SET breakdown = 'ac (向) + cur (精心照顾) + ate → 经过精心校对精确无误的' WHERE id = 1248;
UPDATE root_words SET breakdown = 'so (暂短) + journ (=diurn 日子) → 短暂逗留停留' WHERE id = 1293;
UPDATE root_words SET breakdown = 'al (向) + liter (字母) + ation → 头韵/首字母重复' WHERE id = 1370;
UPDATE root_words SET breakdown = 'pel (彻底) + luc (光) + id → 极其清澈透明的' WHERE id = 1378;
UPDATE root_words SET breakdown = 'ep (在……之上) + onym (名字) → 衍生出地名事物名的人名' WHERE id = 1541;
UPDATE root_words SET breakdown = 'at (向) + test (见证) → 公开证明属实' WHERE id = 1620;
UPDATE root_words SET breakdown = 'suc (在下面) + cumb (躺卧) → 倒下屈服' WHERE id = 2080;
UPDATE root_words SET breakdown = 'an (向) + null (无效) → 使归于无效' WHERE id = 2175;
UPDATE root_words SET breakdown = 'suc (在下方) + cuss (震动) → 从下方猛烈摇晃' WHERE id = 2502;
UPDATE root_words SET breakdown = 'sug (在下面) + gest (携带/提出) → 悄悄把想法带出来提出' WHERE id = 2513;
UPDATE root_words SET breakdown = 'sup (在下面) + press (压) → 从下面压制住' WHERE id = 2861;
UPDATE root_words SET breakdown = 'cat (向下/彻底) + egory (宣称/分类) → 彻底清晰划分出的类别' WHERE id = 3246;
UPDATE root_words SET breakdown = 'ant (对抗) + agon (斗争) + ist → 与主角对抗斗争的人' WHERE id = 3297;
UPDATE root_words SET breakdown = 'extro (向外) + vert (转向) → 精力向外部世界释放的人' WHERE id = 3137;

-- ambuscade 的词源整个编错了，换成真正属于 ambi- 词族的 ambivert
UPDATE root_words SET
  word = 'ambivert',
  phonetic = '/ˈæmbivɜːrt/',
  breakdown = 'ambi (两者) + vert (转向) → 性格两头都转向的人',
  pos = 'n.',
  meaning_cn = '内外向混合型人格的人',
  example_en = 'As an ambivert, she enjoys both quiet nights and lively parties.',
  example_cn = '作为一个内外向混合型的人，她既喜欢安静的夜晚也喜欢热闹的派对。'
WHERE id = 3334;

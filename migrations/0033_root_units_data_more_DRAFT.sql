-- 词根词缀新一批数据的暂存文件——用户正在从一份 Notion 参考文档（比原来那份42单元的
-- PDF 覆盖范围更大，单元编号能到 082+）里取词根内容，直接让 AI 按下面这个模板生成
-- INSERT 语句贴进来，攒够一批再一次性跑 migration（本地 --local 跑完确认没问题，
-- 再 --remote 跑一次写生产库），不是每条都单独执行。
--
-- 本次会话已经直接把 28 个词根单元写进了 root_units（sort_order 1~28，来自旧版42
-- 单元 PDF），这批新内容的 sort_order 直接用 Notion 文档自己的单元编号（比如"082."
-- 就用 82），不用跟旧的 1~28 保持连续——sort_order 允许有空洞，排序不受影响。
--
-- 字符串里的单引号要转义成两个单引号（'t → ''t），不然 SQL 直接报错。
-- root_id 一律用子查询 (SELECT id FROM root_units WHERE root = '...')，不要猜自增 id。

-- ============ 示例：082. -pel-/-puls-（推/驱使/冲动）============
-- INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
-- VALUES ('-pel-/-puls-', '推/驱使/冲动', '记忆小提示整段文字，最后一句速记韵句', 82);
--
-- INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
-- VALUES
--   ((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 1, 'compel', '/kəmˈpel/', 'com（共同/强力）+ pel（推/驱使）→ 强力推进', 'v.', '强迫；迫使', '六级/雅思', 'Bad weather compelled us to stay indoors.', '恶劣的天气迫使我们待在室内。', 0, 0),
--   ((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 2, 'impulse', '/ˈɪmpʌls/', 'im（向内）+ puls（推/冲动）+ e → 内心受到推动', 'n.', '冲动；脉冲；推动力', '高考/托业', 'He bought the watch on impulse.', '他一时冲动买了那块手表。', 0, 0);

-- ============ 把 AI 生成的新单元 SQL 依次贴在下面 ============
-- ========================================================
-- Batch 1: Roots 029 to 038 —— 已于 2026-11-02 执行到生产库（id 29~34 新建，
-- 1/11/13/27 合并追加新词），下面这批内容不要重复执行；新的一批从文件末尾往下接着写
-- ========================================================

-- --------------------------------------------------------
-- 029. -vis-/-vid- (看/看见/看顾)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-vis-/-vid-', '看/看见/看顾', 'vid/vis 看见看顾明，拜访可见提供清，证据修改主管在，设想即兴远见明。', 29);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 1, 'visit', '/ˈvɪzɪt/', 'vis（看）+ it（走）→ 边走边看 / 拜访', 'v./n.', '拜访；参观', '初中/托业', 'We plan to visit the museum this weekend.', '我们计划这周末去参观博物馆。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 2, 'visible', '/ˈvɪzəbl/', 'vis（看）+ ible（可……的）→ 看得见的可视的', 'adj.', '看得见的；明显的', '高考/托业', 'The stars are clearly visible tonight.', '今晚的星星清晰可见。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 3, 'provide', '/prəˈvaɪd/', 'pro（向前）+ vid（看）+ e → 提前向前看顾/准备', 'v.', '提供；准备；供应', '四级/托业', 'The hotel provides free breakfast.', '这家酒店提供免费早餐。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 4, 'evidence', '/ˈevɪdəns/', 'e（向外）+ vid（看）+ ence（名词）→ 拿出来给人看的东西', 'n.', '证据；证明', '六级/托业', 'There is no evidence to support this claim.', '没有证据支持这一说法。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 5, 'revise', '/rɪˈvaɪz/', 're（重新）+ vis（看）+ e → 重新看一遍以修改', 'v.', '复习；修改；修正', '四级/托业', 'You should revise your essay before submitting it.', '你应该在提交论文前修改一下。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 6, 'supervisor', '/ˈsuːpərvaɪzər/', 'super（在上面）+ vis（看）+ or（人）→ 在上面监视/看着的人', 'n.', '监督人；主管；导师', '雅思/托业', 'Report the issue to your immediate supervisor.', '把这个问题向你的直接主管汇报。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 7, 'envisage', '/ɪnˈvɪzɪdʒ/', 'en（使）+ vis（看）+ age → 使能看到未来画面', 'v.', '设想；展望；面对', '雅思/GRE', 'We envisage a future with zero carbon emissions.', '我们展望一个零碳排放的未来。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 8, 'improvise', '/ˈɪmprəvaɪz/', 'im（不）+ pro（预先）+ vis（看）+ e → 没有预先看过就做', 'v.', '即兴创作；临时凑合', 'GRE/托业', 'The speaker forgot his notes and had to improvise.', '演讲者忘了带讲稿，只好即兴发挥。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 9, 'provident', '/ˈprɑːvɪdənt/', 'pro（向前）+ vid（看）+ ent（形容词）→ 能向前看的', 'adj.', '有远见的；节俭的', 'GRE', 'It is provident to save money for rainy days.', '未雨绸缪、存钱以备不时之需是很有远见的。', 0, 0);

-- --------------------------------------------------------
-- 030. -audi-/-audit- (听/倾听)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-audi-/-audit-', '听/倾听', 'audi/audit 倾听声音明，观众礼堂审计清，可听试听音频在，听觉不闻记分明。', 30);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 1, 'audience', '/ˈɔːdiəns/', 'audi（听）+ ence（名词人/群体）→ 前来倾听的人群', 'n.', '观众；听众', '初中/托业', 'The audience applauded enthusiastically.', '听众们热烈鼓掌。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 2, 'auditorium', '/ˌɔːdɪˈtɔːriəm/', 'audit（听）+ orium（场所后缀）→ 专门听报告或音乐的场所', 'n.', '礼堂；大讲堂；观众席', '四级/托业', 'The lecture will be held in the main auditorium.', '讲座将在主礼堂举行。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 3, 'auditor', '/ˈɔːdɪtər/', 'audit（听/审查）+ or（人）→ 听取汇报并审查财务的人', 'n.', '审计员；稽核员；旁听生', '六级/托业', 'External auditors were called in to examine the accounts.', '外部审计员被请来检查账目。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 4, 'audible', '/ˈɔːdəbl/', 'audi（听）+ ble（能……的）→ 能被听见的声音', 'adj.', '听得见的', '六级/雅思', 'Her voice was barely audible above the noise.', '在噪音中几乎听不到她的声音。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 5, 'audition', '/ɔːˈdɪʃn/', 'audit（听）+ ion（名词）→ 现场听其声音或表演以决定录取', 'n./v.', '试听；试演；面试', '雅思/托业', 'She had an audition for a role in the play.', '她参加了剧本角色的试演。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 6, 'audio', '/ˈɔːdioʊ/', 'audi（听）+ o（名词）→ 与声音相关的信号', 'adj./n.', '声音的；音频的；音频', '初中/托业', 'The video quality is good, but the audio is poor.', '视频画质很好，但音频很差。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 7, 'auditory', '/ˈɔːdətɔːri/', 'audi（听）+ tory（形容词）→ 属于听觉器官的', 'adj.', '听觉的', '雅思/GRE', 'The brain processes auditory information rapidly.', '大脑能迅速处理听觉信息。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 8, 'inaudible', '/ɪnˈɔːdəbl/', 'in（不）+ audi（听）+ ble（能）→ 听不到的', 'adj.', '听不见的；不可闻的', 'GRE', 'He whispered something inaudible to his colleague.', '他向同事低声说了些听不清的话。', 0, 0);

-- --------------------------------------------------------
-- 031. -voc-/-vok- → 跟已有的 id=1 "-voc-"（喊叫）是同一个词根家族，8个新词里
-- vocabulary/evoke/advocate/provoke/vocation/revoke 这6个在 id=1 下已经有了，
-- 不新建 root_units 行，只把剩下2个真正没有的新词接到 id=1 后面（sort_order 9起）
-- --------------------------------------------------------
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-voc-'), 9, 'evacuate', '/ɪˈvækjueɪt/', 'e (向外) + vacu (空) + ate → 空出场地撤离 (此处辅助词根)', 'v.', '撤离；疏散', '雅思/托业', 'Residents were ordered to evacuate immediately.', '居民被下令立即撤离。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 10, 'equivocal', '/ɪˈkwɪvəkl/', 'equi (平等/相同) + voc (声音) + al → 两种声音/含义一样重导致模棱两可', 'adj.', '模棱两可的；含糊的', 'GRE', 'His answer was equivocal and left everyone confused.', '他的回答模棱两可，让大家都很困惑。', 0, 0);

-- --------------------------------------------------------
-- 032. -cred- → 跟已有的 id=11 "-cred-" 字符串完全一样，直接插入会撞唯一索引报错。
-- 8个新词里 credit/credible/incredible/discredit 这4个已经有了，credentials跟已有的
-- credential只是单复数几乎同一个词，也跳过；真正新增的是 creed/credulity/incredulous
-- （credulity是名词、incredulous是形容词，跟已有的credulous形容词不完全重复，值得留）
-- --------------------------------------------------------
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-cred-'), 8, 'creed', '/kriːd/', 'cred (相信) → 内心坚定相信的信条', 'n.', '信条；教义；宗旨', '考研/雅思', 'People of all races and creeds were united.', '各种族和不同信仰信条的人们团结在一起。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 9, 'credulity', '/krəˈduːləti/', 'cred (容易相信) + ulity → 轻信的性格倾向', 'n.', '轻信；易受骗', 'GRE', 'Scammers rely on the credulity of naive victims.', '诈骗犯依赖受害者的轻信。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 10, 'incredulous', '/ɪnˈkredʒələs/', 'in (不) + cred (相信) + ulous → 充满不信任感觉的', 'adj.', '怀疑的；不轻信的', 'GRE', 'He gave me an incredulous look when I told him the story.', '当我讲完那个故事时，他给了我一个怀疑的眼神。', 0, 0);

-- --------------------------------------------------------
-- 033. -cur-/-curs-/-cour- (跑/流动/发生)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-cur-/-curs-/-cour-', '跑/流动/发生', 'cur/curs 奔跑流动明，流利货币过程清，发生游览草率在，先驱出现记分明。', 33);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 1, 'current', '/ˈkɜːrənt/', 'cur (流动/跑) + ent (形容词/名词) → 正在流动中的', 'adj./n.', '当前的；流动的；水流/气流/电流', '初中/托业', 'Swimmers should beware of strong ocean currents.', '游泳者应警惕强劲的海流。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 2, 'currency', '/ˈkɜːrənsi/', 'cur (流动) + ency (名词) → 在市场上流动的货币', 'n.', '货币；流通；通用', '高考/托业', 'You can exchange foreign currency at the airport.', '你可以在机场兑换外币。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 3, 'course', '/kɔːrs/', 'cour (跑) + se → 奔跑的路线 / 进程', 'n.', '课程；过程；航向；路线', '初中/托业', 'The river changes its course over time.', '随着时间的推移，河流改变了航道过程。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 4, 'occur', '/əˈkɜːr/', 'oc (=ob 冲着) + cur (跑) → 冲着事情跑过来发生', 'v.', '发生；出现；存在', '四级/托业', 'The accident occurred late last night.', '事故发生在昨晚深夜。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 5, 'excursion', '/ɪkˈskɜːrʒn/', 'ex (向外) + curs (跑) + ion (名词) → 往外跑去玩', 'n.', '远足；短途旅行', '六级/雅思', 'They went on a day excursion to the countryside.', '他们去乡下进行了为期一天的短途旅行。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 6, 'cursory', '/ˈkɜːrsəri/', 'curs (跑) + ory (形容词) → 跑着看过去的 / 仓促粗略的', 'adj.', '粗略的；仓促的；草率的', 'GRE', 'He took a cursory glance at the report.', '他粗略地扫了一眼报告。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 7, 'precursor', '/priːˈkɜːrsər/', 'pre (预先) + curs (跑) + or (人/物) → 跑在前面的先驱', 'n.', '先驱；前身；先兆', 'GRE', 'The invention of printing was a precursor to modern mass media.', '印刷术的发明是现代大众传播媒介的先驱前身。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-cur-/-curs-/-cour-'), 8, 'concur', '/kənˈkɜːr/', 'con (共同) + cur (跑) → 跑到同一个观点上', 'v.', '同意；一致；同时发生', '雅思/GRE', 'Historians concur that the treaty was a mistake.', '历史学家一致同意这项条约是个错误。', 0, 0);

-- --------------------------------------------------------
-- 034. -ped-/-pod- → 跟已有的 id=13 "-ped-"（脚/足）是同一个词根家族，8个新词里
-- pedestrian/expedition/impediment/pedal/impede 这5个已经有了，真正新增的是
-- tripod/expedite/expeditious
-- --------------------------------------------------------
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-ped-'), 9, 'tripod', '/ˈtraɪpɑːd/', 'tri (三) + pod (脚) → 三条腿脚的支架', 'n.', '三脚架', '高考/托业', 'The photographer set up his camera on a tripod.', '摄影师将相机安装在三脚架上。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 10, 'expedite', '/ˈekspədaɪt/', 'ex (向外/拔出) + ped (脚) + ite (动词) → 把受绊的脚拔出来加速', 'v.', '加快；促进；迅速处理', 'GRE/托业', 'We can expedite the delivery process for an extra fee.', '我们可以付费加快配送流程。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 11, 'expeditious', '/ˌekspəˈdɪʃəs/', 'ex (向外) + ped (脚) + itious (形容词) → 脚步飞快的', 'adj.', '迅速的；敏捷的；高效的', 'GRE', 'They promised an expeditious resolution to the dispute.', '他们承诺迅速高效解决该争议。', 0, 0);

-- --------------------------------------------------------
-- 035. -man-/-manu- (手/手艺/操作)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-man-/-manu-', '手/手艺/操作', 'man/manu 双手操作明，手动制作管理清，手稿解放操控在，手册操纵记分明。', 35);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 1, 'manual', '/ˈmænjuəl/', 'manu (手) + al (形容词/名词) → 用手操作的 / 操作指南', 'adj./n.', '手动的；体力的；手册；指南', '四级/托业', 'Please read the instruction manual carefully.', '请仔细阅读说明手册。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 2, 'manufacture', '/ˌmænjuˈfæktʃər/', 'manu (手) + fact (做) + ure → 原指用手做出来 / 制造', 'v./n.', '（大量）制造；加工；制造品', '四级/托业', 'The company manufactures electronic components.', '该公司制造电子零部件。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 3, 'manage', '/ˈmænɪdʒ/', 'man (手/操控) + age → 原指用手牵马操控 / 管理', 'v.', '管理；经营；设法达成', '初中/托业', 'She manages a team of twenty engineers.', '她管理着一个由二十名工程师组成的团队。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 4, 'manuscript', '/ˈmænjuskrɪpt/', 'manu (手) + script (写) → 用手写出来的原稿', 'n.', '手稿；原稿', '六级/雅思', 'The editor is reviewing the author''s manuscript.', '编辑正在审阅作者的手稿。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 5, 'emancipate', '/ɪˈmænsɪpeɪt/', 'e (向外) + man (手) + cip (抓/拿) + ate → 从手中抓住的状态放走', 'v.', '解放；使不受束缚', 'GRE', 'The proclamation aimed to emancipate all enslaved people.', '该宣言旨在解放所有被奴役的人。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 6, 'manipulate', '/məˈnɪpjuleɪt/', 'man (手) + ipul (抓满) + ate (动词) → 用手熟练操作 / 巧妙操纵', 'v.', '操纵；操作；篡改', '六级/雅思', 'He knows how to manipulate public opinion.', '他知道如何操纵公众舆论。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 7, 'manacle', '/ˈmænəkl/', 'man (手) + acle (东西) → 扣住手的东西', 'n./v.', '手铐；束缚', 'GRE', 'The prisoner was held in manacles.', '囚犯被戴上手铐束缚着。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-man-/-manu-'), 8, 'maneuver', '/məˈnuːvər/', 'man (手) + euver (工作/操作) → 用手做精细的演练调度', 'v./n.', '调动；策略；精细操作；演习', '雅思/GRE', 'The pilot performed a skillful tactical maneuver.', '飞行员做出了精湛的技术调动操作。', 0, 0);

-- --------------------------------------------------------
-- 036. -ven-/-vent- → 跟已有的 id=27 "-vent-"（来）是同一个词根家族，8个新词里
-- event/invent/prevent/adventure/convenient 这5个已经有了，真正新增的是
-- convene/intervene/circumvent
-- --------------------------------------------------------
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-vent-'), 9, 'convene', '/kənˈviːn/', 'con (共同) + ven (来到) + e → 共同来到一处开会', 'v.', '召集；开会；集合', '雅思/托业', 'The committee will convene next Tuesday.', '委员会将于下周二召集开会。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 10, 'intervene', '/ˌɪntərˈviːn/', 'inter (在……中间) + ven (来到) + e → 到中间来插手', 'v.', '干预；介入；调停', '六级/雅思', 'The government stepped in to intervene in the crisis.', '政府介入干预了这场危机。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 11, 'circumvent', '/ˌsɜːrkəmˈvent/', 'circum (绕着周围) + vent (走/来) → 绕着走过去避开', 'v.', '规避；绕过；回避', 'GRE', 'They tried to circumvent the strict regulations.', '他们试图规避严格的规章制度。', 0, 0);

-- --------------------------------------------------------
-- 037. -path- (情感/感受/痛苦)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-path-', '情感/感受/痛苦', 'path 情感同感明，同情冷漠反感清，共情同情痛苦在，病理麻木记分明。', 37);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-path-'), 1, 'sympathy', '/ˈsɪmpəθi/', 'sym (共同) + path (感受) + y → 产生相同的感受', 'n.', '同情；赞同；感应', '高考/托业', 'I expressed my deepest sympathy for her loss.', '我对她的不幸表达了最深切的同情。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 2, 'apathy', '/ˈæpəθi/', 'a (无/非) + path (感情) + y → 没有感情状态', 'n.', '冷漠；漠不关心', '六级/雅思', 'Voter apathy led to a very low turnout.', '选民的冷漠导致投票率非常低。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 3, 'antipathy', '/ænˈtɪpəθi/', 'anti (反/反对) + path (感情) + y → 产生反向的情感', 'n.', '反感；厌恶；强烈的敌意', 'GRE', 'She made no secret of her antipathy toward the plan.', '她毫不掩饰自己对该计划的反感。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 4, 'empathy', '/ˈempəθi/', 'em (深入内部) + path (感情) + y → 身临其境置身于他人感情中', 'n.', '共情；同理心；换位思考', '雅思/GRE', 'Counselors need to show empathy toward their clients.', '心理咨询师需要对咨询者表现出同理心共情。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 5, 'pathetic', '/pəˈθetɪk/', 'path (痛苦/感伤) + etic (形容词) → 令人感伤可怜的', 'adj.', '可怜的；悲惨的；令人发指的', '四级/托业', 'The lost puppy looked small and pathetic.', '丢失的小狗看起来又小又可怜。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 6, 'pathology', '/pəˈθɑːlədʒi/', 'path (疾病/痛苦) + ology (学科) → 研究疾病痛苦的学科', 'n.', '病理学；病状', '雅思/GRE', 'Cellular pathology helps doctors understand cancer.', '细胞病理学有助于医生理解癌症。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 7, 'telepathy', '/təˈlepəθi/', 'tele (远距离) + path (感受/感知) + y → 远距离感应感情', 'n.', '心灵感应；远距离知觉', '考研/雅思', 'Identical twins often seem to share a kind of telepathy.', '同卵双胞胎似乎常常有一种心灵感应。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-path-'), 8, 'psychopath', '/ˈsaɪkəpæθ/', 'psycho (精神/心理) + path (患病者) → 精神病态者', 'n.', '精神病态者；变态狂', 'GRE', 'The murderer was described as a dangerous psychopath.', '该谋杀犯被描述为一个危险的精神病态者。', 0, 0);

-- --------------------------------------------------------
-- 038. -morph- (形态/形状/结构)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-morph-', '形态/形状/结构', 'morph 形态形状明，变形无定拟态清，同形拟人形态在，变态异形记分明。', 38);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-morph-'), 1, 'amorphous', '/əˈmɔːrfəs/', 'a (无/非) + morph (形状) + ous → 无固定形状的', 'adj.', '无固定形状的；不定型的；无组织的', 'GRE/雅思', 'Liquid crystal has an amorphous structure.', '液晶具有无固定形状的结构。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 2, 'metamorphosis', '/ˌmetəˈmɔːrfəsɪs/', 'meta (改变) + morph (形态) + osis (过程/现象) → 形态改变的过程', 'n.', '变形；变态；彻底改变', 'GRE/雅思', 'Caterpillars undergo metamorphosis to become butterflies.', '毛毛虫经历变形蜕变成蝴蝶。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 3, 'anthropomorphic', '/ˌænθrəpəˈmɔːrfɪk/', 'anthrop (人类) + o + morph (形态) + ic → 赋予人类形态的', 'adj.', '拟人的；赋予人性的', 'GRE', 'Cartoons often feature anthropomorphic animal characters.', '卡通片经常以拟人化的动物形象为特色。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 4, 'polymorphic', '/ˌpɑːliˈmɔːrfɪk/', 'poly (多) + morph (形态) + ic → 具有多种形态的', 'adj.', '多态的；多形的', 'GRE', 'Certain viruses are polymorphic in nature.', '某些病毒在本质上是多态多形的。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 5, 'morphology', '/mɔːrˈfɑːlədʒi/', 'morph (形态) + ology (学科) → 研究词形/形态结构的学科', 'n.', '形态学；词法学', '雅思/GRE', 'Morphology studies how words are formed in linguistics.', '语言学中的形态学研究词汇是如何构成的。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 6, 'isomorphic', '/ˌaɪsəˈmɔːrfɪk/', 'iso (相同/相等) + morph (形态) + ic → 形态结构相同的', 'adj.', '同形的；同构的', 'GRE', 'The two mathematical systems are completely isomorphic.', '这两个数学系统是完全同构同形的。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 7, 'morpheme', '/ˈmɔːrfiːm/', 'morph (形态/结构) + eme (最小单位) → 最小的语法造词单位', 'n.', '词素；形态素', '雅思/GRE', 'Un- in "unhappy" is a negative bound morpheme.', '"unhappy"中的"un-"是一个否定粘着词素。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-morph-'), 8, 'dimorphic', '/daɪˈmɔːrfɪk/', 'di (二/双) + morph (形态) + ic → 具有双重形态的', 'adj.', '双形的；双态的', 'GRE', 'Many bird species exhibit strong sexual dimorphic traits.', '许多鸟类表现出强烈的两性异形双形特征。', 0, 0);

  -- ========================================================
-- Batch 2: Roots 039 to 048 —— 已于 2026-11-02 执行到生产库（8个新建根词，
-- 25/22 合并追加新词，22 改名为 -pose-），下面这批内容不要重复执行
-- ========================================================

-- --------------------------------------------------------
-- 039. -dict- (言/说/宣告/命令)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-dict-', '言/说/宣告/命令', 'dict 词典宣告命令明，字典预测矛盾清，判决指派预言在，专制矛盾记分明。', 39);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-dict-'), 1, 'dictionary', '/ˈdɪkʃəneri/', 'dict (说/词) + ion + ary → 收集词语并解释说明的书', 'n.', '词典；字典', '初中/托业', 'Look up the new word in the dictionary.', '在词典里查一下这个新单词。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 2, 'predict', '/prɪˈdɪkt/', 'pre (预先) + dict (说) → 预先说出未来发生的事', 'v.', '预测；预言', '四级/托业', 'It is hard to predict the outcome of the election.', '很难预测选举的结果。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 3, 'contradict', '/ˌkɑːntrəˈdɪkt/', 'contra (相反) + dict (说) → 说出相反的话', 'v.', '反驳；与……矛盾；抵触', '四级/托业', 'His actions contradict his previous statements.', '他的行动与他先前的声明相矛盾。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 4, 'verdict', '/ˈvɜːrdɪkt/', 'ver (真实) + dict (宣告) → 宣告真实的裁决', 'n.', '（陪审团的）裁决；裁定；意见', '六级/雅思', 'The jury reached a unanimous verdict of guilty.', '陪审团作出了有罪的一致裁决。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 5, 'dictate', '/ˈdɪkteɪt/', 'dict (命令/说) + ate (动词) → 口述命令让人写下', 'v./n.', '口述；命令；支配', '六级/雅思', 'She dictated a letter to her secretary.', '她向秘书口述了一封信。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 6, 'indict', '/ɪnˈdaɪt/', 'in (向内/针对) + dict (控告/说) → 正式宣告起诉', 'v.', '控告；起诉', 'GRE', 'The grand jury decided to indict the corrupt official.', '大陪审团决定起诉那名贪腐官员。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 7, 'benediction', '/ˌbenɪˈdɪkʃn/', 'bene (好) + dict (说/祝福) + ion → 说好话祝福', 'n.', '祝福；祈祷', 'GRE', 'The priest offered a solemn benediction.', '牧师作了一场庄严的祝福祈祷。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-dict-'), 8, 'interdict', '/ˈɪntərdɪkt/', 'inter (在中间) + dict (命令) → 居中下令禁止', 'v./n.', '禁止；封锁；阻挠', 'GRE', 'The government issued an interdict on drug imports.', '政府发布了禁止毒品进口的禁令。', 0, 0);

-- --------------------------------------------------------
-- 040. -duc-/-duct- → 跟已有的 id=25 "-duc-"（引导/带领）是同一个词根家族，8个新词里
-- introduce/reduce/produce/conduct/deduce/induce 这6个已经有了，真正新增的是
-- abduct/aqueduct（原句里 billionaire's 是弯引号，统一改成直引号再转义）
-- --------------------------------------------------------
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-duc-'), 9, 'abduct', '/æbˈdʌkt/', 'ab (离去/非法) + duct (带走) → 非法带走', 'v.', '绑架；劫持', 'GRE/托业', 'The billionaire''s son was brutally abducted.', '那个亿万富翁的儿子遭到残忍绑架。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 10, 'aqueduct', '/ˈækwədʌkt/', 'aque (水) + duct (引导/输送管道) → 输送水的引水渠', 'n.', '高架渠；引水桥', 'GRE', 'Ancient Romans built magnificent stone aqueducts.', '古罗马人建造了宏伟的石砌引水渠。', 0, 0);

-- --------------------------------------------------------
-- 041. -struct- (建造/构建/结构)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-struct-', '建造/构建/结构', 'struct 建造结构明，破坏建设构造清，指示毁坏重构在，基础设施记分明。', 41);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-struct-'), 1, 'structure', '/ˈstrʌktʃər/', 'struct (建造) + ure (名词) → 建造出来的架构', 'n./v.', '结构；建筑物；构建', '初中/托业', 'The bridge has a very strong steel structure.', '这座桥梁有着非常坚固的钢结构。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 2, 'construct', '/kənˈstrʌkt/', 'con (共同) + struct (建造) → 共同搭建建造', 'v.', '建造；建设；创立', '四级/托业', 'Workers are constructing a new highway.', '工人们正在建设一条新公路。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 3, 'destroy', '/dɪˈstrɔɪ/', 'de (向下/破坏) + stroy (=struct 建造) → 把建好的毁掉', 'v.', '破坏；毁坏；消灭', '初中/托业', 'The storm destroyed several houses.', '暴风雨摧毁了好几栋房屋。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 4, 'instruct', '/ɪnˈstrʌkt/', 'in (内部/教导) + struct (构建精神) → 在内部构建知识/指示', 'v.', '教导；指示；命令', '四级/托业', 'She was instructed to report to the manager.', '她被指示向经理汇报。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 5, 'obstruct', '/əbˈstrʌkt/', 'ob (反/阻挡) + struct (建造) → 在路上建障碍阻挡', 'v.', '阻碍；堵塞；妨碍', '六级/雅思', 'Fallen trees obstructed the traffic.', '倒下的树木阻碍了交通。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 6, 'infrastructure', '/ˈɪnfrəstrʌktʃər/', 'infra (在下方/基础) + structure (结构) → 支撑社会运行的下方结构', 'n.', '基础设施；基础建设', '雅思/托业', 'The city needs to invest more in its public infrastructure.', '这座城市需要加大对公共基础设施的投资。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 7, 'reconstruct', '/ˌriːkənˈstrʌkt/', 're (重新) + construct (建造) → 重新搭建构建', 'v.', '重建；改造；复原', '雅思/托业', 'The ancient town was carefully reconstructed after the war.', '战后这座古镇被仔细重建了。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-struct-'), 8, 'superstructure', '/ˈsuːpərstrʌktʃər/', 'super (在上面) + structure (结构) → 基础之上的上层结构', 'n.', '上层建筑；上部结构', 'GRE', 'Economic base determines the ideological superstructure.', '经济基础决定意识形态的上层建筑。', 0, 0);

-- --------------------------------------------------------
-- 042. -port- (搬运/传送/港口)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-port-', '搬运/传送/港口', 'port 搬运传送港口明，支持重要进出口清，运送护照报告在，交通运输记分明。', 42);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-port-'), 1, 'transport', '/ˈtrænspɔːrt/', 'trans (跨越) + port (搬运) → 跨区域搬运', 'v./n.', '运输；运送；客运', '初中/托业', 'Goods are transported by rail and road.', '货物通过铁路和公路进行运输。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 2, 'import', '/ˈɪmpɔːrt/', 'im (向内) + port (搬运) → 把国外货物搬进来', 'v./n.', '进口；输入', '高考/托业', 'The country imports most of its energy supplies.', '该国的大部分能源供应依赖进口。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 3, 'export', '/ˈekspɔːrt/', 'ex (向外) + port (搬运) → 把国内物品搬到国外', 'v./n.', '出口；输出', '高考/托业', 'China exports various manufactured goods worldwide.', '中国向全球出口各种制造商品。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 4, 'support', '/səˈpɔːrt/', 'sup (=sub 在下面) + port (搬运/扛) → 在下面扛着支撑', 'v./n.', '支持；支撑；赡养', '初中/托业', 'Family and friends supported him through hard times.', '家人和朋友在困难时期支持了他。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 5, 'report', '/rɪˈpɔːrt/', 're (回) + port (带回消息) → 带回情况并宣告', 'v./n.', '报道；报告；汇报', '初中/托业', 'Journalists reported live from the disaster area.', '记者从灾区进行现场报道。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 6, 'passport', '/ˈpæspɔːrt/', 'pass (通行) + port (港口/口岸) → 能在口岸通行的证件', 'n.', '护照；通行证', '初中/托业', 'Make sure your passport is valid before traveling.', '旅行前确保您的护照在有效期内。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 7, 'important', '/ɪmˈpɔːrtnt/', 'im (内部) + port (有分量/搬运份量) → 很有分量的', 'adj.', '重要的；重大的', '初中/托业', 'This is an important decision for our future.', '这对我们的未来是一个重大的重要决定。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-port-'), 8, 'deport', '/dɪˈpɔːrt/', 'de (向外/向下) + port (搬运/运送) → 强制运送出境', 'v.', '驱逐出境；流放', '雅思/GRE', 'Illegal immigrants face the risk of being deported.', '非法移民面临被驱逐出境的风险。', 0, 0);

-- --------------------------------------------------------
-- 043. -spect- (看/观察/景象)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-spect-', '看/观察/景象', 'spect 观察视线景象明，尊敬检查前景清，回顾怀疑视察在，尊严展望记分明。', 43);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-spect-'), 1, 'respect', '/rɪˈspekt/', 're (回看/再次看) + spect (看) → 值得再次注目高看的', 'v./n.', '尊敬；尊重；方面', '初中/托业', 'We should always respect our elders.', '我们应当始终尊敬长辈。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 2, 'aspect', '/ˈæspekt/', 'ad (朝向) + spect (看) → 朝向某个方向的视角层面', 'n.', '方面；层面；外观', '四级/托业', 'We need to consider every aspect of the plan.', '我们需要考虑该计划的各个方面。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 3, 'inspect', '/ɪnˈspekt/', 'in (向内) + spect (看) → 仔细进去查看', 'v.', '检查；视察；检阅', '四级/托业', 'Officials inspected the factory for safety hazards.', '官员们检查了工厂的安全隐患。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 4, 'prospect', '/ˈprɑːspekt/', 'pro (向前) + spect (看) → 向前看的前景', 'n.', '前景；前途；期望', '六级/雅思', 'The job offers good career prospects.', '这份工作提供了良好的职业发展前景。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 5, 'expect', '/ɪkˈspekt/', 'ex (向外/朝着) + spect (看) → 朝着未来盼望看', 'v.', '期待；期望；预计', '初中/托业', 'We expect rain later this afternoon.', '我们预计今天下午晚些时候会有雨。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 6, 'retrospect', '/ˈretrəspekt/', 'retro (向后) + spect (看) → 回头看过去', 'n./v.', '回顾；追溯', '雅思/GRE', 'In retrospect, it was a mistake to trust him.', '回想起来，信任他是个错误。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 7, 'suspect', '/səˈspekt/', 'sus (=sub 在下面) + spect (看) → 在暗地里偷看怀疑', 'v./n.', '怀疑；嫌疑人', '高考/托业', 'Police arrested a primary suspect in the case.', '警方逮捕了该案的一名主要嫌疑人。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spect-'), 8, 'circumspect', '/ˈsɜːrkəmspekt/', 'circum (四周) + spect (看) → 四处张望小心的', 'adj.', '谨慎的；周到的；小心翼翼的', 'GRE', 'He was very circumspect in his business dealings.', '他在商业交易中非常谨慎小心。', 0, 0);

-- --------------------------------------------------------
-- 044. -pos-/-pose- → 跟已有的 id=22 "-pose-"（放/放置）是同一个词根家族，8个新词里
-- position/expose/compose/propose/oppose 这5个已经有了，真正新增的是
-- depose/impose/juxtapose
-- --------------------------------------------------------
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-pose-'), 9, 'depose', '/dɪˈpoʊz/', 'de (向下) + pose (放置/地位) → 从高位上拿下罢免', 'v.', '免职；废黜；作证', 'GRE', 'The dictator was deposed in a military coup.', '该独裁者在军事政变中被废黜免职。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 10, 'impose', '/ɪmˈpoʊz/', 'im (向内/强加) + pose (放置) → 把负担强行放置在别人身上', 'v.', '强加；征收（税款）；施加影响', '六级/雅思', 'The government imposed a tax on luxury goods.', '政府对奢侈品征收了税款。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 11, 'juxtapose', '/ˌdʒʌkstəˈpoʊz/', 'juxta (并排) + pose (放置) → 并排摆放对比', 'v.', '并列；并置', 'GRE', 'The exhibition juxtaposes modern art with ancient relics.', '该展览将现代艺术与古代文物并列摆放。', 0, 0);

-- --------------------------------------------------------
-- 045. -tend-/-tens-/-tent- (伸展/倾向/拉紧)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-tend-/-tens-/-tent-', '伸展/倾向/拉紧', 'tend tens 伸展倾向明，倾向注意紧张清，扩展意图争论在，强烈超额记分明。', 45);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 1, 'tend', '/tend/', 'tend (伸展/方向) → 朝某个方向伸展', 'v.', '倾向于；照顾；护理', '初中/托业', 'Prices tend to rise during the summer months.', '夏季物价往往倾向于上涨。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 2, 'attention', '/əˈtenʃn/', 'at (向) + tent (伸展/集中) + ion → 把精神伸展集中过去', 'n.', '注意力；关心；立正', '初中/托业', 'Please pay close attention to the speaker.', '请密切关注演讲者。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 3, 'tension', '/ˈtenʃn/', 'tens (拉紧) + ion (名词) → 紧绷拉紧的状态', 'n.', '紧张局势；拉力；张力', '六级/雅思', 'Diplomatic talks helped to ease international tension.', '外交会谈有助于缓解国际紧张局势。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 4, 'extend', '/ɪkˈstend/', 'ex (向外) + tend (伸展) → 往外伸展扩大', 'v.', '延伸；扩大；延长', '四级/托业', 'The company plans to extend its business overseas.', '该公司计划将业务拓展到海外。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 5, 'intend', '/ɪnˈtended/', 'in (向内) + tend (伸展目标) → 内心伸向的目标', 'v.', '想要；打算；计划', '初中/托业', 'We intend to visit Japan next spring.', '我们打算明年春天去日本。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 6, 'content', '/kənˈtent/', 'con (共同/包裹) + tent (容纳/拉住) → 范围撑满的内部', 'n./adj.', '内容；目录；满足的', '初中/托业', 'Are you content with your current salary?', '你对目前的薪水感到满足吗？', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 7, 'contend', '/kənˈtend/', 'con (共同) + tend (伸展拉扯) → 互不相让争夺', 'v.', '竞争；争辩；主张', '雅思/GRE', 'Several athletes are contending for the gold medal.', '几位运动员正在争夺金牌。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-tend-/-tens-/-tent-'), 8, 'ostensible', '/ɑːˈstensəbl/', 'ob (向外) + tens (伸展) + ible → 表面伸出来给人看的', 'adj.', '表面上的；声称的', 'GRE', 'The ostensible reason for the trip was business.', '这次行程表面上的原因是商务。', 0, 0);

-- --------------------------------------------------------
-- 046. -ceed-/-cess-/-ced- (走/前进/让步)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-ceed-/-cess-/-ced-', '走/前进/让步', 'ceed cess 向前走明，成功超额过程清，访问衰退让步在，超前过量记分明。', 46);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 1, 'success', '/səkˈses/', 'suc (=sub 在后面) + cess (走) → 紧随别人后面走上去 / 成功', 'n.', '成功；成效；成功的人或事', '初中/托业', 'Hard work is the key to success.', '努力工作是成功的关键。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 2, 'exceed', '/ɪkˈsiːd/', 'ex (向外) + ceed (走) → 走到外面超出界限', 'v.', '超过；胜过；超出（法律规定）', '四级/托业', 'Sales have exceeded our expectations.', '销售额已经超出了我们的预期。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 3, 'process', '/ˈprɑːses/', 'pro (向前) + cess (走) → 向前推进的过程', 'n./v.', '过程；程序；加工处理', '初中/托业', 'Applying for a visa can be a long process.', '申请签证可能是一个漫长的过程。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 4, 'access', '/ˈækses/', 'ac (向) + cess (走/进入) → 走进通道', 'n./v.', '通道；入口；接近；使用权', '四级/托业', 'Students have free access to the library.', '学生可以免费进入使用图书馆。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 5, 'proceed', '/prəˈsiːd/', 'pro (向前) + ceed (走) → 继续往前走', 'v.', '继续进行；行进；起诉', '四级/托业', 'After a short break, we proceeded with the meeting.', '短暂休息后，我们继续开会。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 6, 'recede', '/rɪˈsiːd/', 're (向后) + cede (走) → 往后退走', 'v.', '后退；减弱；远去', '雅思/GRE', 'The flood waters slowly began to recede.', '洪水渐渐开始退去。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 7, 'concede', '/kənˈsiːd/', 'con (完全) + cede (让步) → 完全让步承认', 'v.', '承认；让步；妥协', '雅思/GRE', 'The candidate finally conceded the election.', '该候选人最终承认选举失败让步。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 8, 'intercession', '/ˌɪntərˈseʃn/', 'inter (在中间) + cess (走/介入) + ion → 居中走过去说好话调停', 'n.', '求情；斡旋；调停', 'GRE', 'Thanks to his intercession, her punishment was reduced.', '多亏了他的从中斡旋调停，她的处罚减轻了。', 0, 0);

-- --------------------------------------------------------
-- 047. -spir- (呼吸/心灵/生命)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-spir-', '呼吸/心灵/生命', 'spir 呼吸生命灵气明，启发精神绝望清，喘息呼吸同谋在，阴谋叹息记分明。', 47);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-spir-'), 1, 'spirit', '/ˈspɪrɪt/', 'spir (呼吸/生命力) + it → 吹进体内的生命之气', 'n.', '精神；心灵；幽灵；情绪', '初中/托业', 'Team spirit is vital for winning the match.', '团队精神对于赢得比赛至关重要。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 2, 'inspire', '/ɪnˈspaɪr/', 'in (进入) + spir (呼吸/灵气) → 把灵气吸入体内', 'v.', '鼓舞；激发；给……以灵感', '四级/托业', 'Her courage inspired everyone in the room.', '她的勇气鼓舞了屋里的每一个人。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 3, 'expire', '/ɪkˈspaɪr/', 'ex (向外) + spir (呼吸) → 最后一口气呼出 / 到期', 'v.', '期满；截止；断气；失效', '四级/托业', 'My passport is about to expire next month.', '我的护照下个月就要到期失效了。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 4, 'conspire', '/kənˈspaɪr/', 'con (共同) + spir (呼吸/私语) → 凑在一起窃窃私语谋划', 'v.', '密谋；共谋', '雅思/GRE', 'The weather and traffic seemed to conspire against us.', '天气和交通似乎合伙密谋与我们作对。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 5, 'perspire', '/pərˈspaɪr/', 'per (贯穿) + spir (呼吸/毛孔排气) → 全身毛孔呼吸排汗', 'v.', '出汗；流汗', '高考/托业', 'He was perspiring heavily after the intense workout.', '剧烈运动后他大汗淋漓。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 6, 'despair', '/dɪˈsper/', 'de (无/向下) + spir (呼吸/希望) → 没有了生命气息的绝望', 'n./v.', '绝望', '六级/雅思', 'He gave up his job in absolute despair.', '他在彻底绝望中放弃了工作。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 7, 'respirator', '/ˈrespəreɪtər/', 're (反复) + spir (呼吸) + ator (仪器) → 帮助呼吸的设备', 'n.', '呼吸器；口罩；人工呼吸机', 'GRE/托业', 'Firefighters wore respirators in the smoke-filled room.', '消防员在烟雾弥漫的房间里戴着呼吸器。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-spir-'), 8, 'suspiration', '/ˌsʌspəˈreɪʃn/', 'sus (=sub 在下面) + spir (呼吸) + ation → 叹着气呼吸', 'n.', '叹息；叹气', 'GRE', 'A deep suspiration escaped her lips.', '一声深深的叹息从她唇边逸出。', 0, 0);

-- --------------------------------------------------------
-- 048. -sta-/-stat- (站立/固定/状态)
-- --------------------------------------------------------
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order)
VALUES ('-sta-/-stat-', '站立/固定/状态', 'sta stat 站立固定状态明，车站稳定统计清，障碍常态定居在，坚定持续记分明。', 48);

INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio)
VALUES
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 1, 'station', '/ˈsteɪʃn/', 'sta (站立) + tion (名词) → 固定站立的地方', 'n.', '车站；局；所；驻扎', '初中/托业', 'The train pulled into the central station.', '火车驶入了中央车站。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 2, 'status', '/ˈsteɪtəs/', 'stat (站立/状态) + us → 维持的社会状态地位', 'n.', '地位；身份；状态', '四级/托业', 'They achieved high social status through education.', '他们通过教育获得了很高的社会地位。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 3, 'statistics', '/stəˈtɪstɪks/', 'stat (固定/状态) + istics (学科) → 收集并固定数据的统计学', 'n.', '统计学；统计数据', '四级/托业', 'Official statistics show a rise in employment.', '官方统计数据显示就业率上升。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 4, 'constant', '/ˈkɑːnstənt/', 'con (始终) + stant (=sta 站立) → 始终站在那里的', 'adj./n.', '恒定不变的；持续的；常数', '六级/雅思', 'Children require constant attention and care.', '孩子们需要持续不断的关注和照顾。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 5, 'estate', '/ɪˈsteɪt/', 'e (向外) + state (地产/状态) → 划分固定出来的产业', 'n.', '房地产；庄园；遗产', '高考/托业', 'He inherited a large country estate from his uncle.', '他从叔叔那里继承了一座大型乡村庄园。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 6, 'obstacle', '/ˈɑːbstəkl/', 'ob (反向阻挡) + sta (站立) + cle → 站在路中间挡路的东西', 'n.', '障碍；妨碍；阻碍物', '六级/雅思', 'Financial problems are the main obstacle to their marriage.', '经济问题是他们结婚的主要障碍。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 7, 'stagnant', '/ˈstæɡnənt/', 'stagn (水不流站立) + ant (形容词) → 停滞不前的死水', 'adj.', '停滞的；迟钝的；不景气的', 'GRE/雅思', 'The local economy has remained stagnant for years.', '当地经济多年来一直处于停滞状态。', 0, 0),
  ((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 8, 'stature', '/ˈstætʃər/', 'stat (站立的高度) + ure → 人站立的身高/声望', 'n.', '身材；身长；声誉；名望', 'GRE', 'Despite his short stature, he was a giant in science.', '尽管身材矮小，他在科学界却是个巨匠。', 0, 0);


-- ========================================================
-- Batch 3: Roots 049 to 058 —— 已于 2026-11-02 执行到生产库（8个新建根词，
-- 28 合并追加新词，056 合并进 Batch2 新建的 -sta-/-stat-），下面这批内容不要重复执行；
-- 新的一批从文件末尾往下接着写
-- ========================================================

-- 049. -fer- (带/拿/传送/承受)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fer-', '带/拿/传送/承受', 'fer 带拿传送承受明，提供转移偏爱清，受苦推迟推断在，区分激增大声疾。', 49);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fer-'), 1, 'offer', '/ˈɔːfər/', 'op/of (向) + fer (拿) → 拿给别人', 'v./n.', '提供；出价；提议', '初中/托业', 'He offered to help us with the moving.', '他主动提出帮我们搬家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 2, 'transfer', '/trænsˈfɜːr/', 'trans (跨越) + fer (带) → 从一处带到另一处', 'v./n.', '转移；转账；调动', '四级/托业', 'She transferred the funds to her savings account.', '她把资金转到了储蓄账户。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 3, 'prefer', '/prɪˈfɜːr/', 'pre (在前) + fer (拿) → 拿在前面挑选', 'v.', '更喜欢；宁愿', '初中/托业', 'I prefer coffee to tea in the morning.', '早上相比于茶，我更喜欢咖啡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 4, 'suffer', '/ˈsʌfər/', 'suf (在下方) + fer (承受) → 在底下承受重量', 'v.', '遭受；受苦；忍受', '高考/托业', 'Many businesses suffered heavy losses during the crisis.', '危机期间许多企业遭受了重创。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 5, 'defer', '/dɪˈfɜːr/', 'de (向下/延迟) + fer (推) → 往后推带', 'v.', '推迟；延期；遵从', '雅思/GRE', 'The committee decided to defer the decision.', '委员会决定将决定推迟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 6, 'infer', '/ɪnˈfɜːr/', 'in (内部) + fer (带) → 从证据内部带出含义', 'v.', '推断；推论', '六级/雅思', 'What can you infer from the writer''s tone?', '你能从作者语气中推断出什么？', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 7, 'differentiate', '/ˌdɪfəˈrenʃieɪt/', 'dif (分开) + fer (带) + entiate → 带着不同特点分开', 'v.', '区分；区别', '雅思/GRE', 'It is important to differentiate between facts and opinions.', '区分事实与观点非常重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fer-'), 8, 'proliferate', '/prəˈlɪfəreɪt/', 'proli (后代) + fer (产出) + ate → 大量带出后代', 'v.', '激增；繁衍', 'GRE', 'Mobile apps have proliferated rapidly.', '移动应用近年来激增。', 0, 0);

-- 050. -cap-/-capt-/ -cip- (拿/抓/取/接收)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cap-/-capt-/-cip-', '拿/抓/取/接收', 'cap capt cip 拿抓取拿明，捕获容量参与清，预料接收初期在，迷住解放记分明。', 50);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 1, 'capture', '/ˈkæptʃər/', 'capt (抓) + ure → 抓住；捕获', 'v./n.', '捕获；抓取；俘虏', '高考/托业', 'The police managed to capture the escaped prisoner.', '警察成功抓获了逃犯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 2, 'capacity', '/kəˈpæsəti/', 'cap (容纳) + acity → 能容纳的数量', 'n.', '容量；能力；生产力', '四级/托业', 'The stadium has a seating capacity of 50,000.', '体育场可容纳5万人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 3, 'participate', '/pɑːrˈtɪsɪpeɪt/', 'parti (部分) + cip (拿) + ate → 取得一份份额', 'v.', '参与；参加', '六级/托业', 'Everyone is encouraged to participate.', '鼓励每个人参与。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 4, 'anticipate', '/ænˈtɪsɪpeɪt/', 'anti (预先) + cip (拿) + ate → 预先考虑到', 'v.', '预料；预期；期盼', '雅思/托业', 'We anticipate a significant increase in sales.', '我们预料销售额将大幅增长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 5, 'recipient', '/rɪˈsɪpiənt/', 're (回) + cip (接收) + ient → 接受物品的人', 'n.', '接受者；获奖者', '雅思/托业', 'She was the recipient of the prize.', '她是奖项的获得者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 6, 'incipient', '/ɪnˈsɪpiənt/', 'in (开始) + cip (抓) + ient → 刚开始抓取阶段', 'adj.', '初期的；早期的', 'GRE', 'The doctor detected an incipient infection.', '医生及时发现了初期的感染。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 7, 'captivate', '/ˈkæptɪveɪt/', 'capt (抓) + ivate → 抓紧注意力', 'v.', '迷住；使着迷', '雅思/GRE', 'Her performance captivated the audience.', '她的演出让观众着迷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 8, 'emancipate', '/ɪˈmænsɪpeɪt/', 'e + man (手) + cip + ate → 从手中放开', 'v.', '解放；使不受束缚', 'GRE', 'The movement aimed to emancipate women.', '该运动旨在将女性解放出来。', 0, 0);

-- 051. -mit-/-miss- (送/发射/允许)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mit-/-miss-', '送/发射/允许', 'mit miss 送发允许明，录取承诺解雇清，传输排放汇款在，间歇不懈记分明。', 51);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 1, 'admit', '/ədˈmɪt/', 'ad (向) + mit (放) → 准许进入', 'v.', '承认；准许进入；录取', '高考/托业', 'He was admitted to a prestigious university.', '他被一所名牌大学录取。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 2, 'commit', '/kəˈmɪt/', 'com (彻底) + mit (托付) → 彻底托付', 'v.', '承诺；犯罪；致力于', '四级/托业', 'The company is committed to improving quality.', '公司致力于提高质量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 3, 'dismiss', '/dɪsˈmɪs/', 'dis (散开) + miss (送) → 把人送走散开', 'v.', '解雇；解散；不予理会', '六级/托业', 'The manager decided to dismiss the worker.', '经理决定解雇那个员工。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 4, 'transmit', '/trænzˈmɪt/', 'trans (跨越) + mit (发送) → 跨空间发送', 'v.', '传输；传播；发射', '雅思/托业', 'Signals are transmitted via satellite.', '信号通过卫星传输。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 5, 'emission', '/ɪˈmɪʃn/', 'e (向外) + miss (发送) + ion → 往外排出的东西', 'n.', '排放；散发；排放物', '雅思/托业', 'The government plans to reduce emissions.', '政府计划减少排放。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 6, 'remit', '/rɪˈmɪt/', 're (回) + mit (送) → 把钱寄回去', 'v.', '汇款；赦免', 'GRE/托业', 'Please remit payment within 30 days.', '请在30天内汇寄付款。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 7, 'intermittent', '/ˌɪntərˈmɪtənt/', 'inter (中间) + mitt + ent → 送送停停的', 'adj.', '间歇的；断断续续的', 'GRE/雅思', 'The region experienced intermittent rain.', '该地区下着断断续续的阵雨。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mit-/-miss-'), 8, 'unremitting', '/ˌʌnrɪˈmɪtɪŋ/', 'un (不) + re + mitt + ing → 不松手退回的', 'adj.', '不懈的；持续不断的', 'GRE', 'Success requires unremitting effort.', '成功需要不懈的努力。', 0, 0);

-- 052. -pel-/-puls- (推/驱使/冲动)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pel-/-puls-', '推/驱使/冲动', 'pel puls 推进驱使明，迫使冲动推进清，击退开除必修在，厌恶驱散记分明。', 52);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 1, 'compel', '/kəmˈpel/', 'com (强力) + pel (推) → 强力推进', 'v.', '强迫；迫使', '六级/雅思', 'Bad weather compelled us to stay indoors.', '恶劣天气迫使我们待在室内。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 2, 'impulse', '/ˈɪmpʌls/', 'im (向内) + puls (推) + e → 内心受推动', 'n.', '冲动；脉冲；推动力', '高考/托业', 'He bought the watch on impulse.', '他一时冲动买了手表。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 3, 'propel', '/prəˈpel/', 'pro (向前) + pel (推) → 向前推进', 'v.', '推进；驱使；激励', '雅思/托业', 'The wind propelled the boat.', '风推动了小船。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 4, 'repel', '/rɪˈpel/', 're (反击) + pel (推) → 往回推拒', 'v.', '击退；排斥；使厌恶', '雅思/GRE', 'This spray repels insects.', '这种喷雾可以驱赶昆虫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 5, 'expel', '/ɪkˈspel/', 'ex (向外) + pel (推) → 往外推出去', 'v.', '开除；驱逐；排出', '六级/雅思', 'He was expelled for cheating.', '他因作弊被学校开除。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 6, 'compulsory', '/kəmˈpʌlsəri/', 'com (强力) + puls + ory → 被强力推进的', 'adj.', '强制的；必修的', '雅思/托业', 'English is a compulsory subject.', '英语是必修科目。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 7, 'repulsive', '/rɪˈpʌlsɪv/', 're (反) + puls + ive → 让人想往回推开的', 'adj.', '令人厌恶的；排斥的', 'GRE', 'The garbage had a repulsive smell.', '垃圾散发着令人厌恶的气味。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pel-/-puls-'), 8, 'dispel', '/dɪˈspel/', 'dis (散开) + pel (推) → 驱散推开', 'v.', '驱散；消除', 'GRE/雅思', 'His statement dispelled all rumors.', '他的声明驱散了谣言。', 0, 0);

-- 053. -ceiv-/-cept- (拿/抓/接收/理解)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ceiv-/-cept-', '拿/抓/接收/理解', 'ceiv cept 拿抓接收明，接受概念收到清，感知易受欺骗在，准则容器记分明。', 53);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 1, 'accept', '/əkˈsept/', 'ac (向) + cept (拿) → 拿过来接下', 'v.', '接受；承认；同意', '初中/托业', 'He accepted the invitation.', '他接受了邀请。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 2, 'concept', '/ˈkɑːnsept/', 'con (完全) + cept (抓) → 大脑抓取的想法', 'n.', '概念；观念；设想', '四级/托业', 'Basic economic concepts should be taught.', '应该教授基本的经济学概念。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 3, 'receive', '/rɪˈsiːv/', 're (回) + ceiv (拿) → 拿回送到手中的东西', 'v.', '收到；接收；接待', '初中/托业', 'Did you receive my email?', '你收到我的邮件了吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 4, 'perceive', '/pərˈsiːv/', 'per (彻底) + ceiv (感知) → 彻底感知到', 'v.', '感知；察觉；认为', '六级/雅思', 'Cats can perceive sounds humans cannot hear.', '猫能感知人类听不到的声音。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 5, 'susceptible', '/səˈseptəbl/', 'sus (在下) + cept + ible → 易受影响的', 'adj.', '易受影响的；易感染的', '雅思/GRE', 'Plants are susceptible to disease.', '植物容易患病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 6, 'deceive', '/dɪˈsiːv/', 'de (偏离) + ceiv (抓) → 用手段引偏', 'v.', '欺骗；误导', '六级/雅思', 'You should not deceive yourself.', '你不应该欺骗自己。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 7, 'precept', '/ˈpriːsept/', 'pre (预先) + cept (规则) → 预先设立的规则', 'n.', '准则；格言；戒律', 'GRE', 'He follows the moral precepts.', '他遵循道德准则。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceiv-/-cept-'), 8, 'receptacle', '/rɪˈseptəkl/', 're + cept + acle (容器) → 装东西的地方', 'n.', '容器；贮藏所', 'GRE/托业', 'Trash should be placed in the receptacle.', '垃圾应放入容器内。', 0, 0);

-- 054. -scrib-/-script- → 跟已有的 id=28 "-scrib-/-script-" 字符串完全一样，直接插入会
-- 撞唯一索引报错。8个新词里 describe/script/subscribe/prescribe/manuscript 这5个已经
-- 有了，真正新增的是 circumscribe/proscribe/transcript
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 9, 'circumscribe', '/ˈsɜːrkəmskraɪb/', 'circum (环绕) + scrib (写) → 围圈限定', 'v.', '限制；画外接圆', 'GRE', 'Powers are circumscribed by law.', '权力受到法律限制。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 10, 'proscribe', '/proʊˈskraɪb/', 'pro (公开) + scrib (写) → 写告示禁止', 'v.', '禁止；废除', 'GRE', 'The organization was proscribed.', '该组织被宣布非法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 11, 'transcript', '/ˈtrænskrɪpt/', 'trans (转换) + script (写) → 抄录写出的文字', 'n.', '成绩单；听力文本', '雅思/托业', 'Please submit your official transcript.', '请提交官方成绩单。', 0, 0);

-- 055. -val-/-vail- (强壮/价值/力量)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-val-/-vail-', '强壮/价值/力量', 'val vail 力量价值强壮明，有效评估盛行清，有用矛盾康复在，英勇勇敢记分明。', 55);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 1, 'value', '/ˈvæljuː/', 'val (价值) → 价值；重视', 'n./v.', '价值；价值观；重视', '初中/托业', 'Honesty is a fundamental value.', '诚实是核心价值观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 2, 'valid', '/ˈvælɪd/', 'val (力量/有效) → 有法律效力的', 'adj.', '有效的；有根据的', '四级/托业', 'Your passport must be valid.', '护照必须在有效期内。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 3, 'evaluate', '/ɪˈvæljueɪt/', 'e + valu (价值) + ate → 算/评出价值', 'v.', '评估；评价；估算', '六级/雅思', 'Researchers need to evaluate the impact.', '研究人员需要评估影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 4, 'prevail', '/prɪˈveɪl/', 'pre (胜过) + vail (力量) → 力量盖过占上风', 'v.', '盛行；战胜；占优势', '雅思/GRE', 'Common sense will eventually prevail.', '常识终将战胜恐慌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 5, 'avail', '/əˈveɪl/', 'ad + vail (有用) → 起到作用', 'v./n.', '有用；有助于；效用', '六级/GRE', 'All their efforts were to no avail.', '所有努力毫无效果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 6, 'ambivalent', '/æmˈbɪvələnt/', 'ambi (双向) + val (力量) → 两边力量拉扯', 'adj.', '矛盾心情的；模棱两可的', '雅思/GRE', 'He has an ambivalent attitude.', '他抱有矛盾的心情。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 7, 'convalesce', '/ˌkɑːnvəˈles/', 'con + val (恢复体力) + esce → 逐渐强壮', 'v.', '康复；渐愈', 'GRE', 'He is convalescing at home.', '术后他正在家中休养康复。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 8, 'valiant', '/ˈvæliənt/', 'val (勇敢) + iant → 有力量英勇的', 'adj.', '勇敢的；英勇的', 'GRE', 'The team made a valiant effort.', '该队做出了英勇的努力。', 0, 0);

-- 056. -sta-/-stit-/-sis- → 跟上面 048 刚新建的 "-sta-/-stat-" 是同一个词根家族（同一批
-- 里的交叉重复，048还没落库但两边一起算），8个新词里 station/obstacle 这2个跟048重了，
-- 真正新增的是 stable/assist/constitute/substantial/persist/static，直接接到048后面
-- （sort_order 从9开始），不单独建 root_units 行
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 9, 'stable', '/ˈsteɪbl/', 'sta (站立) + ble → 能站得稳的', 'adj./n.', '稳定的；牢固的；马厩', '高考/托业', 'The patient''s condition is stable.', '病人情况稳定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 10, 'assist', '/əˈsɪst/', 'as + sist (站立) → 去旁边站着帮忙', 'v.', '协助；帮助', '四级/托业', 'She was appointed to assist the director.', '她被任命协助主管。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 11, 'constitute', '/ˈkɑːnstətuːt/', 'con + stit (建立) + ute → 站一起组成', 'v.', '组成；构成；建立', '六级/雅思', 'Women constitute half of the workforce.', '女性占员工一半以上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 12, 'substantial', '/səbˈstænʃl/', 'sub (下) + sta (站) + ntial → 底座稳固的', 'adj.', '大量的；实质的；坚固的', '六级/雅思', 'The company made a substantial profit.', '公司取得了可观的利润。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 13, 'persist', '/pərˈsɪst/', 'per (始终) + sist (站立) → 始终站立不倒', 'v.', '坚持；持续存在', '雅思/GRE', 'If symptoms persist, consult a doctor.', '如果症状持续，请就医。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sta-/-stat-'), 14, 'static', '/ˈstætɪk/', 'sta (静止) + tic → 站着不动的', 'adj./n.', '静态的；静止的；静电', '雅思/GRE', 'The population remained static.', '人口保持相对稳定静止。', 0, 0);

-- 057. -log-/-loqu- (言语/说话/逻辑)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-log-/-loqu-', '言语/说话/逻辑', 'log loqu 说话言语逻辑明，道歉对话逻辑清，雄辩口语独白在，话多绕圈记分明。', 57);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 1, 'apology', '/əˈpɑːlədʒi/', 'apo (偏离) + log (言语) + y → 解释偏离原因的话', 'n.', '道歉；致歉；辩护', '初中/托业', 'He offered a sincere apology.', '他表达了诚挚的歉意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 2, 'dialogue', '/ˈdaɪəlɔːɡ/', 'dia (之间) + log (言语) → 两人之间的对话', 'n.', '对话；会谈', '高考/托业', 'The two countries agreed to dialogue.', '两国同意对话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 3, 'logic', '/ˈlɑːdʒɪk/', 'log (逻辑/思考) + ic → 思维条理性', 'n.', '逻辑；逻辑学', '四级/托业', 'There is a clear logic behind this.', '背后有着清晰的逻辑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 4, 'eloquent', '/ˈeləkwənt/', 'e (向外) + loqu (说话) + ent → 流利表达的', 'adj.', '雄辩的；有说服力的', '雅思/GRE', 'She delivered an eloquent speech.', '她发表了雄辩的演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 5, 'colloquial', '/kəˈloʊkwiəl/', 'col (共同) + loqu (说话) + ial → 日常共同说话', 'adj.', '口语的；通俗的', '六级/雅思', '"Gonna" is a colloquial expression.', 'Gonna是口语化表达。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 6, 'monologue', '/ˈmɑːnəlɔːɡ/', 'mono (单一) + log (言语) → 一个人独言', 'n.', '独白；长篇大论', '雅思/GRE', 'The actor performed a monologue.', '演员表演了一段独白。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 7, 'loquacious', '/loʊˈkweɪʃəs/', 'loqu (说话) + acious → 话特别多的', 'adj.', '话多的；健谈的', 'GRE', 'The loquacious driver chatted all way.', '那个健谈的司机聊个不停。', 0, 0),
((SELECT id FROM root_units WHERE root = '-log-/-loqu-'), 8, 'circumlocution', '/ˌsɜːrkəmloʊˈkjuːʃn/', 'circum (绕圈) + locu (说话) → 绕圈子说话', 'n.', '迂回表达；拐弯抹角', 'GRE', 'Avoid circumlocution and get to the point.', '避免拐弯抹角，请直接切入正题。', 0, 0);

-- 058. -cogn-/-gno- (知道/认知/了解)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cogn-/-gno-', '知道/认知/了解', 'cogn gno 知道认知了解明，笔记注意到认出清，认知诊断预后在，隐姓埋名记分明。', 58);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 1, 'note', '/noʊt/', 'not (标记/知道) + e → 做标记让人知道', 'n./v.', '笔记；便条；注意；记录', '初中/托业', 'Please take notes during the lecture.', '请在讲座期间做好笔记。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 2, 'notice', '/ˈnoʊtɪs/', 'not (知道) + ice → 让人知道的通知', 'v./n.', '注意到；通知；公告', '初中/托业', 'Did you notice any change?', '你注意到有什么变化吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 3, 'recognize', '/ˈrekəɡnaɪz/', 're (重新) + cogn (知道) → 重新认出来', 'v.', '认出；认可；承认', '四级/托业', 'I didn''t recognize her.', '我没认出她。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 4, 'cognition', '/kɑːɡˈnɪʃn/', 'cogn (认知) + ition → 认知获知过程', 'n.', '认知；感知；意识', '六级/雅思', 'Sleep affects human cognition.', '睡眠影响人类认知。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 5, 'diagnose', '/ˌdaɪəɡˈnoʊs/', 'dia (穿过) + gno (知道) → 贯穿病情知病因', 'v.', '诊断；判断问题', '六级/雅思', 'The doctor diagnosed the disease.', '医生诊断出了疾病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 6, 'prognosis', '/prɑːɡˈnoʊsɪs/', 'pro (预先) + gno (知道) → 预先知道发展', 'n.', '预后；预测', 'GRE', 'The economic prognosis remains uncertain.', '经济预测依然不确定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 7, 'incognito', '/ˌɪnkɑːɡˈniːtoʊ/', 'in (不) + cogn (知道) + ito → 不让人知道身份', 'adj./adv.', '隐姓埋名的；伪装地', 'GRE', 'The celebrity traveled incognito.', '这位名人隐姓埋名出行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 8, 'cognitive', '/ˈkɑːɡnətɪv/', 'cogn (认知) + itive → 属认知能力的', 'adj.', '认知的；感知的', '雅思/GRE', 'Puzzles enhance cognitive development.', '拼图促进认知能力发展。', 0, 0);

-- ========================================================
-- Batch 4: Roots 059 to 070 (Academic Core Series) —— 已于 2026-11-02 执行到生产库。
-- 处理记录：061(-tract-)、062(-val-/-vail-)、069(-rupt-) 与已有词根完全/高度重复，
-- 062/069 整单元跳过，061 只合并 intractable+protract 进现有 -tract-。
-- 下面这批内容不要重复执行
-- ========================================================

-- 059. -fac-/-fact-/-fic- (做/制作/建造)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fac-/-fact-/-fic-', '做/制作/建造', 'fac fact fic 制作建造明，工厂缺陷高效清，受益人工制造在，表面造作记分明。', 59);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 1, 'factory', '/ˈfæktəri/', 'fact (做) + ory (场所) → 集中制造物品的场所', 'n.', '工厂；制造厂', '初中/托业', 'The factory produces electronic devices.', '这家工厂生产电子设备。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 2, 'deficit', '/ˈdefɪsɪt/', 'de (向下/不足) + fic (做/产出) → 做出来的成果不够', 'n.', '赤字；逆差；亏损', '六级/雅思', 'The company reported a financial deficit.', '该公司报告了财务赤字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 3, 'efficient', '/ɪˈfɪʃnt/', 'ef (出) + fic (做) + ient → 能出色做出来的', 'adj.', '效率高的；有能力的', '四级/托业', 'Modern LED bulbs are very energy efficient.', '现代LED灯泡非常节能高效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 4, 'beneficial', '/ˌbenɪˈfɪʃl/', 'bene (好) + fic (做) + ial → 做了有好处的', 'adj.', '有益的；有利的', '四级/托业', 'Regular exercise is beneficial to health.', '经常锻炼对健康有益。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 5, 'artificial', '/ˌɑːrtɪˈfɪʃl/', 'arti (手艺/艺术) + fic (做) + ial → 人工手做出来的', 'adj.', '人工的；人造的；假的', '四级/托业', 'The park features an artificial lake.', '公园里有人工湖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 6, 'manufacture', '/ˌmænjuˈfæktʃər/', 'manu (手) + fact (做) → 用手制造', 'v./n.', '大规模制造；加工', '四级/托业', 'They manufacture car components.', '他们制造汽车零部件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 7, 'facade', '/fəˈsɑːd/', 'fac (面) + ade → 建筑物的正面', 'n.', '（建筑物的）正面；表面虚伪的外观', 'GRE', 'He maintained a friendly facade.', '他保持着友善的表面虚伪外观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fac-/-fact-/-fic-'), 8, 'efficacious', '/ˌefɪˈkeɪʃəs/', 'ef (出) + fic (做) + acious → 能产生成效的', 'adj.', '灵验的；有效的', 'GRE', 'The medicine proved efficacious in curing the flu.', '事实证明这种药对治疗流感很有效。', 0, 0);

-- 060. -flu-/-flux- (流动/融化/溢出)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-flu-/-flux-', '流动/融化/溢出', 'flu flux 流动融化明，流利影响波动清，富裕多余涌入在，悦耳甜美记分明。', 60);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 1, 'flow', '/floʊ/', 'flow (=flu 流动) → 液体流动', 'v./n.', '流动；涨潮；流量', '初中/托业', 'Water slowly flowed down the stream.', '水沿着小溪缓缓流动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 2, 'fluent', '/ˈfluːənt/', 'flu (流) + ent → 言语如水般流畅的', 'adj.', '流利的；流畅的', '高考/托业', 'She is fluent in English.', '她的英语很流利。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 3, 'influence', '/ˈɪnfluəns/', 'in (流入) + flu (流) + ence → 潜移默化流入的力量', 'n./v.', '影响；感化；势力', '四级/托业', 'Literature has a deep influence.', '文学有着深远影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 4, 'fluctuate', '/ˈflʌktʃueɪt/', 'flu (流/波动) + uate → 像水波一样起伏', 'v.', '波动；涨落；起伏', '六级/雅思', 'Oil prices fluctuated wildly.', '原油价格剧烈波动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 5, 'affluent', '/ˈæfluənt/', 'af (丰富) + flu (流) + ent → 财富大量流向其中', 'adj.', '富裕的；丰富的', '雅思/GRE', 'They live in an affluent neighborhood.', '他们住在富人区。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 6, 'superfluous', '/suːˈpɜːrfluəs/', 'super (超过) + flu (流) + ous → 流出来多余的', 'adj.', '多余的；过剩的', 'GRE', 'The essay has no superfluous details.', '文章没有多余细节。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 7, 'influx', '/ˈɪnflʌks/', 'in (向内) + flux (流) → 大量涌入', 'n.', '大量涌入；汇集', '雅思/托业', 'The city experienced an influx of tourists.', '城市迎来了大量游客涌入。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flu-/-flux-'), 8, 'mellifluous', '/məˈlɪfluəs/', 'melli (蜜) + flu (流) + ous → 声音像流淌的蜂蜜', 'adj.', '（声音）甜美的；悦耳流畅的', 'GRE', 'Her mellifluous voice entranced the room.', '她悦耳甜美的声音让全场倾倒。', 0, 0);

-- 061. -tract- 整单元是已有词根 -tract- 的重复（attract/contract/abstract/extract/distract/subtract 都已在库），
-- 不新建 root_units，只把两个真正新词合并进现有 -tract-（已有9个词，续写 sort_order 10/11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tract-'), 10, 'intractable', '/ɪnˈtræktəbl/', 'in (不) + tract (拉) + able → 拉不动/难驾驭的', 'adj.', '棘手的；难驾驭的', 'GRE', 'Inflation is an intractable problem.', '通胀是个棘手问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tract-'), 11, 'protract', '/prəˈtrækt/', 'pro (向前) + tract (拉) → 往前拉长时间', 'v.', '延长；拖延', 'GRE', 'Prolonged talks led to a protracted conflict.', '旷日持久的谈判导致冲突延长。', 0, 0);

-- 062. -val-/-vail- 整单元与已有词根 -val-/-vail- 完全重复（8个词全部已在库，Batch3 已执行），跳过不插入

-- 063. -sta-/-stit-/-sis- 整单元内容（station/stable/assist/constitute/substantial/obstacle/persist/static）
-- 已在 Batch3 的 056 号合并进现有 -sta-/-stat- 时全部插入过，跳过不插入

-- 064. -sid-/-sess- (坐/停留/安定)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sid-/-sess-', '坐/停留/安定', 'sid sess 坐停留安定明，评估居住主席清，附属沉淀审议在，解雇常驻记分明。', 64);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 1, 'assess', '/əˈses/', 'ad (朝向) + sess (坐/评定税收原指坐在旁边审评) → 评估', 'v.', '评定；评估；估价', '四级/托业', 'Experts assessed the damage caused by the storm.', '专家评估了暴风雨造成的损失。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 2, 'resident', '/ˈrezɪdənt/', 're (反复/长期) + sid (坐/住) + ent → 长期坐在某地的人', 'n./adj.', '居民；常驻的', '高考/托业', 'Local residents protested against the new tax.', '当地居民抗议新税。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 3, 'president', '/ˈprezɪdənt/', 'pre (在前面) + sid (坐) + ent → 坐在最前面主持会议的人', 'n.', '总统；校长；董事长', '初中/托业', 'The president gave a speech on TV.', '总统在电视上发表了演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 4, 'subsidiary', '/səbˈsɪdiəri/', 'sub (在下面) + sid (坐/支持) + iary → 在母公司下面支撑的子公司', 'n./adj.', '子公司；辅助的', '六级/雅思', 'The firm is a subsidiary of a major corporation.', '该企业是一家大集团的子公司。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 5, 'obsession', '/əbˈsesʃn/', 'ob (对着) + sess (坐/缠着) → 精神被长期缠着不放', 'n.', '执念；着迷；令人着迷的人或事', '六级/雅思', 'Collecting rare books became his obsession.', '收集稀有书籍成了他的执念。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 6, 'sediment', '/ˈsedɪmənt/', 'sed (坐/沉淀) + iment → 沉到水底坐下的物质', 'n.', '沉淀物；沉积岩', '雅思/GRE', 'River water contains mineral sediment.', '河水含有矿物质沉淀物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 7, 'supersede', '/ˌsuːpərˈsiːd/', 'super (在上面) + sede (坐) → 坐到别人上面去取代', 'v.', '取代；替代', 'GRE', 'New technology often supersedes the old.', '新技术经常取代旧技术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sid-/-sess-'), 8, 'dissident', '/ˈdɪsɪdənt/', 'dis (分开) + sid (坐) + ent → 坐在与主流群体对立面的人', 'n./adj.', '持异见者；异议的', 'GRE', 'Political dissidents were imprisoned.', '政治异见者遭到监禁。', 0, 0);

-- 065. -pend-/-pens- (悬挂/花费/称量)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pend-/-pens-', '悬挂/花费/称量', 'pend pens 悬挂花费称量明，悬而未决补偿清，支出悬挂开销在，赔偿悬念记分明。', 65);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 1, 'depend', '/dɪˈpend/', 'de (向下) + pend (悬挂) → 悬挂在……上面依靠', 'v.', '取决于；依靠；信赖', '初中/托业', 'Success depends on hard work.', '成功取决于努力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 2, 'expense', '/ɪkˈspens/', 'ex (出) + pens (花费/称量出的钱) → 支出', 'n.', '费用；开支；代价', '四级/托业', 'Travel expenses will be reimbursed.', '差旅费将予以报销。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 3, 'compensate', '/ˈkɑːmpenseɪt/', 'com (共同) + pens (权衡/补偿) + ate → 平衡补偿损失', 'v.', '补偿；赔偿', '六级/雅思', 'The company compensated him for the loss.', '公司就损失对进行了赔偿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 4, 'suspend', '/səˈspend/', 'sus (在下面) + pend (悬挂) → 挂在半空中', 'v.', '悬挂；暂停；延缓', '四级/托业', 'The match was suspended due to rain.', '比赛因雨暂停。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 5, 'pension', '/ˈpenʃn/', 'pens (支付的钱) + ion → 退休金', 'n.', '退休金；抚恤金', '高考/托业', 'He relies on his pension to live.', '他依靠退休金生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 6, 'impending', '/ɪmˈpendɪŋ/', 'im (压向) + pend (悬挂) → 悬在头顶即将来临的', 'adj.', '即将发生的；迫在眉睫的', '雅思/GRE', 'They braced themselves for the impending storm.', '他们做好了迎接即将来临的风暴的准备。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 7, 'pensive', '/ˈpensɪv/', 'pens (称量/沉思) + ive → 权衡思索的', 'adj.', '沉思的；心事重重的', 'GRE', 'She looked pensive by the window.', '她靠在窗前显得心事重重。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pend-/-pens-'), 8, 'dispense', '/dɪˈspens/', 'dis (分发) + pens (称量/花费) → 称量好分发出去', 'v.', '分发；分配；免除', 'GRE/托业', 'Pharmacists dispense medicine to patients.', '药剂师向病人分发配药。', 0, 0);

-- 066. -solv-/-solut- (松开/溶解/解决)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-solv-/-solut-', '松开/溶解/解决', 'solv solut 松开溶解解决明，溶液绝对绝对清，解散绝对溶解在，绝对解析记分明。', 66);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 1, 'solve', '/sɑːlv/', 'solv (松开/解开) → 把难题解开', 'v.', '解决；解答', '初中/托业', 'Scientists solved the complex math puzzle.', '科学家们解决了复杂的数学谜题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 2, 'solution', '/səˈluːʃn/', 'solut (解开/溶解) + ion → 解决方案或溶液', 'n.', '解决方案；溶液', '初中/托业', 'We need to find a solution to the problem.', '我们需要找到解决问题的办法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 3, 'absolute', '/ˈæbsəluːt/', 'ab (离) + solute (解开/不受约束的) → 完全独立不受限制的', 'adj.', '绝对的；完全的', '四级/托业', 'There is no absolute truth here.', '这里没有绝对的真理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 4, 'dissolve', '/dɪˈzɑːlv/', 'dis (散开) + solve (松开/溶解) → 固体溶解散开', 'v.', '溶解；解散（议会/婚姻）', '四级/托业', 'Salt dissolves easily in warm water.', '盐在温水中很容易溶解。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 5, 'solvent', '/ˈsɑːlvənt/', 'solv (溶解) + ent → 能溶解其他物质的液体', 'n./adj.', '溶剂；有偿付能力的', '六级/雅思', 'Water is a universal solvent.', '水是一种通用溶剂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 6, 'resolute', '/ˈrezəluːt/', 're (加强) + solute (解开/坚决的) → 意志坚定不摇摆的', 'adj.', '坚决的；果断的', 'GRE', 'She remained resolute in her decision.', '她在决定上依然非常坚决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 7, 'absolve', '/əbˈzɑːlv/', 'ab (免除) + solve (解开束缚) → 免除罪责', 'v.', '赦免；免除（责任/罪行）', 'GRE', 'The priest absolved him of his sins.', '牧师赦免了他的罪过。', 0, 0),
((SELECT id FROM root_units WHERE root = '-solv-/-solut-'), 8, 'irresolute', '/ɪˈrezəluːt/', 'ir (不) + resolute (坚决的) → 优柔寡断的', 'adj.', '优柔寡断的；犹豫不决的', 'GRE', 'His irresolute behavior cost them the deal.', '他犹豫不决的行为让他们失去了这笔交易。', 0, 0);

-- 067. -plic-/-ploy-/-plex- (重叠/折叠/复杂)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plic-/-ploy-/-plex-', '重叠/折叠/复杂', 'plic ploy plex 重叠折叠复杂明，申请复杂应用清，暗示复杂组合在，复杂倍数记分明。', 67);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 1, 'complex', '/ˈkɑːmpleks/', 'com (共同) + plex (重叠交织) → 许多层交织在一起', 'adj./n.', '复杂的；综合体', '初中/托业', 'The human brain is a complex organ.', '人脑是一个复杂的器官。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 2, 'apply', '/əˈplaɪ/', 'ap (=ad 去) + ply (=plic 折叠贴合) → 把表格贴合上去申请', 'v.', '申请；应用；涂抹', '初中/托业', 'She applied for a scholarship.', '她申请了一项奖学金。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 3, 'employ', '/ɪmˈplɔɪ/', 'em (进入) + ploy (=ploy 运用/折叠安排) → 让人投入工作', 'v.', '雇佣；使用', '初中/托业', 'The factory employs over 300 workers.', '这家工厂雇佣了300多名工人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 4, 'complicate', '/ˈkɑːmplɪkeɪt/', 'com (共同) + plic (折叠) + ate → 折叠到一块变得复杂', 'v.', '使复杂化；使混乱', '四级/托业', 'Don''t complicate matters further.', '不要把事情进一步复杂化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 5, 'implicate', '/ˈɪmplɪkeɪt/', 'im (进入) + plic (折叠) → 卷入复杂的事件中', 'v.', '牵连；暗示；意味', '六级/雅思', 'New evidence implicated the suspect in the crime.', '新证据将嫌疑人牵连进犯罪中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 6, 'duplicate', '/ˈduːplɪkeɪt/', 'du (二) + plic (折叠/倍数) → 折成两份一样的', 'v./n./adj.', '复制；复印件；两倍的', '四级/托业', 'Please make a duplicate of this key.', '请复制一把这钥匙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 7, 'explicit', '/ɪkˈsplɪsɪt/', 'ex (向外) + plicit (展开/不折叠的) → 毫无保留摊开的', 'adj.', '明确的；清晰的；直率的', '雅思/GRE', 'Give explicit instructions to the team.', '给团队明确的指示。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plic-/-ploy-/-plex-'), 8, 'complicity', '/kəmˈplɪsəti/', 'com (共同) + plic (卷入) + ity → 共同卷入犯罪合谋', 'n.', '同谋；共犯；串通', 'GRE', 'He was accused of complicity in the robbery.', '他被指控涉嫌参与抢劫案。', 0, 0);

-- 068. -strict-/-string- (拉紧/束缚/严厉)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-strict-/-string-', '拉紧/束缚/严厉', 'strict string 拉紧束缚严厉明，严格限制收紧清，压制束缚限制在，严厉收缩记分明。', 68);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 1, 'strict', '/strɪkt/', 'strict (拉紧) → 绷得很紧的 / 规矩严厉的', 'adj.', '严格的；严厉的', '初中/托业', 'The teacher has strict rules in class.', '老师在课堂上有严格的规矩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 2, 'restrict', '/rɪˈstrɪkt/', 're (回/向内) + strict (拉紧) → 往回收紧限制', 'v.', '限制；约束；限定', '四级/托业', 'Speed limits restrict drivers to 60 mph.', '速度限制将司机车速限制在60英里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 3, 'district', '/ˈdɪstrɪkt/', 'dis (分开) + strict (划定的界限) → 划分出的行政区域', 'n.', '区；行政区；地区', '初中/托业', 'He lives in the business district of the city.', '他住在城市的商业区。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 4, 'stringent', '/ˈstrɪndʒənt/', 'string (拉紧) + ent → 绷得极紧的极其严格的', 'adj.', '严厉的；（规章等）严格的', '六级/雅思', 'The bank imposed stringent lending conditions.', '银行实施了极其严格的放贷条件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 5, 'constrict', '/kənˈstrɪkt/', 'con (共同) + strict (收紧) → 四周向中心收紧', 'v.', '收缩；压缩；束缚', 'GRE/雅思', 'Cold temperatures cause blood vessels to constrict.', '低温导致血管收缩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 6, 'astringent', '/əˈstrɪndʒənt/', 'ad (向) + string (收紧) + ent → 収敛紧缩的', 'adj./n.', '收敛性的；严酷的；收敛剂', 'GRE', 'The manager adopted astringent cost-cutting measures.', '经理采取了严厉的削减成本措施。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 7, 'restricted', '/rɪˈstrɪktɪd/', 'restrict (限制) + ed → 被限制的', 'adj.', '受限制的；机密的', '高考/托业', 'Access to the laboratory is restricted.', '实验室禁止随意进入。', 0, 0),
((SELECT id FROM root_units WHERE root = '-strict-/-string-'), 8, 'stricture', '/ˈstrɪktʃər/', 'strict (严厉) + ure → 苛刻的批评指责', 'n.', '严厉批评；非难；狭窄', 'GRE', 'She faced harsh strictures from critics.', '她面临着来自评论家的严厉指责。', 0, 0);

-- 069. -rupt- 整单元（interrupt/rupture/bankrupt/corrupt/abrupt/disrupt）与已有词根 -rupt- 完全重复，
-- 唯一不在库里的 bankrupting 只是 bankrupt 的 -ing 变形，价值不大，整单元跳过不插入

-- 070. -sect- (切割/划分/部门)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sect-', '切割/划分/部门', 'sect 切割划分部门明，剖析部分昆虫清，切开交集分割在，切除分段记分明。', 70);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sect-'), 1, 'section', '/ˈsekʃn/', 'sect (切开) + ion → 切下来的一部分', 'n.', '部分；部门；切片；章节', '初中/托业', 'Read the first section of the report.', '阅读报告的第一部分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 2, 'insect', '/ˈɪnsekt/', 'in (内部) + sect (切痕) → 身体有明显节状切割痕迹的动物', 'n.', '昆虫', '初中/托业', 'Bees and butterflies are common insects.', '蜜蜂和蝴蝶是常见的昆虫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 3, 'intersect', '/ˌɪntərˈsekt/', 'inter (在中间) + sect (切割) → 两条线在中间互相切过', 'v.', '相交；交叉', '四级/托业', 'The two main roads intersect at the town center.', '两条主路在镇中心相交。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 4, 'dissect', '/dɪˈsekt/', 'dis (分离) + sect (切割) → 解剖开来研究', 'v.', '解剖；仔细分析', '六级/雅思', 'Biology students dissected a frog in class.', '生物课上学生们解剖了一只青蛙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 5, 'transect', '/trænˈsekt/', 'trans (横跨) + sect (切割) → 横切；样条剖面', 'v./n.', '横切；横断测量', 'GRE', 'Researchers made a ecological transect.', '研究人员做了一条生态横断面。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 6, 'vivisect', '/ˈvɪvɪsekt/', 'vivi (活体) + sect (切割) → 活体解剖', 'v.', '活体解剖', 'GRE', 'Animal rights activists protest when scientists vivisect animals.', '当科学家活体解剖动物时，动物保护人士会抗议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 7, 'bisect', '/baɪˈsekt/', 'bi (两部分) + sect (切) → 从中间切成两半', 'v.', '平分；二等分', '雅思/托业', 'A line was drawn to bisect the angle.', '画了一条线来平分这个角。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sect-'), 8, 'sectional', '/ˈsekʃənl/', 'section (部门) + al → 属于部门或区域的', 'adj.', '局部的；分段的；派系的', 'GRE', 'Sectional interests should not override national welfare.', '局部派系利益不应凌驾于国家福利之上。', 0, 0);

-- ========================================================
-- Batch 5: Roots 071 to 100 (Advanced Academic & GRE Series) —— 已于 2026-11-02 执行到生产库。
-- 处理记录：071(-terr-) 只合并 Mediterranean+interment 进现有 -terr-；
-- 063(-sta-/-stit-/-sis-) 整单元内容已在 Batch3 的 056 合并过，跳过；
-- 097(-grad-/-gress-) 只合并 graduate/regress/upgrade/gradual/transgress 进现有 -gress-；
-- 081~086 为原文占位注释（内容已在前面批次覆盖），没有实际 INSERT。
-- 下面这批内容不要重复执行
-- ========================================================

-- 071. -terr- 整单元与已有词根 -terr- 重复（territory/terrain/subterranean/extraterrestrial/territorial/terrace 都已在库），
-- 不新建 root_units，只把两个真正新词合并进现有 -terr-（已有8个词，续写 sort_order 9/10）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-terr-'), 9, 'Mediterranean', '/ˌmedɪtəˈreɪniən/', 'medi (中间) + terr (土地/海中间的陆地) + an → 地中海', 'n./adj.', '地中海；地中海地区的', '高考/托业', 'Olive trees thrive in the Mediterranean climate.', '橄榄树在地中海气候下生长茂盛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-terr-'), 10, 'interment', '/ɪnˈtɜːrmənt/', 'in (进入) + terr (土地/埋土) + ment → 埋进土里', 'n.', '埋葬；安葬', 'GRE', 'The private interment was attended by family.', '家族成员参加了私人的安葬仪式。', 0, 0);

-- 072. -spec-/-spic- (看/照镜子/外表)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-spec-/-spic-', '看/照镜子/外表', 'spec spic 看照镜子外表明，特别显眼眼镜清，窥视显而易见在，内省推测记分明。', 72);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 1, 'special', '/ˈspeʃl/', 'spec (看/外表出众的) → 与众不同的', 'adj.', '特别的；专门的', '初中/托业', 'Today is a special occasion.', '今天是特别的场合。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 2, 'conspicuous', '/kənˈspɪkjuəs/', 'con (完全) + spic (看) + uous → 极其引人注目的', 'adj.', '显眼的；明显的', '六级/雅思', 'Her bright red coat made her conspicuous.', '她鲜艳的红色大衣让她很显眼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 3, 'perspicacious', '/ˌpɜːrspɪˈkeɪʃəs/', 'per (穿透) + spic (看) + acious → 能看穿本质的', 'adj.', '有洞察力的；聪慧的', 'GRE', 'The detective made perspicacious observations.', '侦探做出了极具洞察力的观察。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 4, 'introspection', '/ˌɪntrəˈspekʃn/', 'intro (向内) + spect (看) + ion → 往自己内心看', 'n.', '内省；反省', '雅思/GRE', 'Meditation encourages spiritual introspection.', '冥想促进精神内省。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 5, 'speculate', '/ˈspekjuleɪt/', 'spec (看) + ulate → 远远观望并推测', 'v.', '推测；投机', '六级/雅思', 'Analysts speculate about the market trends.', '分析师推测市场趋势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 6, 'despise', '/dɪˈspaɪz/', 'de (向下) + spic (看) → 低头看不起', 'v.', '鄙视；看不起', '六级/雅思', 'He despises dishonesty in any form.', '他鄙视任何形式的不诚实。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 7, 'auspicious', '/ɔːˈspɪʃəs/', 'au (=avis 鸟) + spic (看鸟占卜) → 看到吉兆的', 'adj.', '吉利的；吉祥的', 'GRE', 'They chose an auspicious day for the wedding.', '他们为婚礼选择了一个吉利的日子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spec-/-spic-'), 8, 'perspicuous', '/pərˈspɪkjuəs/', 'per (穿透) + spic (看) + uous → 表达清晰透明的', 'adj.', '清晰明白的；明了的', 'GRE', 'His explanation was remarkably perspicuous.', '他的解释异常清晰明白。', 0, 0);

-- 073. -fid- (信任/信赖/忠诚)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fid-', '信任/信赖/忠诚', 'fid 信任信赖忠诚明，信心保密忠诚清，背叛自信依托在，泄密知己记分明。', 73);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fid-'), 1, 'confident', '/ˈkɑːnfɪdənt/', 'con (完全) + fid (信任) + ent → 对自己充满信任的', 'adj.', '自信的；确信的', '初中/托业', 'She is confident of passing the exam.', '她对通过考试很有信心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 2, 'confidential', '/ˌkɑːnfɪˈdenʃl/', 'confid (信任) + ential → 必须严格保密的', 'adj.', '机密的；保密的', '四级/托业', 'This document is strictly confidential.', '这份文件属于严格机密。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 3, 'fidelity', '/fɪˈdeləti/', 'fid (忠诚) + elity → 忠诚度/保真度', 'n.', '忠诚；忠实；（音频）保真度', '六级/雅思', 'Dogs are known for their absolute fidelity.', '狗以绝对忠诚闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 4, 'perfidious', '/pərˈfɪdiəs/', 'per (破坏) + fid (信任) + ious → 破坏信任背叛的', 'adj.', '背信弃义的；不忠的', 'GRE', 'He could not forgive his friend''s perfidious acts.', '他无法原谅朋友背信弃义的行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 5, 'confide', '/kənˈfaɪd/', 'con (完全) + fid (信任) → 把秘密托付给信任的人', 'v.', '吐露；倾诉；托付', '六级/雅思', 'She confided her secrets to her sister.', '她向姐姐倾诉了秘密。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 6, 'diffident', '/ˈdɪfɪdənt/', 'dis (不) + fid (信任) → 没有自信的', 'adj.', '羞怯的；缺乏自信的', 'GRE', 'The young writer was diffident about his work.', '年轻作家对自己的作品缺乏自信。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 7, 'infidel', '/ˈɪnfɪdel/', 'in (不) + fid (信奉宗教的) → 不信教或异教徒', 'n.', '异教徒；不信神者', 'GRE', 'History books tell of wars fought against infidels.', '历史书讲述了针对异教徒的战争。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fid-'), 8, 'confidant', '/ˈkɑːnfɪdænt/', 'con + fid + ant (人) → 值得信任倾诉的人', 'n.', '知己；密友', 'GRE', 'She was his most trusted confidant.', '她是他最信任的知己。', 0, 0);

-- 074. -sol- (太阳/单独/安慰)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sol-', '太阳/单独/安慰', 'sol 太阳单独安慰明，孤独安慰太阳清，太阳系孤立安慰在，荒凉绝唱记分明。', 74);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sol-'), 1, 'solar', '/ˈsoʊlər/', 'sol (太阳) + ar → 太阳的', 'adj.', '太阳的；太阳能的', '初中/托业', 'The house is powered by solar energy.', '这栋房子靠太阳能供电。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 2, 'solitary', '/ˈsɑːləteri/', 'sol (单独) + itary → 单独一个人呆着的', 'adj.', '孤独的；独自的；单个的', '六级/雅思', 'He led a solitary life in the mountains.', '他在山里过着孤独的生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 3, 'console', '/kənˈsoʊl/', 'con (共同) + sol (安慰) → 在旁给予安慰', 'v./n.', '安慰；抚慰；控制台', '六级/雅思', 'Friends tried to console her after the loss.', '失去亲人后朋友们试图安慰她。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 4, 'solitude', '/ˈsɑːlətuːd/', 'sol (单独) + itude → 独处的状态', 'n.', '独处；孤独；荒凉的地方', '雅思/GRE', 'She enjoyed the peace and solitude of the forest.', '她享受森林的平静与独处。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 5, 'desolate', '/ˈdesələt/', 'de (完全) + sol (孤独/荒芜) + ate → 一片荒凉孤寂的', 'adj.', '荒凉的；孤寂的；悲惨的', '雅思/GRE', 'The landscape was stark and desolate.', '风景光秃秃且一片荒凉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 6, 'soliloquy', '/səˈlɪləkwi/', 'sol (单独) + loqu (说话) → 戏剧中的独白', 'n.', '（戏剧）独白', 'GRE', 'Hamlet delivered his famous soliloquy.', '哈姆雷特发表了他著名的独白。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 7, 'solstice', '/ˈsɑːlstɪs/', 'sol (太阳) + stice (停下) → 太阳运行到极点的至日', 'n.', '至（夏至/冬至）', 'GRE', 'The summer solstice brings the longest day of year.', '夏至带来了全年最长的一天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sol-'), 8, 'parasol', '/ˈpærəsɑːl/', 'para (挡住) + sol (太阳) → 挡太阳的伞', 'n.', '遮阳伞', 'GRE', 'She carried a white lace parasol.', '她撑着一把白色蕾丝遮阳伞。', 0, 0);

-- 075. -nom-/-nomy- (法律/规则/管理/学问)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nom-/-nomy-', '法律/规则/管理/学问', 'nom nomy 法律规则学问明，经济天文学自主清，自治天文学规律在，经济学记分明。', 75);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 1, 'economy', '/ɪˈkɑːnəmi/', 'eco (家/环境) + nomy (管理/规则) → 持家管理的规则 / 经济', 'n.', '经济；节约', '初中/托业', 'Tourism is vital to the local economy.', '旅游业对当地经济至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 2, 'astronomy', '/əˈstrɑːnəmi/', 'astro (星星) + nomy (规则/学问) → 研究星星规律的科学', 'n.', '天文学', '六级/雅思', 'Galileo made major contributions to astronomy.', '伽利略对天文学做出了重大贡献。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 3, 'autonomy', '/ɔːˈtɑːnəmi/', 'auto (自己) + nomy (法律/规则) → 自己给自己定规则', 'n.', '自治；自主权', '雅思/GRE', 'The region was granted political autonomy.', '该地区获得了政治自治权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 4, 'gastronomy', '/ɡæˈstrɑːnəmi/', 'gastro (胃/肚子) + nomy (规则/学问) → 美食烹调学', 'n.', '美食学；烹饪法', 'GRE', 'France is world-famous for its gastronomy.', '法国以其美食烹调学闻名世界。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 5, 'taxonomy', '/tækˈsɑːnəmi/', 'taxo (分类) + nomy (规则) → 生物分类学规则', 'n.', '分类学；分类法', 'GRE', 'Plant taxonomy is complex.', '植物分类学很复杂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 6, 'binomial', '/baɪˈnoʊmiəl/', 'bi (二) + nom (名字/项) + ial → 二项式的', 'n./adj.', '二项式；双名法', 'GRE', 'The mathematical problem involved a binomial theorem.', '数学问题涉及二项式定理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 7, 'autonomous', '/ɔːˈtɑːnəməs/', 'auto (自己) + nom (规律) + ous → 自治的', 'adj.', '自治的；自主的', '雅思/GRE', 'An autonomous vehicle can drive itself.', '自动驾驶汽车可以自己行驶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nom-/-nomy-'), 8, 'economical', '/ˌiːkəˈnɑːmɪkl/', 'economy (经济) + ical → 节省开支的', 'adj.', '节约的；经济的', '四级/托业', 'Diesel cars are more economical to run.', '柴油车运营更经济节约。', 0, 0);

-- 076. -gen-/-gener- (产生/出生/种族/种类)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gen-/-gener-', '产生/出生/种族/种类', 'gen gener 产生出生种类明，一般代代基因清，原住民退化繁殖在，多样性记分明。', 76);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 1, 'general', '/ˈdʒenrəl/', 'gener (种类/大类) + al → 涉及全类总体的', 'adj./n.', '一般的；普遍的；将军', '初中/托业', 'There is a general consensus on the issue.', '在该问题上存在普遍共识。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 2, 'generate', '/ˈdʒenəreɪt/', 'gener (产生) + ate → 产生出能量或结果', 'v.', '产生；生成（电/热等）', '四级/托业', 'Wind turbines generate electricity.', '风力涡轮机产生发电。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 3, 'generation', '/ˌdʒenəˈreɪʃn/', 'gener (出生) + ation → 同一代人', 'n.', '一代人；产生；一代', '初中/托业', 'Younger generations care about the environment.', '年轻一代关心环境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 4, 'indigenous', '/ɪnˈdɪdʒənəs/', 'indi (内部) + gen (出生) + ous → 在当地土生土长的', 'adj.', '本土的；土著的', '雅思/GRE', 'Kangaroos are indigenous to Australia.', '袋鼠是澳大利亚本土特有的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 5, 'degenerate', '/dɪˈdʒenəreɪt/', 'de (向下) + gener (种族/品质) + ate → 品质往下退化', 'v./adj./n.', '退化；堕落；堕落的', 'GRE', 'Moral values are beginning to degenerate.', '道德价值观开始走向退化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 6, 'homogeneous', '/ˌhɑːməˈdʒiːniəs/', 'homo (相同) + gen (种类) + eous → 同一种族的', 'adj.', '同质的；由同类组成的', '雅思/GRE', 'The population is remarkably homogeneous.', '人口结构极其同质化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 7, 'heterogeneous', '/ˌhetərəˈdʒiːniəs/', 'hetero (不同) + gen (种类) → 异质多样的', 'adj.', '异质的；成分杂的', 'GRE', 'The city has a heterogeneous population.', '这座城市拥有多元异质的人口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gen-/-gener-'), 8, 'progeny', '/ˈprɑːdʒəni/', 'pro (向前) + gen (生殖) + y → 向前繁衍的后代', 'n.', '后代；子孙', 'GRE', 'The animal fiercely protects its progeny.', '动物激烈地保护自己的后代。', 0, 0);

-- 077. -grav-/-griev- (重/沉重/悲伤)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-grav-/-griev-', '重/沉重/悲伤', 'grav griev 重沉重悲伤明，重力抱怨沉重清，加重哀悼严重在，重力哀怨记分明。', 77);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 1, 'gravity', '/ˈɡrævəti/', 'grav (重) + ity → 地球吸引重力', 'n.', '重力；严重性；庄严', '四级/托业', 'Newton discovered the law of gravity.', '牛顿发现了万有引力定律。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 2, 'grieve', '/ɡriːv/', 'griev (沉重/心里感到很重) → 悲痛哀悼', 'v.', '悲痛；伤心；哀悼', '六级/雅思', 'Family and friends grieved for the loss.', '家人和朋友为不幸离世感到悲痛哀悼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 3, 'aggravate', '/ˈæɡrəveɪt/', 'ag (加强) + grav (重) + ate → 把事情加重恶化', 'v.', '加重；使恶化；激怒', '六级/雅思', 'Pollution can aggravate respiratory problems.', '污染会加重呼吸系统疾病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 4, 'grave', '/ɡreɪv/', 'grav (重/沉重的) → 严重的；坟墓', 'adj./n.', '严肃的；严重的；坟墓', '四级/托业', 'The situation is a matter of grave concern.', '情况是个严重关切的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 5, 'grievance', '/ˈɡriːvəns/', 'griev (悲伤/痛苦) + ance → 感到痛苦的不满投诉', 'n.', '委屈；怨恨；不平的事', '雅思/GRE', 'Workers filed a formal grievance against management.', '工人们对管理层提出了正式的怨恨投诉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 6, 'gravitate', '/ˈɡrævɪteɪt/', 'grav (重力) + itate → 受重力吸引向某处靠拢', 'v.', '被吸引；受重力作用趋向', 'GRE', 'Shoppers gravitate towards discount stores.', '购物者自然会被吸引向折扣店。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 7, 'aggrieved', '/əˈɡriːvd/', 'ag + griev (感受痛苦) + ed → 受委屈的', 'adj.', '受委屈的；权利受侵害的', 'GRE', 'Aggrieved customers demanded a full refund.', '受委屈的顾客要求全额退款。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grav-/-griev-'), 8, 'gravitas', '/ˈɡrævɪtɑːs/', 'grav (重) + itas → 庄重沉稳的气质', 'n.', '庄严；严肃；沉稳', 'GRE', 'The statesman spoke with great gravitas.', '这位政治家发言时带着极大的庄重沉稳。', 0, 0);

-- 078. -phan-/-phen- (显示/显现/现象)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-phan-/-phen-', '显示/显现/现象', 'phan phen 显示显现现象明，现象幽灵幻觉清，风光发光显现在，狂热幻影记分明。', 78);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 1, 'phenomenon', '/fəˈnɑːmɪnən/', 'phen (显示/发生) + omenon → 自然界显现的事物', 'n.', '现象；奇迹；杰出的人', '四级/托业', 'Aurora borealis is a stunning natural phenomenon.', '北极光是一种令人惊叹的自然现象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 2, 'phantom', '/ˈfæntəm/', 'phan (显示) + tom → 看得见却摸不着的幻影', 'n./adj.', '幽灵；幻影；虚幻的', '六级/雅思', 'He thought he saw a phantom in the dark.', '他以为自己在黑暗中看到了一个幽灵幻影。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 3, 'fantasy', '/ˈfæntəsi/', 'fant (=phan 显示) + asy → 大脑显现出的幻想', 'n./v.', '幻想；奇异小说', '初中/托业', 'She lives in a world of pure fantasy.', '她生活在一个纯粹幻想的世界里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 4, 'emphasis', '/ˈemfəsɪs/', 'em + phas (显示/说) + is → 强调显现出来', 'n.', '强调；重点', '四级/托业', 'The school places emphasis on practical skills.', '学校把重点放在实用技能上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 5, 'epiphany', '/ɪˈpɪfəni/', 'epi (在上面) + phan (显示) + y → 神迹突然显现 / 顿悟', 'n.', '顿悟；神显节', 'GRE', 'She had an epiphany and changed her career.', '她经历了一次顿悟并改变了职业生涯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 6, 'sycophant', '/ˈsɪkəfənt/', 'syco (无花果) + phant (显示) → 拍马屁献媚的人', 'n.', '谄媚者；马屁精', 'GRE', 'The boss was surrounded by sycophants.', '老板周围围满了马屁精。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 7, 'phenomenal', '/fəˈnɑːmɪnl/', 'phenomenon (现象) + al → 异乎寻常的', 'adj.', '惊人的；非凡的', '雅思/GRE', 'The movie was a phenomenal success.', '这部电影取得了非凡惊人的成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phan-/-phen-'), 8, 'diaphanous', '/daɪˈæfənəs/', 'dia (穿透) + phan (显示) + ous → 能透过光清晰显现的透明织物', 'adj.', '（织物）透明的；精致飘渺的', 'GRE', 'She wore a diaphanous silk dress.', '她穿着一件飘渺透明的丝绸连衣裙。', 0, 0);

-- 079. -plac- (平静/取悦/安慰)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plac-', '平静/取悦/安慰', 'plac 平静取悦安慰明，平静抚慰自满清，温和取悦安抚在，自满自得记分明。', 79);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plac-'), 1, 'place', '/pleɪs/', 'place (让人平静安居的地方) → 地点', 'n./v.', '地方；广场；放置', '初中/托业', 'This is a peaceful place to rest.', '这是个休息的平静好地方。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 2, 'placate', '/ˈpleɪkeɪt/', 'plac (平静/安慰) + ate → 使对方情绪平静下来', 'v.', '抚慰；平息；安抚', '六级/雅思', 'The company tried to placate angry customers.', '公司试图安抚愤怒的顾客。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 3, 'complacent', '/kəmˈpleɪsnt/', 'com (完全) + plac (平静/自我取悦) + ent → 自我感觉良好自满的', 'adj.', '自满的；自鸣得意的', '雅思/GRE', 'Success should not make us complacent.', '成功不应该让我们沾沾自喜自满。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 4, 'placid', '/ˈplæsɪd/', 'plac (平静) + id → 平静温和的', 'adj.', '平静的；温和的', '雅思/GRE', 'The lake was placid in the morning sun.', '晨光中的湖水平静温和。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 5, 'implacable', '/ɪmˈplækəbl/', 'im (不) + plac (平静) + able → 无法被抚平平静的', 'adj.', '难和解的；无法平息的', 'GRE', 'He showed implacable hostility toward his rivals.', '他对手显得毫无缓和余地、极难和解。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 6, 'complaisant', '/kəmˈpleɪzənt/', 'com + plac (取悦) + aisant → 愿意取悦顺从别人的', 'adj.', '讨好的；顺从的', 'GRE', 'She was too complaisant to argue.', '她太顺从讨好别人了，不愿争辩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 7, 'placebo', '/pləˈsiːboʊ/', 'place (取悦/使人安心的假药) → 安慰剂', 'n.', '安慰剂；无效对照药', 'GRE', 'Some patients improved after taking a placebo.', '有些病人在服用安慰剂后病情有所改善。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plac-'), 8, 'complacency', '/kəmˈpleɪsənsi/', 'complacent (自满) + ency → 自满情绪', 'n.', '自满；自鸣得意', 'GRE', 'Economic success can lead to complacency.', '经济成功容易导致自满情绪。', 0, 0);

-- 080. -sanct- (神圣/圣洁/庙宇)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sanct-', '神圣/圣洁/庙宇', 'sanct 神圣圣洁庙宇明，庇护所制裁圣洁清，净化神圣庇护在，制裁惩罚记分明。', 80);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sanct-'), 1, 'sanctuary', '/ˈsæŋktʃueri/', 'sanct (神圣/神殿) + uary → 神圣避难所', 'n.', '庇护所；鸟兽保护区；圣殿', '六级/雅思', 'Wildlife sanctuaries protect endangered species.', '野生动物保护区保护着濒危物种。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 2, 'sanction', '/ˈsæŋkʃn/', 'sanct (神圣立法认可) + ion → 正式批准或制裁', 'n./v.', '制裁；批准；认可', '六级/雅思', 'The UN imposed economic sanctions on the nation.', '联合国对该国实施了经济制裁。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 3, 'sanctify', '/ˈsæŋktɪfaɪ/', 'sanct (神圣) + ify (使……) → 使神圣化净化', 'v.', '使神圣；净化；承认合法', 'GRE', 'The church sanctified the marriage.', '教堂使这段婚姻变得神圣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 4, 'sanctimonious', '/ˌsæŋktɪˈmoʊniəs/', 'sanct (神圣) + imonious → 假装品德高尚道貌岸然的', 'adj.', '伪装虔诚的；假清高的', 'GRE', 'He gave a sanctimonious speech about honesty.', '他发表了一篇关于诚实的伪装虔诚假清高演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 5, 'sanctity', '/ˈsæŋktəti/', 'sanct (神圣) + ity (名词) → 圣洁不可侵犯性', 'n.', '神圣；圣洁', '雅思/GRE', 'They fought to protect the sanctity of life.', '他们为捍卫生命的神圣不可侵犯而战。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 6, 'unsanctified', '/ʌnˈsæŋktɪfaɪd/', 'un (不) + sanctified (神圣化的) → 未经圣化的', 'adj.', '未圣化的；不正当的', 'GRE', 'The custom was deemed unsanctified by traditions.', '这一习俗被传统视为不正当的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 7, 'sanctum', '/ˈsæŋktəm/', 'sanct (神圣) + um → 私人静修的圣殿', 'n.', '圣殿；私室；密室', 'GRE', 'He retreated to the quiet sanctum of his study.', '他退回到了自己书房安静的私室里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanct-'), 8, 'sanctioned', '/ˈsæŋkʃnd/', 'sanction (批准) + ed → 经官方正式批准的', 'adj.', '官方认可的；经批准的', '雅思/托业', 'The research was officially sanctioned by the university.', '该研究得到了大学的官方正式批准。', 0, 0);

-- 081. -mit-/-miss- (送/发射/允许) -> 已核对前文，此处作为扩展或完整版闭环确保不缺漏
-- 082. -pel-/-puls- (推/驱使/冲动)
-- 083. -ceiv-/-cept- (拿/抓/接收/理解)
-- 084. -sta-/-stit-/-sis- (立/站立/建立/稳定)
-- 085. -log-/-loqu- (言语/说话/逻辑)
-- 086. -cogn-/-gno- (知道/认知/了解)

-- 087. -terr-/-terr- (已在071定义，现补充全新词根 087: -temper-/ -tempor- 时间/温和)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-temper-/-tempor-', '时间/温和/节制', 'temper tempor 时间温和节制明，临时当代脾气清，临时调节温和在，气候同期记分明。', 87);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 1, 'temporary', '/ˈtempəreri/', 'tempor (时间) + ary → 只维持一段时间的', 'adj.', '临时的；暂时的', '初中/托业', 'She found a temporary job for the summer.', '她找了一份暑期临时工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 2, 'contemporary', '/kənˈtempəreri/', 'con (共同) + tempor (时间) + ary → 处于同一时期的', 'adj./n.', '当代的；同代人', '四级/托业', 'He is one of the leading contemporary artists.', '他是当代杰出的艺术家之一。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 3, 'temperature', '/ˈtemprətʃər/', 'temper (温度/温和) + ature → 冷热度', 'n.', '温度；体温', '初中/托业', 'Water boils at a temperature of 100°C.', '水在100摄氏度的温度下沸腾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 4, 'temperance', '/ˈtempərəns/', 'temper (节制) + ance → 戒酒克制', 'n.', '（饮酒等）节制；禁酒；脾气温和', '雅思/GRE', 'The movement promoted temperance and sobriety.', '该运动提倡节制和清醒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 5, 'extemporaneous', '/ɪkˌstempəˈreɪniəs/', 'ex (出) + tempor (时间/准备) + aneous → 不花时间准备的', 'adj.', '即兴的；无准备的', 'GRE', 'He gave an extemporaneous speech without notes.', '他没有看稿子做了一场即兴演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 6, 'temper', '/ˈtempər/', 'temper (节制/锻炼坚韧) → 脾气/锻炼', 'n./v.', '脾气；情绪；锻炼/回火', '四级/托业', 'He struggled to control his hot temper.', '他努力控制自己急躁的脾气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 7, 'temporize', '/ˈtempəraɪz/', 'tempor (时间) + ize → 拖延时间以观望', 'v.', '拖延；权宜应付；见风使舵', 'GRE', 'The government temporized while crisis grew.', '在危机加剧时政府采取了拖延观望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-temper-/-tempor-'), 8, 'temperate', '/ˈtempərət/', 'temper (节制/温和) + ate → 气候温和适度的', 'adj.', '（气候）温和的；克制的', '雅思/GRE', 'Britain has a temperate climate.', '英国拥有温和的气候。', 0, 0);

-- 088. -sent-/-sens- (感觉/感知/情感)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sent-/-sens-', '感觉/感知/情感', 'sent sens 感觉感知情感明，感觉同意敏感清，赞同灵敏感知在，感伤无感觉记分明。', 88);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 1, 'sense', '/sens/', 'sens (感觉) → 五官接收到的感觉', 'n./v.', '感觉；官能；意义；觉得', '初中/托业', 'Dogs have a sharp sense of smell.', '狗有敏锐的嗅觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 2, 'sensitive', '/ˈsensətɪv/', 'sens (感觉) + itive → 容易产生感觉的', 'adj.', '敏感的；易受伤害的', '四级/托业', 'Her skin is very sensitive to sunlight.', '她的皮肤对阳光非常敏感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 3, 'consent', '/kənˈsent/', 'con (共同) + sent (感觉/意愿) → 大家的意愿达成一致', 'v./n.', '同意；准许；赞同', '六级/雅思', 'Surgery requires the patient''s informed consent.', '手术需要患者的知情同意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 4, 'resent', '/rɪˈzent/', 're (反向) + sent (感觉) → 感到心里不舒服怨恨', 'v.', '怨恨；对……感到不满', '六级/雅思', 'He resented being treated like a child.', '他讨厌被当成小孩子对待。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 5, 'sentiment', '/ˈsentɪmənt/', 'sent (情感) + iment → 内心油然而生的情绪', 'n.', '感情；情绪；观点', '雅思/GRE', 'Public sentiment is turning against the policy.', '公众情绪正转为反对该政策。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 6, 'extrasensory', '/ˌekstrəsˈensəri/', 'extra (超) + sensory (感觉的) → 超出五官的感觉', 'adj.', '超感官的；特异功能的', 'GRE', 'Some people claim to have extrasensory perception.', '有些人声称自己拥有超感官知觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 7, 'sentimental', '/ˌsentɪˈmentl/', 'sentiment (情感) + al → 充满柔情多愁善感的', 'adj.', '多愁善感的；感情用事的', '四级/托业', 'She kept the old letters for sentimental reasons.', '她出于多愁善感的理由保留了旧信件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sent-/-sens-'), 8, 'dissent', '/dɪˈsent/', 'dis (分开/反对) + sent (意见/感觉) → 意见不合持不同看法', 'n./v.', '不同意；持异议', 'GRE', 'Two judges expressed legal dissent.', '两名法官表达了法律上的不同异议。', 0, 0);

-- 089. -apt-/-ept- (适合/能力/熟练)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-apt-/-ept-', '适合/能力/熟练', 'apt ept 适合能力熟练明，适应能力精明清，不当熟练适应在，笨拙合适记分明。', 89);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 1, 'adapt', '/əˈdæpt/', 'ad (去) + apt (适合) → 使适合环境/适应', 'v.', '适应；改编', '初中/托业', 'Animals adapt to changing environments.', '动物会适应不断变化的环境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 2, 'aptitude', '/ˈæptɪtuːd/', 'apt (适合/聪明) + itude → 天生适合某种才能', 'n.', '天资；天赋； aptitude 倾向', '六级/雅思', 'He has a strong aptitude for mathematics.', '他很有数学天赋。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 3, 'inept', '/ɪnˈept/', 'in (不) + ept (有能力的) → 没有能力的', 'adj.', '笨拙的；无能的', 'GRE', 'His inept handling of the crisis caused panic.', '他对危机无能笨拙的处理引起了恐慌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 4, 'adept', '/əˈdept/', 'ad (向) + ept (熟练/有能力) → 在某领域能力很熟练的', 'adj./n.', '内行的；熟练的；能手', '雅思/GRE', 'She is adept at solving complex puzzles.', '她擅长解开复杂的谜题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 5, 'adaptable', '/əˈdæptəbl/', 'adapt (适应) + able → 能够适应的', 'adj.', '能适应的；可改编的', '四级/托业', 'Software must be adaptable to user needs.', '软件必须能够适应用户需求。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 6, 'maladroit', '/ˌmæləˈdrɔɪt/', 'mal (坏) + droit (灵巧/非ept但同义关联) → 不灵巧笨拙的', 'adj.', '笨拙的；不老练的', 'GRE', 'His maladroit remarks offended guests.', '他笨拙的言辞冒犯了宾客。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 7, 'adaptation', '/ˌædæpˈteɪʃn/', 'adapt (适应) + ation → 适应过程/改编作品', 'n.', '适应；改编本', '四级/托业', 'The novel film adaptation was a huge hit.', '该小说的电影改编版大获成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-apt-/-ept-'), 8, 'apt', '/æpt/', 'apt (适合的) → 恰当的 / 倾向于', 'adj.', '恰当的；聪明的；易于……的', '雅思/GRE', 'That was a very apt description of the situation.', '那是对该局势非常恰当的描述。', 0, 0);

-- 090. -opt- (选择/愿望/最佳)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-opt-', '选择/愿望/最佳', 'opt 选择愿望最佳明，乐观选项最优清，领养选择乐观在，最佳选择记分明。', 90);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-opt-'), 1, 'option', '/ˈɑːpʃn/', 'opt (选择) + ion → 可供选择的项目', 'n.', '选项；选择权；选修课', '初中/托业', 'Students have several career options.', '学生们有几种职业选择。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 2, 'optional', '/ˈɑːpʃənl/', 'option (选择) + al → 不是强制的', 'adj.', '可选的；非强制的', '高考/托业', 'Attendance at the seminar is optional.', '研讨会出勤是可选的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 3, 'adopt', '/əˈdɑːpt/', 'ad (去) + opt (选择) → 选定并接收为自己的', 'v.', '收养；采纳；通过（法律）', '初中/托业', 'The couple decided to adopt a child.', '这对夫妇决定收养一个孩子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 4, 'optimal', '/ˈɑːptɪməl/', 'optim (最佳的) + al → 最理想的状态', 'adj.', '最佳的；最理想的', '六级/雅思', 'The plant grows under optimal conditions.', '这种植物在最理想的条件下生长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 5, 'optimistic', '/ˌɑːptɪˈmɪstɪk/', 'optim (最佳) + istic → 对未来抱最好期待的', 'adj.', '乐观的；乐观主义的', '初中/托业', 'She remains optimistic about the future.', '她对未来保持乐观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 6, 'optimum', '/ˈɑːptɪməm/', 'optimum (最佳结果) → 最适宜度', 'n./adj.', '最适宜；最佳条件', '雅思/GRE', 'Find the optimum temperature for fermentation.', '找到发酵的最适宜温度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 7, 'coopt', '/koʊˈɑːpt/', 'co (共同) + opt (选择) → 吸收合并 / 招安', 'v.', '吸收同化；指派；拉拢', 'GRE', 'The committee co-opted two new members.', '委员会吸收了两位新成员。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-'), 8, 'opt out', '/ɑːpt aʊt/ (短语)', 'opt (选择) + out (出去) → 明确选择退出', 'v. (phr.)', '选择退出；决定不参加', '雅思/托业', 'Employees can opt out of the pension scheme.', '员工可以选择退出养老金计划。', 0, 0);

-- 091. -radic- (根基/根本)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-radic-', '根基/根本', 'radic 根基根本明，彻底 radical 清，根除彻底激进在，激进根源记分明。', 91);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-radic-'), 1, 'radical', '/ˈrædɪkl/', 'radic (根) + al → 触及根基的/激进的', 'adj./n.', '激进的；根本的；彻底的', '六级/雅思', 'The party proposed radical economic reforms.', '该党提出了激进的经济改革方案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 2, 'eradicate', '/ɪˈrædɪkeɪt/', 'e (出) + radic (根) + ate → 连根拔起彻底消灭', 'v.', '根除；消灭', '六级/雅思', 'Global campaigns aim to eradicate polio.', '全球运动旨在根除小儿麻痹症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 3, 'radish', '/ˈrædɪʃ/', 'radic (根) + ish → 长在地里的根茎菜', 'n.', '小萝卜', '初中/托业', 'Add sliced radishes to the green salad.', '在蔬菜沙拉里加入切片萝卜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 4, 'radicle', '/ˈrædɪkl/', 'radic (根) + le (小后缀) → 植物的幼根', 'n.', '幼根；胚根', 'GRE', 'The seed germinated, showing a tiny radicle.', '种子发芽了，露出了细小的胚根。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 5, 'deracinate', '/dɪˈræsɪneɪt/', 'de (去除) + racin (=radic 根) + ate → 连根拔起', 'v.', '根除；使脱离本土环境', 'GRE', 'War deracinated thousands of refugees.', '战争使数千名难民背井离乡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 6, 'radicalism', '/ˈrædɪkəlɪzəm/', 'radical (激进) + ism → 激进主义', 'n.', '激进主义；激进思想', 'GRE', 'Political radicalism swept through the campus.', '政治激进主义席卷了校园。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 7, 'radically', '/ˈrædɪkli/', 'radical + ly → 根本性地', 'adv.', '根本地；彻底地', '四级/托业', 'Her life changed radically after graduation.', '毕业后她的生活发生了根本性的改变。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radic-'), 8, 'radication', '/ˌrædɪˈkeɪʃn/', 'radic (根) + ation → 生根扎根过程', 'n.', '扎根；生根', 'GRE', 'The successful radication of the trees ensured survival.', '树木成功扎根确保了存活。', 0, 0);

-- 092. -firm- (坚定/坚固/公司)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-firm-', '坚定/坚固/公司', 'firm 坚定坚固公司明，确认公司坚定清，证实确认坚固在，坚定不移记分明。', 92);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-firm-'), 1, 'firm', '/fɜːrm/', 'firm (坚固的) → 坚固的 / 商业机构公司', 'adj./n./v.', '坚固的；坚定的；公司', '初中/托业', 'She works for a law firm in New York.', '她在纽约一家律所工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 2, 'confirm', '/kənˈfɜːrm/', 'con (完全) + firm (坚定/证实) → 使得事情确凿坚定', 'v.', '证实；确认；批准', '初中/托业', 'Please confirm your flight reservation.', '请确认您的航班预订。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 3, 'affirm', '/əˈfɜːrm/', 'af (向) + firm (坚定宣称) → 坚定正面肯定', 'v.', '断言；肯定；证实', '六级/雅思', 'The court affirmed the previous verdict.', '法院维持了先前的判决肯定了结果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 4, 'infirm', '/ɪnˈfɜːrm/', 'in (不) + firm (坚固健康) → 身体不结实虚弱的', 'adj.', '体弱的；虚弱的（多指老人）', 'GRE', 'He cared for his infirm parents.', '他照顾他体弱多病的父母。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 5, 'infirmary', '/ɪnˈfɜːrməri/', 'infirm (体弱虚弱) + ary (场所) → 医务室', 'n.', '医务室；诊所；医院', '四级/托业', 'The student was taken to the school infirmary.', '那名学生被送到了学校医务室。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 6, 'firmly', '/ˈfɜːrmli/', 'firm (坚定) + ly → 坚定地', 'adv.', '坚决地；牢牢地', '初中/托业', 'She firmly believed in her dream.', '她坚信自己的梦想。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 7, 'confirmation', '/ˌkɑːnfərˈmeɪʃn/', 'confirm (确认) + ation → 确认函', 'n.', '确认；证明；批准', '四级/托业', 'You will receive an email confirmation soon.', '您很快会收到电子邮件确认。', 0, 0),
((SELECT id FROM root_units WHERE root = '-firm-'), 8, 'affirmation', '/ˌæfərˈmeɪʃn/', 'affirm (肯定) + ation → 肯定宣称', 'n.', '肯定；断言；主张', 'GRE', 'His speech was an affirmation of hope.', '他的演讲是对希望的坚定肯定。', 0, 0);

-- 093. -fluct-/-flux- (已在060详细覆盖，现替换为全新核心词根 -grav/gravs 或 -pend 已覆盖，更新为 -flat- 吹气/平坦)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-flat-', '吹气/气囊/平坦', 'flat 吹气平坦气囊明，充气通货膨胀清，吹拂平坦泄气在，膨胀浮夸记分明。', 93);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-flat-'), 1, 'flat', '/flæt/', 'flat (平坦) → 平坦的表面或公寓', 'adj./n./adv.', '平坦的；扁平的；公寓', '初中/托业', 'They live in a rented city flat.', '他们住在城市的一套租来公寓里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 2, 'inflate', '/ɪnˈfleɪt/', 'in (向内) + flat (吹气) → 往内部吹气膨胀', 'v.', '充气；使膨胀；使通货膨胀', '四级/托业', 'Remember to inflate the bicycle tires.', '记得给自行车轮胎充气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 3, 'deflate', '/diːˈfleɪt/', 'de (向下/出去) + flat (气) → 气放掉瘪下去', 'v.', '放气；使紧缩；使沮丧', '六级/雅思', 'The ball slowly deflated overnight.', '球在夜间慢慢瘪了放气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 4, 'inflation', '/ɪnˈfleɪʃn/', 'inflate (膨胀) + ion → 物价上涨通胀', 'n.', '通货膨胀；膨胀', '四级/托业', 'High inflation reduces the value of money.', '高通胀降低了货币价值。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 5, 'flamboyant', '/flæmˈbɔɪənt/', 'flam (火焰/吹气张扬) + boyant → 华丽炫耀的', 'adj.', '艳丽的；炫耀的；浮夸的', 'GRE', 'He is known for his flamboyant personality.', '他以其浮夸张扬的个性而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 6, 'flatulence', '/ˈflætʃuələns/', 'flat (产气) + ulence → 胃肠胀气', 'n.', '胃肠胀气；自负浮夸', 'GRE', 'Dietary changes can reduce stomach flatulence.', '饮食改变可以减少肠胃胀气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 7, 'deflation', '/diːˈfleɪʃn/', 'deflate (紧缩) + ion → 通货紧缩', 'n.', '通货紧缩；放气', '雅思/GRE', 'Economic policies aimed to prevent deflation.', '经济政策旨在防止通货紧缩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flat-'), 8, 'flatter', '/ˈflætər/', 'flat (拍平/拍马屁) → 把人拍平奉承', 'v.', '奉承；讨好；使显得漂亮', '四级/托业', 'He tried to flatter the boss for a promotion.', '他为了晋升试图奉承老板。', 0, 0);

-- 094. -flect-/-flex- (弯曲/折叠)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-flect-/-flex-', '弯曲/折叠', 'flect flex 弯曲折叠明，反射灵活屈曲清，反思折射灵活在，曲折反省记分明。', 94);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 1, 'flexible', '/ˈfleksəbl/', 'flex (弯曲) + ible (能) → 能够弯曲灵活的', 'adj.', '灵活的；可弯曲的；有弹性的', '初中/托业', 'Working hours are quite flexible here.', '这里的上班时间相当灵活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 2, 'reflect', '/rɪˈflekt/', 're (回) + flect (弯曲/光线折回) → 反射/反思', 'v.', '反射；反映；深思', '初中/托业', 'The calm lake reflected the blue sky.', '平静的水面反射出蓝天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 3, 'inflect', '/ɪnˈflekt/', 'in (向内) + flect (弯曲) → 语调弯曲变化', 'v.', '语调变化；屈折变化', 'GRE', 'Speakers inflect their voices to express emotion.', '演讲者通过语调变化表达情感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 4, 'deflect', '/dɪˈflekt/', 'de (偏离) + flect (弯曲) → 偏离方向挡开', 'v.', '使偏斜；使转向；避开', '六级/雅思', 'The shield deflected the incoming arrow.', '盾牌挡开并使射来的箭偏转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 5, 'reflection', '/rɪˈflekʃn/', 'reflect (反思) + ion → 倒影或反思', 'n.', '倒影；反思；反映', '四级/托业', 'She admired her reflection in the mirror.', '她欣赏镜子中的自己倒影。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 6, 'flexibility', '/ˌfleksəˈbɪləti/', 'flexible (灵活) + ity → 灵活性', 'n.', '灵活性；柔韧性', '四级/托业', 'Yoga improves body flexibility.', '瑜伽能提高身体柔韧性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 7, 'inflection', '/ɪnˈflekʃn/', 'inflect (屈折) + ion → 语调屈折', 'n.', '语调变化；词形屈折', 'GRE', 'Her voice had a subtle inflection of irony.', '她的声音带着一丝微妙的讽刺语调。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flect-/-flex-'), 8, 'genuflect', '/ˈdʒenjuflekt/', 'genu (膝盖) + flect (弯曲) → 屈膝下跪', 'v.', '屈膝（表示敬意或礼拜）', 'GRE', 'The worshippers genuflected at the altar.', '信徒们在圣坛前屈膝礼拜。', 0, 0);

-- 095. -fract-/-frag- (破裂/碎裂)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fract-/-frag-', '破裂/碎裂', 'fract frag 破裂碎裂明，碎片骨折打碎清，脆弱折射分形在，粉碎碎片记分明。', 95);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 1, 'fragile', '/ˈfrædʒl/', 'frag (碎) + ile (易……的) → 容易碎的', 'adj.', '易碎的；脆弱的', '初中/托业', 'Handle this glass vase with care; it is fragile.', '小心拿这只玻璃花瓶，它很易碎。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 2, 'fraction', '/ˈfrækʃn/', 'fract (碎裂/切开) + ion → 整体切碎的一小部分', 'n.', '分数；小部分；片断', '四级/托业', 'Only a fraction of the budget was spent.', '只花了一小部分预算。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 3, 'fracture', '/ˈfræktʃər/', 'fract (破裂) + ure → 骨头断裂', 'n./v.', '骨折；裂口；破裂', '六级/雅思', 'He suffered a leg fracture in the accident.', '他在事故中遭遇了腿部骨折。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 4, 'fragment', '/ˈfræɡmənt/', 'frag (碎) + ment (名词) → 打碎后的碎片', 'n./v.', '碎片；片段；使成碎片', '四级/托业', 'Archaeologists found pottery fragments.', '考古学家发现了陶器碎片。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 5, 'refract', '/rɪˈfrækt/', 're (回) + fract (折断) → 光线穿过介质折射弯曲', 'v.', '折射', '雅思/GRE', 'Prisms refract white light into a rainbow.', '三棱镜将白光折射成彩虹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 6, 'infringe', '/ɪnˈfrɪndʒ/', 'in (进入) + fring (=fract 打破) → 打破打破法律侵犯', 'v.', '侵犯（版权/权利）；违反', '六级/雅思', 'Downloading pirated music infringes copyright.', '下载盗版音乐侵犯了版权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 7, 'fragmentary', '/ˈfræɡməntəri/', 'fragment (碎片) + ary → 零碎不完整的', 'adj.', '支离破碎的；片断的', 'GRE', 'Only fragmentary records of the ancient text remain.', '古代文本只剩下支离破碎的记录。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 8, 'refraction', '/rɪˈfrækʃn/', 'refract (折射) + ion → 光线折射现象', 'n.', '折射', 'GRE', 'Light refraction explains optical illusions in water.', '光线折射解释了水中的光学幻觉。', 0, 0);

-- 096. -fus- (流淌/倾倒/融化)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fus-', '流淌/倾倒/融化', 'fus 流淌倾倒融化明，混乱融合注入清，弥漫扩散熔断在，繁复倾倒记分明。', 96);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fus-'), 1, 'confuse', '/kənˈfjuːz/', 'con (共同) + fuse (流淌到一起) → 思绪融到一起分不清', 'v.', '使困惑；混淆', '初中/托业', 'The similar instructions confused the students.', '相似的指令把学生们弄糊涂了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 2, 'refuse', '/rɪˈfjuːz/', 're (向后) + fuse (倾倒/接受) → 倒退拒绝', 'v.', '拒绝；拒收', '初中/托业', 'She refused to answer the question.', '她拒绝回答这个问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 3, 'profuse', '/prəˈfjuːs/', 'pro (向前/大量) + fuse (流淌) → 如泉水般大量涌出的', 'adj.', '极其丰富的；挥霍的；充沛的', 'GRE', 'He offered profuse apologies for the delay.', '他对延误表达了大量的诚挚歉意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 4, 'diffuse', '/dɪˈfjuːz/', 'dis (向四面八方) + fuse (流淌) → 四处扩散弥漫', 'v./adj.', '扩散；传播；弥漫的', '六级/雅思', 'Gas diffuses quickly in the air.', '气体在空气中迅速扩散弥漫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 5, 'fusion', '/ˈfjuːʒn/', 'fus (熔化/融合) + ion → 融为一体', 'n.', '熔合；融合；核聚变', '六级/雅思', 'Their music is a fusion of jazz and rock.', '他们的音乐是爵士乐与摇滚乐的融合。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 6, 'effusive', '/ɪˈfjuːsɪv/', 'ef (出) + fus (流淌) + ive → 情感如泉涌般奔放的', 'adj.', '热情奔放的；感情过分流露的', 'GRE', 'She gave him an effusive greeting at the airport.', '她在机场对给他以热情奔放的问候。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 7, 'infuse', '/ɪnˈfjuːz/', 'in (内部) + fuse (注入) → 把活力注入内部', 'v.', '灌输；注入；泡（茶）', 'GRE', 'The new manager infused fresh energy into the team.', '新经理为团队注入了新鲜活力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fus-'), 8, 'transfuse', '/trænsˈfjuːz/', 'trans (跨越) + fuse (流) → 血液从一人流到另一人', 'v.', '输血；注入', 'GRE', 'Doctors had to transfuse blood immediately.', '医生们必须立即进行输血。', 0, 0);

-- 097. -grad-/-gress- 与已有词根 -gress- 同源重叠（progress/aggressive/congress 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -gress-（已有6个词，续写 sort_order 7~11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gress-'), 7, 'graduate', '/ˈɡrædʒueɪt/', 'grad (级别/台阶) + uate → 走完台阶拿到学位', 'n./v.', '毕业生；毕业；本科生', '初中/托业', 'She graduated from university last year.', '她去年大学毕业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gress-'), 8, 'regress', '/rɪˈɡres/', 're (向后) + gress (走) → 倒退回老样子', 'v./n.', '退步；逆行；复归', '雅思/GRE', 'Stressed patients may sometimes regress in behavior.', '承受压力的病人在行为上有时可能会发生退步。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gress-'), 9, 'upgrade', '/ˈʌpɡreɪd/', 'up (向上) + grad (级别) → 提升级别', 'v./n.', '升级；提升', '初中/托业', 'You should upgrade your computer software.', '你应该升级你的电脑软件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gress-'), 10, 'gradual', '/ˈɡrædʒuəl/', 'grad (台阶) + ual → 一步一个台阶缓慢的', 'adj.', '逐渐的；平缓的', '四级/托业', 'There was a gradual change in climate.', '气候发生了逐渐的变化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gress-'), 11, 'transgress', '/trænzˈɡres/', 'trans (跨越) + gress (走) → 越过道德或法律边界', 'v.', '违背；越界；犯罪', 'GRE', 'He transgressed the rules of polite society.', '他违背了文明社会的礼仪规则。', 0, 0);

-- 098. -graph-/-gram- (写/图表/文字)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-graph-/-gram-', '写/图表/文字', 'graph gram 写图表文字明，照片电报日记清，传记地理图表在，心电图语意记分明。', 98);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 1, 'photograph', '/ˈfoʊtəɡræf/', 'photo (光) + graph (写/画) → 用光画出来的图像', 'n./v.', '照片；相片；拍照', '初中/托业', 'She took a beautiful photograph of sunset.', '她拍了一张美丽的日落照片。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 2, 'telegram', '/ˈtelɪɡræm/', 'tele (远距离) + gram (文字) → 远距离拍发传送的文字', 'n.', '电报', '四级/托业', 'He sent a telegram to announce his arrival.', '他发了一封电报宣告自己的到达。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 3, 'geography', '/dʒiˈɑːɡrəfi/', 'geo (地球) + graphy (写/描述) → 描述地球的学科', 'n.', '地理学；地形', '初中/托业', 'Geography includes the study of earth and climate.', '地理学包括对地球和气候的研究。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 4, 'diagram', '/ˈdaɪəɡræm/', 'dia (穿过/画线) + gram (图表) → 用线条勾勒的图解', 'n./v.', '图表；图解；画图表', '四级/托业', 'The manual contains helpful assembly diagrams.', '说明书包含有用的组装图解。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 5, 'biography', '/baɪˈɑːɡrəfi/', 'bio (生命) + graphy (写) → 记录他人一生的文字', 'n.', '传记', '四级/托业', 'She read a biography of Marie Curie.', '她读了一本居里夫人的传记。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 6, 'program', '/ˈproʊɡræm/', 'pro (预先) + gram (写好的条目) → 程序计划', 'n./v.', '程序；计划；编程', '初中/托业', 'He learned how to write computer programs.', '他学会了如何编写电脑程序。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 7, 'monogram', '/ˈmɑːnəɡræm/', 'mono (单) + gram (写) → 组合字母花押字', 'n.', '（姓名首字母交织的）字母组合图案', 'GRE', 'His shirts were embroidered with his monogram.', '他的衬衫上绣着他姓名的首字母组合图案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-graph-/-gram-'), 8, 'choreography', '/ˌkɔːriˈɑːɡrəfi/', 'choreo (舞蹈) + graphy (记录编写) → 舞蹈编排', 'n.', '舞蹈编导；编舞', 'GRE', 'The stage performance featured brilliant choreography.', '舞台表演以精湛的舞蹈编排为特色。', 0, 0);

-- 099. -gress- (已在097步走覆盖，现替换为全新核心词根 -habit-/ -hibit- 居住/持有/占据)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-habit-/-hibit-', '居住/持有/占据', 'habit hibit 居住持有占据明，习惯禁止栖息清，禁止抑制栖息在，习惯成自然记分明。', 99);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 1, 'habit', '/ˈhæbɪt/', 'habit (占据心灵/习惯) → 习惯', 'n.', '习惯；习俗', '初中/托业', 'Reading before bed is a good habit.', '睡前阅读是个好习惯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 2, 'exhibit', '/ɪɡˈzɪbɪt/', 'ex (向外) + hibit (持有/拿住) → 把收藏拿出来展示', 'v./n.', '展览；陈列；展品', '四级/托业', 'Museums exhibit ancient artifacts.', '博物馆陈列古代文物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 3, 'prohibit', '/prəˈhɪbɪt/', 'pro (在前/阻止) + hibit (持住) → 不让人持有或去做', 'v.', '禁止；阻止', '四级/托业', 'Smoking is strictly prohibited indoors.', '室内严禁吸烟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 4, 'inhabit', '/ɪnˈhæbɪt/', 'in (在内部) + habit (居住) → 居住在内部', 'v.', '居住于；栖息于', '六级/雅思', 'Various species inhabit the rainforest.', '各种物种栖息在热带雨林中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 5, 'cohabit', '/koʊˈhæbɪt/', 'co (共同) + habit (居住) → 共同同居', 'v.', '同居', '雅思/GRE', 'Unmarried couples choosing to cohabit has increased.', '选择同居的未婚夫妇增加了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 6, 'inhibiting', '/ɪnˈhɪbɪtɪŋ/', 'in (向内) + hibit (按住) + ing → 抑制阻碍的', 'adj.', '抑制的；压抑的', 'GRE', 'Social norms have an inhibiting effect on crime.', '社会规范对犯罪具有抑制作用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 7, 'habitat', '/ˈhæbɪtæt/', 'habit (居住) + at → 动物植物栖息的自然家园', 'n.', '（动植物的）栖息地', '四级/托业', 'Destruction of forest ruins animal habitats.', '森林破坏摧毁了动物栖息地。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habit-/-hibit-'), 8, 'exhibition', '/ˌeksɪˈbɪʃn/', 'exhibit (展览) + ion → 展览会', 'n.', '展览会；陈列展', '初中/托业', 'She attended an art exhibition downtown.', '她去市中心参观了一个艺术展。', 0, 0);

-- 100. -ject- (投掷/扔/发射)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ject-', '投掷/扔/发射', 'ject 投掷扔发射明，拒绝注射投影清，主观注射抛弃在，投射辞职记分明。', 100);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ject-'), 1, 'reject', '/rɪˈdʒekt/', 're (向后/反向) + ject (扔) → 扔回去拒绝', 'v./n.', '拒绝；排斥；不合格品', '初中/托业', 'The university rejected his application.', '大学拒绝了他的申请。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 2, 'project', '/ˈprɑːdʒekt/', 'pro (向前) + ject (投掷) → 向前投射的计划/项目', 'n./v.', '项目；计划；投影；凸出', '初中/托业', 'They are working on a new design project.', '他们正在做一个新设计项目。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 3, 'inject', '/ɪnˈdʒekt/', 'in (向内) + ject (投掷/打针) → 把液体打进体内', 'v.', '注射；注入', '四级/托业', 'Doctors injected medicine into the patient.', '医生给病人注射了药物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 4, 'subject', '/ˈsʌbdʒekt/', 'sub (在下面) + ject (投掷/压制) → 处在权力统治下的人/科目', 'n./adj./v.', '主题；科目；国民；使隶属', '初中/托业', 'English is my favorite school subject.', '英语是我最喜欢的学校科目。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 5, 'deject', '/dɪˈdʒekt/', 'de (向下) + ject (投掷精神) → 精气神被打下去', 'v.', '使沮丧；使灰心（常作 dejected）', 'GRE', 'He looked pale and dejected.', '他看起来脸色苍白且沮丧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 6, 'object', '/ˈɑːbdʒekt/', 'ob (对着/反对) + ject (扔) → 挡在前面反对的物体/客体', 'n./v.', '物体；客体；反对', '初中/托业', 'Many residents objected to the new plan.', '许多居民反对这个新计划。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 7, 'trajectory', '/trəˈdʒektəri/', 'trans (跨越) + ject (投掷) + ory → 抛射出去的运动轨迹', 'n.', '（抛射体飞行）轨迹；弹道', '雅思/GRE', 'The missile followed a predictable trajectory.', '导弹沿着可预测的轨迹飞行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ject-'), 8, 'conjecture', '/kənˈdʒektʃər/', 'con (共同) + ject (投掷想法) → 在脑海中把猜测抛到一起', 'n./v.', '推测；猜想', 'GRE', 'His theory was based on mere conjecture.', '他的理论仅仅建立在猜测之上。', 0, 0);


-- ========================================================
-- Batch 5: Roots 101 to 110
-- ========================================================

-- 101. -leg-/-lect- 与已有词根 -lect- 同源重叠（collect/elect/lecture 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -lect-（已有8个词，续写 sort_order 9~13）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lect-'), 9, 'legal', '/ˈliːɡl/', 'leg (法律) + al → 法律的', 'adj.', '法律的；合法的', '初中/托业', 'She took legal advice from a lawyer.', '她听取了律师的法律建议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lect-'), 10, 'legitimate', '/lɪˈdʒɪtɪmət/', 'leg (法律) + it + imate → 合乎法律的', 'adj./v.', '合法的；正当的；使合法', '六级/雅思', 'He had a legitimate reason for absence.', '他有正当的缺席理由。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lect-'), 11, 'intellect', '/ˈɪntəlekt/', 'intel (在中间) + lect (挑选/理解) → 能辨别理解的智力', 'n.', '智力；理解力；知识分子', '六级/雅思', 'Chess requires patience and intellect.', '国际象棋需要耐心和智力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lect-'), 12, 'legislate', '/ˈledʒɪsleɪt/', 'leg (法律) + is + late (提出) → 制定法律', 'v.', '立法；制定法律', '雅思/GRE', 'Parliament plans to legislate on safety.', '议会计划就安全问题立法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lect-'), 13, 'eclectic', '/ɪˈklektɪk/', 'ec (向外) + lect (选择) + ic → 兼收并蓄挑选出来的', 'adj.', '兼收并蓄的；折中的', 'GRE', 'Her music taste is remarkably eclectic.', '她的音乐品味非常兼收并蓄。', 0, 0);

-- 102. -lev- (举起/升起/变轻)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lev-', '举起/升起/变轻', 'lev 举起升起变轻明，电梯减轻缓解清，上升轻浮轻视在，消除缓解记分明。', 102);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lev-'), 1, 'elevator', '/ˈelɪveɪtər/', 'e (向上) + lev (升起) + ator → 把人举上楼的设备', 'n.', '电梯；升降机', '初中/托业', 'We took the elevator to the tenth floor.', '我们乘电梯上了十楼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 2, 'relieve', '/rɪˈliːv/', 're (加强) + lieve (=lev 变轻) → 减轻负担', 'v.', '缓解；减轻；解除', '四级/托业', 'Medication helped to relieve the pain.', '药物有助于缓解疼痛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 3, 'levy', '/ˈlevi/', 'lev (举起/征集) + y → 举手强行征集', 'v./n.', '征收（税款/罚款）；征税', '六级/托业', 'The government imposed a new fuel levy.', '政府征收了新的燃税。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 4, 'alleviate', '/əˈliːvieɪt/', 'al (去) + lev (变轻) + iate → 使重量减轻', 'v.', '减轻；缓和', '六级/雅思', 'Measures were taken to alleviate poverty.', '采取了措施来缓解贫困。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 5, 'levity', '/ˈlevəti/', 'lev (轻) + ity → 态度轻浮轻率', 'n.', '轻浮；轻率；轻微', 'GRE', 'His levity was inappropriate at the funeral.', '他的轻浮在葬礼上是不合时宜的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 6, 'elevate', '/ˈelɪveɪt/', 'e (向上) + lev (举起) + ate → 提升到高处', 'v.', '举起；提升；提高', '四级/托业', 'Reading elevates the mind.', '阅读提升心灵。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 7, 'relevant', '/ˈreləvənt/', 're + lev (抬起/相干) + ant → 拿得出来的有关联的', 'adj.', '相关的；切题的', '四级/托业', 'Please bring all relevant documents.', '请带上所有相关文件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lev-'), 8, 'irrelevant', '/ɪˈreləvənt/', 'ir (不) + relevant (相关的) → 不相关的', 'adj.', '无关的；不切题的', '四级/托业', 'His remarks were completely irrelevant.', '他的话完全无关紧要。', 0, 0);

-- 103. -lud-/-lus- (玩/戏弄/扮演)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lud-/-lus-', '玩/戏弄/扮演', 'lud lus 玩耍戏弄扮演明，前奏幻觉避开清，滑稽暗指勾结在，幻觉讽刺记分明。', 103);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 1, 'illusion', '/ɪˈluːʒn/', 'in (在内) + lus (戏弄/玩耍) + ion → 脑海里被戏弄出的假象', 'n.', '幻觉；错觉；假象', '四级/托业', 'Mirages create an optical illusion.', '海市蜃楼造成光学错觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 2, 'prelude', '/ˈpreljuːd/', 'pre (预先) + lud (戏弄/表演) → 正式演出前的前奏', 'n.', '前奏；序幕；先导', '六级/雅思', 'The meeting was a prelude to peace talks.', '该会议是和谈的前奏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 3, 'elude', '/ɪˈluːd/', 'e (向外) + lud (玩耍/巧妙逃开) + e → 巧妙耍弄避开', 'v.', '逃避；躲避；使……困惑', '六级/雅思', 'The criminal managed to elude the police.', '罪犯成功逃避了警察的追捕。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 4, 'allude', '/əˈluːd/', 'ad (向) + lud (玩耍/戏指) + e → 间接戏言提及', 'v.', '暗指；影射；间接提到', '雅思/GRE', 'She alluded to her painful past.', '她暗指了自己痛苦的过去。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 5, 'collude', '/kəˈluːd/', 'col (共同) + lud (玩耍/耍手段) + e → 串通一气', 'v.', '串通；勾结', 'GRE', 'They colluded to fix market prices.', '他们串通操纵市场价格。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 6, 'delude', '/dɪˈluːd/', 'de (偏离) + lud (戏弄) + e → 用手段戏弄欺骗', 'v.', '欺骗；哄骗', 'GRE', 'Don''t delude yourself into thinking it is easy.', '不要欺骗自己认为这很简单。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 7, 'ludicrous', '/ˈluːdɪkrəs/', 'lud (玩耍/戏弄) + icrous → 像滑稽戏一样可笑的', 'adj.', '荒谬的；滑稽可笑的', 'GRE', 'He made a ludicrous proposal.', '他提出了一个荒谬可笑的提议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lud-/-lus-'), 8, 'ludic', '/ˈluːdɪk/', 'lud (玩耍) + ic → 充满嬉戏趣味的', 'adj.', '有趣的；嬉戏的', 'GRE', 'The poet adopted a playful and ludic tone.', '诗人采用了俏皮有趣的语气。', 0, 0);

-- 104. -magn-/-maj- (大/宏大/主要)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-magn-/-maj-', '大/宏大/主要', 'magn maj 宏大主要庞大明，宏伟主要多数清，夸大专业宏大在，陛下宏伟记分明。', 104);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 1, 'major', '/ˈmeɪdʒər/', 'maj (大) + or → 大的 / 主要的', 'adj./n./v.', '主要的；主修；专业；少校', '初中/托业', 'Housing is a major expense for families.', '住房是家庭的主要开支。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 2, 'majority', '/məˈdʒɔːrəti/', 'major (大) + ity → 绝大多数人或物', 'n.', '多数；过半数', '初中/托业', 'The majority of members voted yes.', '大多数成员投了赞成票。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 3, 'magnificent', '/mæɡˈnɪfɪsnt/', 'magn (大) + fic (做) + ent → 做出宏大效果的', 'adj.', '宏伟的；壮丽的；极好的', '四级/托业', 'The palace has a magnificent garden.', '这座宫殿拥有宏伟的花园。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 4, 'magnify', '/ˈmæɡnɪfaɪ/', 'magn (大) + ify (使) → 放大', 'v.', '放大；夸大', '四级/托业', 'Microscopes magnify tiny objects.', '显微镜能放大微小物体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 5, 'magnitude', '/ˈmæɡnɪtuːd/', 'magn (大) + itude → 巨大程度/规模', 'n.', '巨大；规模；震级', '六级/雅思', 'We did not realize the magnitude of the problem.', '我们没有意识到问题的严重程度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 6, 'majesty', '/ˈmædʒəsti/', 'maj (大) + esty → 尊严威严/陛下', 'n.', '雄伟；威严；陛下', '六级/雅思', 'The mountains possess a quiet majesty.', '群山拥有沉静的雄伟气质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 7, 'magnanimous', '/mæɡˈnænɪməs/', 'magn (大) + anim (心灵) + ous → 心胸宽广大度的', 'adj.', '宽宏大量的；慷慨的', 'GRE', 'He was magnanimous in victory.', '他在获胜时表现得宽宏大量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 8, 'magnate', '/ˈmæɡneɪt/', 'magn (大) + ate (人) → 大人物/巨头', 'n.', '巨头；权贵；大企业主', 'GRE', 'He is a wealthy real estate magnate.', '他是一位富有地产巨头。', 0, 0);

-- 105. -med-/-midi- (中间/中等)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-med-/-midi-', '中间/中等', 'med midi 中间中等明，中等媒介地中清，调停平庸中间在，中世纪平记分明。', 105);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 1, 'medium', '/ˈmiːdiəm/', 'med (中间) + ium → 处于中间状态的 / 媒介', 'adj./n.', '中等的；媒介；手段', '初中/托业', 'He is of medium height.', '他是中等身材。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 2, 'media', '/ˈmiːdiə/', 'medium 的复数形式 → 传播媒介媒体', 'n.', '新闻媒体；大众传媒', '初中/托业', 'The story was widely reported by the media.', '这个故事被媒体广泛报道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 3, 'immediate', '/ɪˈmiːdiət/', 'im (无) + med (中间) + iate → 无中间间隔的/立知的', 'adj.', '立即的；直接的；紧靠的', '初中/托业', 'Take immediate action to resolve the issue.', '采取立即行动解决问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 4, 'intermediate', '/ˌɪntərˈmiːdiət/', 'inter (在……中间) + med (中等) + iate → 处于中级水平的', 'adj.', '中级的；中间的', '四级/托业', 'She is at an intermediate level in French.', '她的法语处于中级水平。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 5, 'mediate', '/ˈmiːdieɪt/', 'med (中间) + iate → 居中调停', 'v.', '调停；调解；斡旋', '六级/雅思', 'The diplomat tried to mediate between the sides.', '外交官试图在两派间调停。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 6, 'medieval', '/ˌmedˈiːvl/', 'medi (中间) + ev (时代) + al → 中世纪的', 'adj.', '中世纪的；古老的', '六级/雅思', 'They visited a medieval castle in Europe.', '他们参观了欧洲一座中世纪城堡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 7, 'mediocre', '/ˌmiːdiˈoʊkər/', 'medi (中间) + ocre (山峰) → 停在半山腰平庸的', 'adj.', '平庸的；平平无奇的', 'GRE', 'The film received mediocre reviews.', '这部电影收到了平庸评价。', 0, 0),
((SELECT id FROM root_units WHERE root = '-med-/-midi-'), 8, 'meditation', '/ˌmedɪˈteɪʃn/', 'med (沉思/调整中间状态) + ation → 冥想', 'n.', '冥想；沉思', '四级/托业', 'Daily meditation helps reduce stress.', '每天冥想有助于减少压力。', 0, 0);

-- 106. -mem-/-ment- (记忆/思考/心灵)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mem-/-ment-', '记忆/思考/心灵', 'mem ment 记忆心灵思考明，记忆精神提醒清，纪念评论纪念在，忘怀纪念记分明。', 106);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 1, 'memory', '/ˈmeməri/', 'mem (记忆) + ory → 记忆力', 'n.', '记忆；记忆力；回忆', '初中/托业', 'She has a good memory for names.', '她对名字有很好的记忆力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 2, 'mental', '/ˈmentl/', 'ment (心灵/大脑) + al → 精神心理的', 'adj.', '精神的；心理的；智力的', '初中/托业', 'Exercise improves physical and mental health.', '运动改善身心健康。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 3, 'remind', '/rɪˈmaɪnd/', 're (再次) + mind (=ment 思考) → 再次提起让人想起', 'v.', '提醒；使想起', '初中/托业', 'Please remind me to call the doctor.', '请提醒我给医生打电话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 4, 'mention', '/ˈmenʃn/', 'ment (思考/提起) + ion → 提到', 'v./n.', '提及；说起', '初中/托业', 'Did he mention the price during the meeting?', '他在会议期间提到价格了吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 5, 'commemorate', '/kəˈmeməreɪt/', 'com (共同) + mem (记忆) + orate → 大家一起缅怀纪念', 'v.', '纪念；庆祝', '六级/雅思', 'The statue commemorates fallen soldiers.', '这座雕像纪念牺牲的士兵。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 6, 'memorandum', '/ˌmeməˈrændəm/', 'mem (记忆) + orandum → 需要保留备忘的事事项', 'n.', '备忘录；便函', '六级/托业', 'The CEO issued an internal memorandum.', '首席执行官发布了一份内部备忘录。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 7, 'memento', '/məˈmentoʊ/', 'mem (记忆) + ento → 留作纪念的物品', 'n.', '纪念品；引起回忆的物品', 'GRE', 'She kept the ticket as a memento of the trip.', '她保留车票作为旅行纪念品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mem-/-ment-'), 8, 'dementia', '/dɪˈmenʃə/', 'de (失去) + ment (大脑智力) + ia → 失去脑力的病症', 'n.', '痴呆；脑力衰退', 'GRE', 'Alzheimer disease is a common form of dementia.', '阿尔茨海默病是常见的痴呆症形式。', 0, 0);

-- 107. -migr- (迁移/移动/移居)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-migr-', '迁移/移动/移居', 'migr 迁移移动移居明，迁移移民迁入清，移民迁移游牧在，流浪迁徙记分明。', 107);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-migr-'), 1, 'migrate', '/ˈmaɪɡreɪt/', 'migr (迁移) + ate → 移居', 'v.', '迁移；移居；按时洄游', '高考/托业', 'Birds migrate south for the winter.', '鸟类冬季向南迁移。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 2, 'emigrate', '/ˈemɪɡreɪt/', 'e (向外) + migr (迁移) + ate → 从本国移居出去', 'v.', '移居国外', '四级/托业', 'His family emigrated from Italy to America.', '他的家人从意大利移居到了美国。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 3, 'immigrate', '/ˈɪmɪɡreɪt/', 'im (向内) + migr (迁移) + ate → 从外国移居进来', 'v.', '外来移居', '四级/托业', 'They immigrated to Canada five years ago.', '他们五年前移居到了加拿大。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 4, 'migrant', '/ˈmaɪɡrənt/', 'migr (迁移) + ant (人/动物) → 迁移的人或动物', 'n./adj.', '候鸟；民工；迁移的', '六级/雅思', 'The farm hires seasonal migrant workers.', '农场雇佣季节性外来务工人员。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 5, 'migration', '/maɪˈɡreɪʃn/', 'migr (迁移) + ation → 迁移过程', 'n.', '大迁移；移居；定期迁徙', '四级/托业', 'The annual migration of wildebeests is famous.', '角马的每年大迁徙非常闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 6, 'immigrant', '/ˈɪmɪɡrənt/', 'im (向内) + migr + ant → 外来移民', 'n.', '外来移民', '高考/托业', 'The country was built by hard-working immigrants.', '这个国家是由勤劳的外来移民建设的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 7, 'transmigrate', '/trænsˈmaɪɡreɪt/', 'trans (跨越) + migr (迁移) + ate → 转世/跨国迁移', 'v.', '转世；迁居', 'GRE', 'Some ancient cultures believed souls transmigrate.', '某些古代文化相信灵魂会转世。', 0, 0),
((SELECT id FROM root_units WHERE root = '-migr-'), 8, 'migratory', '/ˈmaɪɡrətɔːri/', 'migr (迁移) + atory → 有迁徙习惯的', 'adj.', '迁徙的；游牧的', '雅思/GRE', 'Ducks are migratory birds.', '鸭子是迁徙性鸟类。', 0, 0);

-- 108. -min- (小/少/突出/伸出)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-min-', '小/少/突出/伸出', 'min 小少突出伸出明，微小分钟突出清，降低重要杰出在，威胁突出记分明。', 108);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-min-'), 1, 'minute', '/ˈmɪnɪt/', 'min (微小/细碎) + ute → 细碎划分的时间/分钟', 'n./adj.', '分钟；微小的；详细的', '初中/托业', 'Wait a minute, please.', '请稍等一分钟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 2, 'minor', '/ˈmaɪnər/', 'min (小) + or → 较小的/次要的', 'adj./n.', '次要的；未成年人；辅修', '初中/托业', 'It is only a minor issue.', '这只是个次要问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 3, 'minimum', '/ˈmɪnɪməm/', 'min (小) + imum → 最小值', 'n./adj.', '最小值；最低限度', '初中/托业', 'The job requires a minimum of two years experience.', '该工作要求最少两年经验。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 4, 'prominent', '/ˈprɑːmɪnənt/', 'pro (向前) + min (伸出) + ent → 向前伸出来的/显眼的', 'adj.', '杰出的；著名的；凸出的', '六级/雅思', 'He played a prominent role in the negotiation.', '他在谈判中发挥了杰出重要作用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 5, 'imminent', '/ˈɪmɪnənt/', 'im (向内/迫近) + min (伸出) + ent → 头顶伸出来迫近的', 'adj.', '迫在眉睫的；临近的', '雅思/GRE', 'The clouds suggest that rain is imminent.', '乌云表明暴雨迫在眉睫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 6, 'diminish', '/dɪˈmɪnɪʃ/', 'di (使) + min (小) + ish → 使变小减弱', 'v.', '减少；降低；贬低', '六级/雅思', 'The noise began to diminish slowly.', '噪音开始慢慢减弱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 7, 'miniature', '/ˈmɪnətʃər/', 'min (小) + iature → 微缩模型', 'adj./n.', '微型的；微缩模型', '六级/雅思', 'She collects miniature teacups.', '她收集微型茶杯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-min-'), 8, 'eminent', '/ˈemɪnənt/', 'e (向外) + min (突出) + ent → 向外突出显著的', 'adj.', '著名的；卓越的', 'GRE', 'An eminent surgeon performed the operation.', '一位卓越著名的外科医生主持了手术。', 0, 0);

-- 109. -mon-/-monit- (提醒/警告/监视)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mon-/-monit-', '提醒/警告/监视', 'mon monit 提醒警告监视明，监视器警告纪念清，告诫预兆指责在，警告监视记分明。', 109);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 1, 'monitor', '/ˈmɑːnɪtər/', 'monit (提醒/监视) + or → 监控器/班长', 'n./v.', '显示器；班长；监控', '初中/托业', 'Doctors monitor the patient status closely.', '医生密切监控病人状态。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 2, 'monument', '/ˈmɑːnjumənt/', 'mon (提醒/记忆) + ument → 让人记住历史的纪念碑', 'n.', '纪念碑；历史遗迹', '高考/托业', 'The city erected a marble monument.', '这座城市建立了一座大理石纪念碑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 3, 'admonish', '/ədˈmɑːnɪʃ/', 'ad (给予) + mon (警告) + ish → 正式警告规劝', 'v.', '告诫；警告；责备', 'GRE', 'The teacher admonished the boys for swearing.', '老师责备告诫了说脏话的男孩们。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 4, 'premonition', '/ˌpriːməˈnɪʃn/', 'pre (预先) + monit (警告) + ion → 预先出现的警示感', 'n.', '预感；预兆', 'GRE', 'She had a premonition that something was wrong.', '她有一种事情不对劲的预感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 5, 'summon', '/ˈsʌmən/', 'sub (隐秘) + mon (提醒/召唤) → 悄悄命令出席', 'v.', '召集；传唤；鼓起（勇气）', '六级/雅思', 'The king summoned his generals.', '国王召集了他的将军们。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 6, 'monitory', '/ˈmɑːnɪtɔːri/', 'monit (警告) + ory → 给予警示的', 'adj.', '警告的；告诫的', 'GRE', 'He received a monitory letter from his bank.', '他收到了银行发来的警告信。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 7, 'admonition', '/ˌædməˈnɪʃn/', 'admonish (告诫) + ition → 规劝忠告', 'n.', '告诫；警告', 'GRE', 'The judge gave a stern admonition.', '法官给出了严厉告诫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mon-/-monit-'), 8, 'demonstrate', '/ˈdemənstreɪt/', 'de (加强) + monstr (=mon 显现/提醒) + ate → 演示证明', 'v.', '演示；证明；示威游行', '四级/托业', 'The teacher demonstrated how to use software.', '老师演示了如何使用软件。', 0, 0);

-- 110. -mort-/-morb- (死亡/死寂/疾病)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mort-/-morb-', '死亡/死寂/疾病', 'mort morb 死亡死寂疾病明，凡人抵押病态清，不朽病态房贷在，死亡不朽记分明。', 110);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 1, 'mortal', '/ˈmɔːrtl/', 'mort (死亡) + al → 终有一死的凡人', 'adj./n.', '终有一死的；凡人', '六级/雅思', 'All men are mortal.', '人皆有一死。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 2, 'immortal', '/ɪˈmɔːrtl/', 'im (不) + mortal (死) → 不朽永生的', 'adj./n.', '不朽的；神仙', '六级/雅思', 'Shakespeare produced immortal poetry.', '莎士比亚创作了不朽的诗歌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 3, 'mortgage', '/ˈmɔːrɡɪdʒ/', 'mort (死/终身约定) + gage (誓约) → 房屋按揭抵押', 'n./v.', '抵押贷款；房屋贷款', '四级/托业', 'They took out a 30-year mortgage.', '他们办理了30年抵押贷款。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 4, 'morbid', '/ˈmɔːrbɪd/', 'morb (疾病/死亡) + id → 病态的/阴郁的', 'adj.', '病态的；阴郁的；令人毛骨悚然的', 'GRE', 'He has a morbid interest in crime novels.', '他对犯罪小说有病态的兴趣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 5, 'mortify', '/ˈmɔːrtɪfaɪ/', 'mort (死) + ify (使) → 让人想死羞愧难当', 'v.', '使屈辱；使难堪使受辱', 'GRE', 'I was mortified by his rude comment.', '我因他粗鲁的言论感到极其难堪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 6, 'mortuary', '/ˈmɔːrtʃueri/', 'mort (死) + uary (场所) → 停尸房', 'n.', '停尸房；殡仪馆', 'GRE', 'The body was moved to the hospital mortuary.', '遗体被送往医院停尸房。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 7, 'morbidity', '/mɔːrˈbɪdəti/', 'morbid (疾病) + ity → 发病率', 'n.', '发病率；病态', 'GRE', 'The study tracks disease morbidity rates.', '该研究跟踪疾病发病率。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mort-/-morb-'), 8, 'postmortem', '/ˌpoʊstˈmɔːrtəm/', 'post (之后) + mortem (死亡) → 验尸/事后剖析', 'n./adj.', '尸体解剖；事后分析', 'GRE', 'The team held a postmortem after project failed.', '项目失败后团队进行了事后剖析。', 0, 0);

-- ========================================================
-- Batch 6: Roots 111 to 120 —— 已于 2026-11-02 执行到生产库。
-- 处理记录：111(-nat-/-nasc-)、112(-nav-/-naut-) 与已有词根完全重复，只合并真正新词
-- （nascent/prenatal/renascence 进 -nat-；astronaut/nausea/nautical/nauseate 进 -nav-）
-- ========================================================

-- 111. -nat-/-nasc- 整单元与已有词根 -nat- 重复（nation/native/nature/innate/natural 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -nat-（已有8个词，续写 sort_order 9~11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nat-'), 9, 'nascent', '/ˈnæsnt/', 'nasc (诞生) + ent → 刚出生的发端期的', 'adj.', '初生的；萌芽期的', 'GRE', 'The nascent company shows great potential.', '这家初创萌芽期公司展示出巨大潜力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nat-'), 10, 'prenatal', '/ˌpriːˈneɪtl/', 'pre (预先/之前) + nat (出生) + al → 产前的', 'adj.', '出生前的；产前的', '雅思/托业', 'Pregnant women need regular prenatal care.', '孕妇需要定期产前检查。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nat-'), 11, 'renascence', '/rɪˈnæsns/', 're (重新) + nasc (诞生) + ence → 复兴新生', 'n.', '复兴；再生', 'GRE', 'The city experienced a cultural renascence.', '这座城市经历了文化复兴。', 0, 0);

-- 112. -nav-/-naut- 整单元与已有词根 -nav- 重复（navy/navigate/circumnavigate/navigation 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -nav-（已有8个词，续写 sort_order 9~12）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nav-'), 9, 'astronaut', '/ˈæstrənɔːt/', 'astro (星星) + naut (航行者) → 星际航行员', 'n.', '宇航员；航天员', '初中/托业', 'The astronaut spent months in space.', '宇航员在太空待了几月。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nav-'), 10, 'nausea', '/ˈnɔːziə/', 'naut (船) + ia (病) → 晕船引起恶心想吐', 'n.', '恶心；反胃', '六级/雅思', 'The drug may cause nausea and dizziness.', '这种药可能会引起恶心和头晕。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nav-'), 11, 'nautical', '/ˈnɔːtɪkl/', 'naut (船/海) + ical → 航海的', 'adj.', '航海的；海员的；船舶的', '雅思/GRE', 'A nautical mile is longer than land mile.', '一海里比陆地一英里长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nav-'), 12, 'nauseate', '/ˈnɔːzieɪt/', 'nausea (恶心) + ate → 使恶心作呕', 'v.', '使恶心；使厌恶', 'GRE', 'The foul smell nauseated the workers.', '难闻的气味让工人感到恶心。', 0, 0);

-- 113. -nov-/-ne- (新/新鲜/创新)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nov-/-ne-', '新/新鲜/创新', 'nov ne 新鲜创新极新明，小说新手创新清，革新初学者更新在，独特初学记分明。', 113);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 1, 'novel', '/ˈnɑːvl/', 'nov (新) + el → 新奇的新闻故事/长篇小说', 'n./adj.', '长篇小说；新奇的', '初中/托业', 'She enjoys reading historical novels.', '她喜欢读历史小说。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 2, 'novice', '/ˈnɑːvɪs/', 'nov (新) + ice (人) → 刚干这行的新手', 'n.', '新手；初学者', '六级/雅思', 'He is a novice at playing chess.', '他是下国际象棋的新手。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 3, 'innovate', '/ˈɪnəveɪt/', 'in (引入) + nov (新) + ate → 带来新意', 'v.', '创新；改革', '六级/雅思', 'Companies must innovate to stay competitive.', '公司必须创新以保持竞争力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 4, 'renovate', '/ˈrenəveɪt/', 're (重新) + nov (新) + ate → 翻修一新', 'v.', '翻新；修复；整修', '六级/托业', 'They plan to renovate the old farmhouse.', '他们计划翻新那座旧农舍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 5, 'neophyte', '/ˈniːəfaɪt/', 'neo (新) + phyte (植物/新栽) → 新手菜鸟', 'n.', '初学者；新手；新信徒', 'GRE', 'The course is designed for computing neophytes.', '该课程专为计算机初学者设计。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 6, 'novelty', '/ˈnɑːvlti/', 'novel (新奇) + ty → 新奇事物', 'n.', '新奇；新奇的事物', '雅思/GRE', 'Electric cars were once seen as a novelty.', '电动汽车曾被视为一种新奇事物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 7, 'neologism', '/niˈɑːlədʒɪzəm/', 'neo (新) + log (词汇) + ism → 新造的词', 'n.', '新词；新义', 'GRE', 'Tech industry generates many neologisms.', '科技产业创造了许多新词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nov-/-ne-'), 8, 'innovation', '/ˌɪnəˈveɪʃn/', 'innovate (创新) + ion → 创新产品', 'n.', '创新；新方法', '四级/托业', 'Technological innovation drives economy.', '技术创新推动经济发展。', 0, 0);

-- 114. -nounc-/-nunc- (宣告/发表/说出)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nounc-/-nunc-', '宣告/发表/说出', 'nounc nunc 宣告发表说出明，宣布放弃谴责清，公告否定告发在，谴责声明记分明。', 114);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 1, 'announce', '/əˈnaʊns/', 'ad (向) + nounc (宣告) + e → 向大家正式宣告', 'v.', '宣布；宣告；播报', '初中/托业', 'The government announced a new policy.', '政府宣布了一项新政策。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 2, 'pronounce', '/prəˈnaʊns/', 'pro (向前) + nounc (发声) + e → 正式大声发音宣告', 'v.', '发音；宣布；判决', '初中/托业', 'How do you pronounce this word?', '这个单词你怎么发音？', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 3, 'denounce', '/dɪˈnaʊns/', 'de (向下) + nounc (说) + e → 公开指责谴责', 'v.', '谴责；痛斥；告发', '六级/雅思', 'The leader denounces human rights violations.', '该领导人谴责侵犯人权的行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 4, 'renounce', '/rɪˈnaʊns/', 're (回/放弃) + nounc (宣告) + e → 正式开口放弃声明', 'v.', '放弃；声明断绝关系', '雅思/GRE', 'He renounced his claim to the throne.', '他放弃了对王位的继承要求。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 5, 'enunciate', '/ɪˈnʌnsieɪt/', 'e (向外) + nunc (说) + iate → 清楚吐字表明', 'v.', '清晰发音；阐明', 'GRE', 'She enunciated each word carefully.', '她仔细清晰地吐出每个词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 6, 'announcement', '/əˈnaʊnsmənt/', 'announce (宣告) + ment → 公告通知', 'n.', '公告；布告；通告', '初中/托业', 'Listen for airport train announcement.', '倾听机场列车广播通知。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 7, 'pronunciation', '/prəˌnʌnsiˈeɪʃn/', 'pronounce (发音) + iation → 发音结构', 'n.', '发音；读法', '初中/托业', 'His English pronunciation is clear.', '他的英语发音很清晰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nounc-/-nunc-'), 8, 'nuncio', '/ˈnʌnsioʊ/', 'nunc (宣告) + io → 教皇大使', 'n.', '（天主教教皇的）使节', 'GRE', 'The papal nuncio presented credentials.', '教皇使节递交了国书。', 0, 0);

-- 115. -oper- (工作/劳动/操作)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-oper-', '工作/劳动/操作', 'oper 工作劳动操作明，操作合作歌剧清，操作员有效合作在，巨著生效记分明。', 115);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-oper-'), 1, 'operate', '/ˈɑːpəreɪt/', 'oper (工作/操作) + ate → 动手术/运转机器', 'v.', '操作；运转；动手术；经营', '初中/托业', 'Can you operate this machine?', '你会操作这台机器吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 2, 'cooperate', '/koʊˈɑːpəreɪt/', 'co (共同) + oper (工作) + ate → 一起工作合作', 'v.', '合作；配合', '初中/托业', 'The companies agreed to cooperate.', '两家公司同意合作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 3, 'opera', '/ˈɑːprə/', 'oper (制作/艺术作品) + a → 大型歌剧作品', 'n.', '歌剧；歌剧院', '初中/托业', 'They went to watch an Italian opera.', '他们去看了一场意大利歌剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 4, 'inoperable', '/ɪnˈɑːpərəbl/', 'in (不) + oper (操作/手术) + able → 无法实施手术或运行的', 'adj.', '无法手术的；不能运转的', 'GRE', 'The tumor was declared inoperable.', '肿瘤被判定为无法手术切除。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 5, 'opus', '/ˈoʊpəs/', 'op (=oper 作品) + us → 艺术巨著', 'n.', '（杰出的）艺术作品；巨著', 'GRE', 'The symphony was considered his magnum opus.', '这部交响曲被视为他的集大成巨著。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 6, 'operator', '/ˈɑːpəreɪtər/', 'operate (操作) + or → 操作人员', 'n.', '操作员；接线员；经营者', '初中/托业', 'Speak to telephone operator for help.', '向电话接线员求助。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 7, 'cooperation', '/koʊˌɑːpəˈreɪʃn/', 'cooperate (合作) + ion → 合作', 'n.', '合作；协作', '初中/托业', 'International cooperation is essential.', '国际合作至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oper-'), 8, 'operational', '/ˌɑːpəˈreɪʃənl/', 'operation (操作) + al → 运营中的', 'adj.', '运转的；操作上的；准备就绪的', '四级/托业', 'The new system will be operational soon.', '新系统很快就会准备就绪运转。', 0, 0);

-- 116. -ordin- (秩序/命令/顺次)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ordin-', '秩序/命令/顺次', 'ordin 秩序命令顺次明，顺序协调平凡清，下属无规律协调在，异常协调记分明。', 116);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ordin-'), 1, 'order', '/ˈɔːrdər/', 'ord (=ordin 秩序) → 秩序/命令', 'n./v.', '顺序；秩序；命令；订购', '初中/托业', 'Keep your desk in good order.', '让你的桌子保持良好的秩序。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 2, 'ordinary', '/ˈɔːrdneri/', 'ordin (常规秩序) + ary → 平常按规律来的', 'adj.', '普通平淡的；平常的', '初中/托业', 'It was just an ordinary working day.', '这只是个普通平淡的工作日。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 3, 'coordinate', '/koʊˈɔːrdɪneɪt/', 'co (共同) + ordin (秩序) + ate → 使各方按秩序配合', 'v./adj./n.', '协调；配合；同等的', '四级/托业', 'She coordinates marketing campaigns.', '她协调配合市场营销活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 4, 'subordinate', '/səˈbɔːrdɪnət/', 'sub (下) + ordin (秩序) + ate → 处于下级秩序位置的', 'adj./n./v.', '下级的；次要的；部下', '六级/雅思', 'He treats his subordinates with respect.', '他尊重对待他的部下。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 5, 'extraordinary', '/ɪkˈstrɔːrdneri/', 'extra (超出) + ordinary (普通) → 超出常理秩序的', 'adj.', '非凡的；特别的；奇特的', '四级/托业', 'She demonstrated extraordinary talent.', '她展现出了非凡的才能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 6, 'inordinate', '/ɪnˈɔːrdɪnət/', 'in (不) + ordin (秩序/规矩) + ate → 不按常规规矩超量的', 'adj.', '过度的；无节制的', 'GRE', 'He spent an inordinate amount of time on it.', '他在上面花了无节制过多的时间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 7, 'ordain', '/ɔːrˈdeɪn/', 'ordin (命令/指派) → 正式命立任命', 'v.', '（宗教）授予圣职；注定；规定', 'GRE', 'He was ordained as a priest.', '他被授予圣职成为牧师。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ordin-'), 8, 'ordinance', '/ˈɔːrdɪnəns/', 'ordin (法令/命令) + ance → 地方颁布的法令', 'n.', '条例；法令', 'GRE', 'The city passed an ordinance against smoking.', '城市通过了一项禁止吸烟的法令。', 0, 0);

-- 117. -orig-/-ori- (升起/开始/起源)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-orig-/-ori-', '升起/开始/起源', 'orig ori 升起开始起源明，起源原始东方清，起初废除原貌在，取向东方记分明。', 117);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 1, 'origin', '/ˈɔːrɪdʒɪn/', 'orig (开始/起源) + in → 始发原点', 'n.', '起源；出身；起因', '初中/托业', 'The origin of the custom is unclear.', '这种习俗的起源尚不清楚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 2, 'original', '/əˈrɪdʒənl/', 'origin (起源) + al → 原始创新的', 'adj./n.', '原来的；独创的；原稿', '初中/托业', 'Keep a copy of the original document.', '保留一份原始文件的复印件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 3, 'orient', '/ˈɔːriənt/', 'ori (太阳升起) + ent → 太阳升起的东方 / 确定方向', 'n./v./adj.', '东方；朝向；使适应', '四级/托业', 'It takes time to orient yourself in new city.', '在新的城市里确定方向需要时间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 4, 'aboriginal', '/ˌæbəˈrɪdʒənl/', 'ab (从/自古) + original (原始) → 自古就在土生土长的', 'adj./n.', '土著的；土著居民', '雅思/GRE', 'Aboriginal art is famous in Australia.', '土著艺术在澳大利亚很闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 5, 'orientation', '/ˌɔːriənˈteɪʃn/', 'orient (适应/方向) + ation → 新人迎新培训', 'n.', '方向；定位；迎新培训', '四级/托业', 'Attend student orientation week.', '参加学生迎新周活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 6, 'originate', '/əˈrɪdʒɪneɪt/', 'orig (起源) + inate → 发源于', 'v.', '发源；产生；创立', '六级/雅思', 'The tradition originated in 19th century.', '这一传统发源于19世纪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 7, 'disorient', '/dɪsˈɔːrient/', 'dis (失去) + orient (方向) → 迷失方向', 'v.', '使迷失方向；使困惑', 'GRE', 'Bright lights disorient drivers.', '强光使司机迷失方向。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orig-/-ori-'), 8, 'originality', '/əˌrɪdʒəˈnæləti/', 'original (独创的) + ity → 独创力', 'n.', '独创性；新颖', '雅思/GRE', 'The design lacks originality.', '这个设计缺乏独创性。', 0, 0);

-- 118. -par- (准备/平等/产生/出现)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-par-', '准备/平等/产生/出现', 'par 准备平等产生明，准备同等相比清，出现消失分离开在，修理绝伦记分明。', 118);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-par-'), 1, 'prepare', '/prɪˈper/', 'pre (预先) + par (准备) + e → 预先做好准备', 'v.', '准备；预备', '初中/托业', 'We need to prepare for the meeting.', '我们需要为会议做准备。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 2, 'compare', '/kəmˈper/', 'com (共同) + par (平等) + e → 把两者平摊摆放在一起对比', 'v.', '比较；对比', '初中/托业', 'Compare prices before buying.', '购买前先比较价格。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 3, 'appear', '/əˈpɪr/', 'ad + pear (=par 出现) → 显现出来', 'v.', '出现；显现；看似', '初中/托业', 'A rainbow appeared in the sky.', '天空出现了彩虹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 4, 'disappear', '/ˌdɪsəˈpɪr/', 'dis (消失) + appear (出现) → 消失', 'v.', '消失；失踪', '初中/托业', 'The fog disappeared quickly.', '雾很快消失了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 5, 'parity', '/ˈpærəti/', 'par (平等) + ity → 同等平价状态', 'n.', '平等；同等；平价', 'GRE', 'The union demands pay parity.', '工会要求薪酬同等同工同酬。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 6, 'disparity', '/dɪˈspærəti/', 'dis (不) + parity (平等) → 不平等差距', 'n.', '差距；不平等；不同', '六级/雅思', 'There is economic disparity between regions.', '各地区之间存在经济差距。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 7, 'repair', '/rɪˈper/', 're (重新) + par (准备/好) → 重新整理好/修理', 'v./n.', '修理；修补', '初中/托业', 'He knows how to repair cars.', '他知道如何修理汽车。', 0, 0),
((SELECT id FROM root_units WHERE root = '-par-'), 8, 'peerless', '/ˈpɪrləs/', 'peer (=par 同等的人) + less (无) → 无可比拟绝伦的', 'adj.', '无双的；无比的', 'GRE', 'She is a singer of peerless talent.', '她是一位天赋无可比拟无双的歌手。', 0, 0);

-- 119. -part- (部分/分出/分开)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-part-', '部分/分出/分开', 'part 部分分出分开明，部分离开分离清，分伙局部的分离在，分派部分记分明。', 119);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-part-'), 1, 'part', '/pɑːrt/', 'part (部分) → 一部分', 'n./v./adv.', '部分；零件；角色；分离', '初中/托业', 'Auto parts are sold online.', '汽车零件在线销售。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 2, 'depart', '/dɪˈpɑːrt/', 'de (离开) + part (部分/地方) → 离去', 'v.', '离开；起飞；出发', '初中/托业', 'The train departs at 9 AM.', '列车上午9点出发。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 3, 'department', '/dɪˈpɑːrtmənt/', 'depart (分门别类) + ment → 部门科室', 'n.', '部门；系；局', '初中/托业', 'She works in accounting department.', '她在会计部门工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 4, 'partial', '/ˈpɑːrʃl/', 'part (部分) + ial → 局部的/偏袒一部分的', 'adj.', '部分的；偏袒的', '四级/托业', 'The project was only a partial success.', '该项目只是取得了部分成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 5, 'impartial', '/ɪmˈpɑːrʃl/', 'im (不) + partial (偏袒) → 不偏不倚公正的', 'adj.', '公正的；无偏见的', '六级/雅思', 'Judges must remain impartial.', '法官必须保持公正。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 6, 'particle', '/ˈpɑːrtɪkl/', 'part (部分) + icle (微小) → 微小的颗粒', 'n.', '微粒；颗粒；极小量', '四级/托业', 'Dust particles floated in air.', '灰尘微粒浮在空气中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 7, 'partition', '/pɑːrˈtɪʃn/', 'part (分开) + ition → 隔断隔板', 'n./v.', '隔断；分割；划分', 'GRE', 'Glass partition separates office rooms.', '玻璃隔断将办公室分隔开。', 0, 0),
((SELECT id FROM root_units WHERE root = '-part-'), 8, 'bipartisan', '/ˌbaɪpɑːrtɪzn/', 'bi (两) + partisan (党派) → 两党支持的', 'adj.', '两党的；代表两党利益的', 'GRE', 'The bill received bipartisan support.', '法案获得了两党支持。', 0, 0);

-- 120. -pass-/-pac- (迈步/和平/通行)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pass-/-pac-', '迈步/和平/通行', 'pass pac 迈步和平通行明，通过护照和平清，安抚平定步调在，乘客突破记分明。', 120);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 1, 'pass', '/pæs/', 'pass (迈步/通行) → 通过', 'v./n.', '通过；经过；通行证', '初中/托业', 'Did you pass the driving test?', '你通过驾照考试了吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 2, 'passenger', '/ˈpæsɪndʒər/', 'pass (通行/搭乘) + enger → 乘客', 'n.', '乘客；旅客', '初中/托业', 'All passengers must fasten seat belts.', '所有乘客必须系好安全带。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 3, 'peace', '/piːs/', 'pac (=pass 和平) + e → 和平', 'n.', '和平；平静', '初中/托业', 'World peace is wish of all people.', '世界和平是所有人的愿望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 4, 'pacify', '/ˈpæsɪfaɪ/', 'pac (和平) + ify (使) → 使平复安抚', 'v.', '抚慰；平息；安抚', 'GRE', 'Mother tried to pacify crying baby.', '母亲试图安抚哭泣的婴儿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 5, 'compass', '/ˈkʌmpəs/', 'com (共同) + pass (迈步/步调) → 引导步调方向的指南针', 'n./v.', '指南针；罗盘；范围', '四级/托业', 'Hikers use compass to navigate.', '徒步者使用指南针导航。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 6, 'surpass', '/sərˈpæs/', 'sur (超越) + pass (通过) → 超过胜过', 'v.', '超过；胜过；优于', '六级/雅思', 'Sales surpassed last year target.', '销售额超过去年目标。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 7, 'pacific', '/pəˈsɪfɪk/', 'pac (和平) + ific → 产生和平平静的/太平洋', 'adj./n.', '和平的；温和的；太平洋', '高考/托业', 'Pacific Ocean is largest ocean.', '太平洋是最大海洋。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pass-/-pac-'), 8, 'impasse', '/ˈɪmpæs/', 'im (不) + pass (通过) + e → 走不过去的死胡同僵局', 'n.', '僵局；死胡同', 'GRE', 'Talks reached an impasse.', '谈判陷入了僵局。', 0, 0);

-- ========================================================
-- Batch 7: Roots 121 to 130 —— 已于 2026-11-02 执行到生产库。
-- 处理记录：122(-phon-) 与已有词根完全重复，只合并真正新词
-- （cacophony/euphony/homophone 进现有 -phon-）
-- ========================================================

-- 121. -pet-/-petit- (追求/寻求/冲向)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pet-/-petit-', '追求/寻求/冲向', 'pet petit 追求寻求冲向明，竞争请求胃口清，重复胜任极快在，请愿竞争记分明。', 121);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 1, 'compete', '/kəmˈpiːt/', 'com (共同) + pet (追求) + e → 一起追求同一个目标竞争', 'v.', '竞争；比赛', '初中/托业', 'Athletes compete for gold medals.', '运动员竞争金牌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 2, 'petition', '/pəˈtɪʃn/', 'petit (请求/追求) + ion → 正式递交的请愿书', 'n./v.', '请愿书；诉状；请愿', '六级/雅思', 'Residents signed a petition for park.', '居民签署了建立公园的请愿书。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 3, 'appetite', '/ˈæpɪtaɪt/', 'ap (朝向) + pet (追求/想要) + ite → 内心追求食物的欲望', 'n.', '食欲；胃口；欲望', '四级/托业', 'Exercise gave him a good appetite.', '运动给了他好胃口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 4, 'repeat', '/rɪˈpiːt/', 're (再次) + peat (=pet 追求) → 再次追求做一遍', 'v./n.', '重复；重说', '初中/托业', 'Could you repeat your question?', '你能重复你的问题吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 5, 'competent', '/ˈkɑːmpɪtənt/', 'com (共同) + pet (胜任/能达到) + ent → 有能力追求胜任的', 'adj.', '能干的；胜任的', '四级/托业', 'She is a competent manager.', '她是一位胜任的经理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 6, 'impetuous', '/ɪmˈpetʃuəs/', 'im (向内) + pet (冲向) + uous → 猛冲不计后果的', 'adj.', '鲁莽的；冲动的', 'GRE', 'His impetuous decision led to trouble.', '他鲁莽的决定导致了麻烦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 7, 'impetus', '/ˈɪmpɪtəs/', 'im (向内) + pet (冲) + us → 推动向前冲的力量', 'n.', '推动力；促进', '雅思/GRE', 'The grant gave new impetus to research.', '拨款给研究注入了新推动力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pet-/-petit-'), 8, 'incompetent', '/ɪnˈkɑːmpɪtənt/', 'in (不) + competent (胜任) → 无能的', 'adj.', '无能力的；不胜任的', '四级/托业', 'An incompetent official was fired.', '一位不胜任的官员被解雇了。', 0, 0);

-- 122. -phon- 整单元与已有词根 -phon- 完全重复（phone/symphony/microphone/phonetics/megaphone 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -phon-（已有8个词，续写 sort_order 9~11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-phon-'), 9, 'cacophony', '/kəˈkɑːfəni/', 'caco (恶劣/丑陋) + phon (声音) + y → 刺耳难听的声音', 'n.', '刺耳的声音；杂音', 'GRE', 'City traffic created a cacophony.', '城市交通制造了刺耳杂音。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phon-'), 10, 'euphony', '/ˈjuːfəni/', 'eu (美好) + phon (声音) + y → 悦耳和谐的声音', 'n.', '悦耳的声音；声音和谐', 'GRE', 'The poem was celebrated for its euphony.', '这首诗因其声韵悦耳而广受赞誉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phon-'), 11, 'homophone', '/ˈhɑːməfoʊn/', 'homo (同) + phon (声音) + e → 同音不同字的词', 'n.', '同音异义词', '雅思/GRE', '"Bear" and "bare" are homophones.', 'Bear 和 bare 是同音异义词。', 0, 0);

-- 123. -phon-（已在122定义，此处替换为全新核心词根 -phob- 恐惧/厌恶）
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-phob-', '恐惧/厌恶', 'phob 恐惧厌恶极怕明，恐惧恐高密闭清，恐水疏水恐惧在，恐怖仇外记分明。', 123);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-phob-'), 1, 'phobia', '/ˈfoʊbiə/', 'phob (恐惧) + ia (病症) → 恐怖症', 'n.', '恐惧症；极其恐惧', '六级/雅思', 'She has a phobia of spiders.', '她对蜘蛛有恐惧症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 2, 'claustrophobia', '/ˌklɔːstrəˈfoʊbiə/', 'claustr (封闭空间) + phobia (恐惧) → 密闭空间恐惧症', 'n.', '幽闭恐惧症', '雅思/GRE', 'He suffers from claustrophobia in lifts.', '他在电梯里患有幽闭恐惧症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 3, 'xenophobia', '/ˌzenəˈfoʊbiə/', 'xeno (外人/外国人) + phobia (厌恶) → 仇外排外', 'n.', '仇外；排外情绪', 'GRE', 'The report condemned rising xenophobia.', '报告谴责了上升的排外情绪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 4, 'acrophobia', '/ˌækrəˈfoʊbiə/', 'acro (高处) + phobia (恐惧) → 恐高症', 'n.', '恐高症', 'GRE', 'Her acrophobia kept her off balconies.', '她的恐高症让她远离阳台。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 5, 'hydrophobic', '/ˌhaɪdrəˈfoʊbɪk/', 'hydro (水) + phob (怕) + ic → 疏水排水的', 'adj.', '疏水的；患狂犬病的', 'GRE', 'Rain jackets have hydrophobic coating.', '雨衣带有疏水涂层。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 6, 'homophobia', '/ˌhoʊməˈfoʊbiə/', 'homo (同性) + phobia (恐惧/排斥) → 恐同症', 'n.', '对同性恋的恐惧或排斥', '雅思/GRE', 'Campaigns work to eliminate homophobia.', '运动致力于消除恐同偏见。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 7, 'agoraphobia', '/ˌæɡərəˈfoʊbiə/', 'agora (广场/公开场所) + phobia → 旷野广场恐惧症', 'n.', '广场恐惧症；公开场合恐惧', 'GRE', 'Agoraphobia made him afraid to leave home.', '广场恐惧症使他不敢出门。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phob-'), 8, 'technophobia', '/ˌteknəˈfoʊbiə/', 'techno (技术) + phobia → 对科技技术的恐惧', 'n.', '技术恐惧症', 'GRE', 'Training courses help reduce technophobia.', '培训课程有助于减少科技恐惧症。', 0, 0);

-- 124. -plen-/-plet- (满/充满/完备)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plen-/-plet-', '满/充满/完备', 'plen plet 充满完备丰富明，完成补充耗尽清，充足补充耗尽在，丰富过剩记分明。', 124);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 1, 'complete', '/kəmˈpliːt/', 'com (完全) + plet (满) + e → 彻底填满/完成', 'adj./v.', '完整的；完全的；完成', '初中/托业', 'Fill out the complete application form.', '填写完整的申请表。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 2, 'plenty', '/ˈplenti/', 'plen (满/丰富) + ty → 丰富充裕', 'n./adj./adv.', '丰富；大量；充足', '初中/托业', 'There is plenty of food for everyone.', '每个人都有充足的食物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 3, 'replenish', '/rɪˈplenɪʃ/', 're (重新) + plen (满) + ish → 重新填满补充', 'v.', '补充；重新装满', '六级/雅思', 'Drink water to replenish fluids.', '喝水以补充体液。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 4, 'deplete', '/dɪˈpliːt/', 'de (向下/拿走) + plet (满) + e → 把装满的东西用光消耗', 'v.', '消耗；耗尽', '六级/雅思', 'Deforestation depletes natural resources.', '滥伐森林会消耗自然资源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 5, 'plenary', '/ˈpliːnəri/', 'plen (满/全员) + ary → 全体人员出席的', 'adj./n.', '全体出席的；充分的；全权', 'GRE', 'The conference held a plenary session.', '会议举行了全体会议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 6, 'implement', '/ˈɪmplɪment/', 'im (在内) + ple (填满) + ment → 履行填充计划/工具', 'v./n.', '实施；执行；工具', '四级/托业', 'We will implement the strategy next month.', '我们下月实施该策略。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 7, 'plethora', '/ˈpleθərə/', 'ple (满/溢出) + thora → 过剩过量', 'n.', '过量；过剩；充血', 'GRE', 'The shop offers a plethora of choices.', '商店提供了过量的丰富选择。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plen-/-plet-'), 8, 'complement', '/ˈkɑːmplɪment/', 'com (完全) + ple (填满) + ment → 互相填满补足', 'v./n.', '补充；补足物；余角', '四级/托业', 'The red wine complements the steak.', '红酒与牛排相得益彰补足风味。', 0, 0);

-- 125. -popul-/-dem- (人民/民众/人口)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-popul-/-dem-', '人民/民众/人口', 'popul dem 人民民众人口明，受欢迎人口民主清，流行病人口统计在，大众公共记分明。', 125);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 1, 'people', '/ˈpiːpl/', 'popul (=people 人民) → 人民/人们', 'n.', '人；人们；民族', '初中/托业', 'Many people attended the festival.', '很多人参加了节日。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 2, 'popular', '/ˈpɑːpjələr/', 'popul (民众) + ar → 大众受群众欢迎的', 'adj.', '受欢迎的；通俗的；大众的', '初中/托业', 'Soccer is a popular sport worldwide.', '足球是一项受欢迎的运动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 3, 'population', '/ˌpɑːpjuˈleɪʃn/', 'popul (人口) + ation → 人口总数', 'n.', '人口；（某类）动物群体', '初中/托业', 'The city population is growing fast.', '城市人口增长迅速。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 4, 'democracy', '/dɪˈmɑːkrəsi/', 'dem (人民) + o + cracy (统治) → 人民当家作主的制度', 'n.', '民主；民主国家', '四级/托业', 'Freedom of speech is vital in a democracy.', '言论自由在民主制度中至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 5, 'epidemic', '/ˌepɪˈdemɪk/', 'epi (在……中间) + dem (人民) + ic → 在人群中蔓延的传染病', 'n./adj.', '流行病；（坏事）猖獗；流行性的', '六级/雅思', 'Doctors fought the flu epidemic.', '医生与流感流行病抗争。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 6, 'demographic', '/ˌdeməˈɡræfɪk/', 'dem (民众) + o + graph (描述) + ic → 人口统计学的', 'adj./n.', '人口学的；人口特征数据', '雅思/托业', 'The demographic shift affects healthcare.', '人口特征转变影响医疗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 7, 'demagogue', '/ˈdeməɡɑːɡ/', 'dem (民众) + agogue (引导/煽动) → 煽动大众的政客', 'n.', '煽动民众的政客', 'GRE', 'The demagogue appealed to voters fears.', '那个煽动性政客利用了选民恐惧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-popul-/-dem-'), 8, 'populous', '/ˈpɑːpjələs/', 'popul (人口) + ous (多) → 人口稠密的', 'adj.', '人口稠密的；人口多的', '六级/雅思', 'Shanghai is one of most populous cities.', '上海是人口最稠密的城市之一。', 0, 0);

-- 126. -pot- (力量/权力/能力)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pot-', '力量/权力/能力', 'pot 力量权力能力明，潜在能力有力清，全能无能万能在，专制药剂记分明。', 126);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pot-'), 1, 'potential', '/pəˈtenʃl/', 'pot (能力) + ential → 潜在的能力', 'adj./n.', '潜在的；可能性；潜力', '初中/托业', 'She has great potential as a leader.', '她作为领导者有很大潜力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 2, 'potent', '/ˈpoʊtnt/', 'pot (力量) + ent → 力量强大的', 'adj.', '强有力的；效力强的', '六级/雅思', 'The drug has a potent therapeutic effect.', '这种药有强有力的治疗效果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 3, 'omnipotent', '/ɑːmˈnɪpətənt/', 'omni (全/万能) + potent (力量) → 无所不能的', 'adj.', '全能的；无所不能的', 'GRE', 'Ancient kings claimed omnipotent power.', '古代国王声称拥有全能的权力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 4, 'impotent', '/ˈɪmpətənt/', 'im (无) + potent (力量) → 无能无力的', 'adj.', '无力的；无能为力的', 'GRE', 'Police felt impotent against online crime.', '警方对网络犯罪感到无能为力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 5, 'potion', '/ˈpoʊʃn/', 'pot (饮/引申力量药剂) + ion → 有魔力的药水', 'n.', '魔药；药水；一剂', 'GRE', 'Witch prepared a magic potion.', '巫婆准备了一剂魔药。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 6, 'despot', '/ˈdespɑːt/', 'des (房屋主人) + pot (权势) → 专制暴君', 'n.', '专制君主；暴君', 'GRE', 'Country was ruled by a ruthless despot.', '国家由一个残暴专制君主统治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 7, 'potency', '/ˈpoʊtnsi/', 'potent (效力) + cy → 药效力量', 'n.', '效力；力量；权势', '雅思/GRE', 'Herbal tea lost its potency over time.', '草药茶随着时间失去了效力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pot-'), 8, 'despotic', '/dɪˈspɑːtɪk/', 'despot (暴君) + ic → 专横暴虐的', 'adj.', '专制的；暴虐的', 'GRE', 'The despotic regime cracked down on press.', '专制政权镇压新闻界。', 0, 0);

-- 127. -prob-/-prov- (测试/证明/检验/诚实)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-prob-/-prov-', '测试/证明/检验/诚实', 'prob prov 测试证明检验明，证明批准概率清，探针诚实责备在，检定审批记分明。', 127);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 1, 'prove', '/pruːv/', 'prov (证明) + e → 证实证明', 'v.', '证明；证实；结果是', '初中/托业', 'Experiments proved his theory correct.', '实验证明他的理论是正确的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 2, 'probable', '/ˈprɑːbəbl/', 'prob (可测试可证明) + able → 大概率可能的', 'adj.', '很可能的；大概的', '初中/托业', 'Cloudy sky makes rain probable.', '阴沉的天空使下雨变得很可能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 3, 'approve', '/əˈpruːv/', 'ad (向) + prov (检验合格) + e → 检验合格同意批准', 'v.', '批准；赞成；通过', '初中/托业', 'The board approved the budget.', '董事会批准了预算。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 4, 'probe', '/proʊb/', 'prob (探查/测试) + e → 深入探测', 'v./n.', '深入调查；探针；探测器', '六级/雅思', 'Police probe into the cause of fire.', '警方深入调查火灾起因。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 5, 'probity', '/ˈproʊbəti/', 'prob (诚实/测试合格) + ity → 刚正不阿的正直品格', 'n.', '正直；廉洁；诚实', 'GRE', 'Financial director is known for probity.', '财务总监以廉洁正直闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 6, 'reprobate', '/ˈreprəbeɪt/', 're (反/否定) + prob (测试证明) + ate → 被测试证明品行恶劣的人', 'n./adj./v.', '堕落者；恶棍；品行不良的', 'GRE', 'He is an unrepentant old reprobate.', '他是个死不悔改的老恶棍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 7, 'approbation', '/ˌæprəˈbeɪʃn/', 'approve (赞许) + ation → 官方赞许认可', 'n.', '赞许；认可；批准', 'GRE', 'The actor earned critical approbation.', '演员赢得了影评人的赞许。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prob-/-prov-'), 8, 'probation', '/proʊˈbeɪʃn/', 'prob (测试/检验) + ation → 试用期/缓刑', 'n.', '缓刑；试用期；查验期', '雅思/GRE', 'New hires are on probation for 3 months.', '新员工试用期为3个月。', 0, 0);

-- 128. -pugn-/-pung- (战斗/打斗/刺入)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pugn-/-pung-', '战斗/打斗/刺入', 'pugn pung 战斗打斗刺入明，刺鼻好斗反驳清，抨击好斗刺戳在，痛击标点记分明。', 128);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 1, 'pungent', '/ˈpʌndʒənt/', 'pung (刺) + ent → 刺鼻的', 'adj.', '（气味/味道）刺鼻的；尖刻的', '六级/雅思', 'Onions have a pungent smell.', '洋葱有刺鼻的气味。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 2, 'repugnant', '/rɪˈpʌɡnənt/', 're (反击) + pugn (打斗) + ant → 让人反感打退的', 'adj.', '令人厌恶的；反感的；违背的', 'GRE', 'Racism is repugnant to civilized society.', '种族主义令人厌恶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 3, 'pugnacious', '/pʌɡˈneɪʃəs/', 'pugn (打斗) + acious → 好斗挑衅的', 'adj.', '好斗的；好挑衅的', 'GRE', 'The pugnacious politician started debate.', '那个好斗的政客发起了辩论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 4, 'impugn', '/ɪmˈpjuːn/', 'im (攻击) + pugn (打) → 用语言抨击质疑', 'v.', '质疑；抨击；反驳', 'GRE', 'Opponents impugned his integrity.', '反对者质疑抨击了他的正直。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 5, 'compunction', '/kəmˈpʌŋkʃn/', 'com (完全) + punc (=pung 刺入内心) + tion → 内心受到刺痛谴责', 'n.', '内疚；良心不安；后悔', 'GRE', 'He stole money without compunction.', '他毫不内疚地偷了钱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 6, 'punctual', '/ˈpʌŋktʃuəl/', 'punc (=pung 戳点) + ual → 按时间点准时的', 'adj.', '准时的；按时的', '初中/托业', 'Please be punctual for meeting.', '开会请保持准时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 7, 'punctuate', '/ˈpʌŋktʃueɪt/', 'punc (加标点/刺入) + uate → 不时打断加标点', 'v.', '加标点；不时打断', '四级/托业', 'Cheers punctuated speaker address.', '欢呼声不时打断演说。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pugn-/-pung-'), 8, 'expunge', '/ɪkˈspʌndʒ/', 'ex (出) + pung (用针刺擦掉) → 从记录中彻底擦除', 'v.', '擦去；删除；抹去', 'GRE', 'Court ordered to expunge police record.', '法院下令从记录中彻底抹去。', 0, 0);

-- 129. -rect- (直/直立/正)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-rect-', '直/直立/正', 'rect 直立正当纠正明，正确直立修正清，指导直系校长在，竖立纠正记分明。', 129);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-rect-'), 1, 'correct', '/kəˈrekt/', 'cor (完全) + rect (正) → 完全没有错误的', 'adj./v.', '正确的；纠正', '初中/托业', 'Is your answer correct?', '你的答案正确吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 2, 'direct', '/dəˈrekt/', 'di (分开) + rect (直) → 一直走不绕弯的', 'adj./v./adv.', '直接的；指导；直达地', '初中/托业', 'Follow direct instructions given.', '遵循给出的直接指示。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 3, 'erect', '/ɪˈrekt/', 'e (向上) + rect (直立) → 笔直竖立', 'adj./v.', '竖立的；建造；使竖立', '四级/托业', 'Workers erect steel structure.', '工人竖立钢结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 4, 'rectangle', '/ˈrektæŋɡl/', 'rect (直) + angle (角) → 直角四边形/长方形', 'n.', '长方形；矩形', '初中/托业', 'Draw a blue rectangle on paper.', '在纸上画一个蓝色长方形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 5, 'rectify', '/ˈrektɪfaɪ/', 'rect (正) + ify (使) → 使纠正纠偏', 'v.', '纠正；矫正；整顿', '六级/雅思', 'Steps were taken to rectify error.', '采取步骤来纠正错误。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 6, 'rectitude', '/ˈrektɪtuːd/', 'rect (正) + itude → 正直的品行', 'n.', '正直；端正；公正', 'GRE', 'He was respected for moral rectitude.', '他因道德正直受到尊重。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 7, 'rector', '/ˈrektər/', 'rect (管理/引导正道) + or → 教区牧师/校长', 'n.', '校长；教区长', 'GRE', 'Rector welcomed international students.', '校长欢迎了留学生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rect-'), 8, 'direction', '/dəˈrekʃn/', 'direct (指导) + ion → 指导方向', 'n.', '方向；指导；说明书', '初中/托业', 'Read direction before using tool.', '使用工具前阅读说明指南。', 0, 0);

-- 130. -rid-/-ris- (笑/嘲笑/笑柄)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-rid-/-ris-', '笑/嘲笑/笑柄', 'rid ris 笑嘲笑笑柄明，荒谬嘲笑讽刺清，可笑嘲弄讥笑在，滑稽嘲讽记分明。', 130);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 1, 'ridiculous', '/rɪˈdɪkjələs/', 'rid (笑) + iculous → 让人取笑的荒谬的', 'adj.', '荒谬的；可笑的', '初中/托业', 'That price is completely ridiculous.', '那个价格简直荒谬至极。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 2, 'ridicule', '/ˈrɪdɪkjuːl/', 'rid (笑) + icule → 嘲笑', 'n./v.', '嘲笑；奚落', '四级/托业', 'His ideas were met with ridicule.', '他的想法遭到了嘲笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 3, 'deride', '/dɪˈraɪd/', 'de (向下) + rid (笑) + e → 看不起并公开嘲笑', 'v.', '嘲弄；嘲笑；愚弄', '六级/雅思', 'Critics derided his new movie.', '影评人嘲弄了他的新电影。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 4, 'derision', '/dɪˈrɪʒn/', 'deride (嘲笑) + ion → 嘲笑声', 'n.', '嘲笑；愚弄；笑柄', 'GRE', 'Proposal was greeted with derision.', '提议收到了嘲笑和愚弄。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 5, 'risible', '/ˈrɪzəbl/', 'ris (笑) + ible (能) → 引人发笑的', 'adj.', '可笑的；滑稽的', 'GRE', 'He made a risible attempt at song.', '他对唱歌做出了可笑的尝试。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 6, 'derisive', '/dɪˈraɪsɪv/', 'deride (嘲弄) + ive → 充满嘲弄意味的', 'adj.', '嘲笑的；嘲弄的', 'GRE', 'She gave a derisive laugh.', '她发出了一声嘲笑的发笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 7, 'ridiculously', '/rɪˈdɪkjələsli/', 'ridiculous + ly → 极其地', 'adv.', '极其地；荒谬地', '四级/托业', 'House prices are ridiculously high.', '房价高得离谱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rid-/-ris-'), 8, 'derisively', '/dɪˈraɪsɪvli/', 'derisive + ly → 嘲弄地', 'adv.', '嘲笑地；讽刺地', 'GRE', 'He smiled derisively at opponents.', '他对对手冷笑了一声。', 0, 0);

-- ========================================================
-- Batch 9: Roots 131 to 140 —— 已于 2026-11-02 执行到生产库，全部20个根词(131-150)均为
-- 全新词根，与已有词根无重复，无需合并
-- ========================================================

-- 131. -sacr-/-secr- (神圣/圣洁/奉献)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sacr-/-secr-', '神圣/圣洁/奉献', 'sacr secr 神圣圣洁奉献明，牺牲亵渎秘密清，圣洁奉献神圣在，亵渎绝密记分明。', 131);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 1, 'sacrifice', '/ˈsækrɪfaɪs/', 'sacr (神圣) + fic (做) + e → 为神圣事业做贡献/牺牲', 'v./n.', '牺牲；献祭；祭品', '四级/托业', 'Parents often make sacrifices for their children.', '父母常为孩子做出牺牲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 2, 'sacred', '/ˈseɪkrɪd/', 'sacr (神圣) + ed → 神圣的', 'adj.', '神圣的；庄严的', '四级/托业', 'The temple is considered a sacred place.', '这座寺庙被视为神圣之地。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 3, 'desecrate', '/ˈdesɪkreɪt/', 'de (剥夺/破坏) + secr (神圣) + ate → 破坏神圣性', 'v.', '亵渎；玷污；破坏神圣', 'GRE', 'Vandals desecrated the ancient tomb.', '破坏者亵渎了这座古墓。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 4, 'consecrate', '/ˈkɑːnsɪkreɪt/', 'con (完全) + secr (神圣) + ate → 完全奉献为神圣用途', 'v.', '奉献；使神圣；用作圣事', 'GRE', 'The church was consecrated in 1850.', '这座教堂于1850年被奉为圣地。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 5, 'sacrilege', '/ˈsækrəlɪdʒ/', 'sacr (神圣) + leg (偷窃/收集) → 偷窃圣物/亵渎', 'n.', '亵渎圣物；冒犯', 'GRE', 'It was considered sacrilege to wear shoes inside.', '在里面穿鞋被视为亵渎圣物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 6, 'sacrosanct', '/ˈsækroʊsæŋkt/', 'sacro (神圣) + sanct (圣洁) → 双重神圣不可侵犯的', 'adj.', '神圣不可侵犯的', 'GRE', 'Freedom of speech is sacrosanct here.', '言论自由在这里是神圣不可侵犯的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 7, 'secret', '/ˈsiːkrət/', 'se (分开) + cret (=secr 隐藏神圣) → 分开私下隐藏的秘密', 'adj./n.', '秘密的；机密的；秘密', '初中/托业', 'Keep this information secret.', '请对这项信息保密。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sacr-/-secr-'), 8, 'secretary', '/ˈsekrəteri/', 'secret (秘密) + ary (人) → 掌管机密的人', 'n.', '秘书；干事；大臣', '初中/托业', 'The secretary took notes during the meeting.', '秘书在会议期间做记录。', 0, 0);

-- 132. -sal-/-sult- (跳跃/凸出)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sal-/-sult-', '跳跃/凸出', 'sal sult 跳跃凸出显眼明，显著结果侮辱清，跳跃袭击咨询在，散乱凸显记分明。', 132);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 1, 'result', '/rɪˈzʌlt/', 're (回/后) + sult (跳出) → 事情发展后跳出的结局', 'n./v.', '结果；效果；导致', '初中/托业', 'Hard work will yield a good result.', '努力工作会带来好结果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 2, 'insult', '/ɪnˈsʌlt/', 'in (向着/针对) + sult (跳) → 当面跳起来攻击侮辱', 'v./n.', '侮辱；凌辱', '四级/托业', 'His rude words insulted everyone present.', '他粗鲁的话侮辱了在场的每一个人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 3, 'consult', '/kənˈsʌlt/', 'con (共同) + sult (商议跳到一起) → 商讨咨询', 'v.', '咨询；请教；查阅', '四级/托业', 'Consult your doctor before taking medication.', '服药前请咨询你的医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 4, 'salient', '/ˈseɪliənt/', 'sal (跳/凸出) + ient → 凸显出来的', 'adj.', '显著的；突出的；核心的', '六级/雅思', 'He summarized the salient points of the report.', '他总结了报告的核心要点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 5, 'assault', '/əˈsɔːlt/', 'as (去/向) + sault (=sult 猛跳) → 猛扑上去袭击', 'n./v.', '袭击；攻击；侵犯', '六级/雅思', 'Police responded to a physical assault.', '警方对一起人身袭击做出了响应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 6, 'resilient', '/rɪˈzɪliənt/', 're (回) + sili (=sal 跳) + ent → 弹回来复原的', 'adj.', '有弹性的；能迅速恢复的', '六级/雅思', 'Children are often remarkably resilient.', '孩子往往具有非凡的复原适应力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 7, 'desultory', '/ˈdesəltɔːri/', 'de (偏离) + sult (跳) + ory → 从一处跳到另一处漫无目的的', 'adj.', '散漫的；无计划的；断续的', 'GRE', 'They made a desultory attempt to clean up.', '他们做了一次漫无计划的清理尝试。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sal-/-sult-'), 8, 'exult', '/ɪɡˈzʌlt/', 'ex (向外) + ult (=sult 欢跳) → 雀跃欢呼', 'v.', '欢欣鼓舞；欢喜', 'GRE', 'Supporters exulted in the team victory.', '支持者为球队的胜利欢欣鼓舞。', 0, 0);

-- 133. -sci- (知道/知识/科学)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sci-', '知道/知识/科学', 'sci 知道知识科学明，科学良心意识清，有意识无意志在，预知万知记分明。', 133);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sci-'), 1, 'science', '/ˈsaɪəns/', 'sci (知道/知识) + ence → 系统知识/科学', 'n.', '科学；自然科学', '初中/托业', 'Science plays a key role in modern life.', '科学在现代生活中扮演关键角色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 2, 'conscious', '/ˈkɑːnʃəs/', 'con (完全) + sci (知道) + ous → 完全清醒感知到的', 'adj.', '有意识的；察觉到的', '四级/托业', 'He was conscious of his mistakes.', '他意识到了自己的错误。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 3, 'conscience', '/ˈkɑːnʃəns/', 'con (完全) + sci (知道是非) + ence → 内心明辨是非的良知', 'n.', '良心；道德心', '四级/托业', 'His clear conscience allowed him to sleep well.', '他问心无愧，因而睡得很安稳。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 4, 'subconscious', '/ˌsʌbˈkɑːnʃəs/', 'sub (在下面) + conscious (有意识的) → 潜意识的', 'adj./n.', '潜意识的；潜意识', '六级/雅思', 'Dreams reflect our subconscious desires.', '梦境反映了我们的潜意识欲望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 5, 'conscientious', '/ˌkɑːnʃiˈenʃəs/', 'conscience (良心) + tious → 凭良心办事的认真负责的', 'adj.', '认真的；尽责的；凭良心的', '六级/雅思', 'She is a conscientious employee.', '她是一位认真尽责的员工。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 6, 'omniscience', '/ɑːmˈnɪʃəns/', 'omni (全) + sci (知道) + ence → 全知', 'n.', '全知；无所不知', 'GRE', 'Some readers question the author omniscience.', '一些读者质疑作者的全知视角。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 7, 'prescience', '/ˈpreʃəns/', 'pre (预先) + sci (知道) + ence → 预知能力', 'n.', '预知；先见之明', 'GRE', 'He foresaw the crisis with remarkable prescience.', '他以非凡的先见之明预见到了这场危机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sci-'), 8, 'unconscious', '/ʌnˈkɑːnʃəs/', 'un (无) + conscious (意识) → 昏迷无意识的', 'adj.', '无意识的；昏迷的', '初中/托业', 'The patient remained unconscious for hours.', '病人昏迷了数小时。', 0, 0);

-- 134. -sequ-/-secut- (跟随/连续)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sequ-/-secut-', '跟随/连续', 'sequ secut 跟随连续顺次明，后果连续执行清，追求迫害后续在，顺从紧随记分明。', 134);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 1, 'sequence', '/ˈsiːkwəns/', 'sequ (跟随/顺序) + ence → 一连串跟随发生的顺序', 'n./v.', '顺序；一连串；按顺序排列', '四级/托业', 'Arrange the numbers in correct sequence.', '按正确顺序排列数字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 2, 'consequence', '/ˈkɑːnsɪkwens/', 'con (共同) + sequ (跟随) + ence → 随着事件发生紧随而至的结果', 'n.', '结果；后果；重要性', '四级/托业', 'Every action has a consequence.', '每个行为都有后果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 3, 'subsequent', '/ˈsʌbsɪkwənt/', 'sub (紧接在后) + sequ (跟随) + ent → 随后的', 'adj.', '随后的；后来的', '四级/托业', 'Subsequent events proved he was right.', '随后的事件证明他是对的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 4, 'executive', '/ɪɡˈzekjətɪv/', 'ex (执行) + secut (跟随到底) + ive → 执行者/高管', 'n./adj.', '主管；执行者；执行的', '四级/托业', 'She works as a senior marketing executive.', '她担任高级市场主管。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 5, 'prosecute', '/ˈprɑːsɪkjuːt/', 'pro (向前) + secut (跟随/追查) + e → 追查到底提起公诉', 'v.', '起诉；检举；继续从事', '六级/雅思', 'Shoplifters will be prosecuted.', '商店偷窃者将被起诉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 6, 'persecute', '/ˈpɜːrsɪkjuːt/', 'per (彻底) + secut (追踪/迫害) + e → 紧追踪不放残害', 'v.', '迫害；残害；骚扰', '雅思/GRE', 'Religious minorities were persecuted.', '少数宗教群体遭到了迫害。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 7, 'consecutive', '/kənˈsekjətɪv/', 'con (共同) + secut (连续跟随) + ive → 连续不断的', 'adj.', '连续的；连贯的', '六级/托业', 'Rain fell for three consecutive days.', '雨连续下了三天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sequ-/-secut-'), 8, 'obsequious', '/əbˈsiːkwiəs/', 'ob (谄媚地在旁边) + sequ (跟随) + ious → 奉承谄媚的', 'adj.', '谄媚的；奉承的；卑躬屈膝的', 'GRE', 'The waiter had an obsequious manner.', '那个服务员带着一副谄媚的态度。', 0, 0);

-- 135. -sign- (标记/记号/签名)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sign-', '标记/记号/签名', 'sign 标记记号签名明，信号设计分配清，指示签署意义在，指派重要记分明。', 135);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sign-'), 1, 'sign', '/saɪn/', 'sign (记号) → 符号/签名', 'n./v.', '标志；迹象；签名；签署', '初中/托业', 'Look at the traffic sign.', '看那个交通标志。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 2, 'signal', '/ˈsɪɡnəl/', 'sign (标记) + al → 信号', 'n./v./adj.', '信号；发信号；显著的', '初中/托业', 'The red light is a stop signal.', '红灯是停止信号。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 3, 'design', '/dɪˈzaɪn/', 'de (构思) + sign (标记) → 画出构图标记/设计', 'v./n.', '设计；构思；图案', '初中/托业', 'Architects designed the modern building.', '建筑师设计了这座现代建筑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 4, 'assign', '/əˈsaɪn/', 'ad (向) + sign (标记/指定) → 指定任务', 'v.', '分配；指派；布置', '四级/托业', 'Teacher assigned new homework.', '老师布置了新作业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 5, 'significant', '/sɪɡˈnɪfɪkənt/', 'sign (标记) + fic (做) + ant → 值得做标记留意的', 'adj.', '显著的；重大的；有意义的', '四级/托业', 'There was a significant change in policy.', '政策发生了显著变化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 6, 'resign', '/rɪˈzaɪn/', 're (回/放弃) + sign (签署) → 签署声明离职', 'v.', '辞职；放弃；顺从', '四级/托业', 'The CEO decided to resign from his post.', '首席执行官决定辞去职务。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 7, 'designate', '/ˈdezɪɡneɪt/', 'de (明确) + sign (标记) + ate → 明确指定指派', 'v./adj.', '指定；标明；任命；指定的', '六级/雅思', 'This area is designated for parking.', '该区域被指定为停车场。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sign-'), 8, 'insignia', '/ɪnˈsɪɡniə/', 'in (在……上面) + sign (标记) + ia → 勋章/徽章', 'n.', '徽章；勋章；标志', 'GRE', 'He wore the insignia of an army general.', '他佩戴着陆军将军的徽章。', 0, 0);

-- 136. -simil-/-simul- (相似/相同/模仿)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-simil-/-simul-', '相似/相同/模仿', 'simil simul 相似相同模仿明，相似模拟同化清，同时隐瞒相似在，同化模仿记分明。', 136);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 1, 'similar', '/ˈsɪmələr/', 'simil (相似) + ar → 相似的', 'adj.', '相似的；类似的', '初中/托业', 'The two dresses are very similar.', '这两件连衣裙非常相似。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 2, 'simulate', '/ˈsɪmjuleɪt/', 'simul (模仿) + ate → 模拟仿真', 'v.', '模拟；模仿；假装', '六级/雅思', 'Computers can simulate weather patterns.', '计算机可以模拟天气模式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 3, 'assimilate', '/əˈsɪməleɪt/', 'as (去/使) + simil (相同) + ate → 使同化/吸收融入相同', 'v.', '同化；吸收；消化', '六级/雅思', 'Immigrants slowly assimilated into culture.', '移民慢慢融入同化进了文化中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 4, 'simultaneous', '/ˌsaɪmlˈteɪniəs/', 'simul (相同/同时) + taneous → 同一时间发生的', 'adj.', '同时发生的；同步的', '六级/雅思', 'There were simultaneous attacks on targets.', '目标遭到了同时发生的袭击。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 5, 'dissimulate', '/dɪˈsɪmjuleɪt/', 'dis (相反/掩盖) + simul (假装) + ate → 掩饰真实感情', 'v.', '掩饰；假装；隐瞒', 'GRE', 'He tried to dissimulate his disappointment.', '他试图掩饰自己的失望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 6, 'verisimilitude', '/ˌverɪsɪˈmɪlɪtuːd/', 'veri (真实) + simil (相似) + itude → 极像真实逼真度', 'n.', '逼真；貌似真实', 'GRE', 'The movie decor achieved historical verisimilitude.', '电影布景达到了历史的逼真度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 7, 'similarity', '/ˌsɪməˈlærəti/', 'similar (相似) + ity → 相似点', 'n.', '相似；类似之处', '初中/托业', 'There is a strong similarity between brothers.', '兄弟俩之间有很强的相似之处。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simil-/-simul-'), 8, 'simile', '/ˈsɪməli/', 'simil (相似) → 明喻修辞', 'n.', '明喻；直喻', 'GRE', '"As brave as a lion" is a simile.', '"像狮子一样勇敢"是一个明喻。', 0, 0);

-- 137. -soci- (同伴/社会/结交)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-soci-', '同伴/社会/结交', 'soci 同伴社会结交明，社会结交协会清，善交离群反社会在，社会交往记分明。', 137);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-soci-'), 1, 'social', '/ˈsoʊʃl/', 'soci (同伴/社会) + al → 社会的/社交的', 'adj.', '社会的；社交的', '初中/托业', 'Social media changes communication.', '社交媒体改变了沟通方式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 2, 'society', '/səˈsaɪəti/', 'soci (同伴结群) + ety → 人类社会', 'n.', '社会；社团；阶层', '初中/托业', 'Every member has a duty to society.', '每个成员对社会都有一份责任。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 3, 'associate', '/əˈsoʊʃieɪt/', 'as (去) + soci (结交) + ate → 结为同伴/联系在一起', 'v./n./adj.', '关联；结交；副手；伙伴', '四级/托业', 'I associate summer with ice cream.', '我把夏天和冰淇淋联系在一起。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 4, 'sociable', '/ˈsoʊʃəbl/', 'soci (同伴/社交) + able → 善于社交好交友的', 'adj.', '好交际的；合群的', '四级/托业', 'She is a friendly and sociable person.', '她是一个友善且好交际的人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 5, 'dissociate', '/dɪˈsoʊʃieɪt/', 'dis (分离) + soci (结交) + ate → 脱离关系/切割', 'v.', '使分离；与……脱离关系', '六级/雅思', 'He tried to dissociate himself from scandal.', '他试图让自己与丑闻脱离关系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 6, 'sociology', '/ˌsoʊʃiˈɑːlədʒi/', 'soci (社会) + ology (学科) → 社会学', 'n.', '社会学', '六级/雅思', 'She is studying sociology at university.', '她在大学学习社会学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 7, 'unsociable', '/ʌnˈsoʊʃəbl/', 'un (不) + sociable (合群) → 不合群的', 'adj.', '不合群的；不善交际的', '四级/托业', 'He felt unsociable and stayed home.', '他觉得不合群，于是待在家里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soci-'), 8, 'association', '/əˌsoʊʃiˈeɪʃn/', 'associate (关联) + ion → 协会/关联', 'n.', '协会；社团；关联', '四级/托业', 'He is the president of football association.', '他是足球协会的主席。', 0, 0);

-- 138. -son- (声音/响声)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-son-', '声音/响声', 'son 声音响声震耳明，声音超音谐振清，宏亮共鸣噪音在，超声共振记分明。', 138);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-son-'), 1, 'sound', '/saʊnd/', 'soun (=son 声音) → 声音/健全的', 'n./v./adj.', '声音；听起来；健全的', '初中/托业', 'I heard a strange sound outside.', '我听到外面有奇怪的声音。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 2, 'sonic', '/ˈsɑːnɪk/', 'son (声音) + ic → 声音的/超音速的', 'adj.', '声音的；音速的', '六级/雅思', 'Jet broke the sonic barrier.', '喷气式飞机突破了音障。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 3, 'supersonic', '/ˌsuːpərˈsɑːnɪk/', 'super (超越) + sonic (音速的) → 超过音速的', 'adj.', '超音速的', '六级/雅思', 'Supersonic planes fly faster than sound.', '超音速飞机飞行速度快于声音。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 4, 'resonate', '/ˈrezəneɪt/', 're (再次) + son (声音) + ate → 产生共鸣发声', 'v.', '共鸣；共振；产生反响', '雅思/GRE', 'His speech resonated with the audience.', '他的演讲引起了听众的共鸣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 5, 'consonance', '/ˈkɑːnsənəns/', 'con (共同) + son (声音) + ance → 声音和谐一致', 'n.', '和谐；一致；辅音韵', 'GRE', 'There was consonance between goals.', '目标之间有着和谐一致。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 6, 'dissonance', '/ˈdɪsənəns/', 'dis (不) + son (声音) + ance → 声音不和谐不一致', 'n.', '不和谐；冲突；不一致', 'GRE', 'Cognitive dissonance creates tension.', '认知失调/不和谐会产生紧张。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 7, 'sonorous', '/ˈsɑːnərəs/', 'son (声音) + orous → 声音洪亮悦耳的', 'adj.', '洪亮的；响亮的', 'GRE', 'He spoke in a deep, sonorous voice.', '他用深沉洪亮的声音说话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-son-'), 8, 'sonnet', '/ˈsɑːnɪt/', 'son (声音/诗歌韵律) + et → 十四行诗', 'n.', '十四行诗', '六级/雅思', 'Shakespeare wrote many famous sonnets.', '莎士比亚写了许多著名的十四行诗。', 0, 0);

-- 139. -soph- (智慧/聪明)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-soph-', '智慧/聪明', 'soph 智慧聪明知识明，哲学复杂诡辩清，老练自以为是哲学在，老练智慧记分明。', 139);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-soph-'), 1, 'philosophy', '/fəˈlɑːsəfi/', 'philo (喜爱) + soph (智慧) + y → 追求喜爱智慧的学问', 'n.', '哲学；人生观', '四级/托业', 'He studies ancient Greek philosophy.', '他研究古希腊哲学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 2, 'sophisticated', '/səˈfɪstɪkeɪtɪd/', 'soph (智慧/复杂精妙) + icated → 高度精密的/老练的', 'adj.', '复杂的；精密的；老练的', '四级/托业', 'Modern computers use sophisticated software.', '现代计算机使用精密的软件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 3, 'sophomore', '/ˈsɑːfəmɔːr/', 'soph (看似聪明的) + more (=moron 愚蠢) → 半懂不懂的大二学生', 'n.', '（高中或大学的）二年级学生', '四级/托业', 'She is a sophomore at Harvard.', '她是哈佛大学的大二学生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 4, 'sophistry', '/ˈsɑːfɪstri/', 'soph (似是而非的聪明) + istry → 诡辩', 'n.', '诡辩；似是而非的论证', 'GRE', 'His argument was pure sophistry.', '他的论点纯属诡辩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 5, 'sophist', '/ˈsɑːfɪst/', 'soph (智慧) + ist → 智者/诡辩家', 'n.', '诡辩家；智者', 'GRE', 'Ancient sophists taught rhetoric for fee.', '古代诡辩家收费教授修辞学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 6, 'unsophisticated', '/ˌʌnsəˈfɪstɪkeɪtɪd/', 'un (不) + sophisticated (复杂) → 天真单纯的', 'adj.', '单纯的；简单的；不复杂的', '四级/托业', 'The equipment is unsophisticated but works.', '设备很简单但管用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 7, 'sophistication', '/səˌfɪstɪˈkeɪʃn/', 'sophisticated (老练) + ion → 复杂精密/老练', 'n.', '老练；精密；复杂', '六级/雅思', 'Technological sophistication increased rapidly.', '技术精密程度迅速增加。', 0, 0),
((SELECT id FROM root_units WHERE root = '-soph-'), 8, 'philosophical', '/ˌfɪləˈsɑːfɪkl/', 'philosophy (哲学) + ical → 哲学的', 'adj.', '哲学的；达观的', '四级/托业', 'He took a philosophical view of defeat.', '他对失败抱有达观的态度。', 0, 0);

-- 140. -tard-/-tart- (缓慢/迟缓/拖延)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tard-/-tart-', '缓慢/迟缓/拖延', 'tard tart 缓慢迟缓拖延明，迟到迟缓阻碍清，减速迟钝迟缓在，迟延滞后记分明。', 140);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 1, 'retard', '/rɪˈtɑːrd/', 're (向后/延迟) + tard (慢) → 减缓减速', 'v./n.', '阻碍；减缓；延迟', '雅思/GRE', 'Lack of sun can retard plant growth.', '缺乏阳光会阻碍植物生长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 2, 'tardy', '/ˈtɑːrdi/', 'tard (慢) + y → 迟到的缓慢的', 'adj.', '迟到的；缓慢的；拖拉的', '六级/托业', 'He received a warning for tardy arrival.', '他因迟到收到了警告。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 3, 'tardiness', '/ˈtɑːrdinəs/', 'tardy (迟到) + ness → 迟到拖拉', 'n.', '迟到；缓慢', '四级/托业', 'Chronic tardiness led to his dismissal.', '长期迟到导致他被解雇。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 4, 'retardation', '/ˌriːtɑːrˈdeɪʃn/', 'retard (阻碍) + ation → 迟缓阻碍', 'n.', '迟缓；阻碍；发育迟缓', 'GRE', 'Therapy helps child mental retardation.', '治疗有助于改善儿童智力迟缓。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 5, 'retardant', '/rɪˈtɑːrdənt/', 'retard (减缓) + ant → 阻燃剂/减缓剂', 'n./adj.', '阻燃剂；减缓的', 'GRE', 'Firefighters sprayed chemical fire retardant.', '消防员喷洒了化学阻燃剂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 6, 'tardily', '/ˈtɑːrdɪli/', 'tardy + ly → 迟缓地', 'adv.', '迟缓地；缓慢地', 'GRE', 'Help arrived tardily after storm passed.', '暴风雨过后援助迟缓地送达了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 7, 'tardigrade', '/ˈtɑːrdɪɡreɪd/', 'tardi (慢) + grade (走) → 水熊虫/步履缓慢的', 'n./adj.', '水熊虫（缓步动物）；行动缓慢的', 'GRE', 'Tardigrades can survive extreme conditions.', '水熊虫能在极端条件下生存。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tard-/-tart-'), 8, 'tartan', '/ˈtɑːrtn/', 'tart (格子/传统花纹) → 苏格兰格子呢', 'n.', '格子呢；格子图案', '雅思/托业', 'He wore a traditional Scottish tartan kilt.', '他穿着一条传统的苏格兰格子裙。', 0, 0);

-- ========================================================
-- Batch 9: Roots 141 to 150 —— 已于 2026-11-02 执行到生产库
-- ========================================================

-- 141. -techn- (技术/手艺/艺术)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-techn-', '技术/手艺/艺术', 'techn 技术手艺艺术明，科技技术技巧清，技术员技艺专业在，技术性记分明。', 141);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-techn-'), 1, 'technology', '/tekˈnɑːlədʒi/', 'techn (技术) + ology (学科) → 科技/技术', 'n.', '科技；技术', '初中/托业', 'Modern technology shapes daily life.', '现代科技塑造着日常生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 2, 'technique', '/tekˈniːk/', 'techn (手艺) + ique → 技巧/手法', 'n.', '技巧；技术；手法', '初中/托业', 'The artist mastered watercolor technique.', '这位艺术家掌握了水彩画技巧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 3, 'technical', '/ˈteknɪkl/', 'techn (技术) + ical → 技术的/专业的', 'adj.', '技术的；专业的；工艺的', '初中/托业', 'Read technical manual before installation.', '安装前阅读技术手册。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 4, 'technician', '/tekˈnɪʃn/', 'techn (技术) + ician (人员) → 技术员', 'n.', '技术员；技师', '四级/托业', 'A lab technician analyzed the blood sample.', '实验室技术员分析了血样。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 5, 'technocracy', '/tekˈnɑːkrəsi/', 'techn (技术) + o + cracy (统治) → 技术专家治国', 'n.', '技术专家统治；专家政治', 'GRE', 'The system functions as a technocracy.', '该体制作为专家治国体制运行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 6, 'technocrat', '/ˈteknəkræt/', 'techn (技术) + crat (统治者) → 技术专家', 'n.', '技术专家官员', 'GRE', 'Government hired economic technocrats.', '政府聘请了经济技术专家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 7, 'polytechnic', '/ˌpɑːliˈteknɪk/', 'poly (多) + techn (工艺) + ic → 多工科理工学院', 'n./adj.', '理工学院；多工艺的', '高考/托业', 'He studied engineering at polytechnic.', '他在理工学院学习工程学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-techn-'), 8, 'pyrotechnics', '/ˌpaɪroʊˈteknɪks/', 'pyro (火) + techn (艺术/技术) + ics → 烟花制造术', 'n.', '烟火制造术；精彩表演', 'GRE', 'The concert ended with pyrotechnics.', '音乐会在精彩的烟花表演中结束。', 0, 0);

-- 142. -the-/-theo- (神/上帝)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-the-/-theo-', '神/上帝', 'the theo 神上帝信仰明，神学无神论热情清，一神论多神论神权在，热情神圣记分明。', 142);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 1, 'theology', '/θiˈɑːlədʒi/', 'theo (神) + logy (学科) → 研究神的学问/神学', 'n.', '神学；宗教研究', '六级/雅思', 'She holds a degree in Christian theology.', '她拥有基督教神学学位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 2, 'atheist', '/ˈeɪθiɪst/', 'a (无) + the (神) + ist (人) → 无神论者', 'n.', '无神论者', '六级/雅思', 'An atheist does not believe in gods.', '无神论者不信仰神明。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 3, 'enthusiasm', '/ɪnˈθuːziæzəm/', 'en (在……内部) + thu (=theo 神/灵气) + asm → 仿佛神灵附体般的热情', 'n.', '热情；狂热；积极性', '初中/托业', 'Show enthusiasm for your work.', '对你的工作表现出热情。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 4, 'monotheism', '/ˈmɑːnəθiɪzəm/', 'mono (单一) + the (神) + ism → 一神论', 'n.', '一神论', 'GRE', 'Judaism is a form of monotheism.', '犹太教是一神论的一种形式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 5, 'polytheism', '/ˈpɑːliθiɪzəm/', 'poly (多) + the (神) + ism → 多神论', 'n.', '多神论', 'GRE', 'Ancient Greek religion practiced polytheism.', '古希腊宗教奉行多神论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 6, 'theocracy', '/θiˈɑːkrəsi/', 'theo (神) + cracy (统治) → 神权政治', 'n.', '神权政治；神权国家', 'GRE', 'Country was governed as a theocracy.', '国家作为神权国家受治理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 7, 'apotheosis', '/əˌpɑːθiˈoʊsɪs/', 'apo (成为/到达极致) + theo (神) + sis → 封神/完美典范', 'n.', '封神；典范；尊为神圣', 'GRE', 'Career reached its apotheosis with award.', '职业生涯随着获奖达到了巅峰封神境界。', 0, 0),
((SELECT id FROM root_units WHERE root = '-the-/-theo-'), 8, 'enthusiastic', '/ɪnˌθuːziˈæstɪk/', 'enthusiasm (热情) + ic → 热情的', 'adj.', '热情的；热心的', '初中/托业', 'The audience gave an enthusiastic cheer.', '听众发出了热烈的欢呼。', 0, 0);

-- 143. -tort- (扭曲/缠绕/折磨)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tort-', '扭曲/缠绕/折磨', 'tort 扭曲缠绕折磨明，拷问扭曲扭曲清，曲折痛苦勒索在，扭曲折磨记分明。', 143);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tort-'), 1, 'torture', '/ˈtɔːrtʃər/', 'tort (折磨/扭曲) + ure → 折磨/拷问', 'n./v.', '酷刑；折磨；拷问', '六级/雅思', 'Waiting for results was pure torture.', '等待结果纯粹是折磨。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 2, 'distort', '/dɪˈstɔːrt/', 'dis (散开/偏离) + tort (扭曲) → 把事实扭曲偏离', 'v.', '扭曲；变形；曲解', '六级/雅思', 'Media distorted politician remarks.', '媒体曲解了政客的言论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 3, 'extort', '/ɪkˈstɔːrt/', 'ex (向外) + tort (扭拧) → 硬强拧敲诈出来', 'v.', '敲诈；勒索；强索', 'GRE', 'Criminals tried to extort money.', '罪犯试图敲诈勒索钱财。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 4, 'retort', '/rɪˈtɔːrt/', 're (回) + tort (拧/反扭) → 迅速反驳扭回去', 'v./n.', '反驳；回嘴；报复', '六级/雅思', '"No way!" she retorted angrily.', '"绝不可能！"她愤怒地反驳道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 5, 'tortuous', '/ˈtɔːrtʃuəs/', 'tort (弯曲) + uous → 弯弯曲曲的/迂回复杂的', 'adj.', '曲折的；迂回复杂的', 'GRE', 'Mountain road follows a tortuous path.', '盘山公路沿着一条曲折的路线延伸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 6, 'contort', '/kənˈtɔːrt/', 'con (完全) + tort (扭曲) → 身体完全扭曲变样', 'v.', '使扭曲；扭歪；变形', 'GRE', 'His face contorted in pain.', '他的脸因痛苦而扭曲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 7, 'tort', '/tɔːrt/', 'tort (违规扭曲行为) → 民事侵权行为', 'n.', '民事侵权行为', 'GRE/托业', 'Lawyer specializes in personal injury tort.', '律师专注于人身伤害侵权诉讼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tort-'), 8, 'distortion', '/dɪˈstɔːrʃn/', 'distort (扭曲) + ion → 扭曲失真', 'n.', '扭曲；曲解；失真', '四级/托业', 'Sound system caused audio distortion.', '音响系统导致音频失真。', 0, 0);

-- 144. -tribut- (给予/分配/贡品)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tribut-', '给予/分配/贡品', 'tribut 给予分配贡品明，贡献分配归因清，贡品归因分配在，贡献归因记分明。', 144);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tribut-'), 1, 'contribute', '/kənˈtrɪbjuːt/', 'con (共同) + tribut (给予) + e → 大家共同拿出力量贡献', 'v.', '贡献；捐献；撰稿；导致', '四级/托业', 'Everyone should contribute to project.', '每个人都应对项目做出贡献。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 2, 'distribute', '/dɪˈstrɪbjuːt/', 'dis (分开) + tribut (分配) + e → 分发给各处', 'v.', '分发；分配；散布', '四级/托业', 'Volunteers distributed food to poor.', '志愿者向贫民分发食物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 3, 'attribute', '/əˈtrɪbjuːt/', 'ad (向/归为) + tribut (给予) + e → 把原因归给……', 'v./n.', '把……归因于；属性；特征', '四级/托业', 'She attributed her success to luck.', '她把自己的成功归因于运气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 4, 'tribute', '/ˈtrɪbjuːt/', 'tribut (贡品/致敬) → 致敬的献礼/贡品', 'n.', '致敬；贡品；颂词', '六级/雅思', 'Concert was a fitting tribute to singer.', '音乐会是对这位歌手恰当的致敬。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 5, 'retribution', '/ˌretrɪˈbjuːʃn/', 're (回) + tribut (给予) + ion → 给以严厉回击报应', 'n.', '惩罚；报应；严惩', 'GRE', 'Criminal faced harsh retribution.', '罪犯面临了严厉的惩罚报应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 6, 'tributary', '/ˈtrɪbjuteri/', 'tribut (流入汇聚) + ary → 汇入干流的支流', 'n./adj.', '支流；进贡的', '六级/雅思', 'Amazon has hundreds of tributaries.', '亚马逊河有数百条支流。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 7, 'contribution', '/ˌkɑːntrɪˈbjuːʃn/', 'contribute (贡献) + ion → 贡献物', 'n.', '贡献；捐款；稿件', '四级/托业', 'Thank you for your generous contribution.', '感谢您慷慨的捐款贡献。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tribut-'), 8, 'distribution', '/ˌdɪstrɪˈbjuːʃn/', 'distribute (分发) + ion → 分发分布', 'n.', '分发；分布；销售网', '四级/托业', 'Company expanded global distribution.', '公司扩大了全球分销网络。', 0, 0);

-- 145. -trud-/-trus- (推/冲/闯入)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-trud-/-trus-', '推/冲/闯入', 'trud trus 冲推闯入强加明，侵入凸出强加清，侵入显眼推开在，突出闯入记分明。', 145);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 1, 'intrude', '/ɪnˈtruːd/', 'in (向内) + trud (推/闯) + e → 硬闯进去', 'v.', '闯入；侵入；打扰', '六级/雅思', 'Sorry to intrude on your privacy.', '抱歉打扰侵犯了你的隐私。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 2, 'extrude', '/ɪkˈstruːd/', 'ex (向外) + trud (推) + e → 往外挤压挤出', 'v.', '挤出；压出；突出', 'GRE', 'Factory extrudes plastic pipes.', '工厂挤压制造塑胶水管。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 3, 'obtrude', '/əbˈtruːd/', 'ob (向前) + trud (推) + e → 强行推向面前显眼', 'v.', '强加；凸显；出风头', 'GRE', 'Do not obtrude your views on others.', '不要把你的观点强加给别人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 4, 'intrusive', '/ɪnˈtruːsɪv/', 'intrude (闯入) + ive → 侵入打扰的', 'adj.', '侵入的；打扰的；刺眼的', '雅思/GRE', 'Journalist asked intrusive questions.', '记者问了具有侵犯打扰性的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 5, 'protrude', '/proʊˈtruːd/', 'pro (向前) + trud (推) + e → 向前伸出凸出来', 'v.', '突出；伸出；鼓出', '六级/雅思', 'Rock protrudes from cliff edge.', '岩石从悬崖边缘突出延伸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 6, 'unobtrusive', '/ˌʌnəbˈtruːsɪv/', 'un (不) + obtrusive (显眼) → 不引人注意的低调的', 'adj.', '不显眼的；谦虚低调的', 'GRE', 'Staff provided efficient unobtrusive service.', '员工提供了高效低调不打扰的服务。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 7, 'abstruse', '/æbˈstruːs/', 'abs (远离) + trus (推) → 被推到远角落隐晦难懂的', 'adj.', '深奥的；难懂的', 'GRE', 'Philosopher wrote an abstruse essay.', '哲学家写了一篇深奥难懂的论文。', 0, 0),
((SELECT id FROM root_units WHERE root = '-trud-/-trus-'), 8, 'intrusion', '/ɪnˈtruːʒn/', 'intrude (侵入) + ion → 侵入干涉', 'n.', '闯入；打扰；侵犯', '六级/雅思', 'Noise was an unwelcome intrusion.', '噪音是一种不欢迎的打扰。', 0, 0);

-- 146. -turb- (混乱/扰乱/旋转)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-turb-', '混乱/扰乱/旋转', 'turb 混乱扰乱旋转明，扰乱混乱涡轮清，打扰动荡浑浊在，骚乱风暴记分明。', 146);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-turb-'), 1, 'disturb', '/dɪˈstɜːrb/', 'dis (分开/彻底) + turb (混乱) → 把秩序完全搞乱打扰', 'v.', '打扰；扰乱；使不安', '初中/托业', 'Do not disturb sign on hotel door.', '酒店门上的请勿打扰牌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 2, 'turbine', '/ˈtɜːrbaɪn/', 'turb (旋转) + ine → 旋转发动叶片涡轮', 'n.', '涡轮机；汽轮机', '六级/托业', 'Wind turbine generates clean energy.', '风力涡轮机产生清洁能源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 3, 'turbulent', '/ˈtɜːrbjələnt/', 'turb (混乱) + ulent (充满) → 充满混乱动荡的', 'adj.', '动荡的；湍急的；狂暴的', '六级/雅思', 'Plane flew through turbulent air.', '飞机穿过了动荡湍急的气流。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 4, 'perturb', '/pərˈtɜːrb/', 'per (彻底) + turb (扰乱) → 彻底打乱内心安宁', 'v.', '使不安；使心烦意乱；扰乱', 'GRE', 'Bad news perturbed him deeply.', '坏消息使他心里深深不安。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 5, 'turbid', '/ˈtɜːrbɪd/', 'turb (混乱/泥水旋转) + id → 浑浊不清的', 'adj.', '（水等）浑浊的；混乱的', 'GRE', 'Flood left river waters turbid.', '洪水让河水变得浑浊。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 6, 'imperturbable', '/ˌɪmpərˈtɜːrbəbl/', 'im (不) + perturb (打扰) + able → 无法被惊扰的镇定自若的', 'adj.', '冷静的；镇定自若的', 'GRE', 'Captain remained imperturbable in storm.', '船长在暴风雨中保持沉着镇定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 7, 'disturbance', '/dɪˈstɜːrbəns/', 'disturb (打扰) + ance → 骚乱打扰', 'n.', '骚乱；打扰；不安', '四级/托业', 'Police settled noise disturbance.', '警方解决了噪音骚乱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-turb-'), 8, 'turbulence', '/ˈtɜːrbjələns/', 'turbulent (动荡) + ence → 颠簸湍流', 'n.', '湍流；骚乱；动荡', '六级/雅思', 'Flight experienced severe turbulence.', '航班遭遇了严重的颠簸湍流。', 0, 0);

-- 147. -umbr- (阴影/遮蔽)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-umbr-', '阴影/遮蔽', 'umbr 阴影遮蔽雨伞明，雨伞不快半影清，阴影不快遮蔽在，阴暗保护记分明。', 147);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-umbr-'), 1, 'umbrella', '/ʌmˈbrelə/', 'umbr (阴影/遮阳) + ella (小工具) → 遮阴遮雨的伞', 'n.', '雨伞；庇护', '初中/托业', 'Take an umbrella in case it rains.', '带把伞以防下雨。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 2, 'umbrage', '/ˈʌmbrɪdʒ/', 'umbr (阴影) + age → 内心蒙上阴影不快', 'n.', '不快；怨恨；生气', 'GRE', 'He took umbrage at the criticism.', '他对指责批评感到不快生气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 3, 'adumbrate', '/ˈædəmbreɪt/', 'ad (向) + umbr (阴影/勾勒轮廓) + ate → 画出大概轮廓预示', 'v.', '预示；画出……的轮廓；勾勒', 'GRE', 'Chapter adumbrates key themes.', '本章勾勒出了核心主题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 4, 'penumbra', '/pɪˈnʌmbrə/', 'pen (几乎) + umbra (阴影) → 边缘交界半影', 'n.', '半影；边缘领域', 'GRE', 'Moon entered earth penumbra during eclipse.', '月食期间月球进入了地球半影。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 5, 'somber', '/ˈsɑːmbər/', 'sub (在底下) + umbr (阴影) → 笼罩在阴影里的昏暗阴沉的', 'adj.', '阴沉的；昏暗的；严峻的', '六级/雅思', 'Funeral had a somber atmosphere.', '葬礼笼罩着阴沉严肃的气氛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 6, 'umbra', '/ˈʌmbrə/', 'umbr (阴影) → 完全阴影本影', 'n.', '本影；阴影部分', 'GRE', 'Total eclipse occurs inside umbra.', '日全食发生在本影区域内。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 7, 'umbrageous', '/ʌmˈbreɪdʒəs/', 'umbrage (阴影/易怒) + ous → 多荫的/易怒的', 'adj.', '成荫的；易生气的', 'GRE', 'Park features umbrageous oak trees.', '公园以成荫的大橡树为特色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-umbr-'), 8, 'adumbration', '/ˌædəmˈbreɪʃn/', 'adumbrate (勾勒预示) + ion → 轮廓预示', 'n.', '预示；轮廓勾画', 'GRE', 'Essay is an adumbration of theory.', '论文是对该理论的初步轮廓勾画。', 0, 0);

-- 148. -urb- (城市/城镇)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-urb-', '城市/城镇', 'urb 城市城镇街区明，城市郊区文雅清，城市化郊区文雅在，都市文雅记分明。', 148);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-urb-'), 1, 'urban', '/ˈɜːrbən/', 'urb (城市) + an → 城市的', 'adj.', '城市的；都市的', '四级/托业', 'Urban planning improves city life.', '城市规划改善都市生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 2, 'suburb', '/ˈsʌbɜːrb/', 'sub (城市边缘) + urb (城) → 郊区', 'n.', '郊区；近郊', '四级/托业', 'They moved to a quiet suburb.', '他们搬到了安静的郊区。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 3, 'urbane', '/ɜːrˈbeɪn/', 'urb (城市人) + ane → 有大城市人彬彬有礼风度的', 'adj.', '温文尔雅的；彬彬有礼的', 'GRE', 'Host was sophisticated and urbane.', '主人老练且温文尔雅。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 4, 'urbanize', '/ˈɜːrbənaɪz/', 'urban (城市) + ize → 城市化', 'v.', '使城市化', '六级/雅思', 'Rapid growth urbanized rural areas.', '快速增长使农村地区发生了城市化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 5, 'suburban', '/səˈbɜːrbən/', 'suburb (郊区) + an → 郊区的', 'adj.', '郊区的；平淡乏味的', '四级/托业', 'Suburban traffic flows into city.', '郊区交通流向城市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 6, 'urbanity', '/ɜːrˈbænəti/', 'urbane (文雅) + ity → 都市人的文雅礼貌', 'n.', '温文尔雅；都市风格', 'GRE', 'He handled crisis with characteristic urbanity.', '他以特有的温文尔雅处理了危机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 7, 'conurbation', '/ˌkɑːnɜːrˈbeɪʃn/', 'con (共同) + urb (城市) + ation → 多个城市相连的大都市圈', 'n.', '集合城市；大都市圈', 'GRE', 'Tokyo is vast coastal conurbation.', '东京是一个巨大的沿海大都市圈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-urb-'), 8, 'urbanization', '/ˌɜːrbənəˈzeɪʃn/', 'urbanize (城市化) + ation → 城市化进程', 'n.', '城市化', '六级/雅思', 'Urbanization leads to housing demand.', '城市化导致住房需求。', 0, 0);

-- 149. -vac-/-vacu- (空/抽空/空闲)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vac-/-vacu-', '空/抽空/空闲', 'vac vacu 抽空空闲真空明，假期空缺疏散清，真空空洞茫然在，空虚搬空记分明。', 149);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 1, 'vacation', '/veɪˈkeɪʃn/', 'vac (空闲) + ation → 清空工作的休假期', 'n./v.', '假期；休假', '初中/托业', 'They are taking a summer vacation.', '他们正在度暑假。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 2, 'vacancy', '/ˈveɪkənsi/', 'vac (空) + ancy → 职位或房间空缺', 'n.', '空缺；空房；空虚', '四级/托业', 'Hotel has no room vacancy tonight.', '酒店今晚没有空房。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 3, 'vacuum', '/ˈvækjuːm/', 'vacu (空) + um → 里面抽空的真空/吸尘器', 'n./v.', '真空；吸尘器；清扫', '四级/托业', 'Sound cannot travel through a vacuum.', '声音不能在真空中传播。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 4, 'evacuate', '/ɪˈvækjueɪt/', 'e (向外) + vacu (抽空) + ate → 把人群撤空撤离', 'v.', '撤离；疏散；排空', '六级/雅思', 'Police evacuated building after warning.', '警告发出后警方撤离了建筑物内人员。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 5, 'vacuous', '/ˈvækjuəs/', 'vacu (空) + ous → 大脑空洞无物的', 'adj.', '空洞的；发呆的；无意义的', 'GRE', 'He gave a vacuous smile to camera.', '他对镜头露出了空洞发呆的微笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 6, 'vacant', '/ˈveɪkənt/', 'vac (空) + ant → 空着的未被占用的', 'adj.', '空着的；茫然的', '四级/托业', 'Is this seat vacant?', '这个座位空着吗？', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 7, 'vacuity', '/væˈkjuːəti/', 'vacu (空) + ity → 空虚空洞', 'n.', '空虚；思想贫乏；空隙', 'GRE', 'Speech exposed utter vacuity of mind.', '演讲暴露了他思想的彻底空虚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vac-/-vacu-'), 8, 'evacuation', '/ɪˌvækjuˈeɪʃn/', 'evacuate (撤离) + ion → 疏散撤离', 'n.', '撤离；疏散', '六级/雅思', 'Emergency evacuation proceeded smoothly.', '紧急疏散顺利进行。', 0, 0);

-- 150. -vad-/-vas- (走/踩/冲入)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vad-/-vas-', '走/踩/冲入', 'vad vas 踩踏冲入迈步明，入侵逃避推脱清，侵略规避侵入在，逃避迈步记分明。', 150);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 1, 'invade', '/ɪnˈveɪd/', 'in (向内) + vad (迈步冲入) + e → 强行冲入侵略', 'v.', '入侵；侵略；涌入', '四级/托业', 'Army prepared to invade country.', '军队准备入侵该国。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 2, 'evade', '/ɪˈveɪd/', 'e (向外) + vad (迈步走) + e → 拐弯迈步躲避', 'v.', '逃避；规避（税收/责任）', '六级/雅思', 'He tried to evade paying taxes.', '他试图逃避纳税。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 3, 'pervade', '/pərˈveɪd/', 'per (贯穿) + vad (走) + e → 弥漫走遍全场', 'v.', '弥漫；遍及；充斥', '六级/雅思', 'Coffee aroma pervaded the house.', '咖啡香气弥漫了整栋房子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 4, 'invasion', '/ɪnˈveɪʒn/', 'invade (入侵) + ion → 武力武装入侵', 'n.', '入侵；侵犯', '四级/托业', 'D-Day marked Allied invasion of France.', '诺曼底登陆标志着盟军对法国的进军。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 5, 'evasive', '/ɪˈveɪsɪv/', 'evade (逃避) + ive → 模棱两可推脱逃避的', 'adj.', '推脱的；回避的；逃避的', '六级/雅思', 'He gave evasive answer to reporter.', '他对记者给出了模棱两可推脱的回答。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 6, 'pervasive', '/pərˈveɪsɪv/', 'pervade (弥漫) + ive → 普遍深入无处不在的', 'adj.', '无处不在的；广泛弥漫的', '雅思/GRE', 'Influence of internet is pervasive.', '互联网的影响无处不在。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 7, 'wade', '/weɪd/', 'wad (=vad 迈步踩) → 趟水迈步', 'v./n.', '趟水；艰难行走', '高考/托业', 'They had to wade across shallow river.', '他们不得不趟水过浅河。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vad-/-vas-'), 8, 'evasion', '/ɪˈveɪʒn/', 'evade (逃避) + ion → 逃避规避', 'n.', '逃避；规避；推托', '六级/雅思', 'Tax evasion is a serious crime.', '逃税是一项严重犯罪。', 0, 0);

-- ========================================================
-- Batch 10-13: Roots 151 to 200 —— 已于 2026-11-02 执行到生产库。处理记录：
-- 151(-val-/-vail-)、157(-vid-/-vis-)、168(-aud-/-audit-)、172(-capt-/-cap-)、174(-ced-/-cess-)、
-- 175(-chron-)、178(-cogn-)、192(-fract-/-frag-)、195(-grad-/-gress-)、200(-magn-/-maj-) 与已有词根
-- 完全或高度重复，均改为只合并真正新词进现有词根，未新建 root_units；153(-ven-/-vent-)只合并revenue
-- 进-vent-；158(-vok-/-voc-)只合并voice进-voc-；194(-fuse-/-fut-)只合并refute进-fus-；
-- 191(-fess-) 原文缺失 root_units 插入语句，已补齐；167/180/186 根字符串统一去除了斜杠两侧多余空格
-- ========================================================

-- 151. -val-/-vail- 整单元与已有词根 -val-/-vail- 重复（value/valid/prevail/valiant 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -val-/-vail-（已有8个词，续写 sort_order 9~11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 9, 'available', '/əˈveɪləbl/', 'a + vail (有用/有效) + able → 可利用的', 'adj.', '可获得的；可用的；有空的', '初中/托业', 'Tickets are available online.', '门票可在网上购买。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 10, 'invalid', '/ɪnˈvælɪd/', 'in (不) + valid (有效) → 无效的', 'adj./n.', '无效的；病弱者', '四级/托业', 'The contract was declared invalid.', '合同被裁定无效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-val-/-vail-'), 11, 'ambivalence', '/æmˈbɪvələns/', 'ambi (两边) + val (力量) + ence → 两股力量拉扯摇摆', 'n.', '矛盾心理；犹豫不决', 'GRE', 'She felt ambivalence about moving abroad.', '她对移居国外感到内心矛盾。', 0, 0);

-- 152. -var-/-vari- (变化/改变/多样)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-var-/-vari-', '变化/改变/多样', 'var vari 变化改变多样明，改变多样变化清，各种各样变化在，变化预先记分明。', 152);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 1, 'vary', '/ˈveri/', 'var (改变) → 变化', 'v.', '变化；改变；不同', '初中/托业', 'Prices vary according to season.', '价格因季节而异。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 2, 'various', '/ˈveriəs/', 'vari (多样) + ous → 各种各样的', 'adj.', '各种各样的；不同的', '初中/托业', 'She enjoys various kinds of music.', '她喜欢各种各样的音乐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 3, 'variety', '/vəˈraɪəti/', 'vari (多样) + ety → 丰富多样', 'n.', '多样化；种类；品种', '初中/托业', 'The store sells a variety of goods.', '这家商店销售各种各样的商品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 4, 'variable', '/ˈveriəbl/', 'vari (变化) + able → 可变的/变量', 'adj./n.', '易变的；变量', '四级/托业', 'Wind speed is a variable factor.', '风速是一个可变因素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 5, 'variance', '/ˈveriəns/', 'vari (改变) + ance → 差异/不一致', 'n.', '变化；差异；分歧', '六级/雅思', 'There is variance between two reports.', '两份报告之间存在差异。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 6, 'variegated', '/ˈveriəɡeɪtɪd/', 'vari (多样) + eg (做) + ated → 斑驳多彩的', 'adj.', '斑驳的；多彩的；多样化的', 'GRE', 'The plant has variegated leaves.', '这种植物长着斑驳色彩的叶子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 7, 'invariable', '/ɪnˈveriəbl/', 'in (不) + variable (可变) → 恒定不变的', 'adj.', '不变的；恒定的', '六级/雅思', 'His invariable response was a smile.', '他恒定不变的回答就是微笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-var-/-vari-'), 8, 'variation', '/ˌveriˈeɪʃn/', 'vary (变化) + ation → 变体/变化幅度', 'n.', '变化；变体；变更', '四级/托业', 'There is little variation in temperature.', '气温几乎没有变化。', 0, 0);

-- 153. -ven-/-vent- 整单元与已有词根 -vent- 重复（invent/event/prevent/intervene/adventure/convention/convenient 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -vent-（已有11个词，续写 sort_order 12）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vent-'), 12, 'revenue', '/ˈrevənuː/', 're (回) + ven (来到) + ue → 收益流回进来', 'n.', '财政收入；营业收入', '四级/托业', 'Company quarterly revenue increased.', '公司季度营业收入增加了。', 0, 0);

-- 154. -ver- (真实/真理)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ver-', '真实/真理', 'ver 真实真理准确明，证实核实真实清，十分确实真实在，裁判决定记分明。', 154);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ver-'), 1, 'verify', '/ˈverɪfaɪ/', 'ver (真实) + ify (使) → 核实查证', 'v.', '核实；证实；查证', '四级/托业', 'Please verify your phone number.', '请核实您的电话号码。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 2, 'veracity', '/vəˈræsəti/', 'ver (真实) + acity → 诚实真实性', 'n.', '真实性；诚实', 'GRE', 'Officials questioned the veracity of claim.', '官员们质疑该声明的真实性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 3, 'verdict', '/ˈvɜːrdɪkt/', 'ver (真实) + dict (说) → 真实公道的话/判决', 'n.', '裁决；判决；结论', '六级/雅思', 'Jury delivered a guilty verdict.', '陪审团做出了有罪判决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 4, 'veritable', '/ˈverɪtəbl/', 'ver (真实) + itable → 名副其实的', 'adj.', '名副其实的；地道真实的', 'GRE', 'The garden is a veritable paradise.', '这个花园是一个名副其实的天堂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 5, 'verisimilar', '/ˌverɪˈsɪmɪlər/', 'veri (真实) + similar (相似) → 貌似真实的', 'adj.', '貌似真实的；逼真的', 'GRE', 'The fiction paints a verisimilar scenario.', '这部小说勾画了一个貌似真实的情境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 6, 'aver', '/əˈvɜːr/', 'ad (向) + ver (真实) → 断言确信为真', 'v.', '断言；坚称', 'GRE', 'He averred that he was innocent.', '他坚称自己是无辜的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 7, 'verity', '/ˈverəti/', 'ver (真实) + ity → 真理事实', 'n.', '真理；事实；真实', 'GRE', 'Eternal verities of nature endure.', '大自然永恒的真理历久长存。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ver-'), 8, 'verification', '/ˌverɪfɪˈkeɪʃn/', 'verify (核实) + ation → 验证', 'n.', '核实；检验；证实', '四级/托业', 'Enter verification code sent to phone.', '输入发送至手机的验证码。', 0, 0);

-- 155. -vert-/-vers- (旋转/转向/改变)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vert-/-vers-', '旋转/转向/改变', 'vert vers 旋转转向改变明，转化颠覆相反清，版本宇宙转变在，多样争议记分明。', 155);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 1, 'convert', '/kənˈvɜːrt/', 'con (完全) + vert (转变) → 完全改变形式/转化', 'v./n.', '转变；转化；皈依者', '四级/托业', 'Convert dollars into euros here.', '在这里把美元兑换成欧元。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 2, 'reverse', '/rɪˈvɜːrs/', 're (反) + vers (转) + e → 倒转/反向', 'v./adj./n.', '颠覆；反向的；背面', '四级/托业', 'He reversed car out of garage.', '他把车倒出了车库。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 3, 'version', '/ˈvɜːrʒn/', 'vers (转) + ion → 翻转出的衍生版本', 'n.', '版本；译本；说法', '初中/托业', 'Download latest version of app.', '下载应用软件的最新版本。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 4, 'universe', '/ˈjuːnɪvɜːrs/', 'uni (一) + vers (旋转) + e → 汇聚旋转为一体的宇宙', 'n.', '宇宙；万物', '初中/托业', 'Scientists study origin of universe.', '科学家研究宇宙的起源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 5, 'diverse', '/daɪˈvɜːrs/', 'di (分开) + vers (转向) + e → 向各个方向延伸多样的', 'adj.', '多样的；不同的', '四级/托业', 'The city has a diverse population.', '这座城市拥有多元化的人口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 6, 'controversy', '/ˈkɑːntrəvɜːrsi/', 'contro (相反) + vers (转) + y → 意见转向相反引发争议', 'n.', '争议；争论', '六级/雅思', 'The project sparked intense controversy.', '该项目引发了激烈的争议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 7, 'subvert', '/səbˈvɜːrt/', 'sub (在底下) + vert (转) → 从底部翻转颠覆', 'v.', '颠覆；推翻；暗中破坏', 'GRE', 'They plotted to subvert government.', '他们密谋颠覆政府。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vert-/-vers-'), 8, 'introvert', '/ˈɪntrəvɜːrt/', 'intro (向内) + vert (转向) → 性格向内的内向者', 'n./v.', '内向的人；使内向', '六级/雅思', 'He is an introvert who likes solitude.', '他是一个喜欢独处的内向者。', 0, 0);

-- 156. -via-/-voy- (道路/路途/经过)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-via-/-voy-', '道路/路途/经过', 'via voy 道路路途经过明，途径航行偏离清，琐碎护送传送在，明显偏离记分明。', 156);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 1, 'via', '/ˈvaɪə/', 'via (道路/路途) → 经由', 'prep.', '经由；经过；通过', '四级/托业', 'Fly to Tokyo via Hong Kong.', '经由香港飞往东京。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 2, 'voyage', '/ˈvɔɪɪdʒ/', 'voy (路途/航程) + age → 远航航程', 'n./v.', '航程；远航；航行', '初中/托业', 'Ship set off on long ocean voyage.', '轮船开启了漫长的大洋航行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 3, 'deviate', '/ˈdiːvieɪt/', 'de (偏离) + via (道路) + ate → 偏离道路', 'v.', '偏离；背离', '六级/雅思', 'Never deviate from safety rules.', '切勿偏离安全守则。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 4, 'trivial', '/ˈtrɪviəl/', 'tri (三) + via (交叉路口) + al → 闲杂十字路口琐碎的', 'adj.', '琐碎的；微不足道的', '四级/托业', 'Do not waste time on trivial matters.', '不要把时间浪费在琐碎事务上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 5, 'convoy', '/ˈkɑːnvɔɪ/', 'con (共同) + voy (道路) → 结伴同行护送的车队', 'n./v.', '护航队；车队；护送', 'GRE', 'Military convoy moved slowly.', '军事车队缓慢前进。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 6, 'obvious', '/ˈɑːbviəs/', 'ob (在面前) + via (路) + ous → 摆在路正中央一眼能看见的', 'adj.', '明显的；显而易见的', '初中/托业', 'The error was obvious to everyone.', '这个错误对大家来说显而易见。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 7, 'impervious', '/ɪmˈpɜːrviəs/', 'im (不) + per (穿透) + via (路) + ous → 穿不透不进的', 'adj.', '不受影响的；不能穿透的', 'GRE', 'Coat is impervious to water.', '外套防风穿不透水。', 0, 0),
((SELECT id FROM root_units WHERE root = '-via-/-voy-'), 8, 'convey', '/kənˈveɪ/', 'con (共同) + voy (路途/运送) → 沿途输送传达', 'v.', '传送；传达；表达', '四级/托业', 'Words cannot convey my feelings.', '言语无法表达我的感受。', 0, 0);

-- 157. -vid-/-vis- 整单元与已有词根 -vis-/-vid- 重复（visit/visible/provide/revise/envisage 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -vis-/-vid-（已有9个词，续写 sort_order 10~12）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 10, 'video', '/ˈvɪdioʊ/', 'vid (看) + eo → 录像视频', 'n./adj.', '视频；录像', '初中/托业', 'They recorded a short video clip.', '他们录制了一段短视频。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 11, 'evident', '/ˈevɪdənt/', 'e (向外) + vid (看) + ent → 显现出来容易看清的', 'adj.', '明显的；明白的', '四级/托业', 'His disappointment was evident.', '他的失望显而易见。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vis-/-vid-'), 12, 'supervise', '/ˈsuːpərvaɪz/', 'super (在上方) + vis (看) + e → 在上面看着监督', 'v.', '监督；管理；指导', '四级/托业', 'Manager supervises daily operations.', '经理监督日常运营。', 0, 0);

-- 158. -vok-/-voc- 整单元与已有词根 -voc- 重复（vocabulary/advocate/provoke/evoke/revoke/vocation/equivocal 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -voc-（已有10个词，续写 sort_order 11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-voc-'), 11, 'voice', '/vɔɪs/', 'voc (=voice 声音) → 嗓音/发声', 'n./v.', '声音；嗓音；表达', '初中/托业', 'She has a beautiful singing voice.', '她有动听的歌唱嗓音。', 0, 0);

-- 159. -vol-/-volunt- (意志/意愿/想要)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vol-/-volunt-', '意志/意愿/想要', 'vol volunt 意志意愿想要明，志愿意志自愿清，强迫自愿善意在，恶意随心记分明。', 159);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 1, 'volunteer', '/ˌvɑːlənˈtɪr/', 'volunt (自愿) + eer (人) → 志愿者', 'n./v.', '志愿者；自愿做', '初中/托业', 'She works as a hospital volunteer.', '她担任医院志愿者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 2, 'voluntary', '/ˈvɑːlənteri/', 'volunt (意愿) + ary → 出于自愿的', 'adj.', '自愿的；无偿的', '四级/托业', 'Participation in event is voluntary.', '参与活动完全出于自愿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 3, 'benevolent', '/bəˈnevələnt/', 'bene (好) + vol (意愿) + ent → 怀有善意的', 'adj.', '仁慈的；善意的', '六级/雅思', 'The company made a benevolent donation.', '公司做了一笔仁慈善意的捐赠。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 4, 'malevolent', '/məˈlevələnt/', 'male (坏) + vol (意愿) + ent → 怀有恶意的', 'adj.', '恶意的；狠毒的', 'GRE', 'Fairy tale features a malevolent witch.', '童话故事里有一个恶意的女巫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 5, 'volition', '/vəˈlɪʃn/', 'vol (意志) + ition → 出于自己意志做决定', 'n.', '意志；自决；选择', 'GRE', 'He left company of his own volition.', '他出于自己的意志退出了公司。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 6, 'involuntary', '/ɪnˈvɑːlənteri/', 'in (非) + voluntary (自愿) → 非自愿的/无意识的', 'adj.', '非自愿的；无意识的', '四级/托业', 'Blinking is an involuntary muscle action.', '眨眼是无意识的肌肉动作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 7, 'voluntarily', '/ˌvɑːlənˈterəli/', 'voluntary + ly → 自愿地', 'adv.', '自愿地；主动地', '四级/托业', 'He surrendered voluntarily to police.', '他主动向警方自首。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vol-/-volunt-'), 8, 'benevolence', '/bəˈnevələns/', 'benevolent (善意) + ence → 仁慈善行', 'n.', '仁慈；善心', '六级/雅思', 'His benevolence touched many lives.', '他的仁慈善意感动了许多人。', 0, 0);

-- 160. -volv-/-volut- (卷/滚/旋转)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-volv-/-volut-', '卷/滚/旋转', 'volv volut 卷滚旋转卷动明，发展革命涉及清，旋转卷轴反叛在，进化卷曲记分明。', 160);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 1, 'evolve', '/ɪˈvɑːlv/', 'e (向外) + volv (卷/展开) + e → 逐渐展卷进化发展', 'v.', '进化；演变；发展', '四级/托业', 'Animals evolve to adapt to climate.', '动物进化以适应气候变化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 2, 'involve', '/ɪnˈvɑːlv/', 'in (在内) + volv (卷) + e → 卷入其中包含', 'v.', '包含；牵涉；使卷入', '初中/托业', 'Project involves teamwork and research.', '项目涉及团队合作与研究。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 3, 'revolution', '/ˌrevəˈluːʃn/', 're (翻转) + volut (卷) + ion → 翻天覆地的彻底变革', 'n.', '革命；巨变；旋转', '初中/托业', 'Industrial revolution changed history.', '工业革命改变了历史。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 4, 'revolve', '/rɪˈvɑːlv/', 're (再次) + volv (滚/转) + e → 围绕轴心旋转', 'v.', '旋转；围绕；循环', '四级/托业', 'Earth revolves around sun.', '地球围绕太阳旋转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 5, 'volume', '/ˈvɑːljuːm/', 'volu (=volv 卷) + me → 羊皮纸卷轴/体积/音量', 'n.', '体积；卷；音量', '初中/托业', 'Turn down radio volume please.', '请调小收音机音量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 6, 'convoluted', '/ˈkɑːnvəluːtɪd/', 'con (共同) + volut (卷) + ed → 缠绕折叠在一起极其复杂的', 'adj.', '复杂的；费解的；盘绕的', 'GRE', 'Law has convoluted rules.', '这项法律有着复杂费解的规定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 7, 'revolver', '/rɪˈvɑːlvər/', 'revolve (旋转) + er → 转轮手枪', 'n.', '左轮手枪', '高考/托业', 'Officer was equipped with a revolver.', '警官装备了一把左轮手枪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-volv-/-volut-'), 8, 'evolution', '/ˌevəˈluːʃn/', 'evolve (进化) + ion → 演变进化', 'n.', '进化；演变', '四级/托业', 'Darwin theory of evolution is famous.', '达尔文的进化论很闻名。', 0, 0);

-- ========================================================
-- Batch 11: Roots 161 to 180
-- ========================================================

-- 161. -vor- (吃/吞食)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vor-', '吃/吞食', 'vor 吃吞食狼吞明，杂食草食肉食清，求知若渴贪吃在，吞噬食肉记分明。', 161);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vor-'), 1, 'herbivore', '/ˈhɜːrbɪvɔːr/', 'herbi (草) + vor (吃) + e → 食草动物', 'n.', '食草动物', '六级/雅思', 'Cows are typical herbivores.', '母牛是典型的食草动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 2, 'carnivore', '/ˈkɑːrnɪvɔːr/', 'carni (肉) + vor (吃) + e → 食肉动物', 'n.', '食肉动物', '六级/雅思', 'Lions are top carnivores.', '狮子是顶级食肉动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 3, 'omnivore', '/ˈɑːmnɪvɔːr/', 'omni (杂/全) + vor (吃) + e → 杂食动物', 'n.', '杂食动物', '六级/雅思', 'Humans are classified as omnivores.', '人类被归类为杂食动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 4, 'voracious', '/vəˈreɪʃəs/', 'vor (吞食) + acious → 贪婪求知狼吞虎咽的', 'adj.', '贪吃的；狼吞虎咽的；求知若渴的', 'GRE', 'He is a voracious reader of books.', '他是一个求知若渴的爱书者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 5, 'devour', '/dɪˈvaʊər/', 'de (彻底) + vour (=vor 吞) → 彻底一口气吃光/吞噬', 'v.', '狼吞虎咽地吃；吞噬', '六级/雅思', 'Flames devoured entire forest.', '火焰吞噬了整座森林。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 6, 'insectivore', '/ɪnˈsektɪvɔːr/', 'insect (昆虫) + vor (吃) → 食虫动物', 'n.', '食虫动物', 'GRE', 'Frogs are insectivores.', '青蛙是食虫动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 7, 'voracity', '/vəˈræsəti/', 'voracious (贪婪) + ity → 贪吃贪婪', 'n.', '贪食；贪婪', 'GRE', 'Animals ate with great voracity.', '动物们狼吞虎咽地大吃特吃。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vor-'), 8, 'devouring', '/dɪˈvaʊərɪŋ/', 'devour (吞噬) + ing → 毁灭性的/吞噬一切的', 'adj.', '毁灭性的；如饥似渴的', 'GRE', 'She felt a devouring passion for art.', '她对艺术抱有一种如饥似渴的热情。', 0, 0);

-- 162. -vow-/-vot- (发誓/许愿/献身)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vow-/-vot-', '发誓/许愿/献身', 'vow vot 发誓许愿献身明，发誓奉献投票清，忠诚的誓言献言在，祈祷奉献记分明。', 162);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 1, 'vote', '/voʊt/', 'vot (许愿/表态) → 投票表决', 'v./n.', '投票；表决；选票', '初中/托业', 'Citizens voted in national election.', '公民在全国选举中投了票。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 2, 'vow', '/vaʊ/', 'vow (发誓) → 誓言', 'n./v.', '誓言；郑重宣誓', '四级/托业', 'Couples exchange wedding vows.', '新人交换婚礼誓言。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 3, 'devote', '/dɪˈvoʊt/', 'de (加强) + vote (发誓/献出) → 倾注全部精力奉献', 'v.', '奉献；倾注；致力于', '四级/托业', 'She devoted life to medical science.', '她把一生奉献给了医学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 4, 'devout', '/dɪˈvaʊt/', 'devote (奉献/虔诚) → 虔诚执着的', 'adj.', '虔诚的；热心的；真诚的', '六级/雅思', 'He is a devout Catholic.', '他是一位虔诚的天主教徒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 5, 'avow', '/əˈvaʊ/', 'ad (向) + vow (发誓) → 公开发誓承认', 'v.', '公开承认；坦承', 'GRE', 'He avowed his full support for plan.', '他公开表达坦承对计划的全力支持。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 6, 'devotion', '/dɪˈvoʊʃn/', 'devote (奉献) + ion → 奉献忠诚', 'n.', '奉献；忠诚；热爱', '四级/托业', 'Teacher earned respect through devotion.', '老师凭借奉献赢得了尊重。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 7, 'disavow', '/ˌdɪsəˈvaʊ/', 'dis (否认) + avow (承认) → 否认与……有关系', 'v.', '否认；拒绝承认', 'GRE', 'Politician disavowed rogue statements.', '政客否认拒绝承认那些违规言论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vow-/-vot-'), 8, 'votive', '/ˈvoʊtɪv/', 'vot (许愿) + ive → 许愿用的/奉献的', 'adj.', '奉献的；许愿的', 'GRE', 'They lit votive candles in chapel.', '他们在小教堂里点燃了许愿蜡烛。', 0, 0);

-- 163. -vuln- (伤害/受创)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vuln-', '伤害/受创', 'vuln 伤害受创弱点明，易受伤害受创伤清，脆弱受害防护在，无伤脆弱记分明。', 163);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vuln-'), 1, 'vulnerable', '/ˈvʌlnərəbl/', 'vuln (伤) + able → 容易受到伤害的', 'adj.', '易受伤害的；脆弱的', '四级/托业', 'Old people are vulnerable to flu.', '老年人容易患流感脆弱受创。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 2, 'vulnerability', '/ˌvʌlnərəˈbɪləti/', 'vulnerable (脆弱) + ity → 弱点/脆弱性', 'n.', '脆弱性；易受攻击性', '六级/雅思', 'System has security vulnerability.', '系统存在安全漏洞脆弱性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 3, 'invulnerable', '/ɪnˈvʌlnərəbl/', 'in (不) + vulnerable (易受伤) → 无法伤害刀枪不入的', 'adj.', '无法伤害的；刀枪不入的', 'GRE', 'Fortress seemed invulnerable to attack.', '要塞看似固若金汤无法伤害。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 4, 'vulnerably', '/ˈvʌlnərəbli/', 'vulnerable + ly → 脆弱地', 'adv.', '脆弱地；易受伤害地', 'GRE', 'He smiled vulnerably at crowd.', '他向人群显出脆弱地一笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 5, 'vulnerary', '/ˈvʌlnəreri/', 'vuln (伤口) + ary → 治疗伤口的', 'adj./n.', '医治伤口的；创伤药', 'GRE', 'Herbs have vulnerary properties.', '草药具有医治伤口的功效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 6, 'invulnerability', '/ɪnˌvʌlnərəˈbɪləti/', 'invulnerable (刀枪不入) + ity → 坚不可摧性', 'n.', '刀枪不入；坚不可摧', 'GRE', 'Superhero had feeling of invulnerability.', '超级英雄有一种刀枪不入的感觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 7, 'vulnus', '/ˈvʌlnəs/', 'vuln (伤害) + us → 创伤/伤口', 'n.', '创伤；伤口', 'GRE', 'Surgeon examined surgical vulnus.', '外科医生检查了手术伤口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuln-'), 8, 'vulnerating', '/ˈvʌlnəreɪtɪŋ/', 'vuln (伤害) + ating → 导致伤害的', 'adj.', '伤害性的；造成创伤的', 'GRE', 'Weapon was rated highly vulnerating.', '该武器被评定为具有高致伤性。', 0, 0);

-- 164. -zo- (动物/生命)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-zo-', '动物/生命', 'zo 动物生命生灵明，动物园动物学黄道清，生灵原生动植物在，化石动物记分明。', 164);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-zo-'), 1, 'zoo', '/zuː/', 'zo (动物) + o → 动物园', 'n.', '动物园', '初中/托业', 'Kids love visiting local zoo.', '孩子们喜欢参观当地动物园。', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 2, 'zoology', '/zuˈɑːlədʒi/', 'zo (动物) + ology (学科) → 动物学', 'n.', '动物学', '六级/雅思', 'He is studying zoology at college.', '他在大学学习动物学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 3, 'zodiac', '/ˈzoʊdiæk/', 'zo (动物) + diac (光环圈) → 由动物符号组成的黄道带', 'n.', '黄道十二宫；星座带', '六级/雅思', 'What is your zodiac sign?', '你的星座是什么？', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 4, 'protozoan', '/ˌproʊtəˈzoʊən/', 'proto (原始) + zo (动物) + an → 原生动物', 'n.', '原生动物；单细胞动物', 'GRE', 'Amoeba is a microscopic protozoan.', '变形虫是一种微小的原生动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 5, 'zoologist', '/zuˈɑːlədʒɪst/', 'zoology (动物学) + ist (专家) → 动物学家', 'n.', '动物学家', '六级/雅思', 'Zoologist observed lion behavior.', '动物学家观察了狮子的行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 6, 'epizootic', '/ˌepɪzoʊˈɑːtɪk/', 'epi (在……流行) + zo (动物) + tic → 动物流行病', 'n./adj.', '动物流行病；流行在动物中的', 'GRE', 'Outbreak caused an epizootic disease.', '爆发导致了一场动物流行病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 7, 'zooplankton', '/ˌzoʊəˈplæŋktən/', 'zo (动物) + plankton (浮游生物) → 浮游动物', 'n.', '浮游动物', 'GRE', 'Whales feed on tiny zooplankton.', '鲸鱼以微小的浮游动物为食。', 0, 0),
((SELECT id FROM root_units WHERE root = '-zo-'), 8, 'zoomorphic', '/ˌzoʊəˈmɔːrfɪk/', 'zo (动物) + morph (形状) + ic → 兽形的', 'adj.', '动物形状的；兽形的', 'GRE', 'Vase decorated with zoomorphic patterns.', '花瓶上装饰着兽形动物图案。', 0, 0);

-- 165. -ann-/-enn- (年/年度)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ann-/-enn-', '年/年度', 'ann enn 年年度岁月中，周年每年百年清，每两年的世纪在，年鉴每半年记分明。', 165);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 1, 'annual', '/ˈænjuəl/', 'ann (年) + ual → 每年的', 'adj./n.', '每年的；年度的；年刊', '初中/托业', 'We host an annual dinner event.', '我们举办一年一度的晚宴活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 2, 'anniversary', '/ˌænɪˈvɜːrsəri/', 'ann (年) + i + vers (旋转转回) + ary → 每年转回一次的纪念日', 'n.', '周年纪念日', '初中/托业', 'They celebrated 10th wedding anniversary.', '他们庆祝了结婚十周年纪念日。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 3, 'centennial', '/senˈteniəl/', 'cent (百) + enn (年) + ial → 一百周年纪念', 'n./adj.', '一百周年的；一百周年纪念', '六级/雅思', 'City marked its centennial celebration.', '城市举行了百周年庆典。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 4, 'biennial', '/baɪˈeniəl/', 'bi (两) + enn (年) + ial → 每两年一次的', 'adj./n.', '每两年一次的；两年生植物', '雅思/GRE', 'Art exhibition is a biennial event.', '艺术展是一项每两年举办一次的活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 5, 'perennial', '/pəˈreniəl/', 'per (贯穿) + enn (年) + ial → 贯穿多年的长久常青的', 'adj./n.', '长久的；常绿的；多年生植物', '六级/雅思', 'Traffic congestion is a perennial problem.', '交通拥堵是一个长久困扰的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 6, 'annuity', '/əˈnuːəti/', 'ann (年) + uity → 按年领取的养老金年金', 'n.', '年金；养老金', 'GRE/托业', 'Retiree receives a monthly annuity.', '退休人员每月领取年金养老金。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 7, 'superannuated', '/ˌsuːpərˈænjueɪtɪd/', 'super (超出) + annu (年) + ated → 超出工作年龄太老落伍的', 'adj.', '过时的；因年老退休的', 'GRE', 'Company replaced superannuated computers.', '公司更换了过时落伍的电脑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ann-/-enn-'), 8, 'annals', '/ˈænlz/', 'ann (年) + als → 按年份记载的历史年鉴', 'n.', '编年史；年鉴', 'GRE', 'Event was recorded in city annals.', '该事件被记载在城市编年史中。', 0, 0);

-- 166. -arch- (统治/首脑/古老)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-arch-', '统治/首脑/古老', 'arch 统治首脑古老明，君主无政府考古清，架构大主教最高在，寡头古老记分明。', 166);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-arch-'), 1, 'monarchy', '/ˈmɑːnərki/', 'mon (单一) + arch (统治) + y → 君主独裁政体', 'n.', '君主制；君主国', '六级/雅思', 'Britain is a constitutional monarchy.', '英国是一个君主立宪制国家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 2, 'anarchy', '/ˈænərki/', 'an (无) + arch (统治首脑) + y → 没有政府权威的混乱状态', 'n.', '无政府状态；混乱', '六级/雅思', 'Civil war descended country into anarchy.', '内战使国家陷入无政府混乱状态。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 3, 'archaeology', '/ˌɑːrkiˈɑːlədʒi/', 'archae (=arch 古老) + ology (学科) → 考古学', 'n.', '考古学', '六级/雅思', 'She studies Egyptian archaeology.', '她研究埃及考古学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 4, 'architect', '/ˈɑːrkɪtekt/', 'arch (首脑/首席) + tect (施工建造人) → 首席建筑师设计者', 'n.', '建筑师；设计师', '初中/托业', 'Architect drew building plans.', '建筑师绘制了图纸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 5, 'archbishop', '/ˌɑːrtʃˈbɪʃəp/', 'arch (最高) + bishop (主教) → 大主教', 'n.', '大主教', '六级/雅思', 'Archbishop delivered Christmas sermon.', '大主教发表了圣诞布道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 6, 'oligarchy', '/ˈɑːlɪɡɑːrki/', 'olig (少数) + arch (统治) + y → 寡头政治', 'n.', '寡头政治；寡头统治集团', 'GRE', 'Nation was ruled by a wealthy oligarchy.', '国家由富有的寡头集团统治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 7, 'patriarch', '/ˈpeɪtriɑːrk/', 'patri (父亲) + arch (首脑) → 家族家长/男家长', 'n.', '族长；家长', 'GRE', 'Old man is undisputed patriarch of family.', '老者是家族中无可争议的族长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arch-'), 8, 'archaic', '/ɑːrˈkeɪɪk/', 'arch (古老) + aic → 古老的过时的', 'adj.', '古老的；过时的', '六级/雅思', 'The law is archaic and needs update.', '这项法律过时陈旧，需要更新。', 0, 0);

-- 167. -ast-/-astr- (星星/天体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ast-/-astr-', '星星/天体', 'ast astr 星星天体闪耀明，宇航员天文学灾难清，占星星号灾难在，天体恒星记分明。', 167);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 1, 'astronomy', '/əˈstrɑːnəmi/', 'astro (星星) + nomy (规律) → 研究星体运动规律的天文学', 'n.', '天文学', '四级/托业', 'Astronomy reveals mysteries of space.', '天文学揭示了太空的奥秘。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 2, 'disaster', '/dɪˈzæstər/', 'dis (不良) + aster (星象) → 星象凶兆引发的大灾难', 'n.', '灾难；天灾；彻底失败', '初中/托业', 'Earthquake was a human disaster.', '地震是一场人类灾难。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 3, 'astrology', '/əˈstrɑːlədʒi/', 'astro (星星) + logy (占卜/学问) → 占星术', 'n.', '占星术；占星学', '六级/雅思', 'Some people believe in astrology.', '有些人相信占星术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 4, 'asterisk', '/ˈæstərɪsk/', 'aster (小星星) + isk → 星号符号 (*)', 'n.', '星号 (*)', '四级/托业', 'Required fields are marked with an asterisk.', '必填字段标有星号。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 5, 'asteroid', '/ˈæstərɔɪd/', 'aster (星星) + oid (像……的形状) → 像小恒星一样的小行星', 'n.', '小行星', '六级/雅思', 'Asteroid passed near earth orbit.', '小行星掠过了地球轨道附近。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 6, 'astrophysics', '/ˌæstroʊˈfɪzɪks/', 'astro (天体) + physics (物理学) → 天体物理学', 'n.', '天体物理学', '六级/雅思', 'He pursues a doctorate in astrophysics.', '他正在攻读天体物理学博士学位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 7, 'disastrous', '/dɪˈzæstrəs/', 'disaster (灾难) + ous → 灾难性的', 'adj.', '灾难性的；极糟糕的', '四级/托业', 'The fire had disastrous consequences.', '火灾造成了灾难性的后果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ast-/-astr-'), 8, 'astral', '/ˈæstrəl/', 'astr (星星) + al → 星体的', 'adj.', '星体的；星光的', 'GRE', 'She studied astral movement charts.', '她研究了星体运行图。', 0, 0);

-- 168. -aud-/-audit- 整单元与已有词根 -audi-/-audit- 重复（audience/auditorium/auditor/audible/audition/auditory/inaudible 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -audi-/-audit-（已有8个词，续写 sort_order 9）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-audi-/-audit-'), 9, 'audit', '/ˈɔːdɪt/', 'audit (倾听报告查账) → 审计查账', 'n./v.', '审计；查账；旁听', '六级/托业', 'Company undergoes annual financial audit.', '公司接受年度财务审计。', 0, 0);

-- 169. -bell- (战争/打斗)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-bell-', '战争/打斗', 'bell 战争打斗反抗明，叛逆好战反抗清，交战好战反叛在，战前反抗记分明。', 169);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-bell-'), 1, 'rebel', '/ˈrebl/', 're (反) + bel (打斗) → 反叛起义', 'n./v./adj.', '叛逆者；反抗；造反的', '四级/托业', 'Rebels captured local radio station.', '叛军占领了当地广播电台。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 2, 'rebellion', '/rɪˈbeljən/', 'rebel (反抗) + ion → 武装叛乱', 'n.', '叛乱；反抗；暴动', '六级/雅思', 'Army crushed peasant rebellion.', '军队镇压了农民起义叛乱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 3, 'belligerent', '/bəˈlɪdʒərənt/', 'belli (战争) + ger (携带/推行) + ent → 充满挑衅好战的', 'adj./n.', '好战的；挑衅的；交战国', 'GRE', 'Countries maintained a belligerent stance.', '两国保持着好战姿态。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 4, 'bellicose', '/ˈbelɪkoʊs/', 'belli (战争) + cose → 动辄想打仗好斗的', 'adj.', '好斗的；好战的', 'GRE', 'He delivered a bellicose speech.', '他发表了一场好战挑衅的演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 5, 'antebellum', '/ˌæntiˈbeləm/', 'ante (在……之前) + bellum (战争) → （尤指美国内战）战前的', 'adj.', '战前的', 'GRE', 'She collects antebellum furniture.', '她收集美国内战前的家具。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 6, 'rebellious', '/rɪˈbeljəs/', 'rebel (叛逆) + ious → 叛逆抵触的', 'adj.', '叛逆的；造反的', '四级/托业', 'Teenagers often display rebellious behavior.', '青少年常表现出叛逆行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 7, 'belligerence', '/bəˈlɪdʒərəns/', 'belligerent (好战) + ence → 好战好斗性', 'n.', '好战；敌意', 'GRE', 'His belligerence alienated colleagues.', '他的好战敌意疏远了同事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bell-'), 8, 'postbellum', '/poʊstˈbeləm/', 'post (在……之后) + bellum (战争) → 战后的', 'adj.', '战后的', 'GRE', 'Postbellum economy recovered slowly.', '战后经济复苏缓慢。', 0, 0);

-- 170. -brev- (短/简短)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-brev-', '短/简短', 'brev 简短缩短提要明，简短缩写公文清，简短缩写节略在，简短缩写记分明。', 170);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-brev-'), 1, 'brief', '/briːf/', 'brief (=brev 短) → 简短的', 'adj./n./v.', '简短的；摘要；简要汇报', '初中/托业', 'Keep your presentation brief and clear.', '让你的演示简短清晰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 2, 'brevity', '/ˈbrevəti/', 'brev (短) + ity → 简短简洁', 'n.', '简短；简洁', '六级/雅思', 'Brevity is key to effective writing.', '简洁是高效写作的关键。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 3, 'abbreviate', '/əˈbriːvieɪt/', 'ad (使) + brev (短) + iate → 使变短缩写', 'v.', '缩写；缩短；简化', '六级/雅思', 'You can abbreviate January to Jan.', '你可以把 January 缩写为 Jan。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 4, 'abbreviation', '/əˌbriːviˈeɪʃn/', 'abbreviate (缩写) + ion → 缩写词', 'n.', '缩写；缩写词', '四级/托业', 'NASA is an abbreviation.', 'NASA 是一个首字母缩写词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 5, 'briefing', '/ˈbriːfɪŋ/', 'brief (简短汇报) + ing → 简要汇报会', 'n.', '简要情况汇报会；简报', '四级/托业', 'Attended morning press briefing.', '参加了晨间新闻发布简报会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 6, 'briefly', '/ˈbriːfli/', 'brief + ly → 简短地', 'adv.', '简短地；短暂地', '初中/托业', 'Speak briefly about project goals.', '简短谈谈项目目标。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 7, 'breve', '/briːv/', 'brev (短) → 短音符号', 'n.', '（发音）短音符号 (˘)', 'GRE', 'Breve marks short vowel in dictionary.', '短音符号在字典里标示短元音。', 0, 0),
((SELECT id FROM root_units WHERE root = '-brev-'), 8, 'briefcase', '/ˈbriːfkeɪs/', 'brief (公文) + case (箱) → 公文包', 'n.', '公文包', '初中/托业', 'He carried leather briefcase to work.', '他提着皮公文包去上班。', 0, 0);

-- ========================================================
-- Batch 12: Roots 171 to 200 (Grand Final)
-- ========================================================

-- 171. -cand- (白/发光/纯洁)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cand-', '白/发光/纯洁', 'cand 白发光纯洁坦白明，蜡烛坦率候选人清，白炽坦诚热情在，白炽坦白记分明。', 171);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cand-'), 1, 'candidate', '/ˈkændɪdət/', 'cand (穿白袍表纯洁) + idate → 候选人', 'n.', '候选人；应试者', '初中/托业', 'He is a strong mayoral candidate.', '他是一位强有力的市长候选人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 2, 'candid', '/ˈkændɪd/', 'cand (纯洁坦白) + id → 坦诚直率的', 'adj.', '坦白的；直率的；偷拍的', '四级/托业', 'She gave a candid opinion.', '她给出了坦诚直率的意见。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 3, 'candle', '/ˈkændl/', 'cand (发光) + le → 蜡烛', 'n.', '蜡烛', '初中/托业', 'Blow out birthday candle.', '吹灭生日蜡烛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 4, 'incandescent', '/ˌɪnkænˈdesnt/', 'in (在内) + cand (发光) + escent → 白炽发光的', 'adj.', '白炽的；耀眼的；热情的', 'GRE', 'Incandescent light bulb emitted glow.', '白炽灯泡发出了耀眼光芒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 5, 'candor', '/ˈkændər/', 'cand (纯洁/坦白) + or → 坦率直白', 'n.', '坦白；直率；坦诚', 'GRE', 'I admire her candor in interviews.', '我佩服她在采访中的坦诚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 6, 'candidly', '/ˈkændɪdli/', 'candid + ly → 坦率地', 'adv.', '坦白地；直率地', '四级/托业', 'He spoke candidly about challenges.', '他坦率地谈论了挑战。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 7, 'incandescence', '/ˌɪnkænˈdesns/', 'incandescent + ence → 白炽发光', 'n.', '白炽；发光', 'GRE', 'Metal glowed with intense incandescence.', '金属散发着强烈的白炽光辉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cand-'), 8, 'candela', '/kænˈdelə/', 'cand (发光) + ela → 发光强度单位坎德拉', 'n.', '坎德拉（发光强度单位）', 'GRE', 'Candela is base SI unit of luminous intensity.', '坎德拉是发光强度的国际基本单位。', 0, 0);

-- 172. -capt-/-cap- 整单元与已有词根 -cap-/-capt-/-cip- 重复（capture/capacity/captivate 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -cap-/-capt-/-cip-（已有8个词，续写 sort_order 9~13）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 9, 'captain', '/ˈkæptɪn/', 'cap (首脑/队长) + tain → 船长/队长', 'n./v.', '队长；船长；上校', '初中/托业', 'Captain led team to victory.', '队长带领球队取得了胜利。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 10, 'capable', '/ˈkeɪpəbl/', 'cap (抓取/掌握) + able → 有能力掌握的', 'adj.', '有能力的；能干的', '初中/托业', 'She is capable of handling situation.', '她有能力处理这种局势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 11, 'decapitate', '/dɪˈkæpɪteɪt/', 'de (砍掉) + cap (头) + itate → 砍头斩首', 'v.', '斩首；砍头', 'GRE', 'Monarch was decapitated during revolution.', '君主在革命期间被斩首。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 12, 'captive', '/ˈkæptɪv/', 'capt (俘获) + ive → 被俘虏捕获的', 'n./adj.', '俘虏；被困住的', '六级/雅思', 'Hostages were held captive.', '人质被关押扣为俘虏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cap-/-capt-/-cip-'), 13, 'caption', '/ˈkæpʃn/', 'cap (抓取文字要点) + tion → 标题说明文字', 'n./v.', '标题；字幕；说明文字', '四级/托业', 'Read photo caption for context.', '阅读照片说明文字了解背景。', 0, 0);

-- 173. -carn- (肉/肉体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-carn-', '肉/肉体', 'carn 肉肉体世俗明，狂欢节食肉化身清，世俗大屠杀化身在，屠杀肉体记分明。', 173);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-carn-'), 1, 'carnival', '/ˈkɑːrnɪvl/', 'carn (肉) + ival → 告别吃肉前的狂欢节', 'n.', '狂欢节；嘉年华', '四级/托业', 'Rio Carnival is world famous.', '里约狂欢节闻名遐迩。', 0, 2),
((SELECT id FROM root_units WHERE root = '-carn-'), 2, 'incarnation', '/ˌɪnkɑːrˈneɪʃn/', 'in (融入) + carn (肉体) + ation → 赋予肉体化身', 'n.', '化身；体现；转世', 'GRE', 'She is the incarnation of kindness.', '她是善良的化身。', 0, 0),
((SELECT id FROM root_units WHERE root = '-carn-'), 3, 'carnage', '/ˈkɑːrnɪdʒ/', 'carn (血肉) + age → 血肉横飞大屠杀', 'n.', '大屠杀；残杀；惨败', 'GRE', 'Battle ended in horrific carnage.', '战斗在恐怖的流血大屠杀中结束。', 0, 0),
((SELECT id FROM root_units WHERE root = '-carn-'), 4, 'carnal', '/ˈkɑːrnl/', 'carn (肉体) + al → 肉体的/世俗的', 'adj.', '肉体的；世俗的；肉欲的', 'GRE', 'He gave in to carnal desires.', '他屈服于肉体欲望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-carn-'), 5, 'carnelian', '/kɑːrˈniːliən/', 'carn (肉红) + elian → 红玉髓', 'n.', '红玉髓（一种肉红色宝石）', 'GRE', 'Ring was set with a red carnelian.', '戒指上镶嵌着红玉髓。', 0, 0),
((SELECT id FROM root_units WHERE root = '-carn-'), 6, 'incarnate', '/ɪnˈkɑːrnət/', 'in (赋予) + carn (肉体) + ate → 人形化身的', 'adj./v.', '体现的；化身的；赋予肉身', 'GRE', 'Felt villain was evil incarnate.', '感觉反派就是邪恶的化身。', 0, 0),
((SELECT id FROM root_units WHERE root = '-carn-'), 7, 'carnivorous', '/kɑːrˈnɪvərəs/', 'carni (肉) + vor (吃) + ous → 食肉的', 'adj.', '食肉的', '六级/雅思', 'T-Rex was a carnivorous dinosaur.', '霸王龙是食肉恐龙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-carn-'), 8, 'reincarnation', '/ˌriːɪnkɑːrˈneɪʃn/', 're (重新) + incarnation (化身) → 灵魂转世投胎', 'n.', '转世；投胎；再生', 'GRE', 'Belief in reincarnation is widely held.', '转世投胎的信仰被广泛认同。', 0, 0);

-- 174. -ced-/-cess- 整单元与已有词根 -ceed-/-cess-/-ced- 重复（process/access/recede/concede/exceed 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -ceed-/-cess-/-ced-（已有8个词，续写 sort_order 9~11）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 9, 'succeed', '/səkˈsiːd/', 'sub (在下面) + ceed (走) → 紧随其后走下去/成功继承', 'v.', '成功；继承；接替', '初中/托业', 'Hard work will help you succeed.', '努力工作会帮助你成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 10, 'precede', '/prɪˈsiːd/', 'pre (在前面) + cede (走) → 走在……前面预先发生', 'v.', '先于；在……之前', '六级/雅思', 'Brief talk preceded main event.', '主活动前先有一场简短谈话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ceed-/-cess-/-ced-'), 11, 'concession', '/kənˈseʃn/', 'concede (让步) + ion → 妥协让步', 'n.', '让步；妥协；特许权', '六级/雅思', 'Both sides made major concessions.', '双方都做出了重大让步。', 0, 0);

-- 175. -chron- 整单元与已有词根 -chron- 完全重复（chronic/chronology/synchronize/chronicle/anachronism/chronometer 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -chron-（已有8个词，续写 sort_order 9~10）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-chron-'), 9, 'asynchronous', '/eɪˈsɪŋkrənəs/', 'a (非) + syn (同步) + chron (时间) + ous → 不同步异步的', 'adj.', '异步的；不同步发生的', '四级/托业', 'Course uses asynchronous online video.', '课程采用异步在线教学视频。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chron-'), 10, 'chronically', '/ˈkrɑːnɪkli/', 'chronic + ly → 长期地', 'adv.', '长期地；习惯性地', '六级/雅思', 'Department is chronically understaffed.', '部门长期人手不足。', 0, 0);

-- 176. -cid-/-cis- (切/杀/裁断)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cid-/-cis-', '切/杀/裁断', 'cid cis 切割杀死裁断明，决定精确杀虫剂清，切开农药绝然在，切除杀害记分明。', 176);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 1, 'decide', '/dɪˈsaɪd/', 'de (裁断) + cide (切) → 一刀切下断定/决定', 'v.', '决定；裁决', '初中/托业', 'They decided to buy a new car.', '他们决定买一辆新车。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 2, 'precise', '/prɪˈsaɪs/', 'pre (预先) + cise (切) → 预先精细裁切精准的', 'adj.', '精确的；准确的；严谨的', '初中/托业', 'Give me precise measurements.', '给我精确的测量数值。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 3, 'pesticide', '/ˈpestɪsaɪd/', 'pesti (害虫) + cide (杀) → 杀虫剂', 'n.', '杀虫剂；农药', '四级/托业', 'Farmers reduced chemical pesticide use.', '农民减少了化学杀虫剂农药的使用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 4, 'incise', '/ɪnˈsaɪz/', 'in (向内) + cise (切) → 切入刻入', 'v.', '切入；雕刻', 'GRE', 'Engraver incised letters on metal plate.', '雕刻师在金属板上切刻上了字母。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 5, 'concise', '/kənˈsaɪs/', 'con (彻底) + cise (切掉冗余) → 语言简明扼要的', 'adj.', '简明的；简洁的', '四级/托业', 'Write a concise summary of article.', '写一篇简明扼要的文章摘要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 6, 'suicide', '/ˈsuːɪsaɪd/', 'sui (自己) + cide (杀) → 自杀', 'n./v.', '自杀', '四级/托业', 'Crisis helpline helps prevent suicide.', '危机热线有助于预防自杀。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 7, 'excision', '/ɪkˈsɪʒn/', 'ex (切出) + cis (切) + ion → 切除手术', 'n.', '切除；删除', 'GRE', 'Surgeon performed excision of tumor.', '外科医生进行了肿瘤切除手术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cid-/-cis-'), 8, 'homicide', '/ˈhɑːmɪsaɪd/', 'homi (人) + cide (杀) → 杀人罪', 'n.', '杀人；谋杀罪', '六级/雅思', 'Police investigated homicide case.', '警方调查了这起谋杀案。', 0, 0);

-- 177. -claim-/-clam- (呼喊/大叫/宣告)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-claim-/-clam-', '呼喊/大叫/宣告', 'claim clam 呼喊大叫宣告明，声称宣布惊呼清，要求抗议喧闹在，要求索赔记分明。', 177);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 1, 'claim', '/kleɪm/', 'claim (呼喊/主张) → 声称/索赔', 'v./n.', '声称；断言；索赔；要求', '初中/托业', 'He claims to be an expert.', '他声称自己是专家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 2, 'exclaim', '/ɪkˈskleɪm/', 'ex (向外) + claim (大喊) → 惊呼喊出', 'v.', '呼喊；惊叫', '四级/托业', '"What a surprise!" she exclaimed.', '"真是惊喜！"她惊呼道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 3, 'proclaim', '/prəˈkleɪm/', 'pro (向前/公开) + claim (喊) → 公布宣告', 'v.', '宣告；公布；声明', '六级/雅思', 'King proclaimed a national holiday.', '国王宣布了一个全国性假日。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 4, 'clamor', '/ˈklæmər/', 'clam (大喊) + or → 喧闹大声抗议要求', 'n./v.', '喧闹；大声要求；抗议', 'GRE', 'Public clamor forced politician resignation.', '公众的喧闹要求逼迫政客辞职。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 5, 'reclaim', '/rɪˈkleɪm/', 're (重新) + claim (喊着要回) → 开垦收回', 'v.', '开垦；收回；要求归还', '六级/雅思', 'City reclaimed land from sea.', '城市从海洋中填海开垦土地。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 6, 'acclaim', '/əˈkleɪm/', 'ad (向) + claim (大声欢呼) → 喝彩表彰', 'v./n.', '欢呼；喝彩；赞扬', '六级/雅思', 'Film won critical acclaim worldwide.', '这部电影赢得了全球影评人的赞扬。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 7, 'disclaim', '/dɪsˈkleɪm/', 'dis (否认) + claim (主张) → 放弃主张/免责', 'v.', '否认；放弃权益；免责声明', 'GRE', 'Company disclaimed any liability.', '公司否认承担任何责任。', 0, 0),
((SELECT id FROM root_units WHERE root = '-claim-/-clam-'), 8, 'proclamation', '/ˌprɑːkləˈmeɪʃn/', 'proclaim (宣告) + ation → 宣言公告', 'n.', '宣言；公告；声明', '六级/雅思', 'President signed Emancipation Proclamation.', '总统签署了解放黑奴宣言。', 0, 0);

-- 178. -cogn- 整单元与已有词根 -cogn-/-gno- 重复（recognize/cognition/incognito/cognitive 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -cogn-/-gno-（已有8个词，续写 sort_order 9~12）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 9, 'recognition', '/ˌrekəɡˈnɪʃn/', 'recognize (认出) + ition → 认出认可表彰', 'n.', '认出；认可；表彰', '四级/托业', 'She won award in recognition of service.', '她赢得了奖项以表彰其服务。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 10, 'cognizant', '/ˈkɑːɡnɪzənt/', 'cogn (知道) + izant → 察觉到的知晓的', 'adj.', '察觉到的；知晓的', 'GRE', 'Management is cognizant of concerns.', '管理层知晓察觉到了这些关切。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 11, 'cognizance', '/ˈkɑːɡnɪzəns/', 'cognizant + ance → 审理权知晓', 'n.', '认知；审理；察觉', 'GRE', 'Court took cognizance of new evidence.', '法院对新证据进行了审理察觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cogn-/-gno-'), 12, 'unrecognizable', '/ˌʌnrekəɡˈnaɪzəbl/', 'un (无法) + recognize (认出) + able → 无法认出的', 'adj.', '无法认出的；改变极大的', '四级/托业', 'City was unrecognizable after war.', '战后这座城市变得让人无法认出。', 0, 0);

-- 179. -corp- (身体/肉体/团体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-corp-', '身体/肉体/团体', 'corp 身体肉体团体明，公司尸体微粒清，体现包含肥胖在，尸体合并记分明。', 179);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-corp-'), 1, 'corporation', '/ˌkɔːrpəˈreɪʃn/', 'corp (团体法人) + oration → 大型公司/企业法人', 'n.', '公司；企业法人', '初中/托业', 'He works for a global tech corporation.', '他在一家全球科技公司工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 2, 'corpse', '/kɔːrps/', 'corp (躯体) + se → 死者尸体', 'n.', '尸体', '四级/托业', 'Medical examiner examined corpse.', '法医检查了尸体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 3, 'incorporate', '/ɪnˈkɔːrpəreɪt/', 'in (纳入) + corp (躯体/整体) + ate → 包含合并纳入整体', 'v.', '包含；纳入；合并；注册成立公司', '四级/托业', 'New design incorporates latest technology.', '新设计包含了最新的科技。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 4, 'corporeal', '/kɔːrˈpɔːriəl/', 'corp (肉体) + oreal → 肉体有形的', 'adj.', '肉体的；有形的；身体的', 'GRE', 'Spirits lack corporeal form.', '灵魂缺乏肉体有形实体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 5, 'corpulent', '/ˈkɔːrpjələnt/', 'corp (肉体) + ulent (多) → 肥胖发福的', 'adj.', '肥胖的；发福的', 'GRE', 'A corpulent gentleman entered room.', '一位发福肥胖的绅士走进了房间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 6, 'corpus', '/ˈkɔːrpəs/', 'corp (身体/汇集) + us → 语料库/全集', 'n.', '文集；语料库；全集', 'GRE', 'Linguist analyzed corpus of English text.', '语言学家分析了英语文本语料库。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 7, 'corporate', '/ˈkɔːrpərət/', 'corp (公司) + atate → 公司的/社团的', 'adj.', '公司的；社团的；法人的', '初中/托业', 'Corporate culture influences employee morale.', '企业公司文化影响员工士气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-corp-'), 8, 'corps', '/kɔːr/', 'corp (兵团) + s → 军团/特种部队', 'n.', '军团；兵团；特种部队', '六级/雅思', 'He joined peace corps as volunteer.', '他作为志愿者加入了和平队军团。', 0, 0);

-- 180. -cre-/-cresc- (增长/产生/增加)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cre-/-cresc-', '增长/产生/增加', 'cre cresc 增长产生增加明，创造增加渐强清，减退创造具体在，增加产生记分明。', 180);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 1, 'create', '/kriˈeɪt/', 'cre (产生/生长) + ate → 创造创作', 'v.', '创造；创作；引起', '初中/托业', 'Artists create beautiful paintings.', '艺术家创作美丽的画作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 2, 'increase', '/ɪnˈkriːs/', 'in (向内) + crease (=cresc 增长) → 增加增大', 'v./n.', '增加；增长；提高', '初中/托业', 'Sales increased significantly this month.', '本月销售额显著增长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 3, 'decrease', '/dɪˈkriːs/', 'de (向下) + crease (=cresc 减少) → 减少降低', 'v./n.', '减少；降低', '初中/托业', 'Temperature decreased rapidly at night.', '夜间气温迅速降低。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 4, 'crescent', '/ˈkresnt/', 'cresc (增长) + ent → 逐渐变大增长的新月', 'n./adj.', '新月；新月形的', '四级/托业', 'A silver crescent moon hung in sky.', '一轮银白色的新月挂在空中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 5, 'crescendo', '/krəˈʃendoʊ/', 'cresc (增长) + endo → 声音渐强/高潮', 'n./v.', '（音乐）渐强；高潮', 'GRE', 'Music reached a dramatic crescendo.', '音乐达到了戏剧性的渐强高潮。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 6, 'concrete', '/ˈkɑːŋkriːt/', 'con (共同) + crete (=cresc 生长凝固) → 凝固在一起的混凝土/具体的', 'adj./n./v.', '具体的；混凝土；凝固', '四级/托业', 'Give me concrete evidence.', '给我具体的证据。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 7, 'accretion', '/əˈkriːʃn/', 'ad (增加) + cret (增长) + ion → 积聚累积物', 'n.', '积聚；累积；添加物', 'GRE', 'Dust accretion formed small planets.', '尘埃积聚形成了小行星。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cre-/-cresc-'), 8, 'excrescence', '/ɪkˈskresns/', 'ex (向外) + cresc (生长) + ence → 赘生物/难看的多余物', 'n.', '赘生物；多余物', 'GRE', 'Building was considered an architectural excrescence.', '这栋建筑被视为建筑学上的难看多余物。', 0, 0);

-- ========================================================
-- Batch 13: Roots 181 to 200 (Final Sprint)
-- ========================================================

-- 181. -cur- (关心/照顾/治疗)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cur-', '关心/照顾/治疗', 'cur 关心照顾治疗明，治愈好奇准确清，采购珍品护理在，安全治疗记分明。', 181);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cur-'), 1, 'cure', '/kjʊr/', 'cur (治疗/关心) → 治愈/疗法', 'v./n.', '治愈；治疗；疗法', '初中/托业', 'Doctors cured patient of disease.', '医生治愈了病人的疾病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 2, 'curious', '/ˈkjʊriəs/', 'cur (关心/注意) + ious → 充满好奇关心的', 'adj.', '好奇的；求知的', '初中/托业', 'Children are curious about surroundings.', '孩子对周围环境感到好奇。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 3, 'accurate', '/ˈækjərət/', 'ad (向) + cur (精心照顾) + ate → 经过精心校对精确无误的', 'adj.', '准确的；精确的', '初中/托业', 'Report provides accurate information.', '报告提供了准确的信息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 4, 'secure', '/səˈkjʊr/', 'se (远离) + cur (忧虑/关心) → 远离忧虑安全的', 'adj./v.', '安全的；稳妥的；获得', '初中/托业', 'Make sure front door is secure.', '确保前门是安全的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 5, 'procure', '/prəˈkjʊr/', 'pro (向前) + cur (精心照顾/办理) + e → 采购弄到', 'v.', '采购；获得；弄到', '六级/托业', 'Government procured medical supplies.', '政府采购了医疗物资。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 6, 'curator', '/ˈkjʊreɪtər/', 'cur (照顾) + ator (人) → 博物馆馆长/策展人', 'n.', '馆长；策展人', '六级/雅思', 'Curator organized new art exhibition.', '策展人组织了新的艺术展。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 7, 'sinecure', '/ˈsaɪnɪkjʊr/', 'sine (无) + cure (照顾/工作) → 领薪水的闲职', 'n.', '挂名闲职；轻松吃空饷的职位', 'GRE', 'Job was a lucrative sinecure.', '这份工作是一个待遇丰厚的闲职。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cur-'), 8, 'incurable', '/ɪnˈkjʊrəbl/', 'in (不可) + cure (治愈) + able → 不可治愈的', 'adj.', '无法治愈的；绝症的', '四级/托业', 'He was diagnosed with incurable illness.', '他被诊断患有无法治愈的绝症。', 0, 0);

-- 182. -demn-/-damn- (惩罚/损失/伤害)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-demn-/-damn-', '惩罚/损失/伤害', 'demn damn 惩罚损失伤害明，谴责损坏赔偿清，诅咒补偿损毁在，谴责危害记分明。', 182);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 1, 'damage', '/ˈdæmɪdʒ/', 'damn (损害) + age → 损坏破坏', 'n./v.', '损害；破坏；损失', '初中/托业', 'Storm caused severe damage to roofs.', '暴风雨对屋顶造成了严重损坏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 2, 'condemn', '/kənˈdem/', 'con (彻底) + demn (惩罚/指责) → 严厉痛斥谴责', 'v.', '谴责；判刑；宣判……为不宜使用', '六级/雅思', 'World leaders condemned terror attack.', '世界领导人谴责了恐怖袭击。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 3, 'indemnify', '/ɪnˈdemnɪfaɪ/', 'in (无) + demn (损失) + ify (使) → 使免于损失赔偿', 'v.', '赔偿；补偿；保障免受损失', 'GRE/托业', 'Insurance will indemnify against loss.', '保险将对损失进行补偿赔偿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 4, 'indemnity', '/ɪnˈdemnəti/', 'indemnify (赔偿) + ty → 保障赔偿金', 'n.', '赔偿金；补偿；无害保障', 'GRE/托业', 'Company signed indemnity contract.', '公司签署了赔偿保障合同。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 5, 'damn', '/dæm/', 'damn (诅咒/判罪) → 严厉指责/该死', 'v./n./int.', '谴责；诅咒；该死', '四级/托业', 'Don’t damn his effort before trying.', '不要在尝试前就否定谴责他的努力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 6, 'damnation', '/dæmˈneɪʃn/', 'damn (判罪) + ation → 受到万劫不复的惩罚', 'n.', '地狱惩罚；万劫不复', 'GRE', 'Preacher warned of eternal damnation.', '传教士警告了永恒的地狱惩罚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 7, 'damaging', '/ˈdæmɪdʒɪŋ/', 'damage + ing → 有破坏性的', 'adj.', '有损的；有害的', '四级/托业', 'Scandal had damaging effect on business.', '丑闻对业务产生了有损有害的影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-demn-/-damn-'), 8, 'condemnation', '/ˌkɑːndemˈneɪʃn/', 'condemn (谴责) + ation → 谴责定罪', 'n.', '谴责；指责；定罪', '六级/雅思', 'Action met with widespread condemnation.', '行动遭到了广泛的谴责。', 0, 0);

-- 183. -dent- (牙齿)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dent-', '牙齿', 'dent 牙齿咬合齿状明，牙医假牙凹痕清，齿状凹坑三叉在，齿切牙齿记分明。', 183);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dent-'), 1, 'dentist', '/ˈdentɪst/', 'dent (牙齿) + ist (医生) → 牙医', 'n.', '牙科医生', '初中/托业', 'Schedule regular visit to dentist.', '定期预约看牙医。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 2, 'dent', '/dent/', 'dent (牙齿咬出的凹痕) → 凹痕/打击', 'n./v.', '凹痕；削弱；使产生凹陷', '四级/托业', 'Accident left a dent in car door.', '事故在车门上留下了凹痕。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 3, 'denture', '/ˈdentʃər/', 'dent (牙齿) + ure → 人造假牙', 'n.', '假牙；义齿', '六级/雅思', 'Grandfather wears complete dentures.', '祖父佩戴全口假牙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 4, 'indent', '/ɪnˈdent/', 'in (向内) + dent (像牙齿一咬做缺口) → 缩进排版', 'v./n.', '（印刷/写作）缩进；作缺口', '四级/托业', 'Indent first line of each paragraph.', '每个段落的首行都要缩进。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 5, 'dental', '/ˈdentl/', 'dent (牙齿) + al → 牙齿的', 'adj.', '牙齿的；牙科的', '初中/托业', 'Brush daily for good dental hygiene.', '每天刷牙以保持良好的牙齿卫生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 6, 'trident', '/ˈtraɪdnt/', 'tri (三) + dent (齿/叉) → 三叉戟', 'n.', '三叉戟；三叉波波', 'GRE', 'Poseidon held a golden trident.', '波塞冬手握一把金色三叉戟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 7, 'indentation', '/ˌɪndenˈteɪʃn/', 'indent (缩进) + ation → 凹口缩进', 'n.', '缺口；缩进格式', '六级/雅思', 'Check code indentation alignment.', '检查代码缩进对齐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dent-'), 8, 'dentate', '/ˈdenteɪt/', 'dent (牙齿) + ate → 有齿状边缘的', 'adj.', '有齿的；齿状的', 'GRE', 'Leaf has dentate margin.', '叶子边缘呈齿状。', 0, 0);

-- 184. -derm- (皮肤)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-derm-', '皮肤', 'derm 皮肤表皮包覆明，皮肤学表皮皮下清，厚皮动物真皮软膏在，表皮皮肤记分明。', 184);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-derm-'), 1, 'dermatology', '/ˌdɜːrməˈtɑːlədʒi/', 'dermat (=derm 皮肤) + ology (学科) → 皮肤病学', 'n.', '皮肤病学；皮肤科', '六级/雅思', 'She consults specialist in dermatology.', '她咨询了皮肤科专家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 2, 'epidermis', '/ˌepɪˈdɜːrmɪs/', 'epi (在外层) + derm (皮肤) + is → 最外层表皮', 'n.', '表皮；外皮', '六级/雅思', 'Sunburn damaged top layer of epidermis.', '晒伤损害了表皮的最外层。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 3, 'hypodermic', '/ˌhaɪpəˈdɜːrmɪk/', 'hypo (在底下) + derm (皮) + ic → 皮下注射的', 'adj./n.', '皮下的；皮下注射针', 'GRE', 'Nurse used hypodermic needle for shot.', '护士使用皮下注射针头打针。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 4, 'pachyderm', '/ˈpækɪdɜːrm/', 'pachy (厚) + derm (皮) → 厚皮动物（如象）', 'n.', '厚皮动物（如象、犀牛）', 'GRE', 'Elephants are largest land pachyderms.', '大象是最大的陆生厚皮动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 5, 'dermatologist', '/ˌdɜːrməˈtɑːlədʒɪst/', 'dermatology + ist → 皮肤科医生', 'n.', '皮肤科医生', '六级/雅思', 'Dermatologist prescribed skin cream.', '皮肤科医生开出了皮肤软膏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 6, 'dermis', '/ˈdɜːrmɪs/', 'derm (皮) + is → （表皮下的）真皮', 'n.', '真皮；皮肤', 'GRE', 'Dermis contains nerves and blood vessels.', '真皮层包含神经和血管。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 7, 'taxidermy', '/ˈtæksɪdɜːrmi/', 'taxi (排列/整理) + derm (皮) + y → 制作动物标本剥制术', 'n.', '标本剥制术', 'GRE', 'Museum features realistic animal taxidermy.', '博物馆展示了逼真的动物剥制标本。', 0, 0),
((SELECT id FROM root_units WHERE root = '-derm-'), 8, 'dermatitis', '/ˌdɜːrməˈtaɪtɪs/', 'derm (皮肤) + atitis (炎症) → 皮肤炎', 'n.', '皮肤炎', 'GRE', 'Soap allergy triggered skin dermatitis.', '香过敏诱发了皮肤炎。', 0, 0);

-- 185. -dexter- (右边的/敏捷的/巧妙的)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dexter-', '右边的/敏捷的/巧妙的', 'dexter 右边敏捷巧妙明，敏捷巧手左右开弓清，灵巧右侧巧妙在，灵巧敏捷记分明。', 185);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dexter-'), 1, 'dexterous', '/ˈdekstrəs/', 'dexter (敏捷/手巧) + ous → 手脚灵巧敏捷的', 'adj.', '灵巧的；敏捷的；熟练的', '六级/雅思', 'Surgeon performed dexterous operation.', '外科医生进行了灵巧敏捷的手术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 2, 'dexterity', '/dekˈsterəti/', 'dexter (手巧) + ity → 灵巧熟练', 'n.', '灵巧；熟练；敏捷', '六级/雅思', 'Playing piano requires finger dexterity.', '弹钢琴需要手指的灵巧敏捷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 3, 'ambidextrous', '/ˌæmbɪˈdekstrəs/', 'ambi (两边) + dexter (右手/手巧) + ous → 两只手都像右手一样灵巧的', 'adj.', '双手数能用的；左右开弓的', 'GRE', 'She is ambidextrous and writes with both hands.', '她左右开弓，两只手都能写字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 4, 'dexter', '/ˈdekstər/', 'dexter (右边) → 右侧的', 'adj.', '右侧的；右边的', 'GRE', 'Shield featured crest on dexter side.', '盾牌在右侧印有纹章。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 5, 'dexterously', '/ˈdekstrəsli/', 'dexterous + ly → 灵巧地', 'adv.', '灵巧地；敏捷地', 'GRE', 'Magician dexterously shuffled cards.', '魔术师灵巧地洗牌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 6, 'ambidexterity', '/ˌæmbɪdekˈsterəti/', 'ambidextrous + ity → 左右手兼用灵巧', 'n.', '左右手同样灵巧', 'GRE', 'Ambidexterity is rare trait.', '左右手同样灵巧是一种罕见的特质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 7, 'dextral', '/ˈdekstrəl/', 'dexter (右边) + al → 顺时针/右旋的', 'adj.', '右边的；右旋的', 'GRE', 'Snail shell has a dextral spiral.', '蜗牛壳呈右旋螺纹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dexter-'), 8, 'dextrose', '/ˈdekstroʊs/', 'dexter (右旋光性) + ose (糖) → 右旋糖/葡萄糖', 'n.', '右旋糖；葡萄糖', 'GRE', 'Patient received intravenous dextrose.', '病人接受了葡萄糖静脉注射。', 0, 0);

-- 186. -di-/-diurn- (白天/日子)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-di-/-diurn-', '白天/日子', 'di diurn 白天日子时光明，日记白天的子午线清，白天的日常半日在，白昼日子记分明。', 186);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 1, 'diary', '/ˈdaɪəri/', 'di (日子) + ary (记录本) → 按日记录的日记', 'n.', '日记；日程簿', '初中/托业', 'She keeps a daily personal diary.', '她保持写个人日记的习惯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 2, 'diurnal', '/daɪˈɜːrnl/', 'diurn (白天) + al → 白天活动的/每日的', 'adj.', '白天的；每日的；昼行性的', '雅思/GRE', 'Hawks are diurnal predators.', '鹰是昼行性白天的捕食者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 3, 'meridian', '/məˈrɪdiən/', 'meri (中间) + di (白天/太阳) + an → 正午太阳最高点/子午线', 'n./adj.', '子午线；正午；顶峰', '六级/雅思', 'Prime meridian passes through Greenwich.', '本初子午线穿过格林威治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 4, 'quotidian', '/kwoʊˈtɪdiən/', 'quoti (每天) + dian (=diurn 天) → 每日平淡日常的', 'adj.', '日常的；每日的；平淡的', 'GRE', 'She documented quotidian farm life.', '她记录了日常平淡的农场生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 5, 'dial', '/ˈdaɪəl/', 'di (日子/看日晷刻度) + al → 仪表盘/拨号', 'n./v.', '仪表盘；日晷；拨号', '初中/托业', 'Turn dial to adjust volume.', '转动仪表盘刻度调节音量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 6, 'sundial', '/ˈsʌndaɪəl/', 'sun (太阳) + dial (日晷刻度) → 日晷', 'n.', '日晷', '六级/雅思', 'Ancient sundial tells time by shadows.', '古代日晷通过影子告知时间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 7, 'journal', '/ˈdʒɜːrnl/', 'jour (=diurn 白天/一日) + nal → 每日记录期刊/杂志', 'n.', '期刊；日志；报纸', '初中/托业', 'Paper was published in scientific journal.', '论文发表在科学期刊上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-di-/-diurn-'), 8, 'sojourn', '/ˈsoʊdʒɜːrn/', 'sub (暂短) + journ (=diurn 日子) → 短暂逗留停留', 'n./v.', '逗留；旅居', 'GRE', 'His temporary sojourn in Paris inspired novel.', '他在巴黎的短暂逗留激发了小说灵感。', 0, 0);

-- 187. -dom- (房屋/统治/领域)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dom-', '房屋/统治/领域', 'dom 房屋统治领域明，国内统治主导清，王国自由主宰在，统治领域记分明。', 187);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dom-'), 1, 'domestic', '/dəˈmestɪk/', 'dom (房屋/家) + estic → 家庭的/本国的', 'adj.', '国内的；家庭的；驯养的', '初中/托业', 'Domestic flights depart from Terminal 1.', '国内航班从1号航站楼出发。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 2, 'dominate', '/ˈdɑːmɪneɪt/', 'dom (统治) + inate → 主导支配统治', 'v.', '支配；主导；控制', '四级/托业', 'Team dominated game from start.', '球队从一开始就主导支配了比赛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 3, 'domain', '/doʊˈmeɪn/', 'dom (统治领地) + ain → 领土领域域', 'n.', '领域；领地；域名', '四级/托业', 'Physics is outside my professional domain.', '物理学在我专业领域之外。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 4, 'kingdom', '/ˈkɪŋdəm/', 'king (国王) + dom (统治领地) → 王国', 'n.', '王国；界（生物分类）', '初中/托业', 'Lions rule animal kingdom.', '狮子统治动物界王国。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 5, 'predominant', '/prɪˈdɑːmɪnənt/', 'pre (预先/显赫) + dominant (主导) → 占据主导地位的', 'adj.', '主要的；主导的；占优势的', '六级/雅思', 'Green is predominant color in forest.', '绿色是森林里的主导色彩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 6, 'domicile', '/ˈdɑːmɪsaɪl/', 'dom (房屋) + icile → 官方注册的住处', 'n.', '住宅；合法住所', 'GRE', 'His permanent domicile is in London.', '他的永久合法住所位于伦敦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 7, 'freedom', '/ˈfriːdəm/', 'free (自由) + dom (领域状态) → 自由', 'n.', '自由；自主', '初中/托业', 'Freedom of speech is fundamental.', '言论自由是根本。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dom-'), 8, 'domination', '/ˌdɑːmɪˈneɪʃn/', 'dominate (统治) + ion → 统治控制', 'n.', '控制；统治；主导', '六级/雅思', 'Company seeks market domination.', '公司寻求市场控制主导权。', 0, 0);

-- 188. -dors- (背部/背面)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dors-', '背部/背面', 'dors 背部背面背脊明，背部的背书认可清，背部背鳍背书在，背面背脊记分明。', 188);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dors-'), 1, 'dorsal', '/ˈdɔːrsl/', 'dors (背部) + al → 脊背背部的', 'adj.', '背部的；脊背的', '六级/雅思', 'Shark dorsal fin rose above water.', '鲨鱼的背鳍升出了水面。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 2, 'endorse', '/ɪnˈdɔːrs/', 'en (在上面) + dors (背部/支票背面) + e → 支票背面签名/背书支持', 'v.', '背书；支持；代言', '四级/托业', 'Celebrity endorsed new shoes.', '名人代言支持了新鞋。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 3, 'endorsement', '/ɪnˈdɔːrsmənt/', 'endorse (背书) + ment → 代言背书', 'n.', '认可；背书；商业代言', '六级/托业', 'Athlete signed major endorsement deal.', '运动员签署了重大商业代言合同。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 4, 'endorser', '/ɪnˈdɔːrsər/', 'endorse + er → 背书人/代言人', 'n.', '背书人；签署人', '六级/托业', 'Endorser signature is required on check.', '支票上需要背书人的签名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 5, 'dorsoventral', '/ˌdɔːrsoʊˈventrəl/', 'dors (背部) + ventral (腹部) → 背腹两侧的', 'adj.', '背腹的；从背到腹的', 'GRE', 'Flatworms show dorsoventral flattening.', '扁形虫表现出背腹平扁特征。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 6, 'dorsum', '/ˈdɔːrsəm/', 'dors (背部) + um → 解剖学脊背', 'n.', '背；脊；解剖背部', 'GRE', 'Doctor examined dorsum of hand.', '医生检查了手背。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 7, 'indorse', '/ɪnˈdɔːrs/', '（endorse 的变体写法） → 支票背书', 'v.', '背书；赞同', 'GRE', 'Bank clerk verified indorse mark.', '银行柜员核实了背书标记。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dors-'), 8, 'dorsally', '/ˈdɔːrsəli/', 'dorsal + ly → 背部地', 'adv.', '在背部；向背侧', 'GRE', 'Species displays spots dorsally.', '该物种在背部显现出斑点。', 0, 0);

-- 189. -dur- (坚硬/持久/忍受)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dur-', '坚硬/持久/忍受', 'dur 坚硬持久忍受明，期间耐用忍受清，持续持久顽固在，硬化持续记分明。', 189);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dur-'), 1, 'during', '/ˈdʊrɪŋ/', 'dur (持续时间) + ing → 在……期间', 'prep.', '在……期间', '初中/托业', 'Stay indoors during heavy storm.', '暴风雨期间请留在室内。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 2, 'durable', '/ˈdʊrəbl/', 'dur (持久/坚硬) + able → 耐用持久的', 'adj.', '耐用的；持久的', '四级/托业', 'Boot is made of durable leather.', '靴子由耐用持久的皮革制成。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 3, 'endure', '/ɪnˈdʊr/', 'en (在内) + dur (忍受) + e → 坚忍撑下去', 'v.', '忍受；持续；持久', '四级/托业', 'They endured harsh winter conditions.', '他们忍受了严酷的冬天环境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 4, 'duration', '/duˈreɪʃn/', 'dur (持续) + ation → 持续时间长度', 'n.', '持续时间；期间', '四级/托业', 'Flight was smooth for entire duration.', '飞行在整个持续期间都非常平稳。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 5, 'obdurate', '/ˈɑːbdʊrət/', 'ob (顽固抗拒) + dur (坚硬) + ate → 态度极其坚硬顽固的', 'adj.', '顽固的；执拗的；冷酷的', 'GRE', 'He remained obdurate despite pleas.', '尽管哀求，他依然顽固不为所动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 6, 'indurate', '/ˈɪndjʊreɪt/', 'in (使) + dur (坚硬) + ate → 使硬化/坚硬', 'v./adj.', '使硬化；坚硬的', 'GRE', 'Heat indurates clay into brick.', '高温将粘土硬化烧制成砖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 7, 'endurance', '/ɪnˈdʊrəns/', 'endure (忍受) + ance → 耐力', 'n.', '耐力；忍耐力；持久力', '四级/托业', 'Marathon tests physical endurance.', '马拉松测试体力耐力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dur-'), 8, 'durability', '/ˌdʊrəˈbɪləti/', 'durable (耐用) + ity → 耐久性', 'n.', '耐久性；坚固', '四级/托业', 'Engine is famous for high durability.', '该发动机以高耐久性闻名。', 0, 0);

-- 190. -err- (漫游/偏离/错误)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-err-', '漫游/偏离/错误', 'err 漫游偏离错误明，错误差错漂泊清，偏离漫游勘误表在，错误漂泊记分明。', 190);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-err-'), 1, 'error', '/ˈerər/', 'err (偏离/犯错) + or → 错误', 'n.', '错误；差错；失误', '初中/托业', 'Correct spelling error in sentence.', '纠正句子中的拼写错误。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 2, 'erroneous', '/ɪˈroʊniəs/', 'err (错误) + oneous → 错误的不正确的', 'adj.', '错误的；不正确的', '六级/雅思', 'Conclusion was based on erroneous assumptions.', '结论基于错误的假定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 3, 'errant', '/ˈerənt/', 'err (漫游/偏离) + ant → 偏离正道游荡的', 'adj.', '偏离正道的；出轨的；游荡的', 'GRE', 'Knight set off to control errant dragons.', '骑士出发控制游荡的巨龙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 4, 'erratic', '/ɪˈrætɪk/', 'err (偏离/飘忽) + atic → 飘忽不定古怪的', 'adj.', '反复无常的；不稳定的', '六级/雅思', 'His behavior became erratic and weird.', '他的行为变得反复无常且奇怪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 5, 'aberration', '/ˌæbəˈreɪʃn/', 'ab (偏离) + err (走) + ation → 偏离常规反常现象', 'n.', '越轨；反常现象；偏离', 'GRE', 'Snow in April is climate aberration.', '四月下雪是气候反常现象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 6, 'erratum', '/ɪˈrɑːtəm/', 'err (错误) + atum → 勘误表勘误勘错', 'n.', '勘误表；印刷错误', 'GRE', 'Publisher inserted an erratum slip.', '出版商插入了一张勘误表。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 7, 'err', '/er/', 'err (犯错) → 犯错', 'v.', '犯错；出错', '六级/雅思', 'To err is human, to forgive divine.', '人非圣贤孰能无过/犯错乃人之常情。', 0, 0),
((SELECT id FROM root_units WHERE root = '-err-'), 8, 'aberrant', '/æˈberənt/', 'ab (偏离) + err (走) + ant → 偏离正轨反常的', 'adj.', '反常的；异常的；越轨的', 'GRE', 'Doctor treated patient aberrant behavior.', '医生治疗了病人反常越轨的行为。', 0, 0);

-- 191. -fess- (说话/承认/声明)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fess-', '说话/承认/声明', 'fess 说话承认声明明，坦白声称教授清，职业忏悔专业在，自称神父记分明。', 191);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fess-'), 1, 'confess', '/kənˈfes/', 'con (彻底) + fess (说) → 彻底供认坦白', 'v.', '供认；坦白；忏悔', '四级/托业', 'He confessed to police.', '他向警方供认了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 2, 'profess', '/prəˈfes/', 'pro (公开) + fess (声明) → 当众公开声称表白', 'v.', '公开声称；伪称；表示', '六级/雅思', 'He professed innocence.', '他公开坚称无辜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 3, 'professor', '/prəˈfesər/', 'profess (公开讲授) + or (人) → 大学教授', 'n.', '教授', '初中/托业', 'Professor gave history talk.', '教授做了历史讲座。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 4, 'profession', '/prəˈfeʃn/', 'profess (公开从事声明) + ion → 专门职业', 'n.', '职业；专业；宣称', '四级/托业', 'She chose teaching profession.', '她选择了教师职业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 5, 'confession', '/kənˈfeʃn/', 'confess (供认) + ion → 招供忏悔', 'n.', '供词；坦白；忏悔', '四级/托业', 'Suspect signed written confession.', '嫌疑人签署了书面供词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 6, 'professional', '/prəˈfeʃənl/', 'profession (专业) + al → 专业的', 'adj./n.', '专业的；职业的；专业人士', '初中/托业', 'Seek professional medical help.', '寻求专业的医疗帮助。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 7, 'professed', '/prəˈfest/', 'profess + ed → 自称的', 'adj.', '自称的；公开声称的', 'GRE', 'His professed devotion was fake.', '他自称的忠诚是伪造的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fess-'), 8, 'confessor', '/kənˈfesər/', 'confess + or → 告解神父', 'n.', '神父；听告解者', 'GRE', 'King consulted spiritual confessor.', '国王咨询了心灵告解神父。', 0, 0);

-- 192. -fract-/-frag- 整单元与已有词根 -fract-/-frag- 完全重复（fragile/fraction/fracture/fragment/refract/refraction 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -fract-/-frag-（已有8个词，续写 sort_order 9~10）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 9, 'infraction', '/ɪnˈfrækʃn/', 'in (侵犯) + fract (打破) + ion → 打破规则违规', 'n.', '违法；违规', 'GRE', 'Driver received ticket for parking infraction.', '司机因违规停车收到了罚单。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fract-/-frag-'), 10, 'fragility', '/frəˈdʒɪləti/', 'fragile (易碎) + ity → 脆弱性', 'n.', '脆弱；易碎性', '六级/雅思', 'Eco-system has high fragility.', '生态系统具有高度脆弱性。', 0, 0);

-- 193. -fug- (逃跑/逃离/散开)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fug-', '逃跑/逃离/散开', 'fug 逃跑逃离散开明，难民离心机离心清，逃避逃亡离心在，逃难离心记分明。', 193);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fug-'), 1, 'refugee', '/ˌrefjuˈdʒiː/', 're (向后) + fug (逃) + ee (人) → 逃难到后方寻求庇护的人', 'n.', '难民', '四级/托业', 'Camp accommodates war refugees.', '营地容纳了战争难民。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 2, 'refuge', '/ˈrefjuːdʒ/', 're (向后) + fug (逃) + e → 逃避暂避所', 'n.', '庇护所；避难', '四级/托业', 'Shelter provides refuge for homeless.', '避难所为无家可归者提供庇护。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 3, 'centrifuge', '/ˈsentrɪfjuːdʒ/', 'centri (中心) + fug (逃离/散开) + e → 甩开中心的离心机', 'n.', '离心机', '六级/雅思', 'Lab technician operated centrifuge.', '实验室技术员操作了离心机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 4, 'fugitive', '/ˈfjuːdʒətɪv/', 'fug (逃跑) + itive → 在逃犯/逃亡的', 'n./adj.', '逃犯；在逃的；短暂的', '六级/雅思', 'Police captured escaped fugitive.', '警方抓获了逃跑的在逃犯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 5, 'subterfuge', '/ˈsʌbtərfjuːdʒ/', 'sub (隐秘) + fug (逃避) + e → 隐秘逃避的花招诡计', 'n.', '托词；诡计；花招', 'GRE', 'He used subterfuge to escape blame.', '他用诡计花招来逃避指责。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 6, 'centrifugal', '/senˈtrɪfjʊɡl/', 'centri (中心) + fug (逃/甩) + al → 甩离中心的离心力的', 'adj.', '离心的', '六级/雅思', 'Centrifugal force separates liquids.', '离心力分离液体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 7, 'fugacious', '/fjuːˈɡeɪʃəs/', 'fug (逃/逝) + acious → 转瞬即逝的', 'adj.', '易逃逸的；转瞬即逝的', 'GRE', 'Youth is beauty but fugacious.', '青春美丽但转瞬即逝。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fug-'), 8, 'febrifuge', '/ˈfebrɪfjuːdʒ/', 'febri (发烧) + fug (驱散逃跑) + e → 退烧药', 'n.', '退烧药；解热剂', 'GRE', 'Doctor prescribed herbal febrifuge.', '医生开出了草药退烧药。', 0, 0);

-- 194. -fuse-/-fut- 整单元与已有词根 -fus- 重复（refuse/confuse/fusion/infuse/transfuse/profuse/effusive 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -fus-（已有8个词，续写 sort_order 9）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fus-'), 9, 'refute', '/rɪˈfjuːt/', 're (反) + fut (倒) → 将论点倒倒驳回/反驳', 'v.', '反驳；驳斥', '六级/雅思', 'Lawyer refuted evidence with facts.', '律师用事实反驳了证据。', 0, 0);

-- 195. -grad-/-gress- 整单元与已有词根 -gress- 完全重复（progress/gradual/aggressive/regress/digress/transgress 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -gress-（已有11个词，续写 sort_order 12~13）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gress-'), 12, 'grade', '/ɡreɪd/', 'grad (阶梯/迈步) → 等级/年级', 'n./v.', '等级；年级；评分', '初中/托业', 'She earned top grade in math.', '她数学取得了最高等级分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gress-'), 13, 'degrade', '/dɪˈɡreɪd/', 'de (向下) + grade (阶梯) → 降低身份/贬低', 'v.', '贬低；降解；降低', '六级/雅思', 'Plastic degrades slowly in nature.', '塑料在自然界降解极慢。', 0, 0);

-- 196. -her-/-hes- (粘附/连接)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-her-/-hes-', '粘附/连接', 'her hes 粘附连接依附明，连贯粘合继承清，固执粘着继承在，凝聚粘附记分明。', 196);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 1, 'adhere', '/ədˈhɪr/', 'ad (向) + here (粘住) → 粘附/遵守粘着', 'v.', '粘附；坚持；遵守', '四级/托业', 'Adhere to company policy strictly.', '严格遵守公司政策。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 2, 'coherent', '/koʊˈhɪrənt/', 'co (共同) + her (粘结) + ent → 紧密连贯逻辑顺畅的', 'adj.', '连贯的；一致的；条理清晰的', '六级/雅思', 'Essay presents a coherent argument.', '文章呈现出了一个连贯条理清晰的论点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 3, 'adhesive', '/ədˈhiːsɪv/', 'adhere (粘附) + ive → 粘合剂/有粘性的', 'n./adj.', '粘合剂；胶水；带粘性的', '四级/托业', 'Use strong adhesive tape.', '使用强力胶带。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 4, 'cohesion', '/koʊˈhiːʒn/', 'co (共同) + hes (粘) + ion → 凝聚力结合', 'n.', '凝聚力；结合；连贯', '六级/雅思', 'Team lacks social cohesion.', '团队缺乏社会社交凝聚力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 5, 'inherent', '/ɪnˈhɪrənt/', 'in (在内) + her (固定粘住) + ent → 生来固有的', 'adj.', '固有的；内在的', '六级/雅思', 'Risk is inherent in mountain climbing.', '风险是登山固有的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 6, 'incoherent', '/ˌɪnkoʊˈhɪrənt/', 'in (不) + coherent (连贯) → 语无伦次的', 'adj.', '语无伦次的；不连贯的', '六级/雅思', 'He made incoherent speech.', '他发表了语无伦次的演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 7, 'hesitate', '/ˈhezɪteɪt/', 'hes (粘住停滞) + itate → 站立不动犹豫', 'v.', '犹豫；踌躇', '初中/托业', 'Don’t hesitate to contact me.', '毫不犹豫随时联系我。', 0, 0),
((SELECT id FROM root_units WHERE root = '-her-/-hes-'), 8, 'adherent', '/ədˈhɪrənt/', 'adhere (追随) + ent → 追随者拥护者', 'n.', '追随者；拥护者', 'GRE', 'Candidate met with loyal adherents.', '候选人会见了忠诚的追随者。', 0, 0);

-- 197. -later- (边/侧)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-later-', '边/侧', 'later 边缘侧面偏向明，双边多边单边清，侧面平移侧向在，四边侧向记分明。', 197);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-later-'), 1, 'lateral', '/ˈlætərəl/', 'later (侧边) + al → 侧面的', 'adj./n.', '侧面的；横向的', '六级/雅思', 'Car suffered lateral impact damage.', '汽车遭受了侧面横向碰撞损坏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 2, 'bilateral', '/baɪˈlætərəl/', 'bi (双) + later (边) + al → 双边的', 'adj.', '双边的；双方的', '六级/雅思', 'Nations signed bilateral trade agreement.', '两国签署了双边贸易协定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 3, 'multilateral', '/ˌmʌltiˈlætərəl/', 'multi (多) + later (边) + al → 多边的', 'adj.', '多边的；多国参与的', '六级/雅思', 'Multilateral talks aimed at peace.', '多边会谈旨在实现和平。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 4, 'unilateral', '/ˌjuːnɪˈlætərəl/', 'uni (单) + later (边) + al → 单方面的', 'adj.', '单方面的；单角色的', '六级/雅思', 'Government took unilateral decision.', '政府做出了单方面的决定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 5, 'collateral', '/kəˈlætərəl/', 'col (共同) + later (侧边) + al → 旁侧支撑物/抵押品', 'n./adj.', '抵押品；附带的；旁系的', '六级/托业', 'House was used as loan collateral.', '房屋被用作贷款抵押品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 6, 'equilateral', '/ˌiːkwɪˈlætərəl/', 'equi (相等) + later (边) + al → 等边的', 'adj.', '等边的', '四级/托业', 'Draw an equilateral triangle.', '画一个等边三角形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 7, 'quadrilateral', '/ˌkwɑːdrɪˈlætərəl/', 'quadri (四) + later (边) + al → 四边形', 'n./adj.', '四边形；四边的', '四级/托业', 'Square is a regular quadrilateral.', '正方形是规则四边形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-later-'), 8, 'laterally', '/ˈlætərəli/', 'lateral + ly → 侧向地', 'adv.', '侧向地；横向地', 'GRE', 'Crab moves laterally across sand.', '螃蟹横向地在沙滩上行走。', 0, 0);

-- 198. -liter- (文字/字母)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-liter-', '文字/字母', 'liter 文字字母书写明，字面文学文盲清，消除字面音译在，文学识字记分明。', 198);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-liter-'), 1, 'literal', '/ˈlɪtərəl/', 'liter (文字/字母) + al → 字面上的', 'adj.', '字面上的；原意的', '四级/托业', 'Give literal translation of sentence.', '给出句子的字面直译。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 2, 'literature', '/ˈlɪtrətʃər/', 'liter (文字) + ature → 文学作品', 'n.', '文学；文献；印发资料', '初中/托业', 'She is studying English literature.', '她在学习英国文学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 3, 'literate', '/ˈlɪtərət/', 'liter (文字) + ate → 识字有文化修养的', 'adj./n.', '识字的；有文化的', '四级/托业', 'Most adults in nation are literate.', '该国大多数成年人都识字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 4, 'illiterate', '/ɪˈlɪtərət/', 'il (不) + literate (识字) → 文盲的', 'adj./n.', '文盲的；未受教育者', '四级/托业', 'Program helps illiterate adults read.', '该项目帮助文盲成年人阅读。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 5, 'obliterate', '/əˈblɪtəreɪt/', 'ob (擦去/抹掉) + liter (文字) + ate → 涂擦掉字迹/抹杀消除', 'v.', '抹去；消灭；擦掉', 'GRE', 'Bombs obliterated entire village.', '炸弹彻底抹去消灭了整个村庄。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 6, 'transliterate', '/trænsˈlɪtəreɪt/', 'trans (转换) + liter (字母) + ate → 音译', 'v.', '音译；用异国字母拼写', 'GRE', 'Transliterate Chinese names to Latin script.', '将中文名字音译为拉丁字母。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 7, 'literary', '/ˈlɪtəreri/', 'liter (文字) + ary → 文学的', 'adj.', '文学的；书面的', '四级/托业', 'Novel won prestigious literary prize.', '小说赢得了尊贵的文学奖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liter-'), 8, 'alliteration', '/əˌlɪtəˈreɪʃn/', 'ad (向) + liter (字母) + ation → 头韵/首字母重复', 'n.', '头韵（首字母押韵）', 'GRE', 'Poetry uses alliteration for rhythm.', '诗歌使用头韵塑造节奏。', 0, 0);

-- 199. -luc-/-lum- (光/光明/照亮)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-luc-/-lum-', '光/光明/照亮', 'luc lum 光明照亮清晰明，清晰说明发光清，阐明透明发光在，发光照亮记分明。', 199);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 1, 'illuminate', '/ɪˈluːmɪneɪt/', 'il (向内) + lum (光) + inate → 照亮/阐明', 'v.', '照亮；阐明；说明', '六级/雅思', 'Streetlights illuminate dark alley.', '街灯照亮了黑暗的巷子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 2, 'lucid', '/ˈluːsɪd/', 'luc (光/清晰) + id → 表达清晰明白的', 'adj.', '清晰的；易懂的；头脑清醒的', '六级/雅思', 'Gave a lucid explanation of rule.', '对规则给出了清晰易懂的解释。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 3, 'luminary', '/ˈluːmɪneri/', 'lum (光) + inary (人/物体) → 发光天体/杰出领袖', 'n.', '杰出人物；名流；发光天体', 'GRE', 'Nobel laureate is a scientific luminary.', '诺贝尔奖得主是一位科学界的杰出领袖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 4, 'translucent', '/trænsˈluːsnt/', 'trans (穿过) + luc (光) + ent → 半透明透光的', 'adj.', '半透明的', '六级/雅思', 'Frosted glass is translucent.', '磨砂玻璃是半透明的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 5, 'elucidate', '/ɪˈluːsɪdeɪt/', 'e (出) + luc (光/清楚) + idate → 阐明说清楚', 'v.', '阐明；说明；解释', 'GRE', 'Professor elucidated complex theory.', '教授阐明解释了复杂理论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 6, 'luminous', '/ˈluːmɪnəs/', 'lum (光) + inous → 发光的发亮的', 'adj.', '发光的；明亮的', '六级/雅思', 'Watch hands are luminous in dark.', '手表指针在黑暗中发光。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 7, 'luminosity', '/ˌluːmɪˈnɑːsəti/', 'luminous + ity → 发光度/亮度', 'n.', '亮度；发光度', 'GRE', 'Astronomers measured star luminosity.', '天文学家测量了恒星的发光度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-luc-/-lum-'), 8, 'pellucid', '/pəˈluːsɪd/', 'per (彻底) + luc (光) + id → 极其清澈透明的', 'adj.', '清澈的；透明的；易懂的', 'GRE', 'Water of lake was pellucid.', '湖水极其清澈透明。', 0, 0);

-- 200. -magn-/-maj- 整单元与已有词根 -magn-/-maj- 完全重复（magnify/magnitude/magnanimous/magnate 都已在库），
-- 不新建 root_units，只把真正新词合并进现有 -magn-/-maj-（已有8个词，续写 sort_order 9~12）
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 9, 'magnificence', '/mæɡˈnɪfɪsns/', 'magn (大) + fic (做) + ence → 宏伟壮丽', 'n.', '宏伟；壮丽；华丽', '六级/雅思', 'Visitors admired magnificence of palace.', '游客赞叹宫殿的宏伟壮丽。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 10, 'majestic', '/məˈdʒestɪk/', 'maj (大) + estic → 雄伟庄严的', 'adj.', '雄伟的；庄严的', '四级/托业', 'Majestic mountains towered over valley.', '雄伟的山峰矗立在山谷之上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 11, 'magnum opus', '/ˌmæɡnəm ˈoʊpəs/', 'magnum (大) + opus (作品) → 代表作巨著', 'n.', '代表作；集大成之作', 'GRE', 'Novel was considered his magnum opus.', '这部小说被视为他的代表作集大成之作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-magn-/-maj-'), 12, 'magnification', '/ˌmæɡnɪfɪˈkeɪʃn/', 'magnify + ation → 放大倍数', 'n.', '放大；放大率', '六级/雅思', 'Microscope provides high magnification.', '显微镜提供高放大倍率。', 0, 0);

-- ========================================================
-- Batch 14: Roots 201 to 230 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根）
-- ========================================================

-- 201. -anim- (心灵/生命/精神)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-anim-', '心灵/生命/精神', 'anim 心灵生命精神明，动物动画一致清，鼓舞敌意厌恶在，心平气和记分明。', 201);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-anim-'), 1, 'animal', '/ˈænɪml/', 'anim (生命) + al → 有生命的生物', 'n.', '动物', '初中/托业', 'The zoo has many wild animals.', '动物园里有很多野生动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 2, 'animate', '/ˈænɪmeɪt/', 'anim (生命) + ate → 赋予生命活力', 'v./adj.', '使有生气；激励；有生命的', '四级/托业', 'Software can animate simple drawings.', '软件可以让简单的画作动起来。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 3, 'unanimous', '/juˈnænɪməs/', 'un (单一) + anim (心灵) + ous → 众人心灵合一的', 'adj.', '一致同意的；无异议的', '六级/雅思', 'The jury reached a unanimous verdict.', '陪审团做出了一致的裁决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 4, 'animosity', '/ˌænɪˈmɑːsəti/', 'anim (心灵/情绪) + osity → 心中积怨的敌意', 'n.', '敌意；仇恨', '六级/雅思', 'There is deep animosity between rivals.', '对手之间存在深深的敌意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 5, 'equanimity', '/ˌekwəˈnɪməti/', 'equ (平等) + anim (心灵) + ity → 心态平和平静', 'n.', '镇定；沉着；平静', 'GRE', 'She faced the crisis with equanimity.', '她以镇定的心态面对危机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 6, 'magnanimity', '/ˌmæɡnəˈnɪməti/', 'magn (大) + anim (心灵) + ity → 心胸宽大', 'n.', '宽宏大量；大度', 'GRE', 'He treated his rivals with magnanimity.', '他宽宏大量地对待对手。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 7, 'animated', '/ˈænɪmeɪtɪd/', 'animate (赋予活力) + ed → 生动活泼的', 'adj.', '动画的；生气勃勃的；热烈的', '四级/托业', 'Children love watching animated films.', '孩子们喜欢看动画电影。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anim-'), 8, 'animus', '/ˈænɪməs/', 'anim (心灵/情绪) + us → 深藏的敌意', 'n.', '敌意；恶意', 'GRE', 'His animus toward the firm was evident.', '他对公司的敌意显而易见。', 0, 0);

-- 202. -cad-/-cas- (落下/发生)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cad-/-cas-', '落下/发生', 'cad cas 落下发生降落明，事故偶然瀑布清，场合衰落失足在，巧合降落记分明。', 202);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 1, 'accident', '/ˈæksɪdənt/', 'ac (向) + cid (=cad 落下) + ent → 意外落到头上的事', 'n.', '事故；意外；偶然', '初中/托业', 'He was injured in a car accident.', '他在车祸中受了伤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 2, 'occasion', '/əˈkeɪʒn/', 'oc (朝向) + cas (落下/发生) + ion → 恰好落在某个场合', 'n.', '场合；时机；重大活动', '四级/托业', 'This dress is perfect for the occasion.', '这条裙子非常适合这个场合。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 3, 'cascade', '/kæˈskeɪd/', 'cas (落下) + cade → 层层落下的小瀑布', 'n./v.', '小瀑布；倾泻；连锁反应', '六级/雅思', 'Water cascaded down the rocky cliff.', '水从多岩的悬崖上倾泻而下。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 4, 'decadent', '/ˈdekədənt/', 'de (向下) + cad (落下) + ent → 道德堕落衰败的', 'adj.', '颓废的；堕落的；奢靡的', 'GRE', 'The emperor lived a decadent lifestyle.', '皇帝过着颓废奢靡的生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 5, 'coincide', '/ˌkoʊɪnˈsaɪd/', 'co (共同) + in + cid (=cad 落下) + e → 恰好同时落在一起', 'v.', '同时发生；巧合；一致', '六级/雅思', 'Her birthday coincides with Christmas.', '她的生日恰好与圣诞节同一天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 6, 'cadence', '/ˈkeɪdns/', 'cad (落下) + ence → 声音起伏下落的节奏', 'n.', '节奏；抑扬顿挫；韵律', 'GRE', 'The poem has a gentle, flowing cadence.', '这首诗有着轻柔流畅的韵律。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 7, 'casualty', '/ˈkæʒuəlti/', 'cas (偶然发生/降落) + ualty → 意外事故中的伤亡者', 'n.', '伤亡者；受害者', '六级/雅思', 'The storm caused several casualties.', '这场风暴造成了数人伤亡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cad-/-cas-'), 8, 'cadaver', '/kəˈdævər/', 'cad (落下/倒下) + aver → 倒下的尸体', 'n.', '尸体（医学用语）', 'GRE', 'Medical students study a cadaver.', '医学生研究一具尸体。', 0, 0);

-- 203. -clin-/-cliv- (倾斜/倾向)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-clin-/-cliv-', '倾斜/倾向', 'clin cliv 倾斜倾向弯曲明，倾向下降依偎清，斜坡倾斜拒绝在，斜倚气候记分明。', 203);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 1, 'incline', '/ɪnˈklaɪn/', 'in (向内) + clin (倾斜) + e → 心理上向内倾斜倾向', 'v./n.', '倾向于；使倾斜；斜坡', '六级/雅思', 'I am inclined to agree with you.', '我倾向于同意你的看法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 2, 'decline', '/dɪˈklaɪn/', 'de (向下) + clin (倾斜) + e → 向下倾斜衰落', 'v./n.', '下降；拒绝；衰退', '四级/托业', 'Sales declined sharply last quarter.', '上个季度销售额急剧下降。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 3, 'recline', '/rɪˈklaɪn/', 're (向后) + clin (倾斜) + e → 向后倾斜靠着', 'v.', '斜倚；躺卧', '六级/雅思', 'She reclined on the sofa to rest.', '她斜倚在沙发上休息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 4, 'climate', '/ˈklaɪmət/', 'clim (=clin 倾斜角度) + ate → 地球倾斜角度决定的气候', 'n.', '气候；风气；氛围', '初中/托业', 'Tropical climate is hot and humid.', '热带气候炎热潮湿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 5, 'inclination', '/ˌɪnklɪˈneɪʃn/', 'incline (倾向) + ation → 内心的倾向爱好', 'n.', '倾向；爱好；斜度', '六级/雅思', 'He has no inclination to travel.', '他没有旅行的意愿倾向。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 6, 'disclination', '/ˌdɪsklɪˈneɪʃn/', 'dis (不) + inclination (倾向) → 不情愿', 'n.', '不情愿；不愿意', 'GRE', 'She showed a disinclination to compromise.', '她表现出不愿妥协的倾向。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 7, 'declivity', '/dɪˈklɪvəti/', 'de (向下) + cliv (倾斜) + ity → 向下倾斜的斜坡', 'n.', '下坡；斜坡', 'GRE', 'The path led down a gentle declivity.', '小路沿着平缓的斜坡向下延伸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clin-/-cliv-'), 8, 'proclivity', '/proʊˈklɪvəti/', 'pro (向前) + cliv (倾斜) + ity → 向前倾斜的强烈倾向', 'n.', '倾向；癖性', 'GRE', 'He has a proclivity for taking risks.', '他有冒险的倾向。', 0, 0);

-- 204. -cord-/-cardi- (心)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cord-/-cardi-', '心', 'cord cardi 心灵心脏一致明，一致鼓励记录清，和睦不和衷心在，怯懦心脏病记分明。', 204);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 1, 'record', '/rɪˈkɔːrd/', 're (再次) + cord (心/记住) → 重新记入心中/记录', 'v./n.', '记录；录制；唱片', '初中/托业', 'Please record the meeting minutes.', '请记录会议纪要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 2, 'accord', '/əˈkɔːrd/', 'ac (向) + cord (心) → 心意相通一致', 'n./v.', '一致；协议；给予', '六级/雅思', 'The two leaders reached an accord.', '两位领导人达成了协议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 3, 'cordial', '/ˈkɔːrdʒl/', 'cord (心) + ial → 发自内心的热情友好', 'adj.', '热情友好的；衷心的', '六级/雅思', 'They received a cordial welcome.', '他们受到了热情友好的欢迎。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 4, 'discord', '/ˈdɪskɔːrd/', 'dis (不) + cord (心) → 心意不合不和', 'n.', '不和；不一致；纷争', '六级/雅思', 'There was growing discord within party.', '党内的不和日益加剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 5, 'concord', '/ˈkɑːnkɔːrd/', 'con (共同) + cord (心) → 同心同德和睦', 'n.', '和睦；一致；和平', 'GRE', 'The two nations lived in concord.', '两国和睦相处。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 6, 'encourage', '/ɪnˈkɜːrɪdʒ/', 'en (使) + cour (=cord 心) + age → 注入信心鼓励', 'v.', '鼓励；激励；促进', '初中/托业', 'Teachers encourage students to read.', '老师鼓励学生阅读。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 7, 'cardiac', '/ˈkɑːrdiæk/', 'cardi (心脏) + ac → 心脏的', 'adj.', '心脏的', '六级/雅思', 'He suffered a cardiac arrest.', '他突发心脏骤停。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cord-/-cardi-'), 8, 'discourage', '/dɪsˈkɜːrɪdʒ/', 'dis (剥夺) + cour (=cord 心) + age → 挫伤信心使气馁', 'v.', '使气馁；劝阻；阻碍', '四级/托业', 'Failure should not discourage you.', '失败不应该让你气馁。', 0, 0);

-- 205. -doc-/-doct- (教导)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-doc-/-doct-', '教导', 'doc doct 教导学说文件明，医生文件教义清，博士驯服灌输在，可教博学记分明。', 205);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 1, 'doctor', '/ˈdɑːktər/', 'doct (教导/学识) + or → 有学识教人的人', 'n.', '医生；博士', '初中/托业', 'She is a highly respected doctor.', '她是一位备受尊敬的医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 2, 'document', '/ˈdɑːkjumənt/', 'doc (教导/记载) + ument → 记载知识的文件', 'n./v.', '文件；证件；记录', '初中/托业', 'Please sign the legal document.', '请签署这份法律文件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 3, 'doctrine', '/ˈdɑːktrɪn/', 'doct (教导) + rine → 教导传授的教义', 'n.', '教义；学说；原则', '六级/雅思', 'The policy follows a strict doctrine.', '该政策遵循严格的教义原则。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 4, 'indoctrinate', '/ɪnˈdɑːktrɪneɪt/', 'in (向内) + doctrin (教义) + ate → 向内灌输教义', 'v.', '灌输（思想）；教化', 'GRE', 'The regime indoctrinated young children.', '该政权向年幼的孩子灌输思想。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 5, 'docile', '/ˈdɑːsl/', 'doc (可教导) + ile → 容易教导驯服的', 'adj.', '温顺的；驯服的；易教的', '六级/雅思', 'The docile horse was easy to ride.', '这匹温顺的马很容易骑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 6, 'doctorate', '/ˈdɑːktərət/', 'doctor (博士) + ate → 博士学位', 'n.', '博士学位', '六级/雅思', 'She earned a doctorate in physics.', '她获得了物理学博士学位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 7, 'docudrama', '/ˈdɑːkjudrɑːmə/', 'docu (记录教导) + drama (戏剧) → 纪实戏剧', 'n.', '纪实戏剧；记录剧', 'GRE', 'The film is a docudrama about war.', '这部电影是一部关于战争的纪实剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-doc-/-doct-'), 8, 'erudite', '/ˈerudaɪt/', 'e (向外) + rud + doct (=doc 教导) → 教导出来博学的', 'adj.', '博学的；有学问的', 'GRE', 'The professor gave an erudite lecture.', '教授做了一场博学的讲座。', 0, 0);

-- 206. -fin- (结束/界限)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fin-', '结束/界限', 'fin 结束界限边界明，最终定义完成清，无限限定精炼在，终结界限记分明。', 206);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fin-'), 1, 'final', '/ˈfaɪnl/', 'fin (结束) + al → 最后的', 'adj./n.', '最后的；决定性的；决赛', '初中/托业', 'This is the final chance to apply.', '这是申请的最后机会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 2, 'finish', '/ˈfɪnɪʃ/', 'fin (结束) + ish → 完成结束', 'v./n.', '完成；结束；表面处理', '初中/托业', 'Please finish your homework first.', '请先完成你的作业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 3, 'define', '/dɪˈfaɪn/', 'de (完全) + fine (界限) → 划定清晰界限', 'v.', '定义；界定；使明确', '初中/托业', 'Dictionary defines words clearly.', '词典清晰地定义词语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 4, 'infinite', '/ˈɪnfɪnət/', 'in (不/无) + fin (界限) + ite → 没有边界限制的', 'adj.', '无限的；无穷的', '四级/托业', 'Space seems infinite to astronomers.', '在天文学家看来，太空似乎是无限的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 5, 'confine', '/kənˈfaɪn/', 'con (完全) + fine (界限) → 完全限制在界限内', 'v.', '限制；禁闭', '六级/雅思', 'Patients were confined to their beds.', '病人被限制卧床。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 6, 'definite', '/ˈdefɪnət/', 'de (完全) + fin (界限) + ite → 界限清楚明确的', 'adj.', '明确的；确定的', '四级/托业', 'We need a definite answer by Friday.', '我们需要在周五前得到明确答复。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 7, 'refine', '/rɪˈfaɪn/', 're (反复) + fine (使精细) → 反复提纯精炼', 'v.', '精炼；提炼；使完善', '六级/雅思', 'Crude oil must be refined first.', '原油必须先经过提炼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fin-'), 8, 'finite', '/ˈfaɪnaɪt/', 'fin (界限) + ite → 有限度的', 'adj.', '有限的；有限制的', '六级/雅思', 'Natural resources are finite.', '自然资源是有限的。', 0, 0);

-- 207. -form- (形状)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-form-', '形状', 'form 形状形式塑造明，改革统一转变清，使变形符合制服在，信息表格记分明。', 207);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-form-'), 1, 'reform', '/rɪˈfɔːrm/', 're (重新) + form (形状) → 重新塑造改革', 'v./n.', '改革；改良；重新塑造', '四级/托业', 'Government announced education reform.', '政府宣布了教育改革。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 2, 'transform', '/trænsˈfɔːrm/', 'trans (转变) + form (形状) → 彻底改变形态', 'v.', '使改变；转化；变形', '四级/托业', 'Technology transformed daily life.', '科技改变了日常生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 3, 'uniform', '/ˈjuːnɪfɔːrm/', 'uni (单一) + form (形状) → 统一形式的', 'adj./n.', '统一的；一致的；制服', '初中/托业', 'Students must wear school uniform.', '学生必须穿校服。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 4, 'conform', '/kənˈfɔːrm/', 'con (共同) + form (形状) → 与大家形状一致', 'v.', '顺从；遵照；符合', '六级/雅思', 'Products must conform to safety rules.', '产品必须符合安全规定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 5, 'deform', '/dɪˈfɔːrm/', 'de (使变坏) + form (形状) → 破坏原形使变形', 'v.', '使变形；使残废', 'GRE', 'Heat can deform plastic objects.', '高温会使塑料物品变形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 6, 'formula', '/ˈfɔːrmjələ/', 'form (形状/公式) + ula → 固定形式的计算方法', 'n.', '公式；配方；准则', '四级/托业', 'Scientists derived a new formula.', '科学家推导出了一个新公式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 7, 'formidable', '/ˈfɔːrmɪdəbl/', 'form (形体/外观) + idable → 外形令人生畏的', 'adj.', '令人敬畏的；强大的；艰巨的', 'GRE', 'They faced a formidable opponent.', '他们面对的是一位强大的对手。', 0, 0),
((SELECT id FROM root_units WHERE root = '-form-'), 8, 'formation', '/fɔːrˈmeɪʃn/', 'form (形状) + ation → 形成过程/编队', 'n.', '形成；构成；编队', '六级/雅思', 'Clouds reveal interesting rock formations.', '云层显露出有趣的岩层构造。', 0, 0);

-- 208. -fort- (力量/坚固)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fort-', '力量/坚固', 'fort 力量坚固坚强明，堡垒努力安慰清，加固坚韧要塞在，增强舒适记分明。', 208);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fort-'), 1, 'fort', '/fɔːrt/', 'fort (坚固) → 坚固的堡垒', 'n.', '堡垒；要塞', '高考/托业', 'Soldiers defended the old fort.', '士兵们守卫着古老的堡垒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 2, 'effort', '/ˈefərt/', 'ef (向外) + fort (力量) → 使出全身力量', 'n.', '努力；费力', '初中/托业', 'She made a great effort to help.', '她做出了极大的努力来帮忙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 3, 'comfort', '/ˈkʌmfərt/', 'com (完全) + fort (力量) → 给予完全力量支撑安慰', 'n./v.', '安慰；舒适', '初中/托业', 'Her presence brought him comfort.', '她的陪伴给了他安慰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 4, 'fortify', '/ˈfɔːrtɪfaɪ/', 'fort (坚固) + ify (使) → 使坚固加强', 'v.', '加固；增强；设防', '六级/雅思', 'Troops fortified the border post.', '部队加固了边境哨所。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 5, 'fortitude', '/ˈfɔːrtɪtuːd/', 'fort (力量) + itude → 坚强不屈的品质', 'n.', '坚韧；刚毅', 'GRE', 'She endured pain with great fortitude.', '她以极大的坚韧忍受了痛苦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 6, 'fortress', '/ˈfɔːrtrəs/', 'fort (坚固) + ress → 坚固的城堡要塞', 'n.', '堡垒；要塞', '六级/雅思', 'The fortress withstood many sieges.', '这座要塞经受住了多次围攻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 7, 'uncomfortable', '/ʌnˈkʌmftəbl/', 'un (不) + comfort (舒适) + able → 不舒适的', 'adj.', '不舒服的；不自在的', '初中/托业', 'His silence made us uncomfortable.', '他的沉默让我们感到不自在。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fort-'), 8, 'reinforce', '/ˌriːɪnˈfɔːrs/', 're (再次) + in (向内) + force (=fort 力量) → 再次注入力量', 'v.', '加强；增援；强化', '四级/托业', 'Steel bars reinforce the concrete wall.', '钢筋加固了混凝土墙。', 0, 0);

-- 209. -frig- (寒冷)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-frig-', '寒冷', 'frig 寒冷冷却冷藏明，冰箱严寒冷藏清，冷淡制冷寒冷在，严寒的冷冻记分明。', 209);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-frig-'), 1, 'refrigerator', '/rɪˈfrɪdʒəreɪtər/', 're (反复) + frig (冷) + erator → 反复制冷的冰箱', 'n.', '冰箱；冷藏库', '初中/托业', 'Keep milk in the refrigerator.', '把牛奶放在冰箱里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 2, 'frigid', '/ˈfrɪdʒɪd/', 'frig (寒冷) + id → 极度寒冷的', 'adj.', '严寒的；冷淡的', '六级/雅思', 'They endured a frigid Arctic winter.', '他们熬过了严寒的北极冬天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 3, 'refrigerate', '/rɪˈfrɪdʒəreɪt/', 're (反复) + frig (冷) + erate → 使保持低温', 'v.', '冷藏；冷却', '六级/雅思', 'Refrigerate leftovers immediately.', '请立即冷藏剩菜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 4, 'refrigeration', '/rɪˌfrɪdʒəˈreɪʃn/', 'refrigerate (冷藏) + ion → 冷藏技术', 'n.', '冷藏；制冷', '六级/雅思', 'Refrigeration preserves food longer.', '冷藏能让食物保存更久。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 5, 'frigidity', '/frɪˈdʒɪdəti/', 'frigid (寒冷的) + ity → 寒冷冷淡程度', 'n.', '寒冷；冷淡', 'GRE', 'The frigidity of the room was uncomfortable.', '房间的寒冷令人不适。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 6, 'frigorific', '/ˌfrɪɡəˈrɪfɪk/', 'frig (冷) + o + rific (使……的) → 使致冷的', 'adj.', '致冷的；产生寒冷的', 'GRE', 'The compressor has a frigorific effect.', '压缩机具有致冷效果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 7, 'frigidly', '/ˈfrɪdʒɪdli/', 'frigid + ly → 冷淡地', 'adv.', '冷淡地；寒冷地', 'GRE', 'She replied frigidly to his question.', '她冷淡地回答了他的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-frig-'), 8, 'antifreeze', '/ˈæntifriːz/', 'anti (反) + freeze (=frig 结冰) → 防止结冰的液体', 'n.', '防冻剂', '托业', 'Add antifreeze before winter arrives.', '冬天来临前加入防冻剂。', 0, 0);

-- 210. -grat- (令人愉悦/感激)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-grat-', '令人愉悦/感激', 'grat 愉悦感激感谢明，感激祝贺感谢清，免费愉快讨好在，心存感激记分明。', 210);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-grat-'), 1, 'grateful', '/ˈɡreɪtfl/', 'grat (愉悦/感激) + ful → 心怀感激的', 'adj.', '感激的；感谢的', '初中/托业', 'I am grateful for your support.', '我很感激你的支持。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 2, 'congratulate', '/kənˈɡrætʃuleɪt/', 'con (共同) + grat (愉悦) + ulate → 共同表达喜悦祝贺', 'v.', '祝贺；恭喜', '初中/托业', 'We congratulate you on your success.', '我们祝贺你取得的成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 3, 'gratitude', '/ˈɡrætɪtuːd/', 'grat (感激) + itude → 感激之情', 'n.', '感激；感谢', '四级/托业', 'She expressed deep gratitude to helpers.', '她向帮助者表达了深深的感激。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 4, 'gratify', '/ˈɡrætɪfaɪ/', 'grat (愉悦) + ify (使) → 使满意愉悦', 'v.', '使满足；使高兴', '六级/雅思', 'The news gratified everyone present.', '这个消息让在场的所有人都感到满意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 5, 'ingrate', '/ˈɪnɡreɪt/', 'in (不) + grat (感激) + e → 不知感恩的人', 'n.', '忘恩负义的人', 'GRE', 'He was called an ungrateful ingrate.', '他被称为忘恩负义的人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 6, 'gratuitous', '/ɡrəˈtuːɪtəs/', 'grat (白给/免费) + uitous → 无偿免费给出的', 'adj.', '无端的；无偿的；不必要的', 'GRE', 'The movie contained gratuitous violence.', '这部电影包含不必要的暴力情节。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 7, 'gratuity', '/ɡrəˈtuːəti/', 'grat (愉悦/感谢) + uity → 表示感谢给予的小费', 'n.', '小费；赏钱', '六级/托业', 'Leave a gratuity for good service.', '为优质服务留下小费。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grat-'), 8, 'ingratiate', '/ɪnˈɡreɪʃieɪt/', 'in (向内) + grat (愉悦) + iate → 让自己讨人喜欢', 'v.', '讨好；巴结；使得人喜欢', 'GRE', 'He tried to ingratiate himself with boss.', '他试图讨好巴结老板。', 0, 0);

-- 211. -greg- (群/集合)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-greg-', '群/集合', 'greg 群体集合聚集明，聚集隔离总计清，合群过分明显在，废除种族隔离记分明。', 211);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-greg-'), 1, 'congregate', '/ˈkɑːŋɡrɪɡeɪt/', 'con (共同) + greg (群) + ate → 聚成一群', 'v.', '聚集；集合', '六级/雅思', 'Crowds congregated in the town square.', '人群聚集在城镇广场上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 2, 'segregate', '/ˈseɡrɪɡeɪt/', 'se (分开) + greg (群) + ate → 把群体分开隔离', 'v.', '隔离；使分离', '六级/雅思', 'The old law segregated students by race.', '旧法律按种族隔离学生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 3, 'aggregate', '/ˈæɡrɪɡət/', 'ag (向) + greg (群) + ate → 聚拢成总和', 'n./adj./v.', '总数；合计的；聚集', '雅思/GRE', 'The aggregate score determines ranking.', '总分决定排名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 4, 'gregarious', '/ɡrɪˈɡeriəs/', 'greg (群) + arious → 喜欢群居合群的', 'adj.', '群居的；爱社交的', 'GRE', 'She has a gregarious personality.', '她性格开朗合群爱社交。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 5, 'egregious', '/ɪˈɡriːdʒiəs/', 'e (超出) + greg (群) + ious → 超出常规格外显眼的', 'adj.', '极坏的；过分明显的', 'GRE', 'He made an egregious error in judgment.', '他做出了一个极为明显的判断错误。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 6, 'desegregate', '/diːˈseɡrɪɡeɪt/', 'de (去除) + segregate (隔离) → 废除隔离', 'v.', '废除种族隔离', 'GRE', 'The ruling helped desegregate schools.', '该裁决帮助废除了学校的种族隔离。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 7, 'congregation', '/ˌkɑːŋɡrɪˈɡeɪʃn/', 'congregate (聚集) + ion → 聚集的人群', 'n.', '会众；集合', 'GRE', 'The congregation prayed together.', '会众一起祈祷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-greg-'), 8, 'segregation', '/ˌseɡrɪˈɡeɪʃn/', 'segregate (隔离) + ion → 隔离制度', 'n.', '隔离；种族隔离', '六级/雅思', 'The era of racial segregation ended.', '种族隔离时代结束了。', 0, 0);

-- 212. -hum-/-human- (人类/土地)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hum-/-human-', '人类/土地', 'hum human 人类土地谦逊明，人性谦逊谦卑清，屈辱人道挖出在，谦逊人性记分明。', 212);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 1, 'human', '/ˈhjuːmən/', 'human (人类) → 人类的', 'adj./n.', '人类的；人', '初中/托业', 'Human beings need water to survive.', '人类需要水才能生存。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 2, 'humble', '/ˈhʌmbl/', 'hum (土地/谦卑) + ble → 俯身接近土地的谦逊', 'adj./v.', '谦逊的；地位低下的；使谦卑', '四级/托业', 'She remained humble despite her fame.', '尽管成名，她依然保持谦逊。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 3, 'humility', '/hjuːˈmɪləti/', 'humil (=hum 谦卑) + ity → 谦逊的品质', 'n.', '谦逊；谦卑', '六级/雅思', 'He accepted the award with humility.', '他谦逊地接受了这个奖项。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 4, 'humiliate', '/hjuːˈmɪlieɪt/', 'humil (谦卑/低下) + iate → 使地位降低受辱', 'v.', '羞辱；使丢脸', '六级/雅思', 'His comments humiliated her publicly.', '他的言论公开羞辱了她。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 5, 'humanity', '/hjuːˈmænəti/', 'human (人类) + ity → 人类全体/人道', 'n.', '人类；人道；仁慈', '四级/托业', 'War causes great harm to humanity.', '战争对人类造成巨大伤害。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 6, 'exhume', '/ɪɡˈzjuːm/', 'ex (向外) + hum (土地) + e → 从土中挖出', 'v.', '掘出（尸体）；发掘', 'GRE', 'Officials exhumed the body for testing.', '官员们将尸体挖出以进行检验。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 7, 'inhumane', '/ˌɪnhjuːˈmeɪn/', 'in (不) + humane (人道的) → 不人道的', 'adj.', '不人道的；残忍的', '六级/雅思', 'Prisoners faced inhumane treatment.', '囚犯遭受了不人道的对待。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hum-/-human-'), 8, 'humanitarian', '/hjuːˌmænɪˈteriən/', 'human (人类) + itarian → 致力于人道救助的', 'adj./n.', '人道主义的；慈善家', '六级/雅思', 'They sent humanitarian aid to refugees.', '他们向难民提供了人道主义援助。', 0, 0);

-- 213. -jud-/-judic- (判断)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-jud-/-judic-', '判断', 'jud judic 判断法律裁决明，法官裁判偏见清，司法判断审判在，不公正法律记分明。', 213);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 1, 'judge', '/dʒʌdʒ/', 'jud (判断) + ge → 做出判断的人', 'n./v.', '法官；裁判；判断', '初中/托业', 'The judge gave a fair verdict.', '法官做出了公正的裁决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 2, 'judgment', '/ˈdʒʌdʒmənt/', 'judge (判断) + ment → 判断力/判决', 'n.', '判断；判决；看法', '四级/托业', 'Use good judgment when deciding.', '做决定时要运用良好的判断力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 3, 'prejudice', '/ˈpredʒudɪs/', 'pre (预先) + jud (判断) + ice → 未经了解预先做出判断', 'n./v.', '偏见；成见；损害', '六级/雅思', 'Racial prejudice still exists today.', '种族偏见至今仍然存在。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 4, 'judicial', '/dʒuˈdɪʃl/', 'judic (判断/司法) + ial → 司法的', 'adj.', '司法的；审判的', '六级/雅思', 'The case went through judicial review.', '该案件经历了司法审查。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 5, 'adjudicate', '/əˈdʒuːdɪkeɪt/', 'ad (向) + judic (判断) + ate → 正式做出裁定', 'v.', '裁决；判决；仲裁', 'GRE', 'A panel will adjudicate the dispute.', '一个专家小组将对争端进行裁决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 6, 'judicious', '/dʒuˈdɪʃəs/', 'judic (判断) + ious → 判断力强明智的', 'adj.', '明智的；审慎的', 'GRE', 'He made a judicious business decision.', '他做出了一个明智的商业决定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 7, 'injudicious', '/ˌɪndʒuˈdɪʃəs/', 'in (不) + judicious (明智的) → 不明智的', 'adj.', '不明智的；轻率的', 'GRE', 'His injudicious comments caused outrage.', '他不明智的言论引起了公愤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jud-/-judic-'), 8, 'judiciary', '/dʒuˈdɪʃieri/', 'judic (司法) + iary → 司法系统', 'n./adj.', '司法系统；法官团体的', 'GRE', 'The judiciary must remain independent.', '司法系统必须保持独立。', 0, 0);

-- 214. -jug-/-junct- (连接)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-jug-/-junct-', '连接', 'jug junct 连接结合统一明，连接词接合邻近清，结合点征服附属在，接合统一记分明。', 214);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 1, 'junction', '/ˈdʒʌŋkʃn/', 'junct (连接) + ion → 道路线路的连接点', 'n.', '交叉路口；连接点', '六级/雅思', 'Turn left at the next junction.', '在下一个路口左转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 2, 'conjunction', '/kənˈdʒʌŋkʃn/', 'con (共同) + junct (连接) + ion → 共同连接的连词', 'n.', '连词；结合；联合', '六级/雅思', '"And" is a common conjunction.', '"And" 是一个常见连词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 3, 'adjoin', '/əˈdʒɔɪn/', 'ad (向) + join (=jug 连接) → 紧挨着连接', 'v.', '毗连；紧挨', '六级/雅思', 'Their property adjoins the national park.', '他们的地产与国家公园毗连。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 4, 'conjugate', '/ˈkɑːndʒəɡeɪt/', 'con (共同) + jug (连接) + ate → 把动词词形连接变化', 'v./adj.', '使（动词）变化；结合的', 'GRE', 'Students must conjugate French verbs.', '学生必须变位法语动词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 5, 'subjugate', '/ˈsʌbdʒuɡeɪt/', 'sub (在下) + jug (连接/套上轭) → 套上轭使屈服征服', 'v.', '征服；使屈服', 'GRE', 'The empire subjugated neighboring tribes.', '这个帝国征服了邻近的部落。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 6, 'injunction', '/ɪnˈdʒʌŋkʃn/', 'in (向内) + junct (连接/强加) + ion → 法院强加的禁令', 'n.', '（法院）禁令；命令', 'GRE', 'Court issued an injunction against strike.', '法院发布了禁止罢工的禁令。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 7, 'adjunct', '/ˈædʒʌŋkt/', 'ad (向) + junct (连接) → 附加连接上的事物', 'n./adj.', '附属物；兼职的', 'GRE', 'He works as an adjunct professor.', '他担任兼职教授。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jug-/-junct-'), 8, 'junta', '/ˈhʊntə/', 'jug (结合/联盟) + ta → 军事集团', 'n.', '军人执政团；军政府', 'GRE', 'A military junta seized power.', '一个军人执政团夺取了政权。', 0, 0);

-- 215. -lat- (携带/宽广)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lat-', '携带/宽广', 'lat 携带运送宽广明，翻译延迟方言清，关联膨胀宽阔在，法规膨胀记分明。', 215);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lat-'), 1, 'translate', '/trænsˈleɪt/', 'trans (跨越) + lat (携带) + e → 把意义带到另一种语言', 'v.', '翻译；转化', '初中/托业', 'Please translate this letter into English.', '请把这封信翻译成英语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 2, 'relate', '/rɪˈleɪt/', 're (回/反复) + lat (携带/叙述) + e → 反复讲述把事情联系起来', 'v.', '讲述；与……有关；联系', '四级/托业', 'This story relates to my childhood.', '这个故事与我的童年有关。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 3, 'legislature', '/ˈledʒɪsleɪtʃər/', 'leg (法律) + lat (携带提出) + ure → 提出并携带法律的机构', 'n.', '立法机构；议会', '六级/雅思', 'The state legislature passed a new law.', '州议会通过了一项新法律。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 4, 'dilate', '/daɪˈleɪt/', 'di (分开) + lat (携带/扩展) + e → 向外扩展膨胀', 'v.', '使膨胀；使扩大', '六级/雅思', 'Pupils dilate in dim light.', '瞳孔在昏暗光线下会扩张。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 5, 'collate', '/kəˈleɪt/', 'col (共同) + lat (携带) + e → 把各处带来的资料整理比对', 'v.', '核对整理；校对', 'GRE', 'Please collate the printed pages.', '请把打印好的页面整理核对。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 6, 'translation', '/trænsˈleɪʃn/', 'translate (翻译) + ion → 翻译文本', 'n.', '翻译；译文', '四级/托业', 'The translation was accurate and clear.', '这篇译文准确又清晰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 7, 'correlate', '/ˈkɔːrəleɪt/', 'cor (共同) + relate (关联) → 相互关联对应', 'v./n.', '使相关联；相关因素', 'GRE', 'Exercise correlates with better health.', '运动与更好的健康相关。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lat-'), 8, 'ablation', '/əˈbleɪʃn/', 'ab (离开) + lat (携带) + ion → 被带走的消融切除', 'n.', '（医学）切除；（冰川）消融', 'GRE', 'Doctors performed laser ablation therapy.', '医生进行了激光消融治疗。', 0, 0);

-- 216. -loc-/-loco- (地方)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-loc-/-loco-', '地方', 'loc loco 地方位置场所明，定位地方搬迁清，当地对话脱臼在，调动错位记分明。', 216);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 1, 'local', '/ˈloʊkl/', 'loc (地方) + al → 本地的', 'adj./n.', '本地的；当地居民', '初中/托业', 'We bought food at the local market.', '我们在本地市场买了食物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 2, 'location', '/loʊˈkeɪʃn/', 'loc (地方) + ation → 具体位置', 'n.', '位置；场所', '初中/托业', 'The hotel has a convenient location.', '这家酒店地理位置便利。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 3, 'relocate', '/ˌriːloʊˈkeɪt/', 're (重新) + loc (地方) + ate → 重新安置到别处', 'v.', '迁移；重新安置', '六级/雅思', 'The company plans to relocate offices.', '公司计划搬迁办公室。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 4, 'dislocate', '/ˈdɪsloʊkeɪt/', 'dis (离开) + loc (地方) + ate → 偏离原来位置', 'v.', '使脱臼；使移位；扰乱', '六级/雅思', 'He dislocated his shoulder playing rugby.', '他打橄榄球时肩膀脱臼了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 5, 'allocate', '/ˈæləkeɪt/', 'al (向) + loc (地方) + ate → 分配到各个位置', 'v.', '分配；拨给', '六级/雅思', 'The budget was allocated to departments.', '预算被分配到各个部门。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 6, 'locomotion', '/ˌloʊkəˈmoʊʃn/', 'loco (地方) + motion (运动) → 从一处移动到另一处', 'n.', '运动；移动能力', 'GRE', 'Fish use fins for locomotion.', '鱼用鳍进行移动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 7, 'locale', '/loʊˈkæl/', 'loc (地方) + ale → 事件发生的场所', 'n.', '现场；地点', 'GRE', 'The film was shot in a scenic locale.', '这部电影是在风景优美的场地拍摄的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-loc-/-loco-'), 8, 'locomotive', '/ˌloʊkəˈmoʊtɪv/', 'loco (地方) + motive (驱动) → 自行驱动移动的火车头', 'n./adj.', '火车头；移动的', '六级/雅思', 'The old steam locomotive still runs.', '这辆古老的蒸汽火车头依然在运行。', 0, 0);

-- 217. -mater-/-matr- (母亲)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mater-/-matr-', '母亲', 'mater matr 母亲母性母校明，产科物质母校清，母系母校族长在，母性材料记分明。', 217);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 1, 'maternal', '/məˈtɜːrnl/', 'matern (=mater 母亲) + al → 母亲的', 'adj.', '母亲的；母系的', '四级/托业', 'She showed maternal love for the children.', '她对孩子们展现出母爱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 2, 'material', '/məˈtɪriəl/', 'mater (基础物质) + ial → 构成事物的基础材料', 'n./adj.', '材料；物质的', '初中/托业', 'This fabric is a durable material.', '这种织物是一种耐用的材料。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 3, 'matrimony', '/ˈmætrɪmoʊni/', 'matri (母亲) + mony → 组建家庭成为母亲的婚姻状态', 'n.', '婚姻；婚姻生活', 'GRE', 'They entered matrimony after years dating.', '他们恋爱多年后步入了婚姻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 4, 'matriarch', '/ˈmeɪtriɑːrk/', 'matri (母亲) + arch (统治首脑) → 女性家长族长', 'n.', '女族长；女家长', 'GRE', 'The matriarch led the large family.', '女族长统领着这个大家族。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 5, 'maternity', '/məˈtɜːrnəti/', 'matern (母亲) + ity → 孕产的状态', 'n.', '产科；孕妇身份', '六级/雅思', 'She took three months of maternity leave.', '她休了三个月的产假。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 6, 'matron', '/ˈmeɪtrən/', 'matr (母亲) + on → 已婚年长的管理妇女', 'n.', '护士长；已婚妇女', 'GRE', 'The hospital matron supervised nurses.', '医院护士长监督护士工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 7, 'matrilineal', '/ˌmætrɪˈlɪniəl/', 'matri (母亲) + linea (线) + al → 按母系血统传承的', 'adj.', '母系的；母系继承的', 'GRE', 'The tribe follows a matrilineal system.', '该部落遵循母系继承制度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mater-/-matr-'), 8, 'matriculate', '/məˈtrɪkjuleɪt/', 'matri (登记录为母体一员) + culate → 正式注册入学', 'v.', '（大学）注册入学', 'GRE', 'She matriculated at the university in fall.', '她在秋季注册入学该大学。', 0, 0);

-- 218. -neg- (否定)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-neg-', '否定', 'neg 否定拒绝消极明，否定忽略谈判清，拒绝疏忽叛徒在，拒绝往来记分明。', 218);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-neg-'), 1, 'negative', '/ˈneɡətɪv/', 'neg (否定) + ative → 消极否定的', 'adj./n.', '消极的；否定的；负数', '初中/托业', 'He always has a negative attitude.', '他总是持消极态度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 2, 'deny', '/dɪˈnaɪ/', 'de (加强) + ny (=neg 否定) → 坚决否认', 'v.', '否认；拒绝', '初中/托业', 'He denied any involvement in crime.', '他否认参与了这起犯罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 3, 'negotiate', '/nɪˈɡoʊʃieɪt/', 'neg (否定/忙碌) + otiate → 来回协商谈判', 'v.', '谈判；协商', '四级/托业', 'Both sides agreed to negotiate terms.', '双方同意就条款进行谈判。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 4, 'neglect', '/nɪˈɡlekt/', 'neg (否定) + lect (选择/关心) → 不加选择关心忽略', 'v./n.', '忽视；疏忽；忽略', '四级/托业', 'He neglected his health for work.', '他为了工作忽视了自己的健康。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 5, 'negligent', '/ˈneɡlɪdʒənt/', 'neglect (忽视) + ent → 粗心大意的', 'adj.', '疏忽的；玩忽职守的', '六级/雅思', 'The driver was negligent and careless.', '司机疏忽大意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 6, 'renegade', '/ˈrenɪɡeɪd/', 're (重新) + neg (否定) + ade → 重新否定旧立场叛变者', 'n./adj.', '叛徒；背叛者；叛逆的', 'GRE', 'The renegade soldier joined enemy forces.', '这名叛变的士兵加入了敌军。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 7, 'abnegate', '/ˈæbnɪɡeɪt/', 'ab (离开) + neg (否定) + ate → 彻底放弃否定', 'v.', '放弃（权利/信仰）；克制', 'GRE', 'He abnegated his claim to the inheritance.', '他放弃了对遗产的继承权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neg-'), 8, 'negligible', '/ˈneɡlɪdʒəbl/', 'neglect (忽视) + ible → 可以忽略不计的', 'adj.', '微不足道的；可忽略的', '六级/雅思', 'The cost difference is negligible.', '成本差异微不足道。', 0, 0);

-- 219. -numer- (数字)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-numer-', '数字', 'numer 数字数目计算明，数字众多编号清，无数数字学枚举在，数不胜数记分明。', 219);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-numer-'), 1, 'number', '/ˈnʌmbər/', 'numer (数字) + ber → 数字', 'n./v.', '数字；号码；编号', '初中/托业', 'Please write down your phone number.', '请写下你的电话号码。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 2, 'numerous', '/ˈnuːmərəs/', 'numer (数字) + ous (多) → 数量众多的', 'adj.', '众多的；许多的', '四级/托业', 'He has numerous awards for writing.', '他因写作获得了众多奖项。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 3, 'numeral', '/ˈnuːmərəl/', 'numer (数字) + al → 数字符号', 'n./adj.', '数字；数字的', '六级/雅思', 'Roman numerals are used on old clocks.', '罗马数字被用在古老的钟表上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 4, 'enumerate', '/ɪˈnuːməreɪt/', 'e (向外) + numer (数字) + ate → 逐一列举数出来', 'v.', '列举；枚举', '六级/雅思', 'Please enumerate the main reasons.', '请列举主要原因。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 5, 'innumerable', '/ɪˈnuːmərəbl/', 'in (不) + numer (数字) + able → 数不过来的', 'adj.', '无数的；数不清的', '六级/雅思', 'There are innumerable stars in the sky.', '天空中有无数颗星星。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 6, 'numerical', '/nuˈmerɪkl/', 'numer (数字) + ical → 数字的', 'adj.', '数字的；用数字表示的', '六级/雅思', 'List items in numerical order.', '按数字顺序列出项目。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 7, 'numerate', '/ˈnuːmərət/', 'numer (数字) + ate → 有数学计算能力的', 'adj.', '有计算能力的；通晓数学的', 'GRE', 'The job requires being literate and numerate.', '这份工作要求具备读写和计算能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-numer-'), 8, 'supernumerary', '/ˌsuːpərˈnuːməreri/', 'super (超出) + numer (数字) + ary → 超出所需数量的', 'adj./n.', '多余的；额外的；临时演员', 'GRE', 'The budget cut supernumerary staff positions.', '预算削减了多余的员工岗位。', 0, 0);

-- 220. -onym-/-nym- (名字)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-onym-/-nym-', '名字', 'onym nym 名字命名称呼明，同义反义匿名清，首字母缩写同音在，假名化名记分明。', 220);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 1, 'synonym', '/ˈsɪnənɪm/', 'syn (相同) + onym (名字) → 意思相同的名字', 'n.', '同义词', '初中/托业', '"Happy" and "glad" are synonyms.', '"Happy"和"glad"是同义词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 2, 'antonym', '/ˈæntənɪm/', 'ant (相反) + onym (名字) → 意思相反的名字', 'n.', '反义词', '初中/托业', '"Hot" is the antonym of "cold".', '"Hot"是"cold"的反义词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 3, 'anonymous', '/əˈnɑːnɪməs/', 'an (无) + onym (名字) + ous → 没有留下名字的', 'adj.', '匿名的；不知名的', '四级/托业', 'The donor wished to remain anonymous.', '捐赠者希望保持匿名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 4, 'pseudonym', '/ˈsuːdənɪm/', 'pseudo (假的) + onym (名字) → 虚假的名字笔名', 'n.', '笔名；化名', '六级/雅思', 'She writes novels under a pseudonym.', '她用笔名创作小说。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 5, 'acronym', '/ˈækrənɪm/', 'acro (顶端/首字母) + onym (名字) → 首字母组成的名字', 'n.', '首字母缩略词', '六级/雅思', '"NASA" is a well-known acronym.', '"NASA"是一个著名的首字母缩略词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 6, 'homonym', '/ˈhɑːmənɪm/', 'homo (相同) + onym (名字) → 拼写或发音相同的词', 'n.', '同形（或同音）异义词', 'GRE', '"Bank" is a classic homonym.', '"Bank"是一个典型的同形异义词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 7, 'eponym', '/ˈepənɪm/', 'epi (在……之上) + onym (名字) → 衍生出地名事物名的人名', 'n.', '以人名命名的事物；名祖', 'GRE', 'The sandwich is the eponym of Earl of Sandwich.', '三明治是以桑威奇伯爵命名的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-onym-/-nym-'), 8, 'patronymic', '/ˌpætrəˈnɪmɪk/', 'patro (父亲) + nym (名字) + ic → 来自父名的姓氏', 'n./adj.', '父姓；源自父名的', 'GRE', 'His patronymic reveals his father name.', '他的父姓揭示了父亲的名字。', 0, 0);

-- 221. -pan- (全部)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pan-', '全部', 'pan 全部全景万能明，全景大流行全能清，万灵药泛美泛神论在，恐慌全局记分明。', 221);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pan-'), 1, 'panorama', '/ˌpænəˈræmə/', 'pan (全部) + orama (景象) → 全方位的景象', 'n.', '全景；概观', '四级/托业', 'The tower offers a stunning panorama.', '塔上可欣赏到壮丽的全景。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 2, 'pandemic', '/pænˈdemɪk/', 'pan (全部) + demic (人民) → 波及全体人民的流行病', 'n./adj.', '大流行病；流行性的', '六级/雅思', 'The pandemic affected global economy.', '这场大流行病影响了全球经济。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 3, 'panacea', '/ˌpænəˈsiːə/', 'pan (全部) + acea (治愈) → 能治愈一切的万灵药', 'n.', '万灵药；万能办法', 'GRE', 'There is no panacea for economic crisis.', '经济危机没有万能的解决办法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 4, 'panoramic', '/ˌpænəˈræmɪk/', 'panorama (全景) + ic → 全景式的', 'adj.', '全景的；全貌的', '六级/雅思', 'The hotel room has panoramic sea views.', '酒店房间可欣赏全景海景。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 5, 'pantheon', '/ˈpænθiɑːn/', 'pan (全部) + theon (神) → 供奉所有神的殿堂', 'n.', '万神殿；名人堂', 'GRE', 'He is honored in the pantheon of science.', '他在科学名人堂中受到尊崇。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 6, 'pandemonium', '/ˌpændəˈmoʊniəm/', 'pan (全部) + demon (恶魔) + ium → 所有恶魔聚集的混乱场面', 'n.', '大混乱；喧嚣', 'GRE', 'Pandemonium broke out in the stadium.', '体育场里爆发了大混乱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 7, 'panoply', '/ˈpænəpli/', 'pan (全部) + oply (武器装备) → 全副武装装备', 'n.', '全套装备；盛大展示', 'GRE', 'The museum displayed a panoply of armor.', '博物馆展出了一整套盔甲装备。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pan-'), 8, 'panic', '/ˈpænɪk/', 'pan (神/全部) + ic → 山神引发的全面恐慌', 'n./v.', '恐慌；惊慌', '初中/托业', 'Don''t panic during the fire drill.', '消防演习时不要惊慌。', 0, 0);

-- 222. -pater-/-patr- (父亲)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pater-/-patr-', '父亲', 'pater patr 父亲祖国父系明，爱国者父亲赞助清，继承家长移居在，父系祖国记分明。', 222);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 1, 'paternal', '/pəˈtɜːrnl/', 'patern (=pater 父亲) + al → 父亲的', 'adj.', '父亲的；父系的', '四级/托业', 'He showed paternal concern for the team.', '他对团队展现出了父亲般的关心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 2, 'patriot', '/ˈpeɪtriət/', 'patr (祖国) + iot → 热爱祖国的人', 'n.', '爱国者', '六级/雅思', 'He is remembered as a true patriot.', '他被铭记为一位真正的爱国者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 3, 'patron', '/ˈpeɪtrən/', 'patr (父亲般的保护者) + on → 赞助人/老顾客', 'n.', '赞助人；老顾客', '六级/雅思', 'The museum thanked its generous patrons.', '博物馆感谢其慷慨的赞助人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 4, 'patrimony', '/ˈpætrɪmoʊni/', 'patri (父亲) + mony → 父辈传下的遗产', 'n.', '祖传遗产；世袭财产', 'GRE', 'He inherited a vast family patrimony.', '他继承了一大笔家族遗产。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 5, 'expatriate', '/ekˈspeɪtrieɪt/', 'ex (向外) + patri (祖国) + ate → 离开祖国移居国外的人', 'n./v./adj.', '侨民；移居国外的；流亡', '六级/雅思', 'Many expatriates live in Singapore.', '许多侨民生活在新加坡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 6, 'patriarch', '/ˈpeɪtriɑːrk/', 'patri (父亲) + arch (首脑) → 家族男性家长', 'n.', '族长；家长', 'GRE', 'The old man is patriarch of the clan.', '这位老人是家族的族长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 7, 'paternity', '/pəˈtɜːrnəti/', 'patern (父亲) + ity → 父亲身份', 'n.', '父亲身份；父权', '六级/雅思', 'He took paternity leave after birth.', '他在孩子出生后休了陪产假。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pater-/-patr-'), 8, 'patronize', '/ˈpeɪtrənaɪz/', 'patron (赞助人) + ize → 以赞助人姿态对待/惠顾', 'v.', '惠顾；以高人一等态度对待', 'GRE', 'Please don''t patronize me with advice.', '请不要用高高在上的态度给我建议。', 0, 0);

-- 223. -phil-/-philo- (喜爱)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-phil-/-philo-', '喜爱', 'phil philo 喜爱爱好热爱明，哲学慈善爱书清，恋爱亲和力爱好在，亲英恋花记分明。', 223);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 1, 'philosophy', '/fəˈlɑːsəfi/', 'philo (喜爱) + sophy (智慧) → 热爱追求智慧的学问', 'n.', '哲学；人生观', '四级/托业', 'He studies ancient Greek philosophy.', '他研究古希腊哲学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 2, 'philanthropy', '/fɪˈlænθrəpi/', 'phil (喜爱) + anthrop (人类) + y → 对人类的热爱慈善', 'n.', '慈善事业；博爱', '六级/雅思', 'He is known for his philanthropy.', '他以慈善事业闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 3, 'bibliophile', '/ˈbɪbliəfaɪl/', 'biblio (书) + phile (喜爱者) → 爱书之人', 'n.', '藏书家；爱书者', 'GRE', 'The bibliophile owned rare first editions.', '这位藏书家拥有珍贵的初版书。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 4, 'philanthropist', '/fɪˈlænθrəpɪst/', 'philanthropy (慈善) + ist → 慈善家', 'n.', '慈善家', '六级/雅思', 'The philanthropist donated to schools.', '这位慈善家向学校捐款。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 5, 'philharmonic', '/ˌfɪlhɑːrˈmɑːnɪk/', 'phil (喜爱) + harmonic (和谐音乐) → 热爱音乐和谐的', 'adj./n.', '爱乐的；交响乐团', '六级/雅思', 'They attended the city philharmonic concert.', '他们参加了城市爱乐乐团的音乐会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 6, 'anglophile', '/ˈæŋɡləfaɪl/', 'anglo (英国) + phile (喜爱者) → 热爱英国文化的人', 'n.', '亲英派；崇英者', 'GRE', 'As an anglophile, he loves British tea.', '作为亲英派，他喜欢英式茶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 7, 'philology', '/fɪˈlɑːlədʒi/', 'philo (喜爱) + logy (学问) → 热爱研究语言文字的学问', 'n.', '语文学；文献学', 'GRE', 'She specializes in comparative philology.', '她专攻比较语文学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phil-/-philo-'), 8, 'philanderer', '/fɪˈlændərər/', 'phil (喜爱) + ander (男人) + er → 到处留情的男子', 'n.', '到处留情的男子；玩弄女性者', 'GRE', 'He was known as a notorious philanderer.', '他以臭名昭著的多情男子闻名。', 0, 0);

-- 224. -plod-/-plos- (拍击/爆发)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plod-/-plos-', '拍击/爆发', 'plod plos 拍击爆发鼓掌明，爆炸鼓掌内爆清，可信应用内爆在，喝彩爆炸记分明。', 224);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 1, 'explode', '/ɪkˈsploʊd/', 'ex (向外) + plod (拍击/轰出) + e → 轰的一声向外炸开', 'v.', '爆炸；激增；突然发怒', '四级/托业', 'The bomb exploded without warning.', '炸弹毫无预警地爆炸了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 2, 'explosion', '/ɪkˈsploʊʒn/', 'explode (爆炸) + ion → 爆炸事件', 'n.', '爆炸；激增；爆发', '四级/托业', 'The gas explosion damaged the building.', '燃气爆炸损坏了这栋建筑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 3, 'applaud', '/əˈplɔːd/', 'ap (向) + plaud (=plod 拍击) → 鼓掌拍手称赞', 'v.', '鼓掌；称赞', '四级/托业', 'The audience applauded the performance.', '观众为这次演出鼓掌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 4, 'plausible', '/ˈplɔːzəbl/', 'plaus (=plod 拍手赞同) + ible → 能让人拍手认同的', 'adj.', '似乎合理的；可信的', '六级/雅思', 'His excuse sounded plausible at first.', '他的借口乍听起来似乎合理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 5, 'implode', '/ɪmˈploʊd/', 'im (向内) + plod (轰击) + e → 向内猛烈坍缩', 'v.', '内爆；（公司等）崩溃', 'GRE', 'The old stadium was set to implode.', '这座旧体育场被设定内爆拆除。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 6, 'explosive', '/ɪkˈsploʊsɪv/', 'explode (爆炸) + ive → 爆炸性的/炸药', 'adj./n.', '爆炸性的；炸药', '四级/托业', 'Police discovered hidden explosives.', '警方发现了隐藏的炸药。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 7, 'applause', '/əˈplɔːz/', 'applaud (鼓掌) + e → 掌声', 'n.', '鼓掌；喝彩', '四级/托业', 'The speech received warm applause.', '这场演讲获得了热烈的掌声。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plod-/-plos-'), 8, 'plaudits', '/ˈplɔːdɪts/', 'plaud (拍手) + its → 热烈的喝彩赞扬', 'n.', '喝彩；赞扬', 'GRE', 'The film earned plaudits from critics.', '这部电影赢得了影评人的赞扬喝彩。', 0, 0);

-- 225. -put- (思考/计算/修剪)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-put-', '思考/计算/修剪', 'put 思考计算修剪明，计算机争议声誉清，代表归咎可信在，争论不容置疑记分明。', 225);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-put-'), 1, 'compute', '/kəmˈpjuːt/', 'com (共同) + put (计算) + e → 汇总计算', 'v.', '计算；估算', '初中/托业', 'The software can compute large datasets.', '这款软件可以计算大型数据集。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 2, 'dispute', '/dɪˈspjuːt/', 'dis (分开) + put (思考) + e → 想法分开引发争论', 'n./v.', '争论；纠纷；质疑', '四级/托业', 'They had a dispute over the contract.', '他们因合同发生了争执。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 3, 'reputation', '/ˌrepjuˈteɪʃn/', 're (反复) + put (思考/评价) + ation → 反复被人评价形成的声誉', 'n.', '名声；声誉', '四级/托业', 'The company has an excellent reputation.', '这家公司声誉卓著。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 4, 'deputy', '/ˈdepjuti/', 'de (加强) + put (思考/指派) + y → 被委派代为思考处理的人', 'n.', '代理人；副手', '六级/雅思', 'The deputy manager handled the issue.', '副经理处理了这个问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 5, 'putative', '/ˈpjuːtətɪv/', 'put (认为) + ative → 被普遍认为的', 'adj.', '据推测的；公认的', 'GRE', 'He is the putative father of the child.', '他被推定是这个孩子的父亲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 6, 'computation', '/ˌkɑːmpjuˈteɪʃn/', 'compute (计算) + ation → 计算过程', 'n.', '计算；估算', '六级/雅思', 'The computation took several hours.', '这项计算花了几个小时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 7, 'indisputable', '/ˌɪndɪˈspjuːtəbl/', 'in (不) + dispute (质疑) + able → 不容置疑的', 'adj.', '无可争辩的；确凿的', 'GRE', 'The evidence is indisputable and clear.', '这些证据确凿无可争辩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-put-'), 8, 'repute', '/rɪˈpjuːt/', 're (反复) + put (思考/评价) + e → 公认的名声评价', 'n./v.', '名誉；名声；认为', 'GRE', 'He is a doctor of considerable repute.', '他是一位声誉卓著的医生。', 0, 0);

-- 226. -quer-/-quir-/-quest- (询问/寻求)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-quer-/-quir-/-quest-', '询问/寻求', 'quer quir quest 询问寻求请求明，问题要求征服清，获得询问寻求在，好问探究记分明。', 226);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 1, 'question', '/ˈkwestʃən/', 'quest (寻求) + ion → 寻求答案提出的问题', 'n./v.', '问题；质疑', '初中/托业', 'She asked a difficult question.', '她问了一个困难的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 2, 'require', '/rɪˈkwaɪr/', 're (反复) + quir (寻求) + e → 反复要求寻求', 'v.', '需要；要求', '初中/托业', 'This job requires good communication.', '这份工作需要良好的沟通能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 3, 'acquire', '/əˈkwaɪr/', 'ac (向) + quir (寻求) + e → 寻求并得到', 'v.', '获得；取得', '四级/托业', 'She acquired new skills on the job.', '她在工作中获得了新技能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 4, 'inquire', '/ɪnˈkwaɪr/', 'in (向内) + quir (寻求) + e → 深入寻求答案询问', 'v.', '询问；打听；调查', '六级/雅思', 'He inquired about the job opening.', '他询问了这个职位空缺。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 5, 'conquest', '/ˈkɑːŋkwest/', 'con (完全) + quest (寻求) → 完全寻求占有而征服', 'n.', '征服；战胜', '六级/雅思', 'The Norman conquest changed England.', '诺曼征服改变了英格兰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 6, 'querulous', '/ˈkwerələs/', 'quer (询问/抱怨) + ulous → 不断抱怨质疑的', 'adj.', '爱抱怨的；牢骚满腹的', 'GRE', 'The querulous customer complained loudly.', '这位爱抱怨的顾客大声投诉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 7, 'inquisitive', '/ɪnˈkwɪzətɪv/', 'inquire (询问) + sitive → 好打听好问的', 'adj.', '好奇的；好问的；爱打听的', 'GRE', 'The inquisitive child asked many questions.', '这个好问的孩子问了很多问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quer-/-quir-/-quest-'), 8, 'exquisite', '/ɪkˈskwɪzɪt/', 'ex (向外) + quis (=quer 寻求) + ite → 精心寻觅出的精美之物', 'adj.', '精美的；精致的；剧烈的', 'GRE', 'The museum displayed exquisite artwork.', '博物馆展出了精美的艺术品。', 0, 0);

-- 227. -salv-/-salut- (问候/健康/安全)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-salv-/-salut-', '问候/健康/安全', 'salv salut 问候健康安全明，敬礼拯救有益清，打捞问候致意在，有益健康记分明。', 227);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 1, 'salute', '/səˈluːt/', 'salut (问候/致敬) + e → 敬礼问候', 'v./n.', '敬礼；致敬；问候', '六级/雅思', 'Soldiers saluted the national flag.', '士兵们向国旗敬礼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 2, 'salvation', '/sælˈveɪʃn/', 'salv (安全/健康) + ation → 从危险中获救', 'n.', '拯救；救助', '六级/雅思', 'Education was his path to salvation.', '教育是他获得救赎的道路。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 3, 'salutary', '/ˈsæljəteri/', 'salut (有益健康) + ary → 对身心有益的', 'adj.', '有益的；有利的', 'GRE', 'The setback had a salutary effect on him.', '这次挫折对他产生了有益的影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 4, 'salvage', '/ˈsælvɪdʒ/', 'salv (安全) + age → 从危险中抢救打捞', 'v./n.', '抢救；打捞；挽回', '六级/雅思', 'They tried to salvage the sinking ship.', '他们试图打捞这艘下沉的船。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 5, 'salutation', '/ˌsæljuˈteɪʃn/', 'salut (问候) + ation → 书信或会面的问候语', 'n.', '问候语；称呼语', 'GRE', 'The letter began with a formal salutation.', '这封信以正式的问候语开头。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 6, 'salubrious', '/səˈluːbriəs/', 'salu (健康) + brious → 有益健康的环境', 'adj.', '有益健康的；（环境）宜人的', 'GRE', 'They moved to a more salubrious climate.', '他们搬到了更有益健康的气候环境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 7, 'salvageable', '/ˈsælvɪdʒəbl/', 'salvage (挽救) + able → 能够被挽救打捞的', 'adj.', '可挽救的；可打捞的', 'GRE', 'The wrecked car was barely salvageable.', '这辆撞毁的车几乎无法挽救。', 0, 0),
((SELECT id FROM root_units WHERE root = '-salv-/-salut-'), 8, 'insalubrious', '/ˌɪnsəˈluːbriəs/', 'in (不) + salubrious (有益健康的) → 不利健康的', 'adj.', '有害健康的；不卫生的', 'GRE', 'The factory created insalubrious conditions.', '这家工厂造成了有害健康的环境。', 0, 0);

-- 228. -scend-/-scens- (攀登/上升)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-scend-/-scens-', '攀登/上升', 'scend scens 攀登上升明，上升下降超越清，屈尊上升后代在，优势攀升记分明。', 228);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 1, 'ascend', '/əˈsend/', 'a (向) + scend (攀登) → 向上攀登', 'v.', '攀登；上升；登基', '六级/雅思', 'The climbers ascended the steep mountain.', '登山者攀登了这座陡峭的山峰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 2, 'descend', '/dɪˈsend/', 'de (向下) + scend (攀登) → 向下走', 'v.', '下降；下来；遗传', '六级/雅思', 'The plane began to descend slowly.', '飞机开始缓慢下降。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 3, 'transcend', '/trænˈsend/', 'trans (超越) + scend (攀登) → 攀登超越界限', 'v.', '超越；胜过', '雅思/GRE', 'True art transcends cultural boundaries.', '真正的艺术超越了文化界限。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 4, 'condescend', '/ˌkɑːndɪˈsend/', 'con (完全) + de (向下) + scend (攀登) → 屈尊从高处下来', 'v.', '屈尊；俯就；摆架子', 'GRE', 'He condescended to answer my question.', '他屈尊回答了我的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 5, 'ascent', '/əˈsent/', 'a (向) + scent (=scend 攀登) → 向上攀登的过程', 'n.', '上升；攀登；上坡路', '六级/雅思', 'The ascent to the summit took five hours.', '登顶的攀爬过程花了五个小时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 6, 'descendant', '/dɪˈsendənt/', 'descend (下降/传下来) + ant → 一代代传下来的人', 'n.', '后代；子孙', '六级/雅思', 'He is a direct descendant of the king.', '他是国王的直系后代。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 7, 'transcendent', '/trænˈsendənt/', 'transcend (超越) + ent → 超凡脱俗的', 'adj.', '超凡的；卓越的', 'GRE', 'The music had a transcendent quality.', '这段音乐具有一种超凡脱俗的特质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scend-/-scens-'), 8, 'ascendancy', '/əˈsendənsi/', 'ascend (上升) + ancy → 上升到的支配地位', 'n.', '优势；支配地位', 'GRE', 'The party gained ascendancy after the election.', '该党在选举后获得了支配地位。', 0, 0);

-- 229. -tang-/-tact-/-ting- (触摸)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tang-/-tact-/-ting-', '触摸', 'tang tact ting 触摸接触碰触明，接触切线接触清，有形接触相切在，无形接触记分明。', 229);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 1, 'contact', '/ˈkɑːntækt/', 'con (共同) + tact (触摸) → 共同接触', 'n./v.', '接触；联系', '初中/托业', 'Please contact me if you need help.', '如果需要帮助请联系我。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 2, 'tangible', '/ˈtændʒəbl/', 'tang (触摸) + ible → 能摸得到的', 'adj.', '可触摸的；实际的；有形的', '六级/雅思', 'We need tangible proof of success.', '我们需要实实在在的成功证明。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 3, 'intact', '/ɪnˈtækt/', 'in (不) + tact (接触/触碰) → 未被触碰保持完整', 'adj.', '完好无损的；未受影响的', '六级/雅思', 'The ancient vase remained intact.', '这个古老的花瓶完好无损。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 4, 'tactile', '/ˈtæktl/', 'tact (触摸) + ile → 触觉的', 'adj.', '触觉的；有触感的', 'GRE', 'Braille relies on tactile perception.', '盲文依赖触觉感知。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 5, 'tangent', '/ˈtændʒənt/', 'tang (触碰) + ent → 与曲线相切的直线', 'n./adj.', '切线；相切的', 'GRE', 'The line is tangent to the circle.', '这条线与圆相切。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 6, 'intangible', '/ɪnˈtændʒəbl/', 'in (不) + tangible (可触摸的) → 摸不到的无形的', 'adj.', '无形的；难以捉摸的', '六级/雅思', 'Trust is an intangible business asset.', '信任是一种无形的商业资产。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 7, 'contagious', '/kənˈteɪdʒəs/', 'con (共同) + tag (=tang 触碰) + ious → 接触传染的', 'adj.', '（疾病）传染性的；（情绪）有感染力的', '六级/雅思', 'Her laughter is utterly contagious.', '她的笑声极具感染力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tang-/-tact-/-ting-'), 8, 'tact', '/tækt/', 'tact (触碰得体) → 分寸得当的机智', 'n.', '机智；圆滑；得体', '六级/雅思', 'She handled the complaint with great tact.', '她非常得体地处理了这次投诉。', 0, 0);

-- 230. -test- (见证/测试)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-test-', '见证/测试', 'test 见证测试证明明，测试抗议证词清，遗嘱证明证实在，不容置疑记分明。', 230);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-test-'), 1, 'test', '/test/', 'test (见证/检验) → 测试检验', 'n./v.', '测试；检验', '初中/托业', 'Students must pass the final test.', '学生必须通过期末测试。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 2, 'testify', '/ˈtestɪfaɪ/', 'test (见证) + ify (做) → 出庭见证作证', 'v.', '作证；证实', '六级/雅思', 'The witness testified against defendant.', '证人出庭指证了被告。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 3, 'protest', '/ˈproʊtest/', 'pro (公开) + test (见证) → 公开表明立场反对', 'n./v.', '抗议；反对；声明', '四级/托业', 'Citizens staged a peaceful protest.', '市民们举行了和平抗议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 4, 'contest', '/ˈkɑːntest/', 'con (共同) + test (见证/争论) → 公开竞争争论', 'n./v.', '比赛；竞赛；争辩', '初中/托业', 'She won first place in the contest.', '她在比赛中获得了第一名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 5, 'testimony', '/ˈtestɪmoʊni/', 'testi (见证) + mony → 作证的证词', 'n.', '证词；证明', '六级/雅思', 'His testimony helped convict the suspect.', '他的证词帮助定罪了嫌疑人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 6, 'attest', '/əˈtest/', 'ad (向) + test (见证) → 公开证明属实', 'v.', '证明；证实', '六级/雅思', 'Her success attests to hard work.', '她的成功证明了努力的价值。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 7, 'testament', '/ˈtestəmənt/', 'test (见证) + ament → 作为证明的证据/遗嘱', 'n.', '证明；遗嘱', 'GRE', 'The building is a testament to history.', '这座建筑是历史的见证。', 0, 0),
((SELECT id FROM root_units WHERE root = '-test-'), 8, 'incontestable', '/ˌɪnkənˈtestəbl/', 'in (不) + contest (争辩) + able → 无法争辩的', 'adj.', '无可争辩的；确凿的', 'GRE', 'The evidence was incontestable proof.', '这些证据是无可争辩的证明。', 0, 0);

-- ========================================================
-- Batch 15: Roots 231 to 250 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部20个为全新词根）
-- ========================================================

-- 231. -vit-/-viv- (生命/活力)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vit-/-viv-', '生命/活力', 'vit viv 生命活力生动明，重要生动幸存清，复兴活泼生命力在，宜人复活记分明。', 231);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 1, 'vital', '/ˈvaɪtl/', 'vit (生命) + al → 生命攸关的', 'adj.', '至关重要的；生命的', '四级/托业', 'Clean water is vital for survival.', '清洁水源对生存至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 2, 'vivid', '/ˈvɪvɪd/', 'viv (生命/活力) + id → 栩栩如生的', 'adj.', '生动的；鲜明的', '四级/托业', 'She has vivid memories of childhood.', '她对童年有着生动鲜明的记忆。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 3, 'survive', '/sərˈvaɪv/', 'sur (超越) + viv (生命) + e → 在生死关头活下来', 'v.', '幸存；生存；渡过难关', '四级/托业', 'Few animals survive the harsh winter.', '很少有动物能熬过严酷的冬天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 4, 'revive', '/rɪˈvaɪv/', 're (重新) + viv (生命) + e → 重新赋予生机', 'v.', '恢复；苏醒；复兴', '六级/雅思', 'Fresh air helped revive her spirits.', '新鲜空气帮助她恢复了精神。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 5, 'vivacious', '/vɪˈveɪʃəs/', 'viv (活力) + acious → 充满活力的', 'adj.', '活泼的；快活的', 'GRE', 'She has a vivacious personality.', '她性格活泼开朗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 6, 'vitality', '/vaɪˈtæləti/', 'vital (有活力的) + ity → 生命力', 'n.', '活力；生命力', '六级/雅思', 'The city is full of youthful vitality.', '这座城市充满了青春活力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 7, 'convivial', '/kənˈvɪviəl/', 'con (共同) + viv (生活) + ial → 共同生活享受快乐的', 'adj.', '欢乐的；适于社交的', 'GRE', 'The party had a convivial atmosphere.', '聚会上洋溢着欢乐的气氛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vit-/-viv-'), 8, 'revival', '/rɪˈvaɪvl/', 'revive (复兴) + al → 复兴/复苏', 'n.', '复兴；复苏；恢复', '六级/雅思', 'There has been a revival of interest in jazz.', '人们对爵士乐的兴趣有所复苏。', 0, 0);

-- 232. -uni- (统一/单一)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-uni-', '统一/单一', 'uni 统一单一独一明，团结统一联盟清，独角兽重聚统一在，一致普遍记分明。', 232);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-uni-'), 1, 'unite', '/juˈnaɪt/', 'uni (单一) + te → 使合为一体', 'v.', '联合；团结；统一', '初中/托业', 'The crisis united the whole nation.', '这场危机使整个国家团结起来。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 2, 'unity', '/ˈjuːnəti/', 'uni (单一) + ty → 统一一致的状态', 'n.', '团结；统一；一致', '四级/托业', 'The team showed great unity and spirit.', '团队展现出了极大的团结精神。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 3, 'union', '/ˈjuːnjən/', 'uni (单一) + on → 联合体', 'n.', '联盟；工会；结合', '四级/托业', 'Workers formed a labor union.', '工人们成立了工会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 4, 'unicorn', '/ˈjuːnɪkɔːrn/', 'uni (单一) + corn (角) → 只有一只角的神兽', 'n.', '独角兽', '初中/托业', 'The children drew pictures of unicorns.', '孩子们画了独角兽的图画。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 5, 'reunion', '/riˈjuːniən/', 're (重新) + union (联合) → 重新聚合', 'n.', '团聚；重聚；同学会', '六级/雅思', 'They held a joyful family reunion.', '他们举行了一场欢乐的家庭团聚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 6, 'unify', '/ˈjuːnɪfaɪ/', 'uni (单一) + ify (使) → 使统一成一体', 'v.', '统一；使成一体', '六级/雅思', 'The leader tried to unify the country.', '这位领导人试图统一国家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 7, 'unanimity', '/ˌjuːnəˈnɪməti/', 'uni (单一) + animity (心灵) → 众人心灵合一', 'n.', '一致；全体同意', 'GRE', 'The committee reached unanimity quickly.', '委员会很快达成了一致意见。', 0, 0),
((SELECT id FROM root_units WHERE root = '-uni-'), 8, 'universal', '/ˌjuːnɪˈvɜːrsl/', 'uni (单一) + vers (转向) + al → 转向统一涵盖全体的', 'adj.', '普遍的；全体的；通用的', '六级/雅思', 'Music is often called a universal language.', '音乐常被称为通用的语言。', 0, 0);

-- 233. -gam- (婚姻)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gam-', '婚姻', 'gam 婚姻结合配偶明，一夫一妻多配偶清，重婚厌恶婚姻的在，配子族内婚记分明。', 233);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gam-'), 1, 'monogamy', '/məˈnɑːɡəmi/', 'mono (单一) + gam (婚姻) + y → 只与一人结婚', 'n.', '一夫一妻制', '六级/雅思', 'Monogamy is the legal norm in many countries.', '一夫一妻制是许多国家的法定规范。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 2, 'polygamy', '/pəˈlɪɡəmi/', 'poly (多) + gam (婚姻) + y → 与多人结婚', 'n.', '一夫多妻（或一妻多夫）制', '六级/雅思', 'Polygamy is illegal in most Western nations.', '在大多数西方国家，多配偶制是非法的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 3, 'bigamy', '/ˈbɪɡəmi/', 'bi (二) + gam (婚姻) + y → 同时有两次婚姻', 'n.', '重婚罪', 'GRE', 'He was charged with bigamy.', '他被指控犯有重婚罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 4, 'monogamous', '/məˈnɑːɡəməs/', 'monogamy (一夫一妻) + ous → 一夫一妻制的', 'adj.', '一夫一妻制的', '六级/雅思', 'Swans are known as monogamous birds.', '天鹅以一夫一妻制而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 5, 'polygamous', '/pəˈlɪɡəməs/', 'polygamy (多配偶) + ous → 多配偶制的', 'adj.', '一夫多妻（或一妻多夫）制的', '六级/雅思', 'Some ancient societies were polygamous.', '一些古代社会实行多配偶制。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 6, 'gamete', '/ˈɡæmiːt/', 'gam (结合/婚配) + ete → 结合繁殖的生殖细胞', 'n.', '配子；生殖细胞', 'GRE', 'A sperm is a male gamete.', '精子是一种雄性配子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 7, 'misogamy', '/mɪˈsɑːɡəmi/', 'miso (憎恶) + gamy (婚姻) → 厌恶婚姻', 'n.', '厌恶婚姻', 'GRE', 'His misogamy stemmed from a painful divorce.', '他对婚姻的厌恶源于一次痛苦的离婚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gam-'), 8, 'endogamy', '/enˈdɑːɡəmi/', 'endo (内部) + gamy (婚姻) → 只在群体内部通婚', 'n.', '族内婚；内部通婚', 'GRE', 'The custom of endogamy limited outside marriage.', '族内婚的习俗限制了与外族通婚。', 0, 0);

-- 234. -gastr- (胃)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gastr-', '胃', 'gastr 胃肠胃消化明，胃部炎症肠胃学清，美食家胃足动物在，内窥胃肠记分明。', 234);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gastr-'), 1, 'gastric', '/ˈɡæstrɪk/', 'gastr (胃) + ic → 胃的', 'adj.', '胃的', '六级/雅思', 'He suffers from gastric ulcers.', '他患有胃溃疡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 2, 'gastritis', '/ɡæˈstraɪtɪs/', 'gastr (胃) + itis (炎症) → 胃炎', 'n.', '胃炎', '六级/雅思', 'Spicy food can trigger gastritis.', '辛辣食物可能引发胃炎。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 3, 'gastronome', '/ˈɡæstrənoʊm/', 'gastro (胃) + nome (=nomy 规律/学问) → 讲究美食的人', 'n.', '美食家', 'GRE', 'The gastronome praised the chef creativity.', '这位美食家称赞了厨师的创意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 4, 'gastroenterology', '/ˌɡæstroʊˌentəˈrɑːlədʒi/', 'gastro (胃) + enter (肠) + ology (学科) → 胃肠病学', 'n.', '胃肠病学', 'GRE', 'She specializes in gastroenterology.', '她专攻胃肠病学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 5, 'gastropod', '/ˈɡæstrəpɑːd/', 'gastro (胃) + pod (足) → 腹部即足的软体动物', 'n.', '腹足类动物（如蜗牛）', 'GRE', 'Snails are a common type of gastropod.', '蜗牛是常见的腹足类动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 6, 'epigastric', '/ˌepɪˈɡæstrɪk/', 'epi (在……之上) + gastr (胃) + ic → 胃上部的', 'adj.', '上腹部的', 'GRE', 'He complained of epigastric pain.', '他抱怨上腹部疼痛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 7, 'gastrointestinal', '/ˌɡæstroʊɪnˈtestɪnl/', 'gastro (胃) + intestinal (肠的) → 胃肠的', 'adj.', '胃肠的', '六级/雅思', 'He was treated for gastrointestinal issues.', '他因胃肠道问题接受了治疗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gastr-'), 8, 'gastroscopy', '/ɡæˈstrɑːskəpi/', 'gastro (胃) + scopy (观察) → 胃内窥镜检查', 'n.', '胃镜检查', 'GRE', 'The doctor recommended a gastroscopy.', '医生建议进行胃镜检查。', 0, 0);

-- 235. -geo- (地球)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-geo-', '地球', 'geo 地球土地地理明，地理地质地心清，地缘地震波测地在，地磁地球科学记分明。', 235);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-geo-'), 1, 'geography', '/dʒiˈɑːɡrəfi/', 'geo (地球) + graphy (描述) → 描述地球的学科', 'n.', '地理学；地形', '初中/托业', 'She studies the geography of Asia.', '她研究亚洲地理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 2, 'geology', '/dʒiˈɑːlədʒi/', 'geo (地球) + logy (学科) → 研究地球的学科', 'n.', '地质学', '六级/雅思', 'He majored in geology at university.', '他在大学主修地质学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 3, 'geocentric', '/ˌdʒiːoʊˈsentrɪk/', 'geo (地球) + centric (中心的) → 以地球为中心的', 'adj.', '地心说的；以地球为中心的', 'GRE', 'The geocentric model was later disproved.', '地心说模型后来被推翻了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 4, 'geopolitics', '/ˌdʒiːoʊˈpɑːlətɪks/', 'geo (地理) + politics (政治) → 地理因素影响的政治', 'n.', '地缘政治学', '六级/雅思', 'Oil reserves shape regional geopolitics.', '石油储量塑造了地区地缘政治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 5, 'geodesic', '/ˌdʒiːoʊˈdesɪk/', 'geo (地球) + desic (分割测量) → 测量地球表面的', 'adj./n.', '测地线的；短程线', 'GRE', 'The dome has a geodesic structure.', '这座穹顶采用测地线结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 6, 'geostationary', '/ˌdʒiːoʊˈsteɪʃəneri/', 'geo (地球) + stationary (静止的) → 相对地球静止的', 'adj.', '（卫星）地球静止轨道的', 'GRE', 'The satellite orbits in a geostationary position.', '该卫星在地球静止轨道上运行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 7, 'geomagnetic', '/ˌdʒiːoʊmæɡˈnetɪk/', 'geo (地球) + magnetic (磁的) → 地球磁场的', 'adj.', '地磁的', 'GRE', 'A geomagnetic storm disrupted satellites.', '一场地磁风暴扰乱了卫星运行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-geo-'), 8, 'geoscience', '/ˈdʒiːoʊsaɪəns/', 'geo (地球) + science (科学) → 研究地球的综合科学', 'n.', '地球科学', 'GRE', 'Geoscience includes geology and oceanography.', '地球科学包括地质学和海洋学。', 0, 0);

-- 236. -hydr- (水)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hydr-', '水', 'hydr 水液体水分明，补水脱水水力清，氢气疏水发电在，水培脱水记分明。', 236);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hydr-'), 1, 'hydrate', '/ˈhaɪdreɪt/', 'hydr (水) + ate → 补充水分', 'v.', '使补水；使水合', '六级/雅思', 'Drink water to stay hydrated.', '多喝水保持水分充足。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 2, 'dehydrate', '/diːˈhaɪdreɪt/', 'de (去除) + hydr (水) + ate → 使脱去水分', 'v.', '使脱水', '六级/雅思', 'Long exercise can dehydrate the body.', '长时间运动会使身体脱水。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 3, 'hydraulic', '/haɪˈdrɔːlɪk/', 'hydr (水) + aulic (管道) → 利用水或液体压力的', 'adj.', '液压的；水力的', '六级/雅思', 'The machine uses a hydraulic lift.', '这台机器使用液压升降装置。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 4, 'hydrogen', '/ˈhaɪdrədʒən/', 'hydr (水) + gen (产生) → 能产生水的气体', 'n.', '氢；氢气', '六级/雅思', 'Hydrogen is the lightest element.', '氢是最轻的元素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 5, 'hydrophobic', '/ˌhaɪdrəˈfoʊbɪk/', 'hydro (水) + phob (怕) + ic → 排斥水的', 'adj.', '疏水的；惧水的', 'GRE', 'This fabric has a hydrophobic coating.', '这种织物带有疏水涂层。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 6, 'hydroelectric', '/ˌhaɪdroʊɪˈlektrɪk/', 'hydro (水) + electric (电的) → 利用水力发电的', 'adj.', '水力发电的', '六级/雅思', 'The dam generates hydroelectric power.', '这座大坝产生水力发电。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 7, 'hydroponics', '/ˌhaɪdrəˈpɑːnɪks/', 'hydro (水) + ponics (劳作/种植) → 用水栽培植物的技术', 'n.', '水培法', 'GRE', 'Hydroponics allows farming without soil.', '水培法可以不用土壤种植作物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hydr-'), 8, 'dehydration', '/ˌdiːhaɪˈdreɪʃn/', 'dehydrate (脱水) + ion → 脱水状态', 'n.', '脱水', '六级/雅思', 'Severe dehydration requires medical care.', '严重脱水需要医疗救治。', 0, 0);

-- 237. -hetero- (不同)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hetero-', '不同', 'hetero 不同各异差异明，异质异性叛逆清，异质性不同名在，异色异养记分明。', 237);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hetero-'), 1, 'heterogeneous', '/ˌhetərəˈdʒiːniəs/', 'hetero (不同) + gen (种类) + ous → 由不同种类组成的', 'adj.', '异质的；由不同成分组成的', '六级/雅思', 'The class has a heterogeneous mix of students.', '这个班级由背景各异的学生组成。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 2, 'heterosexual', '/ˌhetəroʊˈsekʃuəl/', 'hetero (不同) + sexual (性的) → 对异性产生吸引的', 'adj./n.', '异性恋的；异性恋者', '六级/雅思', 'The survey included heterosexual couples.', '这项调查包括了异性恋夫妻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 3, 'heterodox', '/ˈhetərədɑːks/', 'hetero (不同) + dox (观点/信仰) → 与正统不同的观点', 'adj.', '非正统的；异端的', 'GRE', 'His heterodox views challenged tradition.', '他非正统的观点挑战了传统。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 4, 'heterogeneity', '/ˌhetərədʒəˈniːəti/', 'heterogeneous (异质的) + ity → 异质性', 'n.', '异质性；多样性', 'GRE', 'The region shows great cultural heterogeneity.', '该地区展现出极大的文化多样性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 5, 'heteronym', '/ˈhetərənɪm/', 'hetero (不同) + onym (名字) → 拼写相同读音不同的词', 'n.', '异音同形词', 'GRE', '"Lead" is a classic English heteronym.', '"Lead"是一个典型的英语异音同形词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 6, 'heterochromatic', '/ˌhetəroʊkroʊˈmætɪk/', 'hetero (不同) + chrom (颜色) + atic → 颜色不同的', 'adj.', '异色的；多色的', 'GRE', 'The cat has heterochromatic eyes.', '这只猫有异色双眼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 7, 'heterotrophic', '/ˌhetəroʊˈtrɑːfɪk/', 'hetero (不同) + troph (营养) + ic → 依赖不同来源获取营养的', 'adj.', '异养的', 'GRE', 'Animals are heterotrophic organisms.', '动物是异养生物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hetero-'), 8, 'heterosexuality', '/ˌhetəroʊˌsekʃuˈæləti/', 'heterosexual (异性恋的) + ity → 异性恋倾向', 'n.', '异性恋', 'GRE', 'The study examined attitudes toward heterosexuality.', '该研究考察了对异性恋的态度。', 0, 0);

-- 238. -homo- (相同)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-homo-', '相同', 'homo 相同同一同类明，同质均质同性清，同形异义同名在，同源同性恋记分明。', 238);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-homo-'), 1, 'homogeneous', '/ˌhoʊməˈdʒiːniəs/', 'homo (相同) + gen (种类) + ous → 由相同成分组成的', 'adj.', '同质的；由同类组成的', '六级/雅思', 'The population is remarkably homogeneous.', '人口结构非常同质化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 2, 'homogenize', '/həˈmɑːdʒənaɪz/', 'homogeneous (同质的) + ize → 使均质化', 'v.', '使均质化；使一致', '六级/雅思', 'The process homogenizes milk fat content.', '该过程使牛奶脂肪含量均质化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 3, 'homosexual', '/ˌhoʊməˈsekʃuəl/', 'homo (相同) + sexual (性的) → 对同性产生吸引的', 'adj./n.', '同性恋的；同性恋者', '六级/雅思', 'Attitudes toward homosexual couples have changed.', '人们对同性恋伴侣的态度已经改变。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 4, 'homograph', '/ˈhɑːməɡræf/', 'homo (相同) + graph (写) → 拼写相同的词', 'n.', '同形异义词', 'GRE', '"Tear" (rip) and "tear" (cry) are homographs.', '"Tear"（撕裂）和"tear"（眼泪）是同形异义词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 5, 'homonymous', '/həˈmɑːnɪməs/', 'homo (相同) + onym (名字) + ous → 名字相同的', 'adj.', '同名的；同音异义的', 'GRE', 'The two rivers share a homonymous name.', '这两条河流有着相同的名字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 6, 'homogeneity', '/ˌhoʊmədʒəˈniːəti/', 'homogeneous (同质的) + ity → 同质性', 'n.', '同质性；一致性', 'GRE', 'Critics question the homogeneity of the jury.', '评论人士质疑陪审团的同质性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 7, 'homophonic', '/ˌhɑːməˈfɑːnɪk/', 'homo (相同) + phon (声音) + ic → 声音相同的', 'adj.', '同音的', 'GRE', 'The piece has a simple homophonic texture.', '这段音乐有着简单的同音结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-homo-'), 8, 'homoerotic', '/ˌhoʊmoʊɪˈrɑːtɪk/', 'homo (相同) + erotic (情欲的) → 同性情欲的', 'adj.', '同性恋情欲的', 'GRE', 'The painting has homoerotic undertones.', '这幅画带有同性情欲的潜台词。', 0, 0);

-- 239. -iso- (相等)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-iso-', '相等', 'iso 相等同等均匀明，同位素等距同性清，等腰等张同步在，同分异构等时记分明。', 239);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-iso-'), 1, 'isotope', '/ˈaɪsətoʊp/', 'iso (相等) + tope (位置) → 原子序数相等但质量不同的变体', 'n.', '同位素', '六级/雅思', 'Carbon-14 is a radioactive isotope.', '碳-14是一种放射性同位素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 2, 'isometric', '/ˌaɪsəˈmetrɪk/', 'iso (相等) + metric (测量的) → 各维度相等的', 'adj.', '等长的；等距的', 'GRE', 'She does isometric exercises daily.', '她每天做等长收缩锻炼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 3, 'isosceles', '/aɪˈsɑːsəliːz/', 'iso (相等) + sceles (腿) → 两条边长相等的三角形', 'adj.', '等腰的', '四级/托业', 'Draw an isosceles triangle on the paper.', '在纸上画一个等腰三角形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 4, 'isobar', '/ˈaɪsəbɑːr/', 'iso (相等) + bar (气压) → 气压相等的连线', 'n.', '等压线', 'GRE', 'Weather maps show isobars to indicate pressure.', '天气图用等压线来表示气压。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 5, 'isotonic', '/ˌaɪsəˈtɑːnɪk/', 'iso (相等) + tonic (张力) → 渗透压相等的', 'adj.', '等渗的；等张的', 'GRE', 'Athletes drink isotonic sports drinks.', '运动员饮用等渗运动饮料。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 6, 'isomorphic', '/ˌaɪsəˈmɔːrfɪk/', 'iso (相等) + morph (形状) + ic → 结构形态相同的', 'adj.', '同构的；形态相同的', 'GRE', 'The two systems are mathematically isomorphic.', '这两个系统在数学上是同构的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 7, 'isochronous', '/aɪˈsɑːkrənəs/', 'iso (相等) + chron (时间) + ous → 时间间隔相等的', 'adj.', '等时的', 'GRE', 'The pendulum swings in isochronous intervals.', '钟摆以等时的间隔摆动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-iso-'), 8, 'isomer', '/ˈaɪsəmər/', 'iso (相等) + mer (部分/组成) → 组成相同结构不同的分子', 'n.', '同分异构体', 'GRE', 'Glucose and fructose are structural isomers.', '葡萄糖和果糖是结构异构体。', 0, 0);

-- 240. -macro- (巨大)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-macro-', '巨大', 'macro 巨大宏观大规模明，宏观经济宏观宇宙清，宏观可见天然食物在，宏观演化记分明。', 240);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-macro-'), 1, 'macroeconomics', '/ˌmækroʊˌekəˈnɑːmɪks/', 'macro (巨大) + economics (经济学) → 宏观整体经济学', 'n.', '宏观经济学', '六级/雅思', 'Macroeconomics studies national economic trends.', '宏观经济学研究国家经济趋势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 2, 'macrocosm', '/ˈmækrəkɑːzəm/', 'macro (巨大) + cosm (宇宙) → 宏观宇宙整体', 'n.', '宏观世界；宇宙整体', 'GRE', 'A cell mirrors patterns in the larger macrocosm.', '细胞反映了更大宏观世界中的模式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 3, 'macroscopic', '/ˌmækrəˈskɑːpɪk/', 'macro (巨大) + scopic (观察的) → 肉眼可见的大尺度的', 'adj.', '宏观的；肉眼可见的', 'GRE', 'The change is visible at a macroscopic level.', '这种变化在宏观层面上是可见的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 4, 'macrobiotic', '/ˌmækroʊbaɪˈɑːtɪk/', 'macro (巨大/长久) + bio (生命) + tic → 追求长寿的天然饮食', 'adj.', '长寿饮食法的；天然食物的', 'GRE', 'She follows a strict macrobiotic diet.', '她严格遵循长寿天然饮食法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 5, 'macrophage', '/ˈmækrəfeɪdʒ/', 'macro (大) + phage (吞食者) → 吞噬大量异物的细胞', 'n.', '巨噬细胞', 'GRE', 'Macrophages help fight bacterial infections.', '巨噬细胞有助于对抗细菌感染。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 6, 'macroevolution', '/ˌmækroʊˌevəˈluːʃn/', 'macro (巨大) + evolution (演化) → 大尺度的生物演化', 'n.', '宏观进化', 'GRE', 'Macroevolution occurs over long time spans.', '宏观进化发生在漫长的时间跨度中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 7, 'macroclimate', '/ˈmækroʊklaɪmət/', 'macro (巨大) + climate (气候) → 大范围区域气候', 'n.', '大气候；宏观气候', 'GRE', 'Mountain ranges influence regional macroclimate.', '山脉影响着区域宏观气候。', 0, 0),
((SELECT id FROM root_units WHERE root = '-macro-'), 8, 'macrostructure', '/ˈmækroʊstrʌktʃər/', 'macro (巨大) + structure (结构) → 大尺度的整体结构', 'n.', '宏观结构', 'GRE', 'Engineers analyzed the macrostructure of the bridge.', '工程师分析了这座桥的宏观结构。', 0, 0);

-- 241. -micro- (微小)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-micro-', '微小', 'micro 微小微观细小明，显微镜微生物微波清，微型微芯片微观在，微气候微生物学记分明。', 241);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-micro-'), 1, 'microscope', '/ˈmaɪkrəskoʊp/', 'micro (微小) + scope (观察工具) → 观察微小物体的工具', 'n.', '显微镜', '初中/托业', 'Students examined cells under a microscope.', '学生们用显微镜观察细胞。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 2, 'microbe', '/ˈmaɪkroʊb/', 'micro (微小) + be (=bio 生命) → 微小的生命体', 'n.', '微生物；细菌', '六级/雅思', 'Microbes can cause infectious diseases.', '微生物可能引发传染病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 3, 'microwave', '/ˈmaɪkroʊweɪv/', 'micro (微小) + wave (波) → 微波加热的炉具', 'n./v.', '微波炉；用微波加热', '初中/托业', 'Heat the soup in the microwave.', '用微波炉加热汤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 4, 'microorganism', '/ˌmaɪkroʊˈɔːrɡənɪzəm/', 'micro (微小) + organism (生物体) → 微小的生物体', 'n.', '微生物', '六级/雅思', 'Yogurt contains beneficial microorganisms.', '酸奶含有有益的微生物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 5, 'microchip', '/ˈmaɪkroʊtʃɪp/', 'micro (微小) + chip (芯片) → 微型集成电路', 'n.', '微芯片', '六级/雅思', 'Modern devices rely on tiny microchips.', '现代设备依赖微小的芯片。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 6, 'microcosm', '/ˈmaɪkrəkɑːzəm/', 'micro (微小) + cosm (宇宙) → 缩小版的世界', 'n.', '缩影；小世界', 'GRE', 'The village is a microcosm of society.', '这个村庄是社会的一个缩影。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 7, 'microclimate', '/ˈmaɪkrəklaɪmət/', 'micro (微小) + climate (气候) → 局部小范围气候', 'n.', '小气候；微气候', 'GRE', 'The valley has its own unique microclimate.', '这个山谷有着独特的微气候。', 0, 0),
((SELECT id FROM root_units WHERE root = '-micro-'), 8, 'microbiology', '/ˌmaɪkroʊbaɪˈɑːlədʒi/', 'micro (微小) + biology (生物学) → 研究微生物的学科', 'n.', '微生物学', '六级/雅思', 'She earned a degree in microbiology.', '她获得了微生物学学位。', 0, 0);

-- 242. -mono- (单一)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mono-', '单一', 'mono 单一单调独自明，独白垄断单调清，单色单片眼镜单轨在，单调独石柱记分明。', 242);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mono-'), 1, 'monologue', '/ˈmɑːnəlɔːɡ/', 'mono (单一) + logue (说话) → 一人独自说的话', 'n.', '独白；长篇独白', '六级/雅思', 'The actor delivered a powerful monologue.', '这位演员发表了一段有力的独白。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 2, 'monopoly', '/məˈnɑːpəli/', 'mono (单一) + poly (销售) → 独家垄断销售', 'n.', '垄断；专卖', '六级/雅思', 'The company has a monopoly on local gas.', '这家公司垄断了当地的天然气供应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 3, 'monotone', '/ˈmɑːnətoʊn/', 'mono (单一) + tone (声调) → 单一不变的声调', 'n./adj.', '单调的声音；单调的', '六级/雅思', 'He spoke in a flat monotone voice.', '他用平淡单调的声音说话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 4, 'monotonous', '/məˈnɑːtənəs/', 'mono (单一) + ton (声调) + ous → 一成不变单调乏味的', 'adj.', '单调的；乏味的', '六级/雅思', 'Working the assembly line felt monotonous.', '在流水线上工作感觉很单调。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 5, 'monochrome', '/ˈmɑːnəkroʊm/', 'mono (单一) + chrome (颜色) → 单一颜色的', 'adj./n.', '单色的；黑白的', 'GRE', 'The film was shot in monochrome.', '这部电影是用单色拍摄的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 6, 'monolith', '/ˈmɑːnəlɪθ/', 'mono (单一) + lith (石头) → 一整块独立的巨石', 'n.', '独石柱；巨大坚固的整体', 'GRE', 'The ancient monolith stood in the desert.', '这块古老的独石柱矗立在沙漠中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 7, 'monocle', '/ˈmɑːnəkl/', 'mono (单一) + cle (小物件) → 只戴一只眼的眼镜', 'n.', '单片眼镜', 'GRE', 'The old gentleman wore a monocle.', '这位老绅士戴着单片眼镜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mono-'), 8, 'monorail', '/ˈmɑːnəreɪl/', 'mono (单一) + rail (轨道) → 单根轨道的列车', 'n.', '单轨铁路', '六级/托业', 'Tourists rode the monorail around the park.', '游客乘坐单轨列车游览了公园。', 0, 0);

-- 243. -multi- (多)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-multi-', '多', 'multi 多多种多样明，多倍众多多媒体清，跨国多元多语言在，多面多功能记分明。', 243);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-multi-'), 1, 'multiple', '/ˈmʌltɪpl/', 'multi (多) + ple (折叠/倍数) → 多个的', 'adj./n.', '多个的；倍数', '初中/托业', 'She speaks multiple languages fluently.', '她能流利地说多种语言。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 2, 'multiply', '/ˈmʌltɪplaɪ/', 'multi (多) + ply (折叠) → 增加成多倍', 'v.', '乘；增加；繁殖', '初中/托业', 'Multiply six by seven to get forty-two.', '六乘以七等于四十二。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 3, 'multitude', '/ˈmʌltɪtuːd/', 'multi (多) + tude → 大量众多', 'n.', '大量；众多；群众', '六级/雅思', 'A multitude of people gathered outside.', '大量的人群聚集在外面。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 4, 'multimedia', '/ˌmʌltiˈmiːdiə/', 'multi (多) + media (媒介) → 多种媒介的组合', 'n./adj.', '多媒体；多媒体的', '六级/雅思', 'The museum offers a multimedia exhibit.', '博物馆提供多媒体展览。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 5, 'multinational', '/ˌmʌltiˈnæʃnəl/', 'multi (多) + national (国家的) → 跨多个国家的', 'adj./n.', '跨国的；跨国公司', '六级/雅思', 'He works for a multinational corporation.', '他在一家跨国公司工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 6, 'multicultural', '/ˌmʌltiˈkʌltʃərəl/', 'multi (多) + cultural (文化的) → 包含多种文化的', 'adj.', '多元文化的', '六级/雅思', 'New York is a diverse multicultural city.', '纽约是一座多元文化的城市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 7, 'multilingual', '/ˌmʌltiˈlɪŋɡwəl/', 'multi (多) + lingual (语言的) → 掌握多种语言的', 'adj.', '多语言的', '六级/雅思', 'The company hired multilingual staff.', '公司雇用了掌握多种语言的员工。', 0, 0),
((SELECT id FROM root_units WHERE root = '-multi-'), 8, 'multifaceted', '/ˌmʌltiˈfæsɪtɪd/', 'multi (多) + faceted (有切面的) → 有多个方面的', 'adj.', '多方面的；多层面的', 'GRE', 'The issue is complex and multifaceted.', '这个问题复杂且涉及多个方面。', 0, 0);

-- 244. -omni- (全部)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-omni-', '全部', 'omni 全部一切全能明，全能全知无所不在清，公共汽车全方位全知在，无所不能全创记分明。', 244);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-omni-'), 1, 'omnipotent', '/ɑːmˈnɪpətənt/', 'omni (全部) + potent (力量) → 拥有全部力量的', 'adj.', '全能的；无所不能的', 'GRE', 'Ancient kings claimed to be omnipotent.', '古代国王声称自己无所不能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 2, 'omniscient', '/ɑːmˈnɪʃənt/', 'omni (全部) + sci (知道) + ent → 全知全晓的', 'adj.', '全知的；无所不知的', 'GRE', 'The novel uses an omniscient narrator.', '这部小说使用了全知视角的叙述者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 3, 'omnipresent', '/ˌɑːmnɪˈpreznt/', 'omni (全部) + present (存在的) → 处处都存在的', 'adj.', '无所不在的', 'GRE', 'Smartphones have become omnipresent today.', '智能手机如今已无处不在。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 4, 'omnibus', '/ˈɑːmnɪbəs/', 'omni (全部) + bus (车) → 为所有人服务的公共汽车', 'n./adj.', '公共汽车（古）；综合性的', 'GRE', 'The library published an omnibus edition.', '图书馆出版了一本综合版合集。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 5, 'omnidirectional', '/ˌɑːmnɪdəˈrekʃənl/', 'omni (全部) + directional (方向的) → 向所有方向的', 'adj.', '全向的；全方位的', 'GRE', 'The microphone has omnidirectional pickup.', '这款麦克风具有全向拾音功能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 6, 'omniscience', '/ɑːmˈnɪʃəns/', 'omniscient (全知的) + ce → 全知的状态', 'n.', '全知；无所不知', 'GRE', 'The author questions divine omniscience.', '作者质疑神的全知全能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 7, 'omnipotence', '/ɑːmˈnɪpətəns/', 'omnipotent (全能的) + ce → 全能的状态', 'n.', '全能；无限权力', 'GRE', 'The myth symbolizes the god omnipotence.', '这个神话象征着神的全能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omni-'), 8, 'omnificent', '/ɑːmˈnɪfɪsnt/', 'omni (全部) + fic (做) + ent → 创造一切的', 'adj.', '创造万物的；全创的', 'GRE', 'Poets described nature as omnificent force.', '诗人将自然描述为创造万物的力量。', 0, 0);

-- 245. -pseudo- (虚假)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pseudo-', '虚假', 'pseudo 虚假伪装假冒明，伪科学伪知识分子清，伪足伪造的在，伪经典伪历史记分明。', 245);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pseudo-'), 1, 'pseudoscience', '/ˌsuːdoʊˈsaɪəns/', 'pseudo (虚假) + science (科学) → 假冒科学的理论', 'n.', '伪科学', 'GRE', 'Astrology is often labeled a pseudoscience.', '占星术常被称为伪科学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 2, 'pseudointellectual', '/ˌsuːdoʊˌɪntəˈlektʃuəl/', 'pseudo (虚假) + intellectual (知识分子) → 假装博学的人', 'n./adj.', '假知识分子；假装博学的', 'GRE', 'He dismissed the critic as pseudointellectual.', '他把那位评论家斥为假装博学之人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 3, 'pseudomorph', '/ˈsuːdoʊmɔːrf/', 'pseudo (虚假) + morph (形状) → 保留外形但成分改变的矿物', 'n.', '假晶（矿物学）', 'GRE', 'The museum displayed a rare pseudomorph.', '博物馆展出了一块稀有的假晶矿物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 4, 'pseudopod', '/ˈsuːdəpɑːd/', 'pseudo (虚假) + pod (足) → 变形虫伸出的假足', 'n.', '伪足（生物学）', 'GRE', 'An amoeba moves using a pseudopod.', '变形虫利用伪足移动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 5, 'pseudonymous', '/suːˈdɑːnɪməs/', 'pseudo (虚假) + nym (名字) + ous → 使用假名的', 'adj.', '使用化名的；匿名的', 'GRE', 'The novel was published pseudonymously.', '这部小说以化名发表。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 6, 'pseudoscientific', '/ˌsuːdoʊˌsaɪənˈtɪfɪk/', 'pseudoscience (伪科学) + ic → 伪科学的', 'adj.', '伪科学的', 'GRE', 'The claim was based on pseudoscientific data.', '这一说法基于伪科学的数据。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 7, 'pseudoclassical', '/ˌsuːdoʊˈklæsɪkl/', 'pseudo (虚假) + classical (古典的) → 模仿古典但不真实的', 'adj.', '伪古典主义的', 'GRE', 'The building has a pseudoclassical facade.', '这座建筑有着伪古典主义的外观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pseudo-'), 8, 'pseudohistorical', '/ˌsuːdoʊhɪˈstɔːrɪkl/', 'pseudo (虚假) + historical (历史的) → 假冒历史真实的', 'adj.', '伪历史的', 'GRE', 'The film mixes fact with pseudohistorical myth.', '这部电影将事实与伪历史神话混合在一起。', 0, 0);

-- 246. -scop- (看/观察)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-scop-', '看/观察', 'scop 看观察视野明，望远镜潜望镜听诊器清，万花筒星座陀螺仪在，内窥范围记分明。', 246);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-scop-'), 1, 'telescope', '/ˈtelɪskoʊp/', 'tele (远) + scop (看) + e → 看远方的工具', 'n.', '望远镜', '初中/托业', 'She studied stars through a telescope.', '她用望远镜观察星星。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 2, 'periscope', '/ˈperɪskoʊp/', 'peri (周围) + scop (看) + e → 环顾周围的观察镜', 'n.', '潜望镜', '六级/雅思', 'The submarine crew used a periscope.', '潜艇船员使用了潜望镜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 3, 'stethoscope', '/ˈsteθəskoʊp/', 'stetho (胸部) + scop (看/听) + e → 检查胸部声音的工具', 'n.', '听诊器', '六级/雅思', 'The doctor listened with a stethoscope.', '医生用听诊器听诊。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 4, 'kaleidoscope', '/kəˈlaɪdəskoʊp/', 'kaleido (美丽图案) + scop (看) + e → 看美丽变幻图案的玩具', 'n.', '万花筒', 'GRE', 'The sunset was a kaleidoscope of colors.', '日落呈现出万花筒般的色彩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 5, 'horoscope', '/ˈhɔːrəskoʊp/', 'horo (时辰) + scop (观察) + e → 观察出生时辰推算的星象', 'n.', '占星预测；星座运势', '六级/托业', 'She reads her horoscope every morning.', '她每天早上都看自己的星座运势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 6, 'gyroscope', '/ˈdʒaɪrəskoʊp/', 'gyro (旋转) + scop (观察) + e → 观察旋转运动的装置', 'n.', '陀螺仪', 'GRE', 'Smartphones contain a tiny gyroscope.', '智能手机内置有微小的陀螺仪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 7, 'endoscope', '/ˈendəskoʊp/', 'endo (内部) + scop (看) + e → 观察体内的医疗器械', 'n.', '内窥镜', 'GRE', 'Doctors used an endoscope for the exam.', '医生使用内窥镜进行了检查。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scop-'), 8, 'scope', '/skoʊp/', 'scop (看/观察) + e → 观察的范围', 'n.', '范围；视野；瞄准镜', '四级/托业', 'This is beyond the scope of our study.', '这超出了我们研究的范围。', 0, 0);

-- 247. -tele- (远)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tele-', '远', 'tele 远远方远程明，电话电视远程办公清，电视会议远程广播在，遥测传送记分明。', 247);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tele-'), 1, 'telephone', '/ˈtelɪfoʊn/', 'tele (远) + phone (声音) → 传送远方声音的设备', 'n.', '电话', '初中/托业', 'Please answer the telephone.', '请接电话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 2, 'television', '/ˈtelɪvɪʒn/', 'tele (远) + vision (视觉) → 远距离传送影像的设备', 'n.', '电视', '初中/托业', 'They watched the news on television.', '他们在电视上看了新闻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 3, 'telecommute', '/ˌtelɪkəˈmjuːt/', 'tele (远) + commute (通勤) → 远程办公不必通勤', 'v.', '远程办公', '六级/雅思', 'Many employees now telecommute from home.', '许多员工现在在家远程办公。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 4, 'teleconference', '/ˈtelikɑːnfərəns/', 'tele (远) + conference (会议) → 远距离进行的会议', 'n.', '电话（视频）会议', '六级/雅思', 'The teams held a teleconference across time zones.', '各团队跨时区召开了远程会议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 5, 'telecast', '/ˈtelɪkæst/', 'tele (远) + cast (播送) → 远距离播送节目', 'n./v.', '电视广播；电视播送', 'GRE', 'The event was broadcast as a live telecast.', '该活动以电视直播的形式播出。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 6, 'telemetry', '/təˈlemətri/', 'tele (远) + metry (测量) → 远程传输测量数据', 'n.', '遥测技术', 'GRE', 'Engineers monitored telemetry from the rocket.', '工程师监测了来自火箭的遥测数据。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 7, 'teleport', '/ˈtelɪpɔːrt/', 'tele (远) + port (运送) → 瞬间运送到远方', 'v.', '瞬间移动；远距传输', 'GRE', 'The story imagines a machine that can teleport.', '这个故事设想了一台能瞬间移动物体的机器。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tele-'), 8, 'telethon', '/ˈteləθɑːn/', 'tele (远/电视) + thon (马拉松) → 长时间电视募捐节目', 'n.', '电视筹款马拉松节目', 'GRE', 'The charity telethon raised millions of dollars.', '这场慈善电视筹款节目筹集了数百万美元。', 0, 0);

-- 248. -meter-/-metr- (测量)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-meter-/-metr-', '测量', 'meter metr 测量计量测定明，米千米周长直径清，对称参数几何在，公制几何记分明。', 248);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 1, 'meter', '/ˈmiːtər/', 'meter (测量单位) → 米', 'n.', '米；计量器', '初中/托业', 'The room is five meters wide.', '这个房间宽五米。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 2, 'kilometer', '/kɪˈlɑːmɪtər/', 'kilo (千) + meter (米) → 一千米', 'n.', '千米；公里', '初中/托业', 'The city is ten kilometers away.', '这座城市在十公里之外。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 3, 'perimeter', '/pəˈrɪmɪtər/', 'peri (周围) + meter (测量) → 测量周边的长度', 'n.', '周长；周界', '六级/雅思', 'Guards patrolled the perimeter of the base.', '警卫沿着基地的周界巡逻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 4, 'diameter', '/daɪˈæmɪtər/', 'dia (穿过) + meter (测量) → 穿过中心的测量长度', 'n.', '直径', '四级/托业', 'The circle has a diameter of ten centimeters.', '这个圆的直径为十厘米。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 5, 'symmetry', '/ˈsɪmətri/', 'sym (共同) + metr (测量) + y → 两边测量对等', 'n.', '对称；匀称', '六级/雅思', 'The building has perfect symmetry.', '这座建筑拥有完美的对称性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 6, 'parameter', '/pəˈræmɪtər/', 'para (在旁边) + meter (测量) → 界定范围的测量标准', 'n.', '参数；界限', '六级/雅思', 'Set the parameters for the experiment.', '为实验设定参数。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 7, 'metric', '/ˈmetrɪk/', 'metr (测量) + ic → 公制的测量系统', 'adj./n.', '公制的；度量标准', '六级/雅思', 'Most countries use the metric system.', '大多数国家使用公制系统。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meter-/-metr-'), 8, 'geometry', '/dʒiˈɑːmətri/', 'geo (土地) + metry (测量) → 测量土地形状的学科', 'n.', '几何学', '四级/托业', 'She excels at geometry in school.', '她在学校的几何学上表现出色。', 0, 0);

-- 249. -cosm- (宇宙/秩序)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cosm-', '宇宙/秩序', 'cosm 宇宙秩序万物明，宇宙宇宙的世界性清，宇航员起源化妆品在，美容宇宙学记分明。', 249);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cosm-'), 1, 'cosmos', '/ˈkɑːzmoʊs/', 'cosm (宇宙) + os → 整个有秩序的宇宙', 'n.', '宇宙；天地万物', '六级/雅思', 'The cosmos contains billions of galaxies.', '宇宙中包含数十亿个星系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 2, 'cosmic', '/ˈkɑːzmɪk/', 'cosm (宇宙) + ic → 宇宙的', 'adj.', '宇宙的；浩瀚的', '六级/雅思', 'Scientists detected cosmic radiation.', '科学家探测到了宇宙辐射。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 3, 'cosmopolitan', '/ˌkɑːzməˈpɑːlɪtən/', 'cosmo (宇宙/世界) + politan (城市的) → 具有世界性视野的', 'adj./n.', '世界性的；见多识广的人', '六级/雅思', 'New York is a cosmopolitan city.', '纽约是一座国际化大都市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 4, 'cosmology', '/kɑːzˈmɑːlədʒi/', 'cosm (宇宙) + ology (学科) → 研究宇宙起源结构的学科', 'n.', '宇宙学', 'GRE', 'Cosmology explores the origins of the universe.', '宇宙学探索宇宙的起源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 5, 'cosmonaut', '/ˈkɑːzmənɔːt/', 'cosmo (宇宙) + naut (航行者) → 宇宙航行员', 'n.', '宇航员（俄式用语）', '六级/雅思', 'The cosmonaut returned safely from orbit.', '这位宇航员安全地从轨道返回。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 6, 'cosmogony', '/kɑːzˈmɑːɡəni/', 'cosmo (宇宙) + gony (起源) → 宇宙起源理论', 'n.', '宇宙起源论', 'GRE', 'Ancient myths offer varied cosmogonies.', '古代神话提供了各种各样的宇宙起源论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 7, 'cosmetic', '/kɑːzˈmetɪk/', 'cosm (秩序/装饰) + etic → 使外表井然有序美观的', 'adj./n.', '化妆用的；表面的；化妆品', '六级/雅思', 'The change was merely cosmetic, not structural.', '这个改变只是表面的，并非结构性的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cosm-'), 8, 'cosmetology', '/ˌkɑːzməˈtɑːlədʒi/', 'cosmetic (化妆的) + ology (学科) → 美容美发学科', 'n.', '美容学', 'GRE', 'She studied cosmetology at a trade school.', '她在一所职业学校学习了美容学。', 0, 0);

-- 250. -crat-/-cracy- (统治)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-crat-/-cracy-', '统治', 'crat cracy 统治政体权力明，官僚贵族独裁清，寡头精英官僚主义在，独裁者贵族记分明。', 250);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 1, 'bureaucracy', '/bjʊˈrɑːkrəsi/', 'bureau (办公室) + cracy (统治) → 层级办公机构统治', 'n.', '官僚体制；官僚机构', '六级/雅思', 'Dealing with the bureaucracy took weeks.', '处理官僚机构的事务花了数周时间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 2, 'aristocracy', '/ˌærɪˈstɑːkrəsi/', 'aristo (最优秀) + cracy (统治) → 最优秀阶层的统治', 'n.', '贵族阶层；贵族政治', '六级/雅思', 'The novel depicts the old aristocracy.', '这部小说描绘了旧贵族阶层。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 3, 'autocracy', '/ɔːˈtɑːkrəsi/', 'auto (自己) + cracy (统治) → 独自一人统治', 'n.', '独裁统治；专制政体', 'GRE', 'The country slipped into autocracy.', '这个国家陷入了独裁统治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 4, 'plutocracy', '/pluːˈtɑːkrəsi/', 'pluto (财富) + cracy (统治) → 富人统治的政体', 'n.', '富豪统治；财阀政治', 'GRE', 'Critics call the system a plutocracy.', '评论人士称这个体制为财阀统治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 5, 'meritocracy', '/ˌmerɪˈtɑːkrəsi/', 'merit (功绩) + cracy (统治) → 按能力功绩分配权力', 'n.', '精英管理体制；任人唯贤', 'GRE', 'The company prides itself on meritocracy.', '这家公司以其精英管理体制为豪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 6, 'bureaucrat', '/ˈbjʊrəkræt/', 'bureau (办公室) + crat (统治者) → 官僚机构中的官员', 'n.', '官僚；官员', '六级/雅思', 'The bureaucrat approved the new permit.', '这位官员批准了新的许可证。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 7, 'autocrat', '/ˈɔːtəkræt/', 'auto (自己) + crat (统治者) → 独揽大权的统治者', 'n.', '独裁者；专制统治者', 'GRE', 'The autocrat ruled with an iron fist.', '这位独裁者以铁腕统治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crat-/-cracy-'), 8, 'aristocrat', '/əˈrɪstəkræt/', 'aristo (最优秀) + crat (统治者) → 贵族统治阶层的人', 'n.', '贵族', '六级/雅思', 'The aristocrat inherited a vast estate.', '这位贵族继承了一大片庄园。', 0, 0);

-- ========================================================
-- Batch 16: Roots 251 to 280 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根）
-- ========================================================

-- 251. -pedo-/-paed- (儿童)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pedo-/-paed-', '儿童', 'pedo paed 儿童孩童幼教明，儿科教育学究清，百科全书学究的在，儿科学教学法记分明。', 251);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 1, 'pediatrician', '/ˌpiːdiəˈtrɪʃn/', 'pedo (儿童) + iatr (医治) + ician → 专治儿童的医生', 'n.', '儿科医生', '六级/雅思', 'Take the baby to see the pediatrician.', '带婴儿去看儿科医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 2, 'pediatric', '/ˌpiːdiˈætrɪk/', 'pedo (儿童) + iatric (医治的) → 儿科的', 'adj.', '儿科的', '六级/雅思', 'The hospital has a new pediatric wing.', '这家医院新建了一个儿科病房。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 3, 'pedagogy', '/ˈpedəɡɑːdʒi/', 'paed (儿童) + agogy (引导) → 引导儿童学习的方法', 'n.', '教育学；教学法', '六级/雅思', 'Modern pedagogy emphasizes active learning.', '现代教学法强调主动学习。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 4, 'pedant', '/ˈpednt/', 'ped (=paed 教导儿童) + ant → 死板教条的卖弄学问者', 'n.', '学究；卖弄学问的人', 'GRE', 'Colleagues saw him as a tedious pedant.', '同事们认为他是个乏味的学究。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 5, 'encyclopedia', '/ɪnˌsaɪkləˈpiːdiə/', 'en (在内) + cyclo (圆圈) + paedia (儿童教育) → 涵盖全面知识的教育全书', 'n.', '百科全书', '四级/托业', 'She looked up the term in an encyclopedia.', '她在百科全书中查阅了这个词条。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 6, 'pedagogue', '/ˈpedəɡɑːɡ/', 'paed (儿童) + agogue (引导者) → 引导孩童学习的老师', 'n.', '教育者；（迂腐的）教师', 'GRE', 'The old pedagogue valued strict discipline.', '这位老教书先生重视严格的纪律。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 7, 'pedantic', '/pɪˈdæntɪk/', 'pedant (学究) + ic → 过分拘泥细节的', 'adj.', '学究气的；迂腐的', 'GRE', 'His pedantic corrections annoyed everyone.', '他学究气的纠正惹恼了所有人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pedo-/-paed-'), 8, 'pediatrics', '/ˌpiːdiˈætrɪks/', 'pedo (儿童) + iatrics (医治) → 儿科医学', 'n.', '儿科学', '六级/雅思', 'She specializes in pediatrics at the clinic.', '她在诊所专攻儿科学。', 0, 0);

-- 252. -phot-/-photo- (光)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-phot-/-photo-', '光', 'phot photo 光线光合光电明，光合光子上镜清，光化学光电效应在，光敏光伏记分明。', 252);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 1, 'photosynthesis', '/ˌfoʊtoʊˈsɪnθəsɪs/', 'photo (光) + synthesis (合成) → 利用光合成养分', 'n.', '光合作用', '六级/雅思', 'Plants produce oxygen through photosynthesis.', '植物通过光合作用产生氧气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 2, 'photon', '/ˈfoʊtɑːn/', 'phot (光) + on (粒子) → 光的最小粒子', 'n.', '光子', 'GRE', 'Light travels as a stream of photons.', '光以光子流的形式传播。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 3, 'photogenic', '/ˌfoʊtəˈdʒenɪk/', 'photo (光/照片) + genic (产生的) → 适合拍照上镜的', 'adj.', '上镜的；适合拍照的', '六级/雅思', 'The actress is remarkably photogenic.', '这位女演员非常上镜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 4, 'photochemical', '/ˌfoʊtoʊˈkemɪkl/', 'photo (光) + chemical (化学的) → 光引发化学反应的', 'adj.', '光化学的', 'GRE', 'Sunlight causes photochemical smog in cities.', '阳光会在城市中引发光化学烟雾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 5, 'photoelectric', '/ˌfoʊtoʊɪˈlektrɪk/', 'photo (光) + electric (电的) → 光转化为电的', 'adj.', '光电的', 'GRE', 'Einstein explained the photoelectric effect.', '爱因斯坦解释了光电效应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 6, 'photovoltaic', '/ˌfoʊtoʊvɑːlˈteɪɪk/', 'photo (光) + voltaic (电压的) → 光转化为电压电能的', 'adj.', '光伏的', '六级/雅思', 'Photovoltaic panels convert sunlight into power.', '光伏板将阳光转化为电能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 7, 'photoreceptor', '/ˌfoʊtoʊrɪˈseptər/', 'photo (光) + receptor (接收器) → 接收光线的细胞', 'n.', '感光受体（细胞）', 'GRE', 'Rod cells are photoreceptors in the retina.', '视杆细胞是视网膜中的感光受体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-phot-/-photo-'), 8, 'photosensitive', '/ˌfoʊtoʊˈsensətɪv/', 'photo (光) + sensitive (敏感的) → 对光敏感的', 'adj.', '感光的；对光敏感的', 'GRE', 'Some medications make skin photosensitive.', '有些药物会使皮肤对光敏感。', 0, 0);

-- 253. -polis-/-polit- (城市/政治)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-polis-/-polit-', '城市/政治', 'polis polit 城市政治城邦明，警察政治政策清，政客大都市卫城在，墓地政治学记分明。', 253);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 1, 'police', '/pəˈliːs/', 'polis (城邦/治理) + e → 维护城邦秩序的力量', 'n.', '警察', '初中/托业', 'Call the police if you see a crime.', '如果看到犯罪请报警。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 2, 'politics', '/ˈpɑːlətɪks/', 'polit (城邦事务) + ics → 治理城邦的事务', 'n.', '政治；政治学', '四级/托业', 'He has little interest in politics.', '他对政治不太感兴趣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 3, 'metropolis', '/məˈtrɑːpəlɪs/', 'metro (母亲/主要) + polis (城市) → 核心主要的大城市', 'n.', '大都市', '六级/雅思', 'Tokyo is a bustling metropolis.', '东京是一座繁华的大都市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 4, 'politician', '/ˌpɑːləˈtɪʃn/', 'polit (政治) + ician (从业者) → 从事政治的人', 'n.', '政治家；政客', '四级/托业', 'The politician promised tax reform.', '这位政客承诺进行税收改革。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 5, 'political', '/pəˈlɪtɪkl/', 'politic (政治的) + al → 政治的', 'adj.', '政治的；政治上的', '四级/托业', 'She holds strong political views.', '她持有强烈的政治观点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 6, 'policy', '/ˈpɑːləsi/', 'polis (治理) + y → 治理的方针', 'n.', '政策；方针', '四级/托业', 'The company updated its privacy policy.', '公司更新了其隐私政策。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 7, 'acropolis', '/əˈkrɑːpəlɪs/', 'acro (顶端) + polis (城市) → 建在高处的卫城', 'n.', '卫城（古希腊城邦的高地要塞）', 'GRE', 'Tourists climbed up to the ancient acropolis.', '游客登上了古老的卫城。', 0, 0),
((SELECT id FROM root_units WHERE root = '-polis-/-polit-'), 8, 'necropolis', '/nəˈkrɑːpəlɪs/', 'necro (死亡) + polis (城市) → 死者的城市', 'n.', '墓地；大型公墓', 'GRE', 'Archaeologists excavated an ancient necropolis.', '考古学家发掘了一座古代大型墓地。', 0, 0);

-- 254. -prim- (第一)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-prim-', '第一', 'prim 第一首要原始明，首要原始质朴清，首映首相原始在，原始太初记分明。', 254);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-prim-'), 1, 'primary', '/ˈpraɪmeri/', 'prim (第一) + ary → 最重要首要的', 'adj.', '主要的；首要的；初级的', '初中/托业', 'Education is her primary concern.', '教育是她的首要关切。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 2, 'primitive', '/ˈprɪmətɪv/', 'prim (最初) + itive → 最初原始的', 'adj.', '原始的；早期的；简单的', '四级/托业', 'They used primitive farming tools.', '他们使用原始的农具。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 3, 'prime', '/praɪm/', 'prim (第一) + e → 最好最初的', 'adj./n./v.', '主要的；最佳状态；使准备好', '四级/托业', 'He is in the prime of his career.', '他正处于职业生涯的黄金时期。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 4, 'premier', '/prɪˈmɪr/', 'prem (=prim 第一) + ier → 排名第一的', 'adj./n.', '首要的；总理', '六级/雅思', 'The premier addressed the nation.', '总理向全国发表了讲话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 5, 'primate', '/ˈpraɪmeɪt/', 'prim (第一/最高) + ate → 地位最高等级的动物', 'n.', '灵长类动物；（教会）首席主教', '六级/雅思', 'Chimpanzees are intelligent primates.', '黑猩猩是聪明的灵长类动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 6, 'primeval', '/praɪˈmiːvl/', 'prim (最初) + eval (时代) → 最初远古时代的', 'adj.', '远古的；原始的', 'GRE', 'They trekked through primeval rainforest.', '他们穿越了原始的热带雨林。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 7, 'primordial', '/praɪˈmɔːrdiəl/', 'prim (第一/最初) + ordial → 从最初就存在的', 'adj.', '原始的；最初的', 'GRE', 'Scientists study primordial life forms.', '科学家研究最初的原始生命形式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prim-'), 8, 'primal', '/ˈpraɪml/', 'prim (第一/本原) + al → 最根本原始的', 'adj.', '原始的；本能的；最重要的', 'GRE', 'Fear is a primal human emotion.', '恐惧是一种人类的原始本能情绪。', 0, 0);

-- 255. -propri-/-proper- (自己的/适当的)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-propri-/-proper-', '自己的/适当的', 'propri proper 自己适当恰当明，财产合适产权清，礼节占用适当在，私自挪用私产记分明。', 255);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 1, 'property', '/ˈprɑːpərti/', 'proper (自己的) + ty → 属于自己的财产', 'n.', '财产；地产；性质', '初中/托业', 'The land is private property.', '这片土地是私有财产。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 2, 'appropriate', '/əˈproʊpriət/', 'ap (向) + propri (自己的) + ate → 使归为己用恰当的', 'adj./v.', '恰当的；合适的；挪用', '四级/托业', 'Wear appropriate clothing for the interview.', '为面试穿着得体的服装。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 3, 'proprietor', '/prəˈpraɪətər/', 'propri (自己拥有) + etor → 拥有产权的人', 'n.', '所有者；业主', '六级/雅思', 'The shop proprietor greeted customers warmly.', '店主热情地问候顾客。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 4, 'proper', '/ˈprɑːpər/', 'proper (自己特有恰当的) → 恰当正确的', 'adj.', '恰当的；正确的；真正的', '初中/托业', 'Follow the proper procedure for safety.', '为了安全请遵循正确的流程。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 5, 'propriety', '/prəˈpraɪəti/', 'propri (适当的) + ety → 恰当得体的行为规范', 'n.', '礼节；得体；规矩', 'GRE', 'He behaved with great propriety at dinner.', '他在晚宴上表现得非常得体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 6, 'expropriate', '/ekˈsproʊprieɪt/', 'ex (剥夺) + propri (自己的财产) + ate → 剥夺他人财产', 'v.', '征用；剥夺（财产）', 'GRE', 'The government expropriated the farmland.', '政府征用了这片农田。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 7, 'misappropriate', '/ˌmɪsəˈproʊprieɪt/', 'mis (错误地) + appropriate (挪用) → 不当挪用他人财物', 'v.', '盗用；挪用（公款）', 'GRE', 'The treasurer misappropriated company funds.', '财务主管挪用了公司资金。', 0, 0),
((SELECT id FROM root_units WHERE root = '-propri-/-proper-'), 8, 'proprietary', '/prəˈpraɪəteri/', 'propri (自己拥有) + etary → 专有自己所有的', 'adj.', '专有的；私有的', '六级/雅思', 'The software uses a proprietary format.', '该软件使用专有格式。', 0, 0);

-- 256. -psych- (心灵)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-psych-', '心灵', 'psych 心灵精神灵魂明，心理学精神病医生清，心理的心理疗法在，精神病态灵魂记分明。', 256);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-psych-'), 1, 'psychology', '/saɪˈkɑːlədʒi/', 'psych (心灵) + ology (学科) → 研究心灵的学科', 'n.', '心理学', '四级/托业', 'She is studying psychology at university.', '她在大学学习心理学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 2, 'psychiatrist', '/saɪˈkaɪətrɪst/', 'psych (心灵) + iatr (医治) + ist → 治疗心灵疾病的医生', 'n.', '精神病医生；精神科医生', '六级/雅思', 'He visits a psychiatrist regularly.', '他定期看精神科医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 3, 'psychic', '/ˈsaɪkɪk/', 'psych (心灵) + ic → 心灵感应的', 'adj./n.', '通灵的；心理的；灵媒', '六级/雅思', 'She claims to have psychic abilities.', '她声称自己拥有通灵能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 4, 'psychosis', '/saɪˈkoʊsɪs/', 'psych (心灵) + osis (病态) → 精神严重异常状态', 'n.', '精神病', 'GRE', 'The drug can trigger temporary psychosis.', '这种药物可能引发暂时性精神病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 5, 'psychopath', '/ˈsaɪkəpæθ/', 'psycho (心灵) + path (疾病) → 心理严重异常的人', 'n.', '精神病态者', 'GRE', 'The film portrays a chilling psychopath.', '这部电影刻画了一个令人毛骨悚然的精神病态者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 6, 'psychoanalysis', '/ˌsaɪkoʊəˈnæləsɪs/', 'psycho (心灵) + analysis (分析) → 分析心灵深处的疗法', 'n.', '精神分析（法）', '六级/雅思', 'Freud pioneered the theory of psychoanalysis.', '弗洛伊德开创了精神分析理论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 7, 'psychotherapy', '/ˌsaɪkoʊˈθerəpi/', 'psycho (心灵) + therapy (治疗) → 治疗心理问题的疗法', 'n.', '心理治疗', '六级/雅思', 'She found psychotherapy helpful after loss.', '她发现心理治疗在失去亲人后很有帮助。', 0, 0),
((SELECT id FROM root_units WHERE root = '-psych-'), 8, 'psyche', '/ˈsaɪki/', 'psyche (灵魂/心灵) → 心灵；灵魂', 'n.', '心灵；精神；灵魂', 'GRE', 'The trauma affected his entire psyche.', '这次创伤影响了他整个心灵。', 0, 0);

-- 257. -sum-/-sump- (拿取)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sum-/-sump-', '拿取', 'sum sump 拿取取用消耗明，消费假定推测清，恢复假设推定在，奢华消费记分明。', 257);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 1, 'consume', '/kənˈsuːm/', 'con (完全) + sum (拿取) + e → 全部拿来用掉', 'v.', '消耗；吃喝；消费', '四级/托业', 'The machine consumes a lot of energy.', '这台机器消耗大量能源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 2, 'assume', '/əˈsuːm/', 'as (向) + sum (拿取) + e → 不经证实就拿来当真', 'v.', '假定；假设；承担', '四级/托业', 'I assume you have read the report.', '我假定你已经读过这份报告了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 3, 'presume', '/prɪˈzuːm/', 'pre (预先) + sum (拿取) + e → 预先拿定主意推测', 'v.', '推测；擅自认定', '六级/雅思', 'I presume you are joking.', '我猜你是在开玩笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 4, 'resume', '/rɪˈzuːm/', 're (重新) + sum (拿取) + e → 重新拿起继续', 'v.', '继续；恢复', '四级/托业', 'The meeting will resume after lunch.', '会议将在午饭后继续。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 5, 'consumption', '/kənˈsʌmpʃn/', 'consume (消耗) + tion → 消耗行为', 'n.', '消费；消耗量', '四级/托业', 'Energy consumption rose last year.', '去年能源消耗量上升了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 6, 'assumption', '/əˈsʌmpʃn/', 'assume (假定) + tion → 假定的看法', 'n.', '假设；假定', '六级/雅思', 'The theory rests on a false assumption.', '这个理论建立在一个错误的假设之上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 7, 'presumption', '/prɪˈzʌmpʃn/', 'presume (推测) + tion → 推测的看法', 'n.', '推测；假定；放肆', 'GRE', 'The judge rejected the presumption of guilt.', '法官驳回了有罪的推定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sum-/-sump-'), 8, 'sumptuous', '/ˈsʌmptʃuəs/', 'sumpt (=sump 拿取花费) + uous → 不惜花费的奢华的', 'adj.', '奢华的；豪华的', 'GRE', 'They enjoyed a sumptuous feast.', '他们享用了一顿奢华的盛宴。', 0, 0);

-- 258. -termin- (结束/边界)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-termin-', '结束/边界', 'termin 结束边界终止明，终止终端确定清，消灭无穷术语在，终点预先确定记分明。', 258);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-termin-'), 1, 'terminate', '/ˈtɜːrmɪneɪt/', 'termin (结束/边界) + ate → 走到边界结束', 'v.', '终止；结束；解雇', '四级/托业', 'The company terminated his contract.', '公司终止了他的合同。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 2, 'terminal', '/ˈtɜːrmɪnl/', 'termin (结束/边界) + al → 末端的/终点站', 'adj./n.', '末期的；终点的；航站楼', '四级/托业', 'Flight departs from terminal three.', '航班从三号航站楼出发。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 3, 'determine', '/dɪˈtɜːrmɪn/', 'de (完全) + termin (界限) + e → 完全划定界限确定下来', 'v.', '确定；决定；查明', '四级/托业', 'Tests will determine the cause of the fault.', '测试将确定故障的原因。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 4, 'exterminate', '/ɪkˈstɜːrmɪneɪt/', 'ex (向外) + termin (边界) + ate → 驱逐出边界彻底消灭', 'v.', '消灭；灭绝', '六级/雅思', 'They hired someone to exterminate pests.', '他们雇人来消灭害虫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 5, 'interminable', '/ɪnˈtɜːrmɪnəbl/', 'in (不) + termin (结束) + able → 没完没了无法终止的', 'adj.', '无止境的；冗长乏味的', 'GRE', 'The meeting felt interminable.', '这场会议让人感觉没完没了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 6, 'terminology', '/ˌtɜːrmɪˈnɑːlədʒi/', 'termin (术语/边界) + ology (学科) → 界定专业概念的术语体系', 'n.', '术语；专门用语', '六级/雅思', 'Medical terminology can be confusing.', '医学术语可能令人困惑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 7, 'terminus', '/ˈtɜːrmɪnəs/', 'termin (结束/边界) + us → 路线的终点', 'n.', '终点站；终点', 'GRE', 'The bus route ends at the terminus.', '这条公交线路在终点站结束。', 0, 0),
((SELECT id FROM root_units WHERE root = '-termin-'), 8, 'predetermine', '/ˌpriːdɪˈtɜːrmɪn/', 'pre (预先) + determine (确定) → 事先确定', 'v.', '预先确定', 'GRE', 'Genetics can predetermine certain traits.', '基因可以预先决定某些特征。', 0, 0);

-- 259. -top- (地方)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-top-', '地方', 'top 地方场所位置明，话题乌托邦地形清，拓扑反乌托邦地形图在，花木修剪生物群落记分明。', 259);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-top-'), 1, 'topic', '/ˈtɑːpɪk/', 'top (地方/场所) + ic → 讨论所在的场所话题', 'n.', '话题；主题', '初中/托业', 'Let us discuss a different topic.', '我们来讨论一个不同的话题吧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 2, 'utopia', '/juːˈtoʊpiə/', 'u (没有) + top (地方) + ia → 不存在的理想之地', 'n.', '乌托邦；理想国', '六级/雅思', 'The novel describes a futuristic utopia.', '这部小说描绘了一个未来的乌托邦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 3, 'topography', '/təˈpɑːɡrəfi/', 'top (地方) + graphy (描述) → 描绘地貌的学问', 'n.', '地形；地形学', '六级/雅思', 'The map shows the region topography.', '这张地图显示了该地区的地形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 4, 'topology', '/təˈpɑːlədʒi/', 'top (地方/位置) + ology (学科) → 研究空间位置关系的学科', 'n.', '拓扑学；地志学', 'GRE', 'Network topology affects data speed.', '网络拓扑结构影响数据传输速度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 5, 'dystopia', '/dɪsˈtoʊpiə/', 'dys (坏) + top (地方) + ia → 糟糕反乌托邦的地方', 'n.', '反乌托邦；恶托邦', 'GRE', 'The film depicts a bleak dystopia.', '这部电影描绘了一个阴郁的反乌托邦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 6, 'topographic', '/ˌtɑːpəˈɡræfɪk/', 'topography (地形学) + ic → 地形的', 'adj.', '地形的；地志的', 'GRE', 'The survey produced a topographic map.', '这项勘测绘制出了一张地形图。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 7, 'topiary', '/ˈtoʊpieri/', 'top (地方/庭院) + iary → 修剪成特定形状的庭院艺术', 'n./adj.', '（植物）造型修剪艺术；修剪成形的', 'GRE', 'The garden featured elaborate topiary.', '花园以精巧的植物造型修剪艺术为特色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-top-'), 8, 'biotope', '/ˈbaɪətoʊp/', 'bio (生命) + tope (地方) → 生物生存的特定地点', 'n.', '生物群落栖息地', 'GRE', 'The wetland is a protected biotope.', '这片湿地是受保护的生物群落栖息地。', 0, 0);

-- 260. -tox- (毒)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tox-', '毒', 'tox 毒物毒素中毒明，有毒中毒毒素清，解毒毒理学抗毒素在，毒性无毒记分明。', 260);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tox-'), 1, 'toxic', '/ˈtɑːksɪk/', 'tox (毒) + ic → 有毒的', 'adj.', '有毒的；中毒的', '四级/托业', 'The factory released toxic chemicals.', '这家工厂排放了有毒化学物质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 2, 'intoxicate', '/ɪnˈtɑːksɪkeɪt/', 'in (向内) + tox (毒) + icate → 使毒素进入体内', 'v.', '使中毒；使陶醉', '六级/雅思', 'Alcohol can intoxicate quickly on an empty stomach.', '空腹喝酒会很快使人醉倒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 3, 'toxin', '/ˈtɑːksɪn/', 'tox (毒) + in → 毒性物质', 'n.', '毒素', '六级/雅思', 'Snake venom contains dangerous toxins.', '蛇毒含有危险的毒素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 4, 'detoxify', '/diːˈtɑːksɪfaɪ/', 'de (去除) + tox (毒) + ify (使) → 去除体内毒素', 'v.', '解毒；排毒', '六级/雅思', 'The liver helps detoxify the body.', '肝脏有助于为身体排毒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 5, 'toxicology', '/ˌtɑːksɪˈkɑːlədʒi/', 'tox (毒) + icology (学科) → 研究毒物的学科', 'n.', '毒理学', 'GRE', 'The lab specializes in forensic toxicology.', '该实验室专攻法医毒理学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 6, 'antitoxin', '/ˌæntiˈtɑːksɪn/', 'anti (对抗) + toxin (毒素) → 对抗毒素的物质', 'n.', '抗毒素', 'GRE', 'Doctors administered an antitoxin injection.', '医生注射了抗毒素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 7, 'toxicity', '/tɑːkˈsɪsəti/', 'toxic (有毒的) + ity → 毒性程度', 'n.', '毒性', 'GRE', 'Scientists measured the toxicity of the chemical.', '科学家测量了该化学物质的毒性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tox-'), 8, 'nontoxic', '/nɑːnˈtɑːksɪk/', 'non (无) + toxic (有毒的) → 无毒的', 'adj.', '无毒的', '六级/雅思', 'Choose nontoxic paint for the nursery.', '为婴儿房选择无毒涂料。', 0, 0);

-- 261. -veh-/-vect- (运载)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-veh-/-vect-', '运载', 'veh vect 运载携带运送明，车辆载体矢量清，猛烈怒斥载体在，运载工具载波记分明。', 261);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 1, 'vehicle', '/ˈviːəkl/', 'veh (运载) + icle → 运载人或物的工具', 'n.', '车辆；交通工具；媒介', '初中/托业', 'Park the vehicle in the garage.', '把车停在车库里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 2, 'convection', '/kənˈvekʃn/', 'con (共同) + vect (运载) + ion → 热量被气体液体携带传递', 'n.', '对流；传导', '六级/雅思', 'Heat rises through convection currents.', '热量通过对流上升。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 3, 'vector', '/ˈvektər/', 'vect (运载) + or → 既有方向又有大小的载量', 'n.', '矢量；向量；（疾病）传播媒介', '六级/雅思', 'Mosquitoes are vectors for malaria.', '蚊子是疟疾的传播媒介。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 4, 'inveigh', '/ɪnˈveɪ/', 'in (向内/对着) + veigh (=veh 猛烈运送言辞) → 猛烈抨击', 'v.', '猛烈抨击；怒斥', 'GRE', 'The critic inveighed against censorship.', '评论家猛烈抨击审查制度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 5, 'vehement', '/ˈviːəmənt/', 'veh (运载/猛烈冲动) + ement → 情感猛烈冲出的', 'adj.', '强烈的；激烈的', '六级/雅思', 'He gave a vehement denial of the charges.', '他对指控进行了激烈的否认。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 6, 'vehicular', '/viˈhɪkjələr/', 'vehicle (车辆) + ular → 车辆的', 'adj.', '车辆的', 'GRE', 'Vehicular traffic was heavy downtown.', '市中心的车流量很大。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 7, 'invective', '/ɪnˈvektɪv/', 'in (对着) + vect (运送言辞) + ive → 对着攻击的言辞', 'n.', '谩骂；抨击性言辞', 'GRE', 'The speech was full of political invective.', '这场演讲充满了政治谩骂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-veh-/-vect-'), 8, 'convector', '/kənˈvektər/', 'convect (对流) + or → 利用对流散热的装置', 'n.', '对流式散热器', 'GRE', 'The room is heated by a convector.', '这个房间由对流式散热器供暖。', 0, 0);

-- 262. -verb- (词语)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-verb-', '词语', 'verb 词语言语文字明，动词口头啰嗦清，谚语逐字副词在，赘言表达记分明。', 262);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-verb-'), 1, 'verb', '/vɜːrb/', 'verb (词语/动词) → 动词', 'n.', '动词', '初中/托业', '"Run" is a common verb.', '"Run"是一个常见的动词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 2, 'verbal', '/ˈvɜːrbl/', 'verb (词语) + al → 言语上的', 'adj.', '言语的；口头的', '四级/托业', 'They made a verbal agreement.', '他们达成了口头协议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 3, 'verbose', '/vərˈboʊs/', 'verb (词语) + ose (多) → 词语过多啰嗦的', 'adj.', '啰嗦的；冗长的', 'GRE', 'His verbose explanation confused everyone.', '他啰嗦冗长的解释使所有人都困惑了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 4, 'proverb', '/ˈprɑːvɜːrb/', 'pro (公开) + verb (言语) → 广为流传的话', 'n.', '谚语；格言', '四级/托业', '"Time is money" is a famous proverb.', '"时间就是金钱"是一句著名的谚语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 5, 'verbatim', '/vərˈbeɪtɪm/', 'verb (词语) + atim → 逐字逐句地', 'adv./adj.', '逐字地；照原话的', 'GRE', 'She quoted the speech verbatim.', '她逐字引用了这段演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 6, 'adverb', '/ˈædvɜːrb/', 'ad (附加于) + verb (动词) → 附加在动词旁的词', 'n.', '副词', '初中/托业', '"Quickly" is an adverb.', '"Quickly"是一个副词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 7, 'verbiage', '/ˈvɜːrbiɪdʒ/', 'verb (词语) + iage → 堆砌的冗词', 'n.', '冗词；行话；赘言', 'GRE', 'Cut the unnecessary verbiage from the report.', '删掉报告中不必要的冗词赘语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verb-'), 8, 'verbalize', '/ˈvɜːrbəlaɪz/', 'verbal (言语的) + ize → 用言语表达', 'v.', '用言语表达', 'GRE', 'Young children struggle to verbalize emotions.', '幼儿很难用言语表达情感。', 0, 0);

-- 263. -vest- (穿衣)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vest-', '穿衣', 'vest 穿衣覆盖包裹明，投资背心剥夺清，法衣就职演说在，圣器室伪装记分明。', 263);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vest-'), 1, 'vest', '/vest/', 'vest (穿衣/覆盖) → 背心', 'n./v.', '背心；马甲；授予（权力）', '初中/托业', 'He wore a vest under his jacket.', '他在夹克里面穿了件背心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 2, 'invest', '/ɪnˈvest/', 'in (向内) + vest (穿衣/投入) → 把资金投入其中', 'v.', '投资；投入', '四级/托业', 'They invest in renewable energy projects.', '他们投资于可再生能源项目。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 3, 'divest', '/daɪˈvest/', 'di (去除) + vest (穿衣) → 脱去剥夺', 'v.', '剥夺；使脱离；出售（资产）', '六级/雅思', 'The firm plans to divest its retail arm.', '该公司计划剥离其零售业务。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 4, 'vestment', '/ˈvestmənt/', 'vest (穿衣) + ment → 礼仪场合穿的袍服', 'n.', '法衣；礼服', 'GRE', 'The priest wore ceremonial vestments.', '牧师穿着礼仪法衣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 5, 'travesty', '/ˈtrævəsti/', 'tra (跨越) + vesty (=vest 穿衣伪装) → 荒诞伪装的闹剧', 'n.', '歪曲；闹剧般的仿效', 'GRE', 'The trial was a travesty of justice.', '这场审判是对正义的一场歪曲闹剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 6, 'investiture', '/ɪnˈvestɪtʃər/', 'invest (授予) + iture → 正式授予职位仪式', 'n.', '授职仪式；就职典礼', 'GRE', 'The investiture ceremony took place at the palace.', '授职仪式在宫殿举行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 7, 'vestry', '/ˈvestri/', 'vest (法衣) + ry (场所) → 存放法衣的房间', 'n.', '（教堂的）法衣室；教区委员会', 'GRE', 'The priest changed in the vestry before mass.', '牧师在弥撒前在法衣室更衣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vest-'), 8, 'investment', '/ɪnˈvestmənt/', 'invest (投资) + ment → 投入的资金', 'n.', '投资；投资额', '四级/托业', 'Real estate is a popular investment.', '房地产是一种受欢迎的投资方式。', 0, 0);

-- 264. -semi- (一半)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-semi-', '一半', 'semi 一半半数部分明，半圆半决赛半导体清，半冒号每半年半自动在，半珍贵半意识记分明。', 264);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-semi-'), 1, 'semicircle', '/ˈsemisɜːrkl/', 'semi (一半) + circle (圆) → 半个圆形', 'n.', '半圆（形）', '四级/托业', 'The chairs were arranged in a semicircle.', '椅子被摆成了半圆形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 2, 'semifinal', '/ˌsemiˈfaɪnl/', 'semi (一半) + final (决赛) → 决赛前的一轮比赛', 'n.', '半决赛', '初中/托业', 'Our team lost in the semifinal.', '我们的队在半决赛中输了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 3, 'semiconductor', '/ˌsemikənˈdʌktər/', 'semi (一半) + conductor (导体) → 导电性介于导体绝缘体之间的材料', 'n.', '半导体', '六级/雅思', 'The factory manufactures semiconductor chips.', '这家工厂生产半导体芯片。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 4, 'semicolon', '/ˈsemikoʊlən/', 'semi (一半) + colon (冒号) → 功能介于逗号和句号之间的标点', 'n.', '分号 (;)', '六级/雅思', 'Use a semicolon to join two related clauses.', '用分号连接两个相关的分句。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 5, 'semiannual', '/ˌsemiˈænjuəl/', 'semi (一半) + annual (每年的) → 每半年一次的', 'adj.', '每半年一次的', '六级/雅思', 'The company holds semiannual meetings.', '公司每半年召开一次会议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 6, 'semiautomatic', '/ˌsemiɔːtəˈmætɪk/', 'semi (一半) + automatic (自动的) → 部分自动化的', 'adj.', '半自动的', 'GRE', 'The factory uses semiautomatic machinery.', '工厂使用半自动化的机械。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 7, 'semiprecious', '/ˌsemiˈpreʃəs/', 'semi (一半) + precious (珍贵的) → 价值不如宝石珍贵的', 'adj.', '次贵重的（宝石）', 'GRE', 'Amethyst is a popular semiprecious stone.', '紫水晶是一种受欢迎的次贵重宝石。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semi-'), 8, 'semiconscious', '/ˌsemiˈkɑːnʃəs/', 'semi (一半) + conscious (有意识的) → 半清醒半昏迷的', 'adj.', '半昏迷的；半清醒的', 'GRE', 'The patient was found semiconscious.', '病人被发现处于半昏迷状态。', 0, 0);

-- 265. -super-/-supr- (在……之上)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-super-/-supr-', '在……之上', 'super supr 在上超越至高明，超级至高迷信清，超强叠加高级在，最高级超自然记分明。', 265);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 1, 'superior', '/suˈpɪriər/', 'super (在上面) + ior → 地位更高的', 'adj./n.', '优秀的；上级的；上级', '四级/托业', 'This product is superior in quality.', '这款产品质量更优秀。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 2, 'superb', '/suˈpɜːrb/', 'super (在上面/超出) + b → 超出一般水平杰出的', 'adj.', '极好的；卓越的', '四级/托业', 'The chef prepared a superb meal.', '厨师准备了一顿极好的美餐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 3, 'supreme', '/suˈpriːm/', 'supr (最上面) + eme → 处于最高地位的', 'adj.', '至高的；最高的', '六级/雅思', 'The supreme court made its final ruling.', '最高法院做出了最终裁决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 4, 'superstition', '/ˌsuːpərˈstɪʃn/', 'super (超出/站在上面) + stition (站立) → 凌驾理性之上的迷信', 'n.', '迷信', '六级/雅思', 'Many old superstitions persist today.', '许多古老的迷信至今依然存在。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 5, 'superimpose', '/ˌsuːpərɪmˈpoʊz/', 'super (在上面) + impose (放置) → 把一层叠放在另一层上面', 'v.', '使重叠；把……覆盖在上面', 'GRE', 'The artist superimposed two photographs.', '艺术家把两张照片叠加在一起。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 6, 'superfluous', '/suˈpɜːrfluəs/', 'super (超出) + flu (流) + ous → 超出所需流淌而出多余的', 'adj.', '多余的；过剩的', 'GRE', 'The report has no superfluous details.', '这份报告没有多余的细节。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 7, 'superlative', '/suˈpɜːrlətɪv/', 'super (在上面) + lative (携带) → 带到最高级别的', 'adj./n.', '最高级的；最好的；最高级（语法）', 'GRE', 'Critics praised her superlative performance.', '评论家称赞了她极致出色的表演。', 0, 0),
((SELECT id FROM root_units WHERE root = '-super-/-supr-'), 8, 'supernatural', '/ˌsuːpərˈnætʃrəl/', 'super (超出) + natural (自然的) → 超出自然规律的', 'adj.', '超自然的', '六级/雅思', 'The film features supernatural creatures.', '这部电影以超自然生物为特色。', 0, 0);

-- 266. -mut- (变化)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mut-', '变化', 'mut 变化变异改变明，变异共同通勤清，不变排列转变在，变异突变体记分明。', 266);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mut-'), 1, 'mutate', '/ˈmjuːteɪt/', 'mut (变化) + ate → 发生变化', 'v.', '（基因）突变；变化', '六级/雅思', 'The virus mutated into a new strain.', '病毒突变成了一种新毒株。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 2, 'mutual', '/ˈmjuːtʃuəl/', 'mut (变化/交换) + ual → 彼此交换给予的', 'adj.', '相互的；共同的', '四级/托业', 'They have mutual respect for each other.', '他们彼此相互尊重。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 3, 'commute', '/kəˈmjuːt/', 'com (共同) + mut (变化/交换) + e → 来回交换往返', 'v./n.', '通勤；交换；减刑', '六级/雅思', 'She commutes to work by train.', '她乘火车通勤上班。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 4, 'immutable', '/ɪˈmjuːtəbl/', 'im (不) + mut (变化) + able → 不能改变的', 'adj.', '不可改变的；永恒的', 'GRE', 'Scientific laws are often seen as immutable.', '科学定律通常被视为不可改变的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 5, 'permutation', '/ˌpɜːrmjuˈteɪʃn/', 'per (彻底) + mut (变化) + ation → 彻底打乱重新排列', 'n.', '排列；排列方式；变化', 'GRE', 'There are many permutations of the letters.', '这些字母有很多种排列方式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 6, 'transmute', '/trænsˈmjuːt/', 'trans (转变) + mut (变化) + e → 转变成另一种形态', 'v.', '使变形；使转化', 'GRE', 'Alchemists tried to transmute lead into gold.', '炼金术士曾试图把铅转化为黄金。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 7, 'mutation', '/mjuːˈteɪʃn/', 'mutate (突变) + ion → 突变现象', 'n.', '突变；变化', '六级/雅思', 'Genetic mutation can cause rare diseases.', '基因突变可能导致罕见疾病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mut-'), 8, 'mutant', '/ˈmjuːtənt/', 'mut (变化) + ant → 发生变异的个体', 'n./adj.', '突变体；变异的', '雅思/GRE', 'The movie features mutant superheroes.', '这部电影以变异超能力英雄为主角。', 0, 0);

-- 267. -chrom-/-chromo- (颜色)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-chrom-/-chromo-', '颜色', 'chrom chromo 颜色色彩彩色明，色彩染色体铬清，多彩单色度无色在，彩色体彩色质记分明。', 267);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 1, 'chromatic', '/kroʊˈmætɪk/', 'chrom (颜色) + atic → 色彩的', 'adj.', '色彩的；半音的（音乐）', 'GRE', 'The painting shows a vivid chromatic range.', '这幅画展现出鲜艳的色彩范围。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 2, 'chromosome', '/ˈkroʊməsoʊm/', 'chromo (颜色) + some (体) → 染色体（因染色后可见而得名）', 'n.', '染色体', '六级/雅思', 'Humans have forty-six chromosomes.', '人类有四十六条染色体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 3, 'chromium', '/ˈkroʊmiəm/', 'chrom (颜色) + ium → 能产生多种颜色化合物的金属', 'n.', '铬（元素）', 'GRE', 'Chromium plating prevents metal corrosion.', '镀铬可以防止金属腐蚀。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 4, 'polychrome', '/ˈpɑːlikroʊm/', 'poly (多) + chrome (颜色) → 多种颜色的', 'adj./n.', '多色的；多彩的装饰', 'GRE', 'The temple features polychrome sculptures.', '这座寺庙以多彩的雕塑为特色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 5, 'monochromatic', '/ˌmɑːnəkroʊˈmætɪk/', 'mono (单一) + chrom (颜色) + atic → 单一颜色的', 'adj.', '单色的', 'GRE', 'She prefers a monochromatic color scheme.', '她偏爱单色的配色方案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 6, 'achromatic', '/ˌækroʊˈmætɪk/', 'a (无) + chrom (颜色) + atic → 没有颜色的', 'adj.', '消色差的；无色的', 'GRE', 'Achromatic lenses correct color distortion.', '消色差镜头能矫正色彩失真。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 7, 'chromaticity', '/ˌkroʊməˈtɪsəti/', 'chromatic (色彩的) + ity → 色度', 'n.', '色度（物理术语）', 'GRE', 'Engineers measured the display chromaticity.', '工程师测量了显示屏的色度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-chrom-/-chromo-'), 8, 'chromoplast', '/ˈkroʊməplæst/', 'chromo (颜色) + plast (构成物) → 含有色素的细胞器', 'n.', '有色体（植物细胞器）', 'GRE', 'Chromoplasts give carrots their orange color.', '有色体赋予了胡萝卜橙色。', 0, 0);

-- 268. -clud-/-clus-/-clos- (关闭/包含)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-clud-/-clus-/-clos-', '关闭/包含', 'clud clus clos 关闭包含明，包括排除结束清，关闭隐居阻止在，终止隐士记分明。', 268);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 1, 'include', '/ɪnˈkluːd/', 'in (在内) + clud (关闭) + e → 关在里面包含', 'v.', '包括；包含', '初中/托业', 'The price includes breakfast.', '价格包含早餐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 2, 'exclude', '/ɪkˈskluːd/', 'ex (向外) + clud (关闭) + e → 关在门外排除', 'v.', '排除；不包括；驱逐', '四级/托业', 'Children under six are excluded from the event.', '六岁以下儿童不得参加此活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 3, 'conclude', '/kənˈkluːd/', 'con (完全) + clud (关闭) + e → 彻底关闭结束', 'v.', '推断；结束；缔结', '四级/托业', 'The jury concluded that he was innocent.', '陪审团断定他是无辜的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 4, 'closure', '/ˈkloʊʒər/', 'clos (关闭) + ure → 关闭状态', 'n.', '关闭；终止；了结感', '六级/雅思', 'The factory closure affected many workers.', '工厂关闭影响了许多工人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 5, 'seclude', '/sɪˈkluːd/', 'se (分开) + clud (关闭) + e → 隔开关闭独处', 'v.', '使隔离；使隐居', 'GRE', 'She secluded herself from the outside world.', '她把自己与外界隔绝开来。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 6, 'recluse', '/ˈrekluːs/', 're (反复) + clus (关闭) + e → 反复把自己关起来的人', 'n.', '隐士；遁世者', 'GRE', 'The old writer lived as a recluse.', '这位老作家过着隐士般的生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 7, 'preclude', '/prɪˈkluːd/', 'pre (预先) + clud (关闭) + e → 预先把门关上阻止', 'v.', '排除（可能性）；阻止', 'GRE', 'Lack of funds precluded further research.', '资金不足阻止了进一步的研究。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clud-/-clus-/-clos-'), 8, 'disclose', '/dɪsˈkloʊz/', 'dis (反转) + clos (关闭) + e → 把关着的打开披露', 'v.', '揭露；透露；公开', '六级/雅思', 'The company refused to disclose its profits.', '公司拒绝披露其利润。', 0, 0);

-- 269. -spher- (球体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-spher-', '球体', 'spher 球体圆球球形明，半球大气球形清，平流层生物圈球形在，半球形大气记分明。', 269);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-spher-'), 1, 'sphere', '/sfɪr/', 'spher (球体) + e → 球', 'n.', '球体；领域；范围', '四级/托业', 'The earth is roughly a sphere.', '地球大致是一个球体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 2, 'hemisphere', '/ˈhemɪsfɪr/', 'hemi (一半) + spher (球体) + e → 半球', 'n.', '半球；（大脑）半球', '六级/雅思', 'Australia is in the Southern Hemisphere.', '澳大利亚位于南半球。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 3, 'atmosphere', '/ˈætməsfɪr/', 'atmo (气体) + spher (球体) + e → 包裹地球的气体层', 'n.', '大气层；气氛', '四级/托业', 'The restaurant has a cozy atmosphere.', '这家餐厅氛围温馨。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 4, 'spherical', '/ˈsfɪrɪkl/', 'spher (球体) + ical → 球形的', 'adj.', '球形的', '六级/雅思', 'The balloon is spherical in shape.', '气球呈球形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 5, 'stratosphere', '/ˈstrætəsfɪr/', 'strato (层) + spher (球体) + e → 大气分层中的平流层', 'n.', '平流层', 'GRE', 'Jet planes fly near the stratosphere.', '喷气式飞机在接近平流层处飞行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 6, 'biosphere', '/ˈbaɪəsfɪr/', 'bio (生命) + spher (球体) + e → 生命存在的圈层', 'n.', '生物圈', '雅思/GRE', 'Pollution threatens the entire biosphere.', '污染威胁着整个生物圈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 7, 'hemispherical', '/ˌhemɪˈsferɪkl/', 'hemisphere (半球) + ical → 半球形的', 'adj.', '半球形的', 'GRE', 'The dome has a hemispherical shape.', '这座穹顶呈半球形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-spher-'), 8, 'atmospheric', '/ˌætməsˈferɪk/', 'atmosphere (大气) + ic → 大气的', 'adj.', '大气的；气氛的', '六级/雅思', 'Atmospheric pressure drops at high altitude.', '高海拔地区大气压下降。', 0, 0);

-- 270. -flor- (花)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-flor-', '花', 'flor 花朵花卉开花明，花卉花商繁荣清，植物群小花栽培在，盛放辞藻记分明。', 270);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-flor-'), 1, 'floral', '/ˈflɔːrəl/', 'flor (花) + al → 花的', 'adj.', '花的；花卉图案的', '四级/托业', 'She wore a floral dress.', '她穿着印花连衣裙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 2, 'flourish', '/ˈflɜːrɪʃ/', 'flor (=flour 花/开花) + ish → 像花一样绽放繁荣', 'v.', '繁荣；茂盛生长', '六级/雅思', 'The business flourished after expansion.', '业务扩张后蓬勃发展。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 3, 'florist', '/ˈflɔːrɪst/', 'flor (花) + ist (从业者) → 卖花的人', 'n.', '花商；花店', '初中/托业', 'She bought roses from the florist.', '她从花店买了玫瑰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 4, 'flora', '/ˈflɔːrə/', 'flor (花) + a → 植物群', 'n.', '（某地区的）植物群', '六级/雅思', 'The island has unique flora and fauna.', '这座岛屿有独特的动植物群。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 5, 'floret', '/ˈflɔːrət/', 'flor (花) + et (小) → 小花', 'n.', '小花；（蔬菜的）小花球', 'GRE', 'Cut the broccoli into florets.', '把西兰花切成小花球。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 6, 'floriculture', '/ˈflɔːrɪkʌltʃər/', 'flor (花) + i + culture (栽培) → 花卉栽培', 'n.', '花卉栽培', 'GRE', 'Floriculture is a major industry in the Netherlands.', '花卉栽培是荷兰的主要产业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 7, 'efflorescence', '/ˌefləˈresns/', 'ef (向外) + flor (花) + escence → 向外绽放盛开', 'n.', '开花期；盛放；鼎盛时期', 'GRE', 'The era marked an efflorescence of art.', '这个时代标志着艺术的鼎盛绽放。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flor-'), 8, 'flowery', '/ˈflaʊəri/', 'flower (花) + y → 花哨辞藻华丽的', 'adj.', '花卉的；辞藻华丽的', 'GRE', 'His flowery speech impressed no one.', '他辞藻华丽的演讲没有打动任何人。', 0, 0);

-- 271. -cause-/-cuse- (原因/借口)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cause-/-cuse-', '原因/借口', 'cause cuse 原因借口起因明，借口控诉因果清，起诉回避起因在，起诉性回避记分明。', 271);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 1, 'cause', '/kɔːz/', 'cause (原因) → 导致发生的原因', 'n./v.', '原因；事业；引起', '初中/托业', 'What was the cause of the delay?', '延误的原因是什么？', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 2, 'excuse', '/ɪkˈskjuːz/', 'ex (向外) + cuse (指责/原因) → 把过错推脱出去的理由', 'n./v.', '借口；理由；原谅', '初中/托业', 'He gave a weak excuse for being late.', '他为迟到找了个站不住脚的借口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 3, 'accuse', '/əˈkjuːz/', 'ac (向) + cuse (指责) → 指向某人指责', 'v.', '指责；控告', '四级/托业', 'They accused him of lying.', '他们指责他撒谎。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 4, 'accusation', '/ˌækjuˈzeɪʃn/', 'accuse (指责) + ation → 指控的内容', 'n.', '指控；指责', '六级/雅思', 'He denied the serious accusation.', '他否认了这项严重的指控。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 5, 'causality', '/kɔːˈzæləti/', 'cause (原因) + ality → 因果关系', 'n.', '因果关系', 'GRE', 'Scientists study causality between variables.', '科学家研究变量之间的因果关系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 6, 'causation', '/kɔːˈzeɪʃn/', 'cause (原因) + ation → 引起的作用', 'n.', '因果关系；起因', 'GRE', 'Correlation does not always imply causation.', '相关性并不总是意味着因果关系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 7, 'recusal', '/rɪˈkjuːzl/', 're (向后) + cuse (指责/回避) + al → 因利益冲突而回避', 'n.', '（法官等的）回避；自请回避', 'GRE', 'The judge announced his recusal from the case.', '法官宣布自己回避该案件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cause-/-cuse-'), 8, 'causative', '/ˈkɔːzətɪv/', 'cause (原因) + ative → 起因的；致使的', 'adj.', '起因的；致使的；使役的（语法）', 'GRE', 'Smoking is a causative factor in lung disease.', '吸烟是肺病的一个致病因素。', 0, 0);

-- 272. -vag- (漫游)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vag-', '漫游', 'vag 漫游流浪模糊明，含糊流浪奢侈清，流浪汉奇思异想漫游在，游荡挥霍记分明。', 272);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vag-'), 1, 'vague', '/veɪɡ/', 'vag (漫游/模糊游移) + ue → 不明确游移不定的', 'adj.', '含糊的；模糊的；不明确的', '四级/托业', 'He gave a vague answer to the question.', '他对这个问题给出了含糊的回答。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 2, 'vagrant', '/ˈveɪɡrənt/', 'vag (漫游) + rant → 四处游荡没有固定住所的人', 'n./adj.', '流浪汉；流浪的', '六级/雅思', 'The city built shelters for vagrants.', '这座城市为流浪者建造了庇护所。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 3, 'extravagant', '/ɪkˈstrævəɡənt/', 'extra (超出) + vag (漫游) + ant → 超出常规漫无节制的', 'adj.', '奢侈的；过度的；放纵的', '六级/雅思', 'They threw an extravagant wedding party.', '他们举办了一场奢华的婚礼派对。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 4, 'vagabond', '/ˈvæɡəbɑːnd/', 'vaga (漫游) + bond → 四处游荡的流浪者', 'n./adj.', '流浪者；漂泊的', 'GRE', 'He lived as a vagabond for years.', '他多年来一直过着流浪者的生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 5, 'vagary', '/ˈveɪɡəri/', 'vag (漫游) + ary → 思绪游移不定的异想', 'n.', '奇思异想；反复无常', 'GRE', 'Farmers depend on the vagaries of weather.', '农民依赖于天气的反复无常。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 6, 'vagrancy', '/ˈveɪɡrənsi/', 'vagrant (流浪的) + cy → 流浪状态', 'n.', '流浪；游荡罪', 'GRE', 'He was arrested for vagrancy downtown.', '他因在市中心流浪而被捕。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 7, 'divagate', '/ˈdaɪvəɡeɪt/', 'di (分开) + vag (漫游) + ate → 偏离主题游走', 'v.', '离题；漫谈', 'GRE', 'The lecturer tended to divagate from the topic.', '这位讲师容易偏离主题漫谈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vag-'), 8, 'extravagance', '/ɪkˈstrævəɡəns/', 'extravagant (奢侈的) + ce → 奢侈行为', 'n.', '奢侈；挥霍', 'GRE', 'His extravagance quickly drained his savings.', '他的挥霍很快耗尽了积蓄。', 0, 0);

-- 273. -culp- (过错/责备)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-culp-', '过错/责备', 'culp 过错责备罪责明，罪犯有责任归咎清，开脱指控免罪在，可指责的记分明。', 273);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-culp-'), 1, 'culprit', '/ˈkʌlprɪt/', 'culp (过错) + rit → 犯有过错的人', 'n.', '罪犯；犯错者；肇事者', '六级/雅思', 'Police finally caught the culprit.', '警方终于抓住了肇事者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 2, 'culpable', '/ˈkʌlpəbl/', 'culp (过错) + able → 应负过错责任的', 'adj.', '有过失的；该受责备的', 'GRE', 'The driver was found culpable for the crash.', '司机被认定对这起车祸负有过失责任。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 3, 'inculpate', '/ɪnˈkʌlpeɪt/', 'in (向内/加于) + culp (过错) + ate → 把罪责加在某人身上', 'v.', '使负罪；指控', 'GRE', 'New evidence may inculpate the suspect.', '新证据可能会指控该嫌疑人有罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 4, 'exculpate', '/ˈekskʌlpeɪt/', 'ex (去除) + culp (过错) + ate → 去除罪责使其清白', 'v.', '证明无罪；开脱', 'GRE', 'The witness testimony exculpated him completely.', '证人证词完全证明了他的清白。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 5, 'culpability', '/ˌkʌlpəˈbɪləti/', 'culpable (有过错的) + ity → 应负的责任程度', 'n.', '罪责；过失', 'GRE', 'The court assessed his degree of culpability.', '法院评估了他应负的罪责程度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 6, 'culpably', '/ˈkʌlpəbli/', 'culpable (有过错的) + ly → 有过失地', 'adv.', '有过失地；该受责备地', 'GRE', 'He acted culpably negligent toward safety.', '他在安全方面的表现有过失且疏忽。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 7, 'inculpatory', '/ɪnˈkʌlpətɔːri/', 'inculpate (指控) + ory → 用来指控定罪的', 'adj.', '归罪的；指控性的', 'GRE', 'Prosecutors presented inculpatory evidence.', '检方出示了指控性证据。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culp-'), 8, 'exculpatory', '/ɪkˈskʌlpətɔːri/', 'exculpate (开脱) + ory → 用来证明无罪的', 'adj.', '辩解的；开脱罪责的', 'GRE', 'The lawyer found exculpatory evidence.', '律师找到了能证明无罪的证据。', 0, 0);

-- 274. -funct- (运转/执行)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-funct-', '运转/执行', 'funct 运转执行功能明，功能故障失灵清，官员功能正常在，机能失调性记分明。', 274);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-funct-'), 1, 'function', '/ˈfʌŋkʃn/', 'funct (运转/执行) + ion → 正常运转发挥的作用', 'n./v.', '功能；职责；运转', '初中/托业', 'The key function of this app is messaging.', '这款应用的主要功能是发送消息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 2, 'malfunction', '/ˌmælˈfʌŋkʃn/', 'mal (坏) + funct (运转) + ion → 运转不良故障', 'n./v.', '故障；失灵', '六级/雅思', 'The engine malfunction caused the delay.', '发动机故障造成了延误。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 3, 'defunct', '/dɪˈfʌŋkt/', 'de (去除/停止) + funct (运转) → 已经停止运转的', 'adj.', '不复存在的；已停止运作的', 'GRE', 'The defunct factory was later demolished.', '这座废弃的工厂后来被拆除了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 4, 'functionary', '/ˈfʌŋkʃəneri/', 'funct (执行) + ionary → 执行公务的人员', 'n.', '官员；公职人员', 'GRE', 'A low-level functionary processed the request.', '一名基层官员处理了这项申请。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 5, 'functional', '/ˈfʌŋkʃənl/', 'function (功能) + al → 功能正常实用的', 'adj.', '功能性的；实用的；正常运转的', '四级/托业', 'The design is both elegant and functional.', '这个设计既优雅又实用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 6, 'dysfunctional', '/dɪsˈfʌŋkʃənl/', 'dys (不良) + functional (功能性的) → 功能运作不良的', 'adj.', '机能失调的；不正常运作的', '六级/雅思', 'He grew up in a dysfunctional family.', '他在一个功能失调的家庭中长大。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 7, 'nonfunctional', '/ˌnɑːnˈfʌŋkʃənl/', 'non (不) + functional (功能性的) → 不能正常运作的', 'adj.', '不起作用的；无功能的', 'GRE', 'The old elevator is now nonfunctional.', '这台旧电梯现在已经无法运作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-funct-'), 8, 'functionality', '/ˌfʌŋkʃəˈnæləti/', 'functional (功能性的) + ity → 具备的功能特性', 'n.', '功能性；实用性', '六级/雅思', 'The update added new functionality to the app.', '此次更新为应用增加了新功能。', 0, 0);

-- 275. -ortho- (正确/直)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ortho-', '正确/直', 'ortho 正确笔直矫正明，矫正拼写法正统清，非正统正交矫形在，正统性矫正器记分明。', 275);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ortho-'), 1, 'orthodox', '/ˈɔːrθədɑːks/', 'ortho (正确) + dox (观点) → 被认为是正确的正统观点', 'adj.', '正统的；传统的', '六级/雅思', 'He follows orthodox medical treatment.', '他遵循正统的医疗方案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 2, 'orthopedic', '/ˌɔːrθəˈpiːdɪk/', 'ortho (矫正/直) + ped (儿童/足) + ic → 矫正骨骼使其正直的', 'adj.', '矫形外科的；骨科的', '六级/雅思', 'She saw an orthopedic surgeon for her knee.', '她因膝盖问题去看了骨科医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 3, 'orthography', '/ɔːrˈθɑːɡrəfi/', 'ortho (正确) + graphy (书写) → 正确拼写书写系统', 'n.', '正字法；拼写法', 'GRE', 'English orthography can be inconsistent.', '英语的拼写规则有时并不一致。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 4, 'orthodontist', '/ˌɔːrθəˈdɑːntɪst/', 'ortho (矫正) + dont (牙齿) + ist → 矫正牙齿的医生', 'n.', '牙齿矫正医师', '六级/雅思', 'The orthodontist fitted her with braces.', '牙齿矫正医师给她装上了牙套。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 5, 'unorthodox', '/ʌnˈɔːrθədɑːks/', 'un (不) + orthodox (正统的) → 不正统的', 'adj.', '非正统的；不落俗套的', 'GRE', 'The coach used unorthodox training methods.', '教练使用了非正统的训练方法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 6, 'orthogonal', '/ɔːrˈθɑːɡənl/', 'ortho (直/垂直) + gonal (角的) → 成直角垂直的', 'adj.', '正交的；直角的', 'GRE', 'The two lines are mathematically orthogonal.', '这两条线在数学上是正交的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 7, 'orthodoxy', '/ˈɔːrθədɑːksi/', 'orthodox (正统的) + y → 正统性；正统观念', 'n.', '正统观念；传统信仰', 'GRE', 'The scholar challenged religious orthodoxy.', '这位学者挑战了宗教正统观念。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ortho-'), 8, 'orthotic', '/ɔːrˈθɑːtɪk/', 'ortho (矫正) + tic → 矫正身体功能的支具', 'adj./n.', '矫形的；矫形器具', 'GRE', 'He wears an orthotic insole for flat feet.', '他为扁平足佩戴矫形鞋垫。', 0, 0);

-- 276. -mand- (命令)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mand-', '命令', 'mand 命令指令托付明，命令需求训令清，遣返强制性反命令在，训令委托记分明。', 276);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mand-'), 1, 'command', '/kəˈmænd/', 'com (加强) + mand (命令) → 下达命令', 'v./n.', '命令；指挥；掌握', '初中/托业', 'The general gave the command to attack.', '将军下达了进攻的命令。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 2, 'demand', '/dɪˈmænd/', 'de (加强) + mand (命令) → 强烈要求命令', 'v./n.', '要求；需求', '四级/托业', 'Workers demanded higher wages.', '工人们要求提高工资。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 3, 'mandate', '/ˈmændeɪt/', 'mand (命令) + ate → 正式下达的命令授权', 'n./v.', '授权；命令；要求', '六级/雅思', 'The government has a mandate to reform.', '政府拥有进行改革的授权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 4, 'commandment', '/kəˈmændmənt/', 'command (命令) + ment → 命令规诫', 'n.', '戒律；诫命', '六级/雅思', 'The Ten Commandments are central to the faith.', '十诫是这一信仰的核心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 5, 'mandatory', '/ˈmændətɔːri/', 'mandate (命令) + ory → 强制命令的', 'adj.', '强制性的；义务的', '六级/雅思', 'Wearing a seatbelt is mandatory.', '系安全带是强制性的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 6, 'remand', '/rɪˈmænd/', 're (回) + mand (命令) → 命令送回羁押', 'v./n.', '将（案件）发回；还押候审', 'GRE', 'The court remanded the suspect in custody.', '法院下令将嫌疑人还押候审。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 7, 'countermand', '/ˈkaʊntərmænd/', 'counter (反对) + mand (命令) → 反对撤销原命令', 'v.', '撤销（命令）；取消', 'GRE', 'The officer countermanded the earlier order.', '长官撤销了先前的命令。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mand-'), 8, 'mandamus', '/mænˈdeɪməs/', 'mand (命令) + amus → 法院发出的强制令', 'n.', '（法律）执行令；强制令', 'GRE', 'The court issued a writ of mandamus.', '法院发出了一份强制执行令。', 0, 0);

-- 277. -mir-/-mira- (惊奇)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mir-/-mira-', '惊奇', 'mir mira 惊奇惊讶奇迹明，钦佩奇迹镜子清，海市蜃楼惊叹赞美在，惊奇不可思议记分明。', 277);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 1, 'admire', '/ədˈmaɪr/', 'ad (向) + mir (惊奇) + e → 对某人心生惊叹', 'v.', '钦佩；欣赏', '初中/托业', 'I admire her determination and courage.', '我钦佩她的决心和勇气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 2, 'miracle', '/ˈmɪrəkl/', 'mira (惊奇) + cle → 令人惊奇的奇迹', 'n.', '奇迹', '四级/托业', 'Doctors called her recovery a miracle.', '医生称她的康复是一个奇迹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 3, 'mirror', '/ˈmɪrər/', 'mir (惊奇/映照) + ror → 映照出影像令人惊叹的器物', 'n./v.', '镜子；反映', '初中/托业', 'She looked at herself in the mirror.', '她照了照镜子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 4, 'mirage', '/mɪˈrɑːʒ/', 'mir (惊奇) + age → 令人惊讶的光学幻象', 'n.', '海市蜃楼；幻象', '六级/雅思', 'The desert heat created a shimmering mirage.', '沙漠的热浪制造出闪烁的海市蜃楼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 5, 'marvel', '/ˈmɑːrvl/', 'marv (=mir 惊奇) + el → 令人惊叹的事物', 'v./n.', '惊叹；奇迹；奇观', '六级/雅思', 'Tourists marvel at the ancient pyramids.', '游客们对古老的金字塔惊叹不已。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 6, 'admiration', '/ˌædməˈreɪʃn/', 'admire (钦佩) + ation → 钦佩之情', 'n.', '钦佩；赞赏', '六级/雅思', 'She watched the performance with admiration.', '她满怀钦佩地观看了这场表演。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 7, 'miraculous', '/mɪˈrækjələs/', 'miracle (奇迹) + ous → 奇迹般的', 'adj.', '奇迹般的；不可思议的', 'GRE', 'The team staged a miraculous comeback.', '这支队伍上演了一场奇迹般的逆转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mir-/-mira-'), 8, 'admirable', '/ˈædmərəbl/', 'admire (钦佩) + able → 值得钦佩的', 'adj.', '令人钦佩的', '六级/雅思', 'She showed admirable patience with the children.', '她对孩子们表现出了令人钦佩的耐心。', 0, 0);

-- 278. -plore- (哭喊/恳求)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plore-', '哭喊/恳求', 'plore 哭喊恳求哀求明，探索哀叹恳求清，探险可悲恳求地在，探索者悲叹记分明。', 278);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plore-'), 1, 'explore', '/ɪkˈsplɔːr/', 'ex (向外) + plore (哭喊/探寻) → 大声呼喊着向外探寻', 'v.', '探索；探讨', '初中/托业', 'They explored the ancient cave together.', '他们一起探索了那个古老的洞穴。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 2, 'deplore', '/dɪˈplɔːr/', 'de (加强) + plore (哭喊) → 为某事痛心哭诉', 'v.', '谴责；痛惜', '六级/雅思', 'Leaders deplored the violence in the city.', '领导人谴责了这座城市的暴力行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 3, 'implore', '/ɪmˈplɔːr/', 'im (向内) + plore (哭喊) → 含泪恳求', 'v.', '恳求；哀求', '六级/雅思', 'She implored him to stay a little longer.', '她恳求他再多留一会儿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 4, 'exploration', '/ˌekspləˈreɪʃn/', 'explore (探索) + ation → 探索活动', 'n.', '探索；考察', '四级/托业', 'Space exploration fascinates many children.', '太空探索令许多孩子着迷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 5, 'deplorable', '/dɪˈplɔːrəbl/', 'deplore (痛惜) + able → 令人痛心悲叹的', 'adj.', '令人悲叹的；糟糕透顶的', 'GRE', 'The housing conditions were deplorable.', '住房条件糟糕透顶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 6, 'exploratory', '/ɪkˈsplɔːrətɔːri/', 'explore (探索) + atory → 探索性的', 'adj.', '探索性的；探查性的', '六级/雅思', 'Doctors performed an exploratory surgery.', '医生进行了探查性手术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 7, 'imploringly', '/ɪmˈplɔːrɪŋli/', 'implore (恳求) + ingly → 以恳求的方式', 'adv.', '恳求地；哀求地', 'GRE', 'The child looked at her mother imploringly.', '孩子恳求地看着母亲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plore-'), 8, 'explorer', '/ɪkˈsplɔːrər/', 'explore (探索) + er → 从事探索的人', 'n.', '探险家；勘探者', '四级/托业', 'The explorer discovered a hidden valley.', '这位探险家发现了一个隐秘的山谷。', 0, 0);

-- 279. -sper- (希望)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sper-', '希望', 'sper 希望繁荣期望明，绝望绝望的繁荣清，失望繁荣的孤注一掷在，悲观繁荣记分明。', 279);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sper-'), 1, 'despair', '/dɪˈsper/', 'de (失去) + sper (希望) + e → 失去希望', 'n./v.', '绝望', '四级/托业', 'She felt a deep sense of despair.', '她感到一种深深的绝望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 2, 'desperate', '/ˈdespərət/', 'de (失去) + sper (希望) + ate → 绝望中孤注一掷的', 'adj.', '绝望的；不顾一切的；极度渴望的', '四级/托业', 'They made a desperate attempt to escape.', '他们做出了不顾一切的逃跑尝试。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 3, 'prosper', '/ˈprɑːspər/', 'pro (向前) + sper (希望) → 带着希望向前发展繁荣', 'v.', '繁荣；兴旺', '六级/雅思', 'The small business began to prosper.', '这家小企业开始繁荣兴旺。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 4, 'prosperity', '/prɑːˈsperəti/', 'prosper (繁荣) + ity → 繁荣的状态', 'n.', '繁荣；兴旺', '六级/雅思', 'The region enjoyed years of prosperity.', '这个地区经历了多年的繁荣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 5, 'desperation', '/ˌdespəˈreɪʃn/', 'desperate (绝望的) + ion → 绝望的状态', 'n.', '绝望；孤注一掷', '六级/雅思', 'In desperation, he sold his car.', '出于绝望，他卖掉了自己的车。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 6, 'prosperous', '/ˈprɑːspərəs/', 'prosper (繁荣) + ous → 繁荣的', 'adj.', '繁荣的；成功的', '六级/雅思', 'They wished him a prosperous new year.', '他们祝愿他新年繁荣昌盛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 7, 'despairing', '/dɪˈsperɪŋ/', 'despair (绝望) + ing → 流露绝望的', 'adj.', '绝望的；令人绝望的', 'GRE', 'She gave a despairing sigh.', '她发出了一声绝望的叹息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sper-'), 8, 'desperado', '/ˌdespəˈrɑːdoʊ/', 'desperate (不顾一切的) + ado → 不顾一切的亡命之徒', 'n.', '亡命之徒；亡命暴徒', 'GRE', 'The old film featured a lone desperado.', '那部老电影以一个孤独的亡命之徒为主角。', 0, 0);

-- 280. -found-/-fund- (底部/建立)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-found-/-fund-', '底部/建立', 'found fund 底部建立基础明，基础建立基金清，创始人深刻混淆在，毫无根据的根本的记分明。', 280);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 1, 'found', '/faʊnd/', 'found (打下根基) → 建立', 'v.', '建立；创立', '四级/托业', 'The company was founded in 1990.', '该公司成立于1990年。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 2, 'foundation', '/faʊnˈdeɪʃn/', 'found (建立) + ation → 建立的基础', 'n.', '基础；地基；基金会', '四级/托业', 'They laid the foundation for the new building.', '他们为新建筑打下了地基。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 3, 'fund', '/fʌnd/', 'fund (根基/资金底子) → 资金', 'n./v.', '基金；资金；资助', '四级/托业', 'The charity relies on a trust fund.', '这家慈善机构依靠一笔信托基金。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 4, 'fundamental', '/ˌfʌndəˈmentl/', 'fund (基础) + amental → 作为基础根本的', 'adj./n.', '基本的；根本的；基本原理', '四级/托业', 'Trust is fundamental to any relationship.', '信任是任何关系的根本。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 5, 'profound', '/prəˈfaʊnd/', 'pro (向前/深入) + found (底部) → 深入到底部深刻的', 'adj.', '深刻的；深远的；渊博的', '六级/雅思', 'The book had a profound impact on readers.', '这本书对读者产生了深远的影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 6, 'founder', '/ˈfaʊndər/', 'found (建立) + er → 建立者/创始人', 'n./v.', '创始人；奠基者；失败沉没', '四级/托业', 'The company founder gave a speech.', '公司创始人发表了讲话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 7, 'confound', '/kənˈfaʊnd/', 'con (完全) + found (建立/混合根基) → 把事情彻底搅乱混淆', 'v.', '使困惑；使混淆；驳倒', 'GRE', 'The results confounded researchers expectations.', '这个结果让研究人员的预期落空了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-found-/-fund-'), 8, 'unfounded', '/ʌnˈfaʊndɪd/', 'un (不) + found (有根基的) + ed → 没有根基依据的', 'adj.', '没有根据的；无稽的', '六级/雅思', 'The rumors turned out to be unfounded.', '这些谣言最终被证实是毫无根据的。', 0, 0);

-- ========================================================
-- Batch 17: Roots 281 to 300 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部20个为全新词根）
-- ========================================================

-- 281. -prehend-/-prehens- (抓住/理解)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-prehend-/-prehens-', '抓住/理解', 'prehend prehens 抓住理解掌握明，理解逮捕全面清，可谴责的忧虑的抓取在，理解力忧虑记分明。', 281);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 1, 'comprehend', '/ˌkɑːmprɪˈhend/', 'com (完全) + prehend (抓住) → 完全抓住理解含义', 'v.', '理解；领会', '四级/托业', 'Young children may not comprehend death.', '幼儿可能无法理解死亡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 2, 'apprehend', '/ˌæprɪˈhend/', 'ap (向) + prehend (抓住) → 抓住嫌犯/抓住理解', 'v.', '逮捕；理解；担忧', '六级/雅思', 'Police apprehended the suspect quickly.', '警方迅速逮捕了嫌疑人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 3, 'reprehensible', '/ˌreprɪˈhensəbl/', 're (反复) + prehens (抓住/指责) + ible → 值得反复谴责抓住把柄的', 'adj.', '应受谴责的；不道德的', 'GRE', 'His behavior at the party was reprehensible.', '他在聚会上的行为应受谴责。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 4, 'comprehensive', '/ˌkɑːmprɪˈhensɪv/', 'comprehend (理解) + ive → 全面涵盖理解的', 'adj.', '全面的；综合的', '四级/托业', 'The report offers a comprehensive analysis.', '这份报告提供了全面的分析。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 5, 'apprehensive', '/ˌæprɪˈhensɪv/', 'apprehend (担忧) + ive → 心里抓着不安的', 'adj.', '忧虑的；担心的', '六级/雅思', 'She felt apprehensive before the interview.', '面试前她感到忧虑不安。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 6, 'prehensile', '/prɪˈhensl/', 'prehens (抓住) + ile → 能用来抓取的', 'adj.', '（动物肢体）能抓握的', 'GRE', 'Monkeys have a prehensile tail for climbing.', '猴子有能抓握的尾巴用来攀爬。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 7, 'comprehension', '/ˌkɑːmprɪˈhenʃn/', 'comprehend (理解) + ion → 理解能力', 'n.', '理解；领悟力', '四级/托业', 'The exam tests reading comprehension.', '这场考试测试阅读理解能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-prehend-/-prehens-'), 8, 'apprehension', '/ˌæprɪˈhenʃn/', 'apprehend (担忧/逮捕) + ion → 忧虑的心情', 'n.', '忧虑；逮捕；理解', '六级/雅思', 'There is growing apprehension about the economy.', '人们对经济的忧虑日益加深。', 0, 0);

-- 282. -rog-/-rogat- (询问/要求)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-rog-/-rogat-', '询问/要求', 'rog rogat 询问要求提出明，审问傲慢废除清，特权代理贬损在，傲慢审问记分明。', 282);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 1, 'interrogate', '/ɪnˈterəɡeɪt/', 'inter (在中间) + rogat (询问) + e → 反复追问审问', 'v.', '审问；盘问', '六级/雅思', 'Police interrogated the witness for hours.', '警方审问了这名证人数小时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 2, 'arrogant', '/ˈærəɡənt/', 'ar (向) + rogant (要求/自以为是) → 自以为是地向人提要求的', 'adj.', '傲慢的；自大的', '四级/托业', 'His arrogant attitude annoyed colleagues.', '他傲慢的态度惹恼了同事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 3, 'abrogate', '/ˈæbrəɡeɪt/', 'ab (离开) + rogat (提出法案) + e → 通过提案废除法律', 'v.', '废除（法律/协议）', 'GRE', 'The new government abrogated the old treaty.', '新政府废除了旧条约。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 4, 'prerogative', '/prɪˈrɑːɡətɪv/', 'pre (优先) + rogat (要求) + ive → 优先要求的特权', 'n.', '特权；特有的权利', 'GRE', 'It is the manager prerogative to decide.', '这是经理的特权来做决定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 5, 'surrogate', '/ˈsɜːrəɡət/', 'sur (代替) + rogat (提出/要求) + e → 代替行使要求权的人', 'n./adj.', '代理人；替代的', '六级/雅思', 'Grandparents acted as surrogate parents.', '祖父母充当了代理父母。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 6, 'derogatory', '/dɪˈrɑːɡətɔːri/', 'de (向下) + rogat (提出) + ory → 提出贬低他人的言辞', 'adj.', '贬损的；侮辱性的', '六级/雅思', 'He made derogatory remarks about colleagues.', '他对同事发表了贬损性的言论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 7, 'arrogate', '/ˈærəɡeɪt/', 'ar (向) + rogat (要求) + e → 擅自要求据为己有', 'v.', '妄称；擅自据为己有', 'GRE', 'He arrogated power without authorization.', '他未经授权就擅自揽权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rog-/-rogat-'), 8, 'interrogation', '/ɪnˌterəˈɡeɪʃn/', 'interrogate (审问) + ion → 审问过程', 'n.', '审问；讯问', '六级/雅思', 'The suspect was held for interrogation.', '嫌疑人被扣留接受审问。', 0, 0);

-- 283. -vinc-/-vict- (征服)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vinc-/-vict-', '征服', 'vinc vict 征服战胜说服明，说服定罪胜利清，驱逐坚信不移的胜利在，说服力定罪记分明。', 283);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 1, 'convince', '/kənˈvɪns/', 'con (完全) + vinc (征服) + e → 用道理完全征服对方的想法', 'v.', '说服；使确信', '四级/托业', 'She convinced him to change his mind.', '她说服他改变了主意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 2, 'convict', '/kənˈvɪkt/', 'con (完全) + vict (征服/证明有罪) → 完全证明有罪', 'v./n.', '定罪；罪犯', '六级/雅思', 'The jury convicted him of fraud.', '陪审团判定他犯有欺诈罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 3, 'victory', '/ˈvɪktəri/', 'vict (征服) + ory → 征服取得的胜利', 'n.', '胜利', '初中/托业', 'The team celebrated a hard-earned victory.', '球队庆祝了来之不易的胜利。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 4, 'invincible', '/ɪnˈvɪnsəbl/', 'in (不) + vinc (征服) + ible → 不可被征服的', 'adj.', '不可战胜的；无敌的', '六级/雅思', 'The champion seemed truly invincible.', '这位冠军看起来真的所向无敌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 5, 'evict', '/ɪˈvɪkt/', 'e (向外) + vict (征服/驱逐) → 用法律手段驱逐出去', 'v.', '驱逐；逐出（房客）', '六级/雅思', 'The landlord evicted tenants for nonpayment.', '房东因租客欠租将其驱逐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 6, 'conviction', '/kənˈvɪkʃn/', 'convict (定罪/说服) + ion → 定罪或坚定的信念', 'n.', '定罪；坚定的信念', '六级/雅思', 'He spoke with great conviction.', '他说话时带着坚定的信念。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 7, 'victorious', '/vɪkˈtɔːriəs/', 'victor (胜利者) + ious → 取得胜利的', 'adj.', '胜利的；获胜的', '六级/雅思', 'The victorious team lifted the trophy.', '获胜的队伍举起了奖杯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vinc-/-vict-'), 8, 'convincing', '/kənˈvɪnsɪŋ/', 'convince (说服) + ing → 有说服力的', 'adj.', '令人信服的；有说服力的', '四级/托业', 'She gave a convincing argument.', '她提出了一个令人信服的论点。', 0, 0);

-- 284. -und- (波浪/充满)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-und-', '波浪/充满', 'und 波浪充满大量明，丰富多余泛滥清，波动淹没冗余在，波浪起伏过剩记分明。', 284);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-und-'), 1, 'abundant', '/əˈbʌndənt/', 'ab (离开) + und (波浪/充满) + ant → 如波浪般大量涌出的', 'adj.', '丰富的；大量的', '四级/托业', 'The region has abundant natural resources.', '该地区拥有丰富的自然资源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 2, 'redundant', '/rɪˈdʌndənt/', 're (反复) + und (波浪/充满) + ant → 反复充满多余出来的', 'adj.', '多余的；累赘的；被裁员的', '六级/雅思', 'Remove redundant words from the sentence.', '删除句子中多余的词语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 3, 'undulate', '/ˈʌndʒuleɪt/', 'und (波浪) + ulate → 像波浪一样起伏', 'v.', '（使）波动；起伏', 'GRE', 'The hills undulate gently across the landscape.', '丘陵在大地上缓缓起伏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 4, 'inundate', '/ˈɪnʌndeɪt/', 'in (向内) + und (波浪) + ate → 波浪涌入淹没', 'v.', '淹没；（事物）大量涌入', '六级/雅思', 'Floods inundated the coastal town.', '洪水淹没了这座沿海城镇。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 5, 'abundance', '/əˈbʌndəns/', 'abundant (丰富的) + ce → 丰富的状态', 'n.', '丰富；大量', '四级/托业', 'There is an abundance of fresh fruit here.', '这里有大量新鲜水果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 6, 'redundancy', '/rɪˈdʌndənsi/', 'redundant (多余的) + cy → 多余的状态', 'n.', '多余；裁员；冗余', '六级/雅思', 'The merger led to staff redundancy.', '合并导致了员工裁员。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 7, 'undulating', '/ˈʌndʒuleɪtɪŋ/', 'undulate (起伏) + ing → 波浪起伏的', 'adj.', '起伏的；波动的', 'GRE', 'They drove through undulating countryside.', '他们驱车穿过起伏的乡间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-und-'), 8, 'superabundant', '/ˌsuːpərəˈbʌndənt/', 'super (超出) + abundant (丰富的) → 超出需要的过剩的', 'adj.', '过剩的；极其丰富的', 'GRE', 'The harvest produced a superabundant crop.', '这次收获产生了过剩的农作物。', 0, 0);

-- 285. -sua-/-suas- (劝说)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sua-/-suas-', '劝说', 'sua suas 劝说说服劝导明，说服劝阻说服力清，劝阻的无说服力地说服性在，劝阻性记分明。', 285);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 1, 'persuade', '/pərˈsweɪd/', 'per (彻底) + suade (=sua 劝说) → 彻底说服使人信服', 'v.', '说服；劝说', '四级/托业', 'She persuaded him to apply for the job.', '她说服他去申请这份工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 2, 'dissuade', '/dɪˈsweɪd/', 'dis (反) + suade (劝说) → 反过来劝说打消念头', 'v.', '劝阻；说服……不要做', '六级/雅思', 'They tried to dissuade her from quitting.', '他们试图劝阻她不要辞职。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 3, 'persuasive', '/pərˈsweɪsɪv/', 'persuade (说服) + ive → 有说服力的', 'adj.', '有说服力的', '六级/雅思', 'He made a persuasive case for change.', '他为变革提出了一个有说服力的理由。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 4, 'persuasion', '/pərˈsweɪʒn/', 'persuade (说服) + ion → 说服的行为或能力', 'n.', '说服；劝说；信念', '六级/雅思', 'Gentle persuasion worked better than force.', '温和的劝说比强迫更有效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 5, 'dissuasion', '/dɪˈsweɪʒn/', 'dissuade (劝阻) + sion → 劝阻的行为', 'n.', '劝阻', 'GRE', 'His dissuasion came too late to help.', '他的劝阻来得太晚已帮不上忙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 6, 'unpersuasive', '/ˌʌnpərˈsweɪsɪv/', 'un (不) + persuasive (有说服力的) → 没有说服力的', 'adj.', '缺乏说服力的', 'GRE', 'The argument was weak and unpersuasive.', '这个论点薄弱且缺乏说服力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 7, 'persuasively', '/pərˈsweɪsɪvli/', 'persuasive (有说服力的) + ly → 有说服力地', 'adv.', '有说服力地', '六级/雅思', 'She argued persuasively for the proposal.', '她为这项提议进行了有说服力的辩护。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sua-/-suas-'), 8, 'dissuasive', '/dɪˈsweɪsɪv/', 'dissuade (劝阻) + sive → 起劝阻作用的', 'adj.', '劝阻性的；起威慑作用的', 'GRE', 'Fines act as a dissuasive measure.', '罚款起到了劝阻性的作用。', 0, 0);

-- 286. -radi- (光线/辐射)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-radi-', '光线/辐射', 'radi 光线辐射射线明，半径光芒发光清，辐射放射状辐照在，放射科射线状记分明。', 286);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-radi-'), 1, 'radius', '/ˈreɪdiəs/', 'radi (光线/辐条) + us → 从中心辐射出的半径', 'n.', '半径；范围', '六级/雅思', 'The circle has a radius of five meters.', '这个圆的半径为五米。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 2, 'radiant', '/ˈreɪdiənt/', 'radi (光线) + ant → 向外发光的', 'adj.', '光芒四射的；容光焕发的', '六级/雅思', 'She had a radiant smile on her face.', '她脸上洋溢着灿烂的笑容。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 3, 'radiate', '/ˈreɪdieɪt/', 'radi (光线) + ate → 向四周发出光热', 'v.', '辐射；散发；流露', '六级/雅思', 'The stove radiated warmth across the room.', '炉子向整个房间散发出温暖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 4, 'radiation', '/ˌreɪdiˈeɪʃn/', 'radiate (辐射) + ion → 辐射现象', 'n.', '辐射；放射线', '六级/雅思', 'The patient received radiation therapy.', '病人接受了放射治疗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 5, 'radioactive', '/ˌreɪdioʊˈæktɪv/', 'radio (辐射) + active (活跃的) → 持续释放辐射的', 'adj.', '放射性的', '六级/雅思', 'Radioactive waste must be stored safely.', '放射性废料必须安全存放。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 6, 'radial', '/ˈreɪdiəl/', 'radi (辐条/射线) + al → 从中心向外辐射的', 'adj.', '放射状的；半径的', 'GRE', 'The wheel has a radial spoke pattern.', '这个轮子有放射状的辐条图案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 7, 'irradiate', '/ɪˈreɪdieɪt/', 'ir (向内) + radi (辐射) + ate → 用辐射照射处理', 'v.', '照射；辐照', 'GRE', 'Food can be irradiated to kill bacteria.', '食物可以通过辐照来杀灭细菌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-radi-'), 8, 'radiography', '/ˌreɪdiˈɑːɡrəfi/', 'radio (辐射) + graphy (记录) → 用射线记录成像', 'n.', '放射照相术；X光摄影', 'GRE', 'Radiography helps diagnose broken bones.', '放射照相术有助于诊断骨折。', 0, 0);

-- 287. -mens-/-mensur- (测量)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mens-/-mensur-', '测量', 'mens mensur 测量尺度计量明，巨大维度相称清，测量法不相称可通约的在，维度性相称的记分明。', 287);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 1, 'immense', '/ɪˈmens/', 'im (不) + mens (测量) + e → 大到无法测量的', 'adj.', '巨大的；无边无际的', '四级/托业', 'The project requires an immense amount of work.', '这个项目需要巨大的工作量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 2, 'dimension', '/daɪˈmenʃn/', 'di (完全) + mens (测量) + ion → 测量出的尺寸维度', 'n.', '尺寸；维度；方面', '六级/雅思', 'Measure the dimensions of the room first.', '先测量房间的尺寸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 3, 'commensurate', '/kəˈmenʃərət/', 'com (共同) + mensur (测量) + ate → 测量尺度相当对称的', 'adj.', '相称的；相当的', 'GRE', 'Her salary is commensurate with her experience.', '她的薪资与经验相称。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 4, 'mensuration', '/ˌmenʃəˈreɪʃn/', 'mensur (测量) + ation → 测量的方法', 'n.', '测量法；求积法', 'GRE', 'Mensuration is a key topic in geometry.', '测量法是几何学中的一个重要主题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 5, 'dimensional', '/daɪˈmenʃənl/', 'dimension (维度) + al → 维度的', 'adj.', '维度的；空间的', '六级/雅思', 'The software creates three-dimensional models.', '该软件创建三维模型。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 6, 'incommensurate', '/ˌɪnkəˈmenʃərət/', 'in (不) + commensurate (相称的) → 不相称的', 'adj.', '不相称的；不成比例的', 'GRE', 'His pay seemed incommensurate with his effort.', '他的薪酬似乎与他的努力不相称。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 7, 'commensurable', '/kəˈmenʃərəbl/', 'commensurate (相称的) + able → 能够用同一标准测量比较的', 'adj.', '可通约的；可比较的', 'GRE', 'The two systems are not easily commensurable.', '这两个系统不易用同一标准比较。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mens-/-mensur-'), 8, 'immensity', '/ɪˈmensəti/', 'immense (巨大的) + ity → 巨大的程度', 'n.', '巨大；无限', 'GRE', 'The immensity of the ocean is overwhelming.', '海洋的浩瀚令人震撼。', 0, 0);

-- 288. -cub-/-cumb- (躺卧)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cub-/-cumb-', '躺卧', 'cub cumb 躺卧卧倒孵化明，孵化屈服卧室清，现任者斜倚妾室在，孵化期孵化器记分明。', 288);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 1, 'incubate', '/ˈɪŋkjubeɪt/', 'in (在内) + cub (躺卧) + ate → 伏卧孵化蛋', 'v.', '孵化；培育', '六级/雅思', 'Hens incubate their eggs for weeks.', '母鸡孵蛋需要数周时间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 2, 'succumb', '/səˈkʌm/', 'sub (在下面) + cumb (躺卧) → 倒下屈服', 'v.', '屈服；因……死去', '六级/雅思', 'He finally succumbed to the pressure.', '他最终屈服于压力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 3, 'recumbent', '/rɪˈkʌmbənt/', 're (向后) + cumb (躺卧) + ent → 向后躺卧的', 'adj.', '躺着的；斜倚的', 'GRE', 'The patient remained in a recumbent position.', '病人保持躺卧姿势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 4, 'incumbent', '/ɪnˈkʌmbənt/', 'in (在内/占据) + cumb (躺卧) + ent → 占据职位躺着不走的', 'adj./n.', '现任的；现任者；有责任的', 'GRE', 'The incumbent mayor won re-election easily.', '现任市长轻松赢得了连任。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 5, 'cubicle', '/ˈkjuːbɪkl/', 'cub (躺卧/卧室) + icle → 小小的卧室隔间', 'n.', '小隔间；小卧室', '六级/雅思', 'She works in a small office cubicle.', '她在一个狭小的办公室隔间工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 6, 'concubine', '/ˈkɑːŋkjubaɪn/', 'con (共同) + cub (躺卧) + ine → 同床共枕的非正式配偶', 'n.', '妾；情妇', 'GRE', 'The emperor had several concubines.', '皇帝有好几位妃嫔。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 7, 'incubation', '/ˌɪŋkjuˈbeɪʃn/', 'incubate (孵化) + ion → 孵化过程', 'n.', '孵化；（疾病）潜伏期', '六级/雅思', 'The virus has a short incubation period.', '这种病毒的潜伏期很短。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cub-/-cumb-'), 8, 'incubator', '/ˈɪŋkjubeɪtər/', 'incubate (孵化) + or → 孵化用的装置', 'n.', '孵化器；保温箱；培育场所', '六级/雅思', 'The premature baby was placed in an incubator.', '早产儿被放入了保温箱。', 0, 0);

-- 289. -ocul- (眼睛)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ocul-', '眼睛', 'ocul 眼睛视觉目光明，眼睛的双筒单筒清，验光师接种眼动的在，接种疫苗罕见记分明。', 289);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ocul-'), 1, 'ocular', '/ˈɑːkjələr/', 'ocul (眼睛) + ar → 眼睛的', 'adj.', '眼睛的；视觉的', 'GRE', 'The doctor examined his ocular health.', '医生检查了他的眼部健康状况。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 2, 'binocular', '/baɪˈnɑːkjələr/', 'bi (两) + ocul (眼睛) + ar → 用双眼看的', 'adj./n.', '双筒望远镜的；(复数)双筒望远镜', '六级/雅思', 'He watched birds through binoculars.', '他用双筒望远镜观察鸟类。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 3, 'monocular', '/məˈnɑːkjələr/', 'mono (单一) + ocul (眼睛) + ar → 只用一只眼看的', 'adj./n.', '单眼的；单筒望远镜', 'GRE', 'The pirate used a monocular telescope.', '海盗使用了一副单筒望远镜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 4, 'oculist', '/ˈɑːkjəlɪst/', 'ocul (眼睛) + ist → 专治眼睛的医生', 'n.', '眼科医生（旧称）', 'GRE', 'She visited an oculist for glasses.', '她去看眼科医生配眼镜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 5, 'inoculate', '/ɪˈnɑːkjuleɪt/', 'in (向内) + ocul (眼睛/嫁接芽眼) + ate → 像嫁接芽眼一样将疫苗植入', 'v.', '接种（疫苗）', '六级/雅思', 'Children are inoculated against measles.', '儿童接种疫苗预防麻疹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 6, 'inoculation', '/ɪˌnɑːkjuˈleɪʃn/', 'inoculate (接种) + ion → 接种过程', 'n.', '接种；预防接种', '六级/雅思', 'Inoculation rates rose during the campaign.', '疫苗接种率在此次运动期间上升。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 7, 'oculomotor', '/ˌɑːkjəloʊˈmoʊtər/', 'oculo (眼睛) + motor (运动的) → 控制眼球运动的', 'adj.', '动眼的（神经）', 'GRE', 'The oculomotor nerve controls eye movement.', '动眼神经控制眼球运动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ocul-'), 8, 'ocularly', '/ˈɑːkjələrli/', 'ocular (眼睛的) + ly → 以视觉方式', 'adv.', '以视觉方式；目视地', 'GRE', 'The defect is not ocularly detectable.', '这个缺陷无法用肉眼检测到。', 0, 0);

-- 290. -sperg-/-spers- (撒/散布)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sperg-/-spers-', '撒/散布', 'sperg spers 撒播散布分散明，分散稀疏诽谤清，散布其间分散的在，散布毁谤点缀记分明。', 290);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 1, 'disperse', '/dɪˈspɜːrs/', 'dis (分散) + spers (撒) + e → 向四处撒开分散', 'v.', '（使）散开；驱散', '六级/雅思', 'Police dispersed the crowd peacefully.', '警方和平地驱散了人群。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 2, 'sparse', '/spɑːrs/', 'spars (=spers 撒开) + e → 稀疏地散布的', 'adj.', '稀疏的；稀少的', '六级/雅思', 'The region has a sparse population.', '该地区人口稀少。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 3, 'aspersion', '/əˈspɜːrʒn/', 'a (向) + spers (撒) + ion → 把脏水泼向他人的诽谤', 'n.', '诽谤；中伤', 'GRE', 'He cast aspersions on her character.', '他对她的人品进行了诽谤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 4, 'dispersal', '/dɪˈspɜːrsl/', 'disperse (分散) + al → 分散的行为', 'n.', '分散；驱散', 'GRE', 'The seed dispersal depends on wind patterns.', '种子的传播分散取决于风的模式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 5, 'dispersion', '/dɪˈspɜːrʒn/', 'disperse (分散) + ion → 分散现象', 'n.', '分散；（光的）色散', '六级/雅思', 'A prism causes the dispersion of light.', '棱镜会导致光的色散。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 6, 'asperse', '/əˈspɜːrs/', 'a (向) + sperse (撒) → 把污蔑之词泼向某人', 'v.', '诽谤；中伤', 'GRE', 'The article aspersed his professional reputation.', '这篇文章诽谤了他的职业声誉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 7, 'intersperse', '/ˌɪntərˈspɜːrs/', 'inter (在中间) + sperse (撒) → 在中间散布点缀', 'v.', '散布；点缀', 'GRE', 'She interspersed jokes throughout her speech.', '她在演讲中穿插了一些笑话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sperg-/-spers-'), 8, 'interspersed', '/ˌɪntərˈspɜːrst/', 'intersperse (散布) + ed → 被散布点缀的', 'adj.', '散布的；点缀的', 'GRE', 'The park has benches interspersed among trees.', '公园里树木间散布着长椅。', 0, 0);

-- 291. -stud- (努力/学习)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-stud-', '努力/学习', 'stud 努力学习专注明，学生学习工作室清，刻苦钻研替补专心致志在，刻苦地深思熟虑的记分明。', 291);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-stud-'), 1, 'student', '/ˈstuːdnt/', 'stud (努力学习) + ent → 刻苦学习的人', 'n.', '学生', '初中/托业', 'She is a diligent college student.', '她是一名勤奋的大学生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 2, 'study', '/ˈstʌdi/', 'stud (努力) + y → 专心努力钻研', 'v./n.', '学习；研究；书房', '初中/托业', 'He likes to study late at night.', '他喜欢在深夜学习。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 3, 'studio', '/ˈstuːdioʊ/', 'stud (专心钻研) + io → 专心创作的工作室', 'n.', '工作室；录音室；演播室', '初中/托业', 'The artist works in a small studio.', '这位艺术家在一间小工作室里工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 4, 'studious', '/ˈstuːdiəs/', 'stud (努力学习) + ious → 勤奋好学的', 'adj.', '勤奋好学的；用心的', '六级/雅思', 'He was a quiet and studious child.', '他是个安静好学的孩子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 5, 'understudy', '/ˈʌndərstʌdi/', 'under (在下面) + study (钻研) → 暗中学习准备替补的人', 'n./v.', '替补演员；暗中准备接替', 'GRE', 'The understudy performed brilliantly that night.', '那晚替补演员表现得非常出色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 6, 'studiously', '/ˈstuːdiəsli/', 'studious (勤奋好学的) + ly → 专心刻苦地', 'adv.', '刻苦地；小心翼翼地', 'GRE', 'She studiously avoided the controversial topic.', '她小心翼翼地避开了那个有争议的话题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 7, 'etude', '/ˈeɪtuːd/', 'etude (=stud 练习曲) → 为练习技巧而作的乐曲', 'n.', '练习曲（音乐）', 'GRE', 'The pianist performed a Chopin etude.', '钢琴家演奏了一首肖邦练习曲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stud-'), 8, 'studied', '/ˈstʌdid/', 'study (钻研) + ed → 经过深思熟虑的', 'adj.', '深思熟虑的；故作姿态的', 'GRE', 'He gave a studied, careful response.', '他给出了一个深思熟虑、谨慎的回答。', 0, 0);

-- 292. -vulg- (平民/普通)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vulg-', '平民/普通', 'vulg 平民普通粗俗明，粗俗泄露庸俗清，颁布庸俗粗鄙地在，大众拉丁文记分明。', 292);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vulg-'), 1, 'vulgar', '/ˈvʌlɡər/', 'vulg (平民/普通) + ar → 普通百姓常用的粗俗的', 'adj.', '粗俗的；庸俗的', '六级/雅思', 'He told a vulgar joke at dinner.', '他在晚餐时讲了一个粗俗的笑话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 2, 'divulge', '/daɪˈvʌldʒ/', 'di (分开/向外) + vulg (公开/平民) + e → 向大众公开秘密', 'v.', '泄露；透露', '六级/雅思', 'She refused to divulge her source.', '她拒绝透露消息来源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 3, 'vulgarity', '/vʌlˈɡærəti/', 'vulgar (粗俗的) + ity → 粗俗的特质', 'n.', '粗俗；庸俗之言行', 'GRE', 'The film was criticized for its vulgarity.', '这部电影因其粗俗内容而受到批评。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 4, 'vulgarize', '/ˈvʌlɡəraɪz/', 'vulgar (粗俗的) + ize → 使变得粗俗庸俗', 'v.', '使庸俗化；使粗俗', 'GRE', 'Critics say the remake vulgarizes the classic.', '评论家称这部翻拍作品使经典变得庸俗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 5, 'promulgate', '/ˈproʊmlɡeɪt/', 'pro (向前) + mulgate (=vulg 公开) → 向公众正式颁布', 'v.', '颁布（法令）；传播', 'GRE', 'The king promulgated a new legal code.', '国王颁布了一部新法典。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 6, 'vulgarism', '/ˈvʌlɡərɪzəm/', 'vulgar (粗俗的) + ism → 粗俗的言辞', 'n.', '粗俗语；庸俗的说法', 'GRE', 'The script was full of crude vulgarisms.', '这部剧本充满了粗俗的用语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 7, 'vulgarly', '/ˈvʌlɡərli/', 'vulgar (粗俗的) + ly → 粗俗地；通俗地', 'adv.', '粗俗地；通俗地（也作俗称）', 'GRE', 'The plant is vulgarly known as a weed.', '这种植物俗称为杂草。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vulg-'), 8, 'vulgate', '/ˈvʌlɡeɪt/', 'vulg (大众的) + ate → 大众通用的拉丁文译本', 'n.', '（拉丁文圣经）通俗译本；通行文本', 'GRE', 'Scholars compared the text to the Vulgate.', '学者们将文本与通俗拉丁文译本进行了比较。', 0, 0);

-- 293. -cruc-/-crux- (十字/关键)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cruc-/-crux-', '十字/关键', 'cruc crux 十字架关键核心明，关键受难苦难清，十字形十字军坩埚在，极度痛苦的十字架刑记分明。', 293);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 1, 'crucial', '/ˈkruːʃl/', 'cruc (十字路口/关键) + ial → 处于决定性十字路口的', 'adj.', '至关重要的；关键的', '四级/托业', 'Teamwork is crucial to project success.', '团队合作对项目成功至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 2, 'crucify', '/ˈkruːsɪfaɪ/', 'cruc (十字架) + ify (使) → 钉在十字架上', 'v.', '把……钉死在十字架上；严厉批评', '六级/雅思', 'The press crucified the actor for his remarks.', '媒体因他的言论对这位演员进行了严厉批评。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 3, 'crux', '/krʌks/', 'crux (十字/关键交叉点) → 问题的核心关键', 'n.', '（问题的）关键；症结', 'GRE', 'The crux of the matter is trust.', '问题的关键在于信任。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 4, 'excruciating', '/ɪkˈskruːʃieɪtɪŋ/', 'ex (彻底) + cruc (十字架受难) + iating → 如同被钉十字架般痛苦的', 'adj.', '极度痛苦的；折磨人的', 'GRE', 'He suffered excruciating pain from the injury.', '他因受伤承受着极度痛苦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 5, 'cruciform', '/ˈkruːsɪfɔːrm/', 'cruc (十字) + form (形状) → 十字形的', 'adj.', '十字形的', 'GRE', 'The cathedral has a cruciform floor plan.', '这座大教堂的平面图呈十字形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 6, 'crusade', '/kruːˈseɪd/', 'cruc (十字架标志) + ade → 打着十字标志的远征运动', 'n./v.', '十字军东征；运动；斗争', '六级/雅思', 'She led a crusade against pollution.', '她领导了一场反对污染的斗争运动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 7, 'crucible', '/ˈkruːsəbl/', 'cruc (十字架/严酷考验) + ible → 经受熔炼考验的容器', 'n.', '坩埚；严峻的考验', 'GRE', 'War became a crucible for his character.', '战争成了磨炼他性格的严峻考验。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cruc-/-crux-'), 8, 'cruciate', '/ˈkruːʃieɪt/', 'cruc (十字) + iate → 呈十字形交叉的', 'adj.', '十字形的；交叉的（解剖学）', 'GRE', 'He tore his anterior cruciate ligament.', '他撕裂了前交叉韧带。', 0, 0);

-- 294. -don-/-dot- (给予)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-don-/-dot-', '给予', 'don dot 给予赠送捐赠明，捐赠者赦免解毒剂清，捐赠逸事嫁妆在，未公开的轶事记分明。', 294);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 1, 'donate', '/ˈdoʊneɪt/', 'don (给予) + ate → 把东西给出去', 'v.', '捐赠；捐献', '四级/托业', 'They donated food to the homeless shelter.', '他们向收容所捐赠了食物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 2, 'donor', '/ˈdoʊnər/', 'don (给予) + or → 捐赠的人', 'n.', '捐赠者；供体', '六级/雅思', 'The hospital needs more blood donors.', '医院需要更多的献血者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 3, 'pardon', '/ˈpɑːrdn/', 'par (完全) + don (给予) → 完全给予原谅', 'n./v.', '原谅；赦免', '初中/托业', 'The governor granted a full pardon.', '州长给予了全面赦免。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 4, 'condone', '/kənˈdoʊn/', 'con (完全) + don (给予/原谅) + e → 完全既往不咎', 'v.', '宽恕；容忍（不良行为）', 'GRE', 'The school does not condone bullying.', '学校不容忍欺凌行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 5, 'antidote', '/ˈæntidoʊt/', 'anti (对抗) + dote (=dot 给予解药) → 给予对抗毒性的药', 'n.', '解药；解毒剂；对策', '六级/雅思', 'Scientists developed an antidote for the toxin.', '科学家研发出了这种毒素的解药。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 6, 'donation', '/doʊˈneɪʃn/', 'donate (捐赠) + ion → 捐赠的财物', 'n.', '捐赠；捐赠物', '四级/托业', 'The charity received a generous donation.', '这家慈善机构收到了一笔慷慨的捐赠。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 7, 'anecdote', '/ˈænɪkdoʊt/', 'an (不) + ec (向外) + dote (=dot 公开给予) → 未曾公开流传的小故事', 'n.', '轶事；趣闻', '六级/雅思', 'He shared an amusing anecdote from his travels.', '他分享了一段旅行中有趣的轶事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-don-/-dot-'), 8, 'dowry', '/ˈdaʊri/', 'dow (=dot 给予) + ry → 婚嫁时给予的财物', 'n.', '嫁妆', 'GRE', 'The bride brought a large dowry to the marriage.', '新娘带着丰厚的嫁妆出嫁。', 0, 0);

-- 295. -flagr-/-flam- (燃烧)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-flagr-/-flam-', '燃烧', 'flagr flam 燃烧火焰烈火明，火焰易燃炎症清，大火明显的点燃在，易燃性炎症性记分明。', 295);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 1, 'flame', '/fleɪm/', 'flam (燃烧) + e → 火焰', 'n./v.', '火焰；燃烧', '初中/托业', 'The candle flame flickered in the wind.', '蜡烛的火焰在风中摇曳。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 2, 'flammable', '/ˈflæməbl/', 'flam (燃烧) + mable → 容易燃烧的', 'adj.', '易燃的', '六级/雅思', 'Keep flammable liquids away from heat.', '易燃液体应远离热源存放。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 3, 'inflammation', '/ˌɪnfləˈmeɪʃn/', 'in (向内) + flam (燃烧) + mation → 体内如火燃烧般的红肿反应', 'n.', '炎症；红肿', '六级/雅思', 'The injury caused severe inflammation.', '这次受伤引起了严重的炎症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 4, 'conflagration', '/ˌkɑːnfləˈɡreɪʃn/', 'con (完全) + flagr (燃烧) + ation → 完全蔓延的大火', 'n.', '大火；大火灾', 'GRE', 'The conflagration destroyed several city blocks.', '这场大火摧毁了数个街区。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 5, 'flagrant', '/ˈfleɪɡrənt/', 'flagr (燃烧) + ant → 燃烧般显眼恶劣的', 'adj.', '明目张胆的；公然的', 'GRE', 'This is a flagrant violation of the rules.', '这是对规则的公然违反。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 6, 'inflame', '/ɪnˈfleɪm/', 'in (向内) + flame (火焰) → 点燃使愤怒或红肿', 'v.', '激怒；使发炎', '六级/雅思', 'His comments inflamed public anger.', '他的言论激起了公众的愤怒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 7, 'flammability', '/ˌflæməˈbɪləti/', 'flammable (易燃的) + ity → 易燃程度', 'n.', '易燃性', 'GRE', 'Engineers tested the fabric flammability.', '工程师测试了该织物的易燃性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-flagr-/-flam-'), 8, 'inflammatory', '/ɪnˈflæmətɔːri/', 'inflame (煽动/使发炎) + atory → 煽动性或引发炎症的', 'adj.', '煽动性的；引起炎症的', 'GRE', 'He gave an inflammatory political speech.', '他发表了一篇煽动性的政治演讲。', 0, 0);

-- 296. -lax- (放松)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lax-', '放松', 'lax 放松松弛懈怠明，放松泻药松懈清，放松的松弛状态轻松在，宽松地记分明。', 296);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lax-'), 1, 'relax', '/rɪˈlæks/', 're (向后) + lax (放松) → 紧绷状态松弛下来', 'v.', '放松；休息', '初中/托业', 'Take time to relax after a long day.', '漫长的一天后花点时间放松一下。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 2, 'lax', '/læks/', 'lax (放松) → 松懈的', 'adj.', '松懈的；不严格的', '六级/雅思', 'Security at the venue was surprisingly lax.', '该场地的安保措施出奇地松懈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 3, 'laxative', '/ˈlæksətɪv/', 'lax (放松) + ative → 使肠道放松排便的药', 'n./adj.', '泻药；通便的', 'GRE', 'The doctor prescribed a mild laxative.', '医生开了一种温和的泻药。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 4, 'relaxation', '/ˌriːlækˈseɪʃn/', 'relax (放松) + ation → 放松的状态', 'n.', '放松；休闲', '四级/托业', 'Yoga is a popular form of relaxation.', '瑜伽是一种受欢迎的放松方式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 5, 'laxity', '/ˈlæksəti/', 'lax (松懈的) + ity → 松懈的程度', 'n.', '松懈；懈怠', 'GRE', 'The report criticized laxity in enforcement.', '该报告批评了执法方面的松懈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 6, 'relaxing', '/rɪˈlæksɪŋ/', 'relax (放松) + ing → 令人放松的', 'adj.', '令人放松的；轻松的', '四级/托业', 'They spent a relaxing weekend at the beach.', '他们在海滩度过了一个轻松的周末。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 7, 'relaxed', '/rɪˈlækst/', 'relax (放松) + ed → 处于放松状态的', 'adj.', '放松的；悠闲的', '四级/托业', 'He seemed calm and relaxed before the exam.', '考试前他看起来平静又放松。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lax-'), 8, 'laxly', '/ˈlæksli/', 'lax (松懈的) + ly → 松懈地', 'adv.', '松懈地；不严格地', 'GRE', 'The rules were laxly enforced at the border.', '边境的规定执行得很松懈。', 0, 0);

-- 297. -noc-/-nic- (伤害)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-noc-/-nic-', '伤害', 'noc nic 伤害有害损害明，无辜有毒讨厌清，致命的烦恼骚扰在，自相残杀地有毒地记分明。', 297);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 1, 'innocent', '/ˈɪnəsnt/', 'in (不) + noc (伤害) + ent → 不会造成伤害的', 'adj.', '无辜的；天真的；无害的', '初中/托业', 'The jury found him innocent of the crime.', '陪审团判定他无罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 2, 'noxious', '/ˈnɑːkʃəs/', 'nox (=noc 伤害) + ious → 有毒有害的', 'adj.', '有害的；有毒的', '六级/雅思', 'The factory released noxious fumes.', '这家工厂排放了有毒烟雾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 3, 'obnoxious', '/əbˈnɑːkʃəs/', 'ob (对着) + nox (伤害) + ious → 冲着人伤害引起反感的', 'adj.', '讨厌的；令人反感的', '六级/雅思', 'His obnoxious behavior annoyed everyone.', '他令人反感的行为惹恼了所有人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 4, 'innocuous', '/ɪˈnɑːkjuəs/', 'in (不) + noc (伤害) + uous → 不会造成伤害的', 'adj.', '无害的；不会冒犯人的', '六级/雅思', 'He made an innocuous remark about weather.', '他对天气发表了一句无害的评论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 5, 'pernicious', '/pərˈnɪʃəs/', 'per (彻底) + nic (伤害) + ious → 彻底造成伤害的', 'adj.', '有害的；致命的（常指缓慢而隐秘的伤害）', 'GRE', 'Misinformation has a pernicious effect on society.', '虚假信息对社会产生了有害的影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 6, 'nuisance', '/ˈnuːsns/', 'nuis (=noc 伤害/烦扰) + ance → 造成烦扰的事物', 'n.', '讨厌的人（或事物）；骚扰', '六级/雅思', 'The noisy neighbor is a real nuisance.', '这个吵闹的邻居真是个麻烦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 7, 'internecine', '/ˌɪntərˈnesiːn/', 'inter (相互) + nec (=noc 伤害) + ine → 相互残杀伤害的', 'adj.', '自相残杀的；两败俱伤的', 'GRE', 'The party was weakened by internecine conflict.', '该党因内部自相残杀的冲突而受到削弱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-noc-/-nic-'), 8, 'noxiously', '/ˈnɑːkʃəsli/', 'noxious (有害的) + ly → 有害地', 'adv.', '有害地；有毒地', 'GRE', 'The chemical smelled noxiously strong.', '这种化学品散发出强烈的有害气味。', 0, 0);

-- 298. -labor- (劳动)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-labor-', '劳动', 'labor 劳动工作辛劳明，详尽合作辛苦清，实验室过分雕琢协作在，合作性劳累过度记分明。', 298);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-labor-'), 1, 'labor', '/ˈleɪbər/', 'labor (劳动) → 劳动；工作', 'n./v.', '劳动；劳工；分娩', '初中/托业', 'Manual labor can be physically exhausting.', '体力劳动会让人身体疲惫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 2, 'elaborate', '/ɪˈlæbərət/', 'e (出) + labor (劳动) + ate → 费力加工出来的精细成果', 'adj./v.', '精心制作的；详尽阐述', '六级/雅思', 'She gave an elaborate explanation.', '她给出了详尽的解释。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 3, 'collaborate', '/kəˈlæbəreɪt/', 'col (共同) + labor (劳动) + ate → 共同付出劳动合作', 'v.', '合作；协作', '六级/雅思', 'Scientists collaborate across countries.', '科学家们跨国界进行合作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 4, 'laborious', '/ləˈbɔːriəs/', 'labor (劳动) + ious → 需要大量劳动的', 'adj.', '费力的；辛苦的', 'GRE', 'Data entry can be a laborious task.', '数据录入可能是一项费力的工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 5, 'collaboration', '/kəˌlæbəˈreɪʃn/', 'collaborate (合作) + ion → 合作行为', 'n.', '合作；协作', '六级/雅思', 'The project succeeded through close collaboration.', '这个项目通过密切合作取得了成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 6, 'belabor', '/bɪˈleɪbər/', 'be (使) + labor (劳动) → 反复费力地讲述', 'v.', '喋喋不休地讲；过分强调', 'GRE', 'There is no need to belabor the point.', '没必要在这一点上喋喋不休。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 7, 'laboratory', '/ˈlæbrətɔːri/', 'labor (劳动) + atory (场所) → 从事科学劳动的场所', 'n.', '实验室', '初中/托业', 'The sample was sent to the laboratory.', '样本被送到了实验室。', 0, 0),
((SELECT id FROM root_units WHERE root = '-labor-'), 8, 'collaborative', '/kəˈlæbərətɪv/', 'collaborate (合作) + ive → 合作性的', 'adj.', '合作的；协作的', '六级/雅思', 'They adopted a collaborative approach to design.', '他们在设计中采用了协作的方式。', 0, 0);

-- 299. -habil-/-abil- (能力)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-habil-/-abil-', '能力', 'habil abil 能力才能技能明，能力使能使残疾清，康复无能力残疾在，使能无能力记分明。', 299);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 1, 'ability', '/əˈbɪləti/', 'abil (能力) + ity → 做某事的能力', 'n.', '能力；才能', '初中/托业', 'She has a natural ability for languages.', '她在语言方面有天生的能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 2, 'enable', '/ɪˈneɪbl/', 'en (使) + able (有能力的) → 使有能力去做', 'v.', '使能够；使可行', '四级/托业', 'The app enables users to track expenses.', '该应用使用户能够跟踪开支。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 3, 'disable', '/dɪsˈeɪbl/', 'dis (剥夺) + able (有能力的) → 剥夺做某事的能力', 'v.', '使残疾；使失去能力；禁用', '六级/雅思', 'The accident disabled him permanently.', '这次事故使他永久残疾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 4, 'rehabilitate', '/ˌriːəˈbɪlɪteɪt/', 're (重新) + habil (能力) + itate → 恢复原有的能力', 'v.', '使康复；使复原；改造（罪犯）', '六级/雅思', 'The program helps rehabilitate injured athletes.', '该项目帮助受伤运动员康复。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 5, 'disability', '/ˌdɪsəˈbɪləti/', 'disable (使丧失能力) + ity → 丧失能力的状态', 'n.', '残疾；无能力', '六级/雅思', 'The building has access for people with disabilities.', '这栋建筑为残疾人设有无障碍通道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 6, 'enablement', '/ɪˈneɪblmənt/', 'enable (使能够) + ment → 使能够的状态或过程', 'n.', '使能；授权', 'GRE', 'Technology enablement drives business growth.', '技术赋能推动了业务增长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 7, 'habilitate', '/həˈbɪlɪteɪt/', 'habil (能力) + itate → 赋予能力资格', 'v.', '使具备资格；装备', 'GRE', 'The training aims to habilitate new recruits.', '该培训旨在使新兵具备相应能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-habil-/-abil-'), 8, 'inability', '/ˌɪnəˈbɪləti/', 'in (不) + ability (能力) → 没有能力', 'n.', '无能力；不能', '六级/雅思', 'His inability to listen caused problems.', '他不会倾听的毛病引发了问题。', 0, 0);

-- 300. -null- (无效)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-null-', '无效', 'null 无效虚无零明，废除无效使无效清，无效性无效的废除在，完全废除记分明。', 300);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-null-'), 1, 'annul', '/əˈnʌl/', 'ad (向) + null (无效) → 使归于无效', 'v.', '宣告无效；废除（婚姻等）', '六级/雅思', 'The court annulled the illegal contract.', '法院宣布这份非法合同无效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 2, 'nullify', '/ˈnʌlɪfaɪ/', 'null (无效) + ify (使) → 使成为无效', 'v.', '使无效；废止', '六级/雅思', 'The judge nullified the previous ruling.', '法官宣布之前的裁决无效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 3, 'null', '/nʌl/', 'null (无/零) → 无效的', 'adj.', '无效的；零的', 'GRE', 'The agreement is null and void.', '该协议无效且作废。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 4, 'nullification', '/ˌnʌlɪfɪˈkeɪʃn/', 'nullify (使无效) + ation → 使无效的行为', 'n.', '废止；无效化', 'GRE', 'The act led to the nullification of the law.', '该法案导致了这项法律的废止。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 5, 'annulment', '/əˈnʌlmənt/', 'annul (废除) + ment → 废除的决定', 'n.', '废除；（婚姻）废止', '六级/雅思', 'They sought an annulment of their marriage.', '他们寻求废止他们的婚姻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 6, 'nullity', '/ˈnʌləti/', 'null (无效) + ity → 无效的状态', 'n.', '无效；无效性', 'GRE', 'The contract was declared a nullity.', '这份合同被宣告为无效。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 7, 'nullified', '/ˈnʌlɪfaɪd/', 'nullify (使无效) + ed → 已经无效的', 'adj.', '已被宣告无效的', 'GRE', 'The nullified vote was removed from the count.', '这张已被宣告无效的选票被从计票中剔除。', 0, 0),
((SELECT id FROM root_units WHERE root = '-null-'), 8, 'disannul', '/ˌdɪsəˈnʌl/', 'dis (加强) + annul (废除) → 彻底完全废除', 'v.', '完全废除；彻底取消', 'GRE', 'The council voted to disannul the old charter.', '理事会投票彻底废除了旧章程。', 0, 0);

-- ========================================================
-- Batch 18: Roots 301 to 330 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根）
-- ========================================================

-- 301. -crypt- (隐藏)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-crypt-', '隐藏', 'crypt 隐藏秘密加密明，加密解密密码清，密码学隐秘的密码分析在，加密术隐秘记分明。', 301);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-crypt-'), 1, 'cryptic', '/ˈkrɪptɪk/', 'crypt (隐藏) + ic → 意思隐藏难懂的', 'adj.', '神秘的；意义隐晦的', '六级/雅思', 'He left a cryptic message on the door.', '他在门上留下了一条神秘难懂的信息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 2, 'encrypt', '/ɪnˈkrɪpt/', 'en (使) + crypt (隐藏) → 使信息隐藏起来', 'v.', '加密', '六级/雅思', 'The app encrypts all your messages.', '该应用会加密你所有的消息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 3, 'cryptography', '/krɪpˈtɑːɡrəfi/', 'crypto (隐藏) + graphy (书写) → 隐藏信息的书写技术', 'n.', '密码学', 'GRE', 'Cryptography protects sensitive data online.', '密码学保护网络上的敏感数据。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 4, 'decrypt', '/diːˈkrɪpt/', 'de (去除) + crypt (隐藏) → 去除隐藏还原信息', 'v.', '解密', '六级/雅思', 'Experts decrypted the secret file.', '专家们解密了这份机密文件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 5, 'apocryphal', '/əˈpɑːkrəfl/', 'apo (离开) + crypt (隐藏) + al → 来源隐秘不明的故事', 'adj.', '伪托的；来源可疑的（故事）', 'GRE', 'The tale is probably apocryphal, not historical fact.', '这个故事很可能是伪托的，并非历史事实。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 6, 'encryption', '/ɪnˈkrɪpʃn/', 'encrypt (加密) + ion → 加密的过程', 'n.', '加密', '六级/雅思', 'Banks rely on strong encryption methods.', '银行依赖强大的加密方法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 7, 'cryptogram', '/ˈkrɪptəɡræm/', 'crypto (隐藏) + gram (文字) → 隐藏信息的密文', 'n.', '密码；密文', 'GRE', 'She solved the cryptogram in the puzzle.', '她解开了这道谜题中的密码。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crypt-'), 8, 'cryptanalysis', '/ˌkrɪptəˈnæləsɪs/', 'crypto (隐藏) + analysis (分析) → 分析破解密码', 'n.', '密码分析；破译术', 'GRE', 'Cryptanalysis helped crack the enemy code.', '密码分析帮助破译了敌方的密码。', 0, 0);

-- 302. -cycl- (循环/圆)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cycl-', '循环/圆', 'cycl 循环圆圈周期明，自行车气旋回收清，周期的独轮车循环的在，骑自行车的人周期性记分明。', 302);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cycl-'), 1, 'cycle', '/ˈsaɪkl/', 'cycl (循环) + e → 循环周期', 'n./v.', '周期；循环；骑自行车', '初中/托业', 'The water cycle includes evaporation and rain.', '水循环包括蒸发和降雨。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 2, 'bicycle', '/ˈbaɪsɪkl/', 'bi (两) + cycl (圆/轮) + e → 两个轮子的车', 'n.', '自行车', '初中/托业', 'She rides her bicycle to school daily.', '她每天骑自行车上学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 3, 'cyclone', '/ˈsaɪkloʊn/', 'cycl (旋转/圆) + one → 旋转的风暴', 'n.', '气旋；龙卷风', '六级/雅思', 'The cyclone caused widespread flooding.', '这场气旋造成了大范围洪涝。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 4, 'recycle', '/riːˈsaɪkl/', 're (重新) + cycle (循环) → 使物品重新进入循环', 'v.', '回收利用；再循环', '四级/托业', 'We should recycle glass and plastic.', '我们应该回收玻璃和塑料。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 5, 'cyclic', '/ˈsaɪklɪk/', 'cycl (循环) + ic → 循环往复的', 'adj.', '循环的；周期性的', 'GRE', 'The economy follows a cyclic pattern.', '经济遵循着一种周期性的模式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 6, 'unicycle', '/ˈjuːnisaɪkl/', 'uni (单一) + cycl (轮) + e → 单个轮子的车', 'n.', '独轮车', '六级/雅思', 'The clown rode a unicycle in the circus.', '小丑在马戏团里骑独轮车。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 7, 'cyclical', '/ˈsaɪklɪkl/', 'cyclic (循环的) + al → 周期性反复发生的', 'adj.', '周期性的；循环的', 'GRE', 'Fashion trends are often cyclical.', '时尚潮流往往是周期性的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cycl-'), 8, 'cyclist', '/ˈsaɪklɪst/', 'cycle (自行车) + ist → 骑自行车的人', 'n.', '骑自行车的人', '四级/托业', 'The cyclist wore a helmet for safety.', '这位骑车人戴着头盔以确保安全。', 0, 0);

-- 303. -dynam- (力量)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dynam-', '力量', 'dynam 力量动力能量明，动态炸药王朝清，发电机空气动力学活力在，王朝的动态地记分明。', 303);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dynam-'), 1, 'dynamic', '/daɪˈnæmɪk/', 'dynam (力量) + ic → 充满活力力量的', 'adj./n.', '动态的；有活力的；动力', '四级/托业', 'She has a dynamic and energetic personality.', '她性格充满活力和能量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 2, 'dynamite', '/ˈdaɪnəmaɪt/', 'dynam (力量) + ite → 威力巨大的炸药', 'n.', '炸药；极具震撼力的事物', '六级/雅思', 'Workers used dynamite to clear the rocks.', '工人们用炸药清除了岩石。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 3, 'dynasty', '/ˈdaɪnəsti/', 'dynam (力量/权力) + sty → 掌权统治的家族世系', 'n.', '王朝；朝代', '六级/雅思', 'The Tang Dynasty was a golden age in China.', '唐朝是中国的一个黄金时代。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 4, 'dynamo', '/ˈdaɪnəmoʊ/', 'dynam (力量) + o → 产生动力的发电机', 'n.', '发电机；精力充沛的人', 'GRE', 'The old dynamo generates electricity for the farm.', '这台老发电机为农场提供电力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 5, 'aerodynamic', '/ˌeroʊdaɪˈnæmɪk/', 'aero (空气) + dynam (力量) + ic → 关于空气作用力的', 'adj.', '空气动力学的；流线型的', 'GRE', 'The car has an aerodynamic design.', '这辆车采用了流线型空气动力学设计。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 6, 'dynamism', '/ˈdaɪnəmɪzəm/', 'dynam (力量) + ism → 充满活力的状态', 'n.', '活力；力量', 'GRE', 'The city is known for its economic dynamism.', '这座城市以其经济活力而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 7, 'dynastic', '/daɪˈnæstɪk/', 'dynasty (王朝) + ic → 王朝的', 'adj.', '王朝的；世袭的', 'GRE', 'The war disrupted dynastic succession.', '战争扰乱了王朝的世袭继承。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dynam-'), 8, 'dynamically', '/daɪˈnæmɪkli/', 'dynamic (动态的) + ally → 动态地', 'adv.', '充满活力地；动态地', '六级/雅思', 'The two actors interacted dynamically on stage.', '两位演员在舞台上充满活力地互动。', 0, 0);

-- 304. -esthet-/-aesthet- (美感)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-esthet-/-aesthet-', '美感', 'esthet aesthet 美感审美感觉明，美学麻醉共感觉清，动觉麻醉剂审美地在，审美观记分明。', 304);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 1, 'aesthetic', '/esˈθetɪk/', 'aesthet (美感) + ic → 关于美感的', 'adj./n.', '美学的；审美的；美感', '六级/雅思', 'The building has a modern aesthetic appeal.', '这座建筑具有现代的审美吸引力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 2, 'anesthesia', '/ˌænəsˈθiːʒə/', 'an (无) + esthe (感觉) + sia → 失去感觉的状态', 'n.', '麻醉；麻木', '六级/雅思', 'The surgery was performed under general anesthesia.', '手术是在全身麻醉下进行的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 3, 'aesthetics', '/esˈθetɪks/', 'aesthetic (美感的) + s → 研究美的学科', 'n.', '美学', 'GRE', 'She studied aesthetics in art school.', '她在艺术学院学习美学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 4, 'anesthetic', '/ˌænəsˈθetɪk/', 'an (无) + esthet (感觉) + ic → 使人失去感觉的药', 'n./adj.', '麻醉剂；麻醉的', '六级/雅思', 'The dentist applied a local anesthetic.', '牙医使用了局部麻醉剂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 5, 'synesthesia', '/ˌsɪnəsˈθiːʒə/', 'syn (共同) + esthe (感觉) + sia → 感官之间产生共鸣的现象', 'n.', '通感；联觉', 'GRE', 'Some people experience synesthesia, tasting colors.', '有些人患有联觉，能"尝到"颜色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 6, 'kinesthetic', '/ˌkɪnəsˈθetɪk/', 'kine (运动) + esthet (感觉) + ic → 关于运动感觉的', 'adj.', '动觉的；运动感知的', 'GRE', 'Dancers rely heavily on kinesthetic awareness.', '舞者高度依赖运动感知能力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 7, 'aesthetically', '/esˈθetɪkli/', 'aesthetic (美学的) + ally → 从审美角度', 'adv.', '美学上地；审美地', '六级/雅思', 'The garden is aesthetically pleasing in spring.', '这座花园在春天看起来赏心悦目。', 0, 0),
((SELECT id FROM root_units WHERE root = '-esthet-/-aesthet-'), 8, 'anesthetize', '/əˈnesθətaɪz/', 'anesthesia (麻醉) + ize → 使失去知觉', 'v.', '使麻醉', 'GRE', 'The vet anesthetized the dog before surgery.', '兽医在手术前给狗做了麻醉。', 0, 0);

-- 305. -ethn- (种族/民族)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ethn-', '种族/民族', 'ethn 种族民族族群明，民族的种族中心清，民族志跨民族的多民族在，民族学民族志学记分明。', 305);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ethn-'), 1, 'ethnic', '/ˈeθnɪk/', 'ethn (种族/民族) + ic → 民族的', 'adj.', '民族的；种族的', '四级/托业', 'The festival celebrates diverse ethnic cultures.', '这个节日庆祝多元的民族文化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 2, 'ethnicity', '/eθˈnɪsəti/', 'ethnic (民族的) + ity → 民族身份特征', 'n.', '种族；民族特性', '六级/雅思', 'The form asks about race and ethnicity.', '表格询问种族和民族信息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 3, 'ethnography', '/eθˈnɑːɡrəfi/', 'ethno (民族) + graphy (记录) → 记录描述民族文化的学问', 'n.', '民族志；人种志', 'GRE', 'She conducted an ethnography of a remote tribe.', '她对一个偏远部落进行了民族志研究。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 4, 'ethnocentric', '/ˌeθnoʊˈsentrɪk/', 'ethno (民族) + centric (以……为中心的) → 以本民族为中心看待他人的', 'adj.', '种族中心主义的', 'GRE', 'His ethnocentric views offended the visitors.', '他种族中心主义的观点冒犯了来访者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 5, 'ethnology', '/eθˈnɑːlədʒi/', 'ethno (民族) + logy (学科) → 比较研究各民族的学科', 'n.', '人种学；民族学', 'GRE', 'Ethnology compares cultures across societies.', '民族学比较不同社会间的文化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 6, 'interethnic', '/ˌɪntərˈeθnɪk/', 'inter (之间) + ethnic (民族的) → 不同民族之间的', 'adj.', '不同民族间的', 'GRE', 'Interethnic marriage has become more common.', '跨民族婚姻变得更加常见。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 7, 'multiethnic', '/ˌmʌltiˈeθnɪk/', 'multi (多) + ethnic (民族的) → 由多个民族组成的', 'adj.', '多民族的', '六级/雅思', 'New York is a vibrant multiethnic city.', '纽约是一座充满活力的多民族城市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ethn-'), 8, 'ethnographic', '/ˌeθnəˈɡræfɪk/', 'ethnography (民族志) + ic → 民族志的', 'adj.', '民族志的；人种志的', 'GRE', 'The museum displayed ethnographic artifacts.', '博物馆展出了民族志文物。', 0, 0);

-- 306. -fall-/-fals- (错误/欺骗)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fall-/-fals-', '错误/欺骗', 'fall fals 错误欺骗虚假明，虚假谬论伪造清，荒谬的不会错的伪造在，虚假地谎言记分明。', 306);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 1, 'false', '/fɔːls/', 'fals (错误) + e → 不真实错误的', 'adj.', '错误的；虚假的', '初中/托业', 'The rumor turned out to be completely false.', '这个谣言被证实完全是假的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 2, 'fallacy', '/ˈfæləsi/', 'fall (错误) + acy → 错误的看法观点', 'n.', '谬论；谬误', '六级/雅思', 'It is a common fallacy that money brings happiness.', '金钱带来幸福是一种常见的谬论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 3, 'falsify', '/ˈfɔːlsɪfaɪ/', 'fals (虚假) + ify (使) → 使成为虚假的', 'v.', '伪造；篡改', '六级/雅思', 'He was accused of falsifying the records.', '他被指控篡改了记录。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 4, 'fallacious', '/fəˈleɪʃəs/', 'fall (错误) + acious → 基于错误推理的', 'adj.', '谬误的；靠不住的', 'GRE', 'His argument was based on fallacious reasoning.', '他的论点基于谬误的推理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 5, 'infallible', '/ɪnˈfæləbl/', 'in (不) + fall (错误) + ible → 不会出错的', 'adj.', '绝对可靠的；不会犯错的', 'GRE', 'No system is completely infallible.', '没有任何系统是绝对不会出错的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 6, 'falsification', '/ˌfɔːlsɪfɪˈkeɪʃn/', 'falsify (伪造) + ation → 伪造行为', 'n.', '伪造；篡改', 'GRE', 'The scandal involved falsification of data.', '这起丑闻涉及数据的伪造篡改。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 7, 'falsely', '/ˈfɔːlsli/', 'false (虚假的) + ly → 虚假地', 'adv.', '错误地；虚假地', '四级/托业', 'He was falsely accused of theft.', '他被错误地指控犯有盗窃罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fall-/-fals-'), 8, 'falsehood', '/ˈfɔːlshʊd/', 'false (虚假的) + hood → 虚假的状态或言辞', 'n.', '谎言；虚假', '六级/雅思', 'The politician was accused of spreading falsehoods.', '这位政客被指控散布谎言。', 0, 0);

-- 307. -fig- (形状)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fig-', '形状', 'fig 形状形象塑造明，人物配置毁容清，比喻性的使变形预示在，图案小雕像记分明。', 307);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fig-'), 1, 'figure', '/ˈfɪɡjər/', 'fig (形状) + ure → 塑造出的形象/数字', 'n./v.', '人物；数字；图形；认为', '初中/托业', 'She is a leading figure in the industry.', '她是业内的一位领军人物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 2, 'configure', '/kənˈfɪɡjər/', 'con (共同) + fig (形状) + ure → 把各部分配置成一体', 'v.', '配置；设置', '六级/雅思', 'Configure the printer before first use.', '首次使用前请配置打印机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 3, 'disfigure', '/dɪsˈfɪɡjər/', 'dis (破坏) + fig (形状) + ure → 破坏原本的形状', 'v.', '使毁容；损毁外观', 'GRE', 'The fire disfigured the old building facade.', '这场火灾损毁了这座老建筑的外观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 4, 'figurative', '/ˈfɪɡjərətɪv/', 'figure (形象) + ative → 用形象比喻表达的', 'adj.', '比喻的；象征性的', 'GRE', 'The phrase is used in a figurative sense.', '这个短语是用比喻意义来使用的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 5, 'transfigure', '/trænsˈfɪɡjər/', 'trans (转变) + fig (形状) + ure → 使形态彻底转变', 'v.', '使改变形象；使变容', 'GRE', 'Love seemed to transfigure her entire outlook.', '爱情似乎彻底改变了她的整个人生观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 6, 'configuration', '/kənˌfɪɡjəˈreɪʃn/', 'configure (配置) + ation → 配置的方式', 'n.', '布局；配置；结构', '六级/雅思', 'Check the network configuration settings.', '检查网络配置设置。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 7, 'figurine', '/ˌfɪɡjəˈriːn/', 'figure (人物形象) + ine → 小型人物雕像', 'n.', '小雕像；小塑像', 'GRE', 'She collects porcelain figurines of animals.', '她收集瓷质的动物小雕像。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fig-'), 8, 'prefigure', '/priːˈfɪɡjər/', 'pre (预先) + fig (形状) + ure → 预先塑造显现出来', 'v.', '预示；预表', 'GRE', 'The early sketches prefigure the final design.', '早期的草图预示了最终的设计。', 0, 0);

-- 308. -idio- (个人特有)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-idio-', '个人特有', 'idio 个人特有独特明，习语白痴特质清，惯用语特异的个人特质在，个人语言系统独特疾病记分明。', 308);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-idio-'), 1, 'idiom', '/ˈɪdiəm/', 'idio (特有) + m → 某语言特有的表达', 'n.', '习语；惯用语', '四级/托业', '"Break the ice" is a common English idiom.', '"Break the ice"是一个常见的英语习语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 2, 'idiosyncrasy', '/ˌɪdiəˈsɪŋkrəsi/', 'idio (个人特有) + syncrasy (混合特质) → 个人独有的习惯特质', 'n.', '癖好；特质；个人习惯', 'GRE', 'Everyone has their own little idiosyncrasies.', '每个人都有自己独特的小癖好。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 3, 'idiot', '/ˈɪdiət/', 'idio (个人/与众隔绝) + t → 原指脱离公共事务的普通人，后指愚钝者', 'n.', '白痴；傻瓜', '初中/托业', 'Don''t be an idiot and waste your money.', '别傻乎乎地浪费你的钱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 4, 'idiomatic', '/ˌɪdiəˈmætɪk/', 'idiom (习语) + atic → 符合习惯用语的', 'adj.', '符合习惯用法的；地道的', '六级/雅思', 'Her English sounds natural and idiomatic.', '她的英语听起来自然又地道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 5, 'idiosyncratic', '/ˌɪdiəsɪŋˈkrætɪk/', 'idiosyncrasy (个人特质) + ic → 个人特有古怪的', 'adj.', '特殊的；古怪的；个人独有的', 'GRE', 'The artist has an idiosyncratic painting style.', '这位艺术家有一种独特古怪的绘画风格。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 6, 'idiopathic', '/ˌɪdioʊˈpæθɪk/', 'idio (个人特有) + path (疾病) + ic → 病因不明个体特有的', 'adj.', '（疾病）原因不明的；自发性的', 'GRE', 'The condition is classified as idiopathic.', '这种病症被归类为原因不明的疾病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 7, 'idiolect', '/ˈɪdioʊlekt/', 'idio (个人特有) + lect (言语/方言) → 个人独特的语言使用方式', 'n.', '个人言语特征；个人方言', 'GRE', 'Each speaker has a unique idiolect.', '每个说话者都有独特的个人语言特征。', 0, 0),
((SELECT id FROM root_units WHERE root = '-idio-'), 8, 'idioglossia', '/ˌɪdioʊˈɡlɑːsiə/', 'idio (个人特有) + glossia (语言) → 个人或双胞胎间特有的私密语言', 'n.', '私密语（如双胞胎间的自创语言）', 'GRE', 'The twins developed their own idioglossia.', '这对双胞胎发展出了他们自己的私密语言。', 0, 0);

-- 309. -mania- (疯狂/狂热)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mania-', '疯狂/狂热', 'mania 疯狂狂热痴迷明，疯狂症自大狂偷窃癖清，纵火癖疯狂的藏书癖在，躁狂的记分明。', 309);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mania-'), 1, 'maniac', '/ˈmeɪniæk/', 'mania (疯狂) + c → 疯狂的人', 'n.', '疯子；狂热爱好者', '六级/雅思', 'He drives like a maniac on the highway.', '他在高速公路上开车跟疯子一样。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 2, 'mania', '/ˈmeɪniə/', 'mania (疯狂) → 狂热；躁狂症', 'n.', '狂热；躁狂症', '六级/雅思', 'Soccer mania sweeps the country every four years.', '每隔四年足球热潮就会席卷全国。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 3, 'megalomania', '/ˌmeɡəloʊˈmeɪniə/', 'megalo (巨大) + mania (狂热) → 自以为伟大的妄想狂热', 'n.', '自大狂；夸大妄想症', 'GRE', 'His megalomania led to disastrous decisions.', '他的自大狂导致了灾难性的决策。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 4, 'kleptomania', '/ˌkleptoʊˈmeɪniə/', 'klepto (偷窃) + mania (狂热) → 无法控制的偷窃冲动', 'n.', '偷窃癖', 'GRE', 'She was diagnosed with kleptomania.', '她被诊断患有偷窃癖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 5, 'pyromania', '/ˌpaɪroʊˈmeɪniə/', 'pyro (火) + mania (狂热) → 对纵火的病态冲动', 'n.', '纵火癖', 'GRE', 'Pyromania is a rare psychological disorder.', '纵火癖是一种罕见的心理障碍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 6, 'maniacal', '/məˈnaɪəkl/', 'maniac (疯子) + al → 疯狂的', 'adj.', '疯狂的；狂热的', 'GRE', 'The villain gave a maniacal laugh.', '这个反派发出了疯狂的笑声。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 7, 'bibliomania', '/ˌbɪbliəˈmeɪniə/', 'biblio (书) + mania (狂热) → 对收藏书籍的病态痴迷', 'n.', '藏书癖；购书狂', 'GRE', 'His bibliomania filled every room with books.', '他的藏书癖让每个房间都堆满了书。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mania-'), 8, 'manic', '/ˈmænɪk/', 'mania (狂热) + ic → 处于躁狂状态的', 'adj.', '躁狂的；狂热的', 'GRE', 'He worked at a manic pace before the deadline.', '截止日期前他以疯狂的速度工作。', 0, 0);

-- 310. -mar-/-marit- (海洋)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mar-/-marit-', '海洋', 'mar marit 海洋大海海事明，海洋的海事的潜水艇清，海蓝宝石码头水手在，腌制卤汁记分明。', 310);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 1, 'marine', '/məˈriːn/', 'mar (海洋) + ine → 海洋的', 'adj./n.', '海洋的；海运的；海军陆战队士兵', '四级/托业', 'They study marine life in the coral reef.', '他们在珊瑚礁研究海洋生物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 2, 'maritime', '/ˈmærɪtaɪm/', 'marit (海洋) + ime → 与海洋相关的', 'adj.', '海事的；沿海的', '六级/雅思', 'The country has a long maritime history.', '这个国家有着悠久的海事历史。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 3, 'submarine', '/ˈsʌbməriːn/', 'sub (在……下面) + mar (海洋) + ine → 在海面下航行的船', 'n./adj.', '潜水艇；海底的', '六级/雅思', 'The submarine dove beneath the waves.', '潜水艇潜入了海浪之下。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 4, 'aquamarine', '/ˌɑːkwəməˈriːn/', 'aqua (水) + mar (海洋) + ine → 海水般的蓝绿色', 'n./adj.', '海蓝宝石；海蓝色', 'GRE', 'She wore an aquamarine necklace.', '她戴着一条海蓝宝石项链。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 5, 'marina', '/məˈriːnə/', 'mar (海洋) + ina → 停靠船只的港湾', 'n.', '小船坞；游艇码头', '六级/雅思', 'They keep their yacht at the local marina.', '他们把游艇停在当地的游艇码头。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 6, 'mariner', '/ˈmærɪnər/', 'mar (海洋) + iner → 以海为生的人', 'n.', '水手；海员', 'GRE', 'The old mariner told tales of distant seas.', '这位老水手讲述着遥远海洋的故事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 7, 'marinate', '/ˈmærɪneɪt/', 'mar (海洋/盐水) + inate → 用盐水调味料浸泡', 'v.', '腌制（食物）', 'GRE', 'Marinate the chicken overnight for flavor.', '把鸡肉腌制一夜以增添风味。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mar-/-marit-'), 8, 'marinade', '/ˌmærɪˈneɪd/', 'marinate (腌制) + ade → 用来腌制的调味汁', 'n.', '腌泡汁', 'GRE', 'She prepared a spicy marinade for the beef.', '她为牛肉准备了一种辛辣的腌泡汁。', 0, 0);

-- 311. -mega- (大)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mega-', '大', 'mega 大巨大庞大明，兆字节巨石大都市清，兆瓦特大城市巨型结构在，超大剂量超级明星记分明。', 311);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mega-'), 1, 'megabyte', '/ˈmeɡəbaɪt/', 'mega (大/百万) + byte (字节) → 百万字节', 'n.', '兆字节（计算机存储单位）', '六级/雅思', 'The file is only a few megabytes in size.', '这个文件只有几兆字节大小。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 2, 'megalopolis', '/ˌmeɡəˈlɑːpəlɪs/', 'mega (大) + polis (城市) → 巨大的城市群', 'n.', '特大城市；超级都市圈', 'GRE', 'Tokyo is part of a vast megalopolis.', '东京是一个庞大超级都市圈的一部分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 3, 'megalith', '/ˈmeɡəlɪθ/', 'mega (大) + lith (石头) → 巨大的石头建筑', 'n.', '巨石（纪念碑）', 'GRE', 'Stonehenge is made of ancient megaliths.', '巨石阵由古代巨石建造而成。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 4, 'megawatt', '/ˈmeɡəwɑːt/', 'mega (百万) + watt (瓦特) → 百万瓦特', 'n.', '兆瓦（功率单位）', 'GRE', 'The power plant generates 500 megawatts.', '这座发电厂发电量为500兆瓦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 5, 'megacity', '/ˈmeɡəsɪti/', 'mega (大) + city (城市) → 人口庞大的超级城市', 'n.', '超大城市', '六级/雅思', 'Shanghai has grown into a global megacity.', '上海已发展成为全球性的超大城市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 6, 'megastructure', '/ˈmeɡəstrʌktʃər/', 'mega (大) + structure (结构) → 巨型建筑结构', 'n.', '巨型建筑；超大型结构物', 'GRE', 'The dam is an engineering megastructure.', '这座大坝是一座工程学上的巨型结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 7, 'megadose', '/ˈmeɡədoʊs/', 'mega (大) + dose (剂量) → 超大剂量', 'n.', '超大剂量', 'GRE', 'Doctors warned against a megadose of vitamins.', '医生警告不要服用超大剂量的维生素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mega-'), 8, 'megastar', '/ˈmeɡəstɑːr/', 'mega (大) + star (明星) → 超级巨星', 'n.', '超级巨星', '六级/托业', 'The megastar sold out the stadium in minutes.', '这位超级巨星几分钟内就售罄了体育场门票。', 0, 0);

-- 312. -mim- (模仿)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mim-', '模仿', 'mim 模仿模拟仿效明，模仿模仿秀哑剧清，哑剧演员模拟的模仿说在，模仿的油印记分明。', 312);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mim-'), 1, 'mimic', '/ˈmɪmɪk/', 'mim (模仿) + ic → 模仿他人', 'v./n.', '模仿；模仿者', '四级/托业', 'Parrots can mimic human speech.', '鹦鹉能模仿人类说话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 2, 'mimicry', '/ˈmɪmɪkri/', 'mimic (模仿) + ry → 模仿的行为', 'n.', '模仿；（生物）拟态', '六级/雅思', 'Some insects use mimicry to avoid predators.', '一些昆虫利用拟态来躲避天敌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 3, 'pantomime', '/ˈpæntəmaɪm/', 'panto (全部) + mime (模仿) → 用全身动作模仿表演', 'n.', '哑剧；滑稽戏（英式圣诞剧）', 'GRE', 'The children watched a Christmas pantomime.', '孩子们观看了一场圣诞哑剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 4, 'mime', '/maɪm/', 'mim (模仿) + e → 用动作模仿表演', 'n./v.', '哑剧；哑剧演员；用动作表演', '六级/雅思', 'The street performer did a silent mime act.', '街头艺人表演了一出无声的哑剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 5, 'mimetic', '/mɪˈmetɪk/', 'mim (模仿) + etic → 模仿性的', 'adj.', '模仿的；拟态的', 'GRE', 'The lizard shows mimetic coloring for camouflage.', '这只蜥蜴呈现出用于伪装的拟态色彩。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 6, 'mimesis', '/mɪˈmiːsɪs/', 'mim (模仿) + esis → 艺术对现实的模仿再现', 'n.', '模仿；（文学理论）模仿再现', 'GRE', 'Ancient Greek drama relied heavily on mimesis.', '古希腊戏剧高度依赖对现实的模仿再现。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 7, 'mimeograph', '/ˈmɪmiəɡræf/', 'mimeo (模仿复制) + graph (书写) → 复制文件的旧式油印机', 'n.', '油印机；油印本', 'GRE', 'Teachers once used a mimeograph for handouts.', '老师们曾经用油印机印制讲义。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mim-'), 8, 'mimicked', '/ˈmɪmɪkt/', 'mimic (模仿) + ed → 被模仿的', 'adj./v.', '模仿过的', 'GRE', 'He mimicked his teacher accent perfectly.', '他完美地模仿了老师的口音。', 0, 0);

-- 313. -opt-/-ops- (眼睛/视觉)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-opt-/-ops-', '眼睛/视觉', 'opt ops 眼睛视觉视力明，视力的配镜师概要清，近视验光师验光在，视神经解剖记分明。', 313);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 1, 'optic', '/ˈɑːptɪk/', 'opt (眼睛) + ic → 视觉的', 'adj.', '眼的；视觉的', '六级/雅思', 'The optic nerve connects the eye to the brain.', '视神经连接眼睛和大脑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 2, 'optician', '/ɑːpˈtɪʃn/', 'opt (眼睛) + ician → 配制眼镜的专业人员', 'n.', '配镜师；眼镜商', '六级/雅思', 'She visited the optician for new glasses.', '她去配镜师那里配了新眼镜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 3, 'optical', '/ˈɑːptɪkl/', 'opt (眼睛) + ical → 视觉的；光学的', 'adj.', '光学的；视觉的', '六级/雅思', 'It was just an optical illusion.', '那只是一种视觉错觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 4, 'synopsis', '/sɪˈnɑːpsɪs/', 'syn (共同) + ops (视觉/看) + is → 把全局概览呈现出来', 'n.', '概要；梗概', '六级/雅思', 'The book cover includes a brief synopsis.', '这本书的封面包含简短的梗概。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 5, 'myopia', '/maɪˈoʊpiə/', 'my (闭合) + opia (视觉) → 眯眼才能看清的近视', 'n.', '近视；目光短浅', 'GRE', 'He wears glasses to correct his myopia.', '他戴眼镜矫正近视。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 6, 'optometrist', '/ɑːpˈtɑːmɪtrɪst/', 'opt (眼睛) + o + metr (测量) + ist → 检测视力的专业人员', 'n.', '验光师', '六级/雅思', 'The optometrist checked her eyesight.', '验光师检查了她的视力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 7, 'optometry', '/ɑːpˈtɑːmɪtri/', 'opt (眼睛) + o + metry (测量学) → 检测视力的学科', 'n.', '验光学', 'GRE', 'She is pursuing a degree in optometry.', '她正在攻读验光学学位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-opt-/-ops-'), 8, 'autopsy', '/ˈɔːtɑːpsi/', 'auto (自己) + ops (看) + y → 亲眼查看内部的尸检', 'n.', '尸检；验尸', 'GRE', 'The coroner performed an autopsy on the victim.', '验尸官对受害者进行了尸检。', 0, 0);

-- 314. -preci- (价值/价格)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-preci-', '价值/价格', 'preci 价值价格珍贵明，珍惜贬值感激贬值清，无价的感激的不受重视在，升值珍贵的记分明。', 314);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-preci-'), 1, 'precious', '/ˈpreʃəs/', 'preci (价值) + ous → 价值极高的', 'adj.', '珍贵的；贵重的', '初中/托业', 'Time is more precious than money.', '时间比金钱更珍贵。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 2, 'appreciate', '/əˈpriːʃieɪt/', 'ap (向) + preci (价值) + ate → 认识到价值并感激', 'v.', '感激；欣赏；（价值）增值', '四级/托业', 'I really appreciate your help today.', '我非常感激你今天的帮助。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 3, 'depreciate', '/dɪˈpriːʃieɪt/', 'de (向下) + preci (价值) + ate → 价值向下降低', 'v.', '贬值；轻视', '六级/雅思', 'New cars depreciate quickly in value.', '新车的价值会迅速贬值。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 4, 'appreciation', '/əˌpriːʃiˈeɪʃn/', 'appreciate (感激/欣赏) + ion → 感激或欣赏之情', 'n.', '感激；欣赏；（价值）增值', '四级/托业', 'She expressed her appreciation with a gift.', '她用一份礼物表达了她的感激之情。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 5, 'depreciation', '/dɪˌpriːʃiˈeɪʃn/', 'depreciate (贬值) + ion → 价值降低的过程', 'n.', '贬值；折旧', '六级/雅思', 'The car accounting includes annual depreciation.', '汽车的账目核算包括年度折旧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 6, 'priceless', '/ˈpraɪsləs/', 'price (=preci 价格) + less (无) → 无法用价格衡量的', 'adj.', '无价的；极其珍贵的', '六级/雅思', 'The painting is considered a priceless treasure.', '这幅画被视为无价之宝。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 7, 'appreciative', '/əˈpriːʃətɪv/', 'appreciate (感激) + ive → 表达感激的', 'adj.', '表示感激的；欣赏的', 'GRE', 'The audience gave an appreciative round of applause.', '观众报以感激的掌声。', 0, 0),
((SELECT id FROM root_units WHERE root = '-preci-'), 8, 'unappreciated', '/ˌʌnəˈpriːʃieɪtɪd/', 'un (不) + appreciate (感激/重视) + ed → 未受到重视的', 'adj.', '未被赏识的；未受感激的', 'GRE', 'She felt unappreciated despite her hard work.', '尽管努力工作，她仍感到未受重视。', 0, 0);

-- 315. -acr-/-acri- (尖锐/苦)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-acr-/-acri-', '尖锐/苦', 'acr acri 尖锐刺鼻尖刻明，刺鼻的怨恨尖酸的清，杂技演员剧烈的恶化在，激化刺鼻地记分明。', 315);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 1, 'acrid', '/ˈækrɪd/', 'acr (尖锐/刺激) + id → 刺鼻辛辣的', 'adj.', '刺鼻的；尖刻的', '六级/雅思', 'Acrid smoke filled the burning building.', '刺鼻的浓烟弥漫了这座燃烧的建筑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 2, 'acrimony', '/ˈækrɪmoʊni/', 'acri (尖酸/苦) + mony → 言辞尖酸带来的怨恨', 'n.', '怨恨；尖刻', 'GRE', 'The divorce was settled without acrimony.', '这场离婚在没有怨恨的情况下解决了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 3, 'acrobat', '/ˈækrəbæt/', 'acro (尖端/顶端) + bat (走) → 踮脚尖行走表演的人', 'n.', '杂技演员；特技演员', '四级/托业', 'The acrobat performed a daring flip.', '这位杂技演员表演了一个大胆的翻腾动作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 4, 'acerbic', '/əˈsɜːrbɪk/', 'acer (=acr 尖酸) + bic → 言辞尖酸刻薄的', 'adj.', '尖酸刻薄的', 'GRE', 'The critic is known for his acerbic reviews.', '这位评论家以其尖酸刻薄的评论而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 5, 'acridity', '/əˈkrɪdəti/', 'acrid (刺鼻的) + ity → 刺鼻的程度', 'n.', '辛辣；刺鼻', 'GRE', 'The sauce has a noticeable acridity.', '这种酱汁有明显的辛辣味。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 6, 'acrimonious', '/ˌækrɪˈmoʊniəs/', 'acrimony (尖刻) + ious → 言辞激烈充满怨恨的', 'adj.', '激烈的；充满怨恨的', 'GRE', 'The two sides had an acrimonious dispute.', '双方发生了一场激烈的争执。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 7, 'exacerbate', '/ɪɡˈzæsərbeɪt/', 'ex (加强) + acerb (=acr 尖锐/刺激) + ate → 使情况变得更加尖锐恶化', 'v.', '使恶化；使加剧', 'GRE', 'The drought exacerbated the food shortage.', '干旱加剧了粮食短缺。', 0, 0),
((SELECT id FROM root_units WHERE root = '-acr-/-acri-'), 8, 'acridly', '/ˈækrɪdli/', 'acrid (刺鼻的) + ly → 刺鼻尖刻地', 'adv.', '刺鼻地；尖刻地', 'GRE', 'She spoke acridly about her former boss.', '她尖刻地谈论了她的前任老板。', 0, 0);

-- 316. -ali-/-alter- (其他/改变)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ali-/-alter-', '其他/改变', 'ali alter 其他改变异于明，外星人改变疏远清，替代的交替不可改变的在，改变疏远记分明。', 316);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 1, 'alien', '/ˈeɪliən/', 'ali (其他/别的) + en → 来自别处陌生的', 'adj./n.', '外国的；外星人；陌生的', '四级/托业', 'The film features a friendly alien creature.', '这部电影塑造了一个友好的外星生物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 2, 'alter', '/ˈɔːltər/', 'alter (其他/改变) → 使变成另一种样子', 'v.', '改变；修改', '四级/托业', 'She altered her plans at the last minute.', '她在最后一刻改变了计划。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 3, 'alternative', '/ɔːlˈtɜːrnətɪv/', 'alter (其他的) + native → 可供选择的另一个', 'adj./n.', '替代的；备选方案', '四级/托业', 'They offered an alternative solution.', '他们提供了一个替代解决方案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 4, 'alienate', '/ˈeɪliəneɪt/', 'alien (陌生的) + ate → 使变得疏远陌生', 'v.', '使疏远；使孤立', '六级/雅思', 'His harsh words alienated his friends.', '他刻薄的话语疏远了他的朋友们。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 5, 'alteration', '/ˌɔːltəˈreɪʃn/', 'alter (改变) + ation → 改变的结果', 'n.', '改变；修改', '六级/雅思', 'The tailor made minor alterations to the suit.', '裁缝对西装做了小幅修改。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 6, 'alternate', '/ˈɔːltərneɪt/', 'alter (其他的) + ate → 交替轮流改变', 'v./adj.', '交替；轮流；备用的', '四级/托业', 'The days alternate between sun and rain.', '天气在晴天和雨天之间交替。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 7, 'unalterable', '/ʌnˈɔːltərəbl/', 'un (不) + alter (改变) + able → 无法改变的', 'adj.', '不能改变的', 'GRE', 'The decision is final and unalterable.', '这个决定是最终且不可改变的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ali-/-alter-'), 8, 'alienation', '/ˌeɪliəˈneɪʃn/', 'alienate (使疏远) + ion → 疏远的状态', 'n.', '疏远；异化', 'GRE', 'Social media can increase feelings of alienation.', '社交媒体可能会加剧疏远感。', 0, 0);

-- 317. -celer- (快速)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-celer-', '快速', 'celer 快速加速迅速明，加速加速度减速清，加速剂减速度加速的在，加速进行记分明。', 317);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-celer-'), 1, 'accelerate', '/əkˈseləreɪt/', 'ac (向) + celer (快速) + ate → 使速度加快', 'v.', '加速；促进', '四级/托业', 'The car accelerated quickly on the highway.', '这辆车在高速公路上迅速加速。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 2, 'celerity', '/səˈlerəti/', 'celer (快速) + ity → 快速敏捷的状态', 'n.', '敏捷；迅速', 'GRE', 'The team responded with remarkable celerity.', '团队以惊人的敏捷迅速做出了反应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 3, 'acceleration', '/əkˌseləˈreɪʃn/', 'accelerate (加速) + ion → 加速的过程', 'n.', '加速；加速度', '六级/雅思', 'The sports car has impressive acceleration.', '这辆跑车的加速性能令人印象深刻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 4, 'decelerate', '/diːˈseləreɪt/', 'de (向下/减少) + celer (快速) + ate → 使速度减慢', 'v.', '减速', '六级/雅思', 'The train began to decelerate near the station.', '火车在接近车站时开始减速。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 5, 'deceleration', '/diːˌseləˈreɪʃn/', 'decelerate (减速) + ion → 减速的过程', 'n.', '减速', '六级/雅思', 'Sudden deceleration can cause injuries.', '突然减速可能会造成伤害。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 6, 'accelerant', '/əkˈselərənt/', 'accelerate (加速) + ant → 促进燃烧加速的物质', 'n.', '助燃剂；催化剂', 'GRE', 'Investigators found traces of an accelerant.', '调查人员发现了助燃剂的痕迹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 7, 'accelerative', '/əkˈselərətɪv/', 'accelerate (加速) + ive → 具有加速作用的', 'adj.', '加速的；促进的', 'GRE', 'The policy had an accelerative effect on growth.', '该政策对增长起到了加速作用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-celer-'), 8, 'accelerating', '/əkˈseləreɪtɪŋ/', 'accelerate (加速) + ing → 正在加速的', 'adj.', '加速中的', '六级/雅思', 'The economy is showing accelerating growth.', '经济正显示出加速增长的态势。', 0, 0);

-- 318. -centr- (中心)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-centr-', '中心', 'centr 中心中央核心明，中心的核心离心的集中清，震中同心的集中在，权力下放中心地记分明。', 318);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-centr-'), 1, 'center', '/ˈsentər/', 'centr (中心) + er → 中心；中间点', 'n./v.', '中心；中央；使集中', '初中/托业', 'The library is in the center of town.', '图书馆位于镇中心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 2, 'central', '/ˈsentrəl/', 'centr (中心) + al → 中心的；核心的', 'adj.', '中心的；主要的', '初中/托业', 'Trust is central to any relationship.', '信任是任何关系的核心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 3, 'eccentric', '/ɪkˈsentrɪk/', 'ec (离开) + centr (中心) + ic → 偏离中心常规古怪的', 'adj./n.', '古怪的；怪人', '六级/雅思', 'He is known for his eccentric behavior.', '他以古怪的行为而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 4, 'concentrate', '/ˈkɑːnsntreɪt/', 'con (共同) + centr (中心) + ate → 把注意力集中到一点', 'v./n.', '集中（注意力）；浓缩；浓缩液', '四级/托业', 'Please concentrate on your work.', '请集中精力工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 5, 'centralize', '/ˈsentrəlaɪz/', 'central (中心的) + ize → 使集中到中心', 'v.', '使集中；使中央集权化', '六级/雅思', 'The company decided to centralize its operations.', '公司决定将其运营集中化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 6, 'epicenter', '/ˈepɪsentər/', 'epi (在……之上) + centr (中心) + er → 地震震源正上方的中心点', 'n.', '震中；中心点', 'GRE', 'The town was near the earthquake epicenter.', '这座小镇靠近地震震中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 7, 'concentric', '/kənˈsentrɪk/', 'con (共同) + centr (中心) + ic → 共用同一个中心的', 'adj.', '同心的（圆）', 'GRE', 'Draw three concentric circles on the paper.', '在纸上画三个同心圆。', 0, 0),
((SELECT id FROM root_units WHERE root = '-centr-'), 8, 'decentralize', '/diːˈsentrəlaɪz/', 'de (去除) + centralize (集中化) → 把权力从中心分散出去', 'v.', '使分散；权力下放', 'GRE', 'The government plans to decentralize power.', '政府计划实行权力下放。', 0, 0);

-- 319. -circ-/-circum- (环绕)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-circ-/-circum-', '环绕', 'circ circum 环绕圆圈周围明，circuit周长马戏团清，环形的环绕包围在，圆周率环形记分明。', 319);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 1, 'circle', '/ˈsɜːrkl/', 'circ (环绕/圆) + le → 圆形', 'n./v.', '圆；圈子；环绕', '初中/托业', 'They sat together in a circle.', '他们围坐成一个圈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 2, 'circuit', '/ˈsɜːrkɪt/', 'circ (环绕) + uit → 环绕一圈的路径', 'n.', '电路；环形路线；巡回', '六级/雅思', 'There is a short circuit in the wiring.', '这条线路中存在短路。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 3, 'circumstance', '/ˈsɜːrkəmstæns/', 'circum (周围) + stance (站立) → 围绕事件站立的情况', 'n.', '情况；环境；境遇', '四级/托业', 'Under no circumstance should you leave early.', '在任何情况下都不应该提前离开。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 4, 'circulate', '/ˈsɜːrkjəleɪt/', 'circ (环绕) + ulate → 沿环状路径流动', 'v.', '循环；流通；传播', '六级/雅思', 'Blood circulates throughout the body.', '血液在全身循环流动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 5, 'circus', '/ˈsɜːrkəs/', 'circ (圆形场地) + us → 圆形的表演场地', 'n.', '马戏团；混乱场面', '初中/托业', 'The children loved watching the circus.', '孩子们喜欢看马戏表演。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 6, 'circumference', '/sərˈkʌmfərəns/', 'circum (周围) + fer (携带) + ence → 围绕圆周携带延伸的长度', 'n.', '周长；圆周', '六级/雅思', 'Calculate the circumference of the circle.', '计算这个圆的周长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 7, 'encircle', '/ɪnˈsɜːrkl/', 'en (使) + circle (圆圈) → 使围成一圈包围', 'v.', '包围；环绕', 'GRE', 'Mountains encircle the small valley.', '群山环绕着这个小山谷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-circ-/-circum-'), 8, 'circular', '/ˈsɜːrkjələr/', 'circ (圆) + ular → 圆形的', 'adj./n.', '圆形的；循环的；通告', '六级/雅思', 'The table has a circular shape.', '这张桌子是圆形的。', 0, 0);

-- 320. -clar- (清晰)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-clar-', '清晰', 'clar 清晰明了声明明，宣布澄清清晰度清，声明明确清除不清楚在，清白清楚地记分明。', 320);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-clar-'), 1, 'clear', '/klɪr/', 'clar (清晰) + e → 清楚明了', 'adj./v./adv.', '清楚的；清除；明确地', '初中/托业', 'The instructions were clear and simple.', '这些说明清楚又简单。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 2, 'declare', '/dɪˈkler/', 'de (完全) + clar (清晰) + e → 说清楚公开宣布', 'v.', '宣布；声明；申报', '四级/托业', 'He declared his candidacy for president.', '他宣布参选总统。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 3, 'clarify', '/ˈklærɪfaɪ/', 'clar (清晰) + ify (使) → 使变得清楚明了', 'v.', '澄清；阐明', '四级/托业', 'Let me clarify what I meant.', '让我澄清一下我的意思。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 4, 'clarity', '/ˈklærəti/', 'clar (清晰) + ity → 清晰的程度', 'n.', '清晰；清楚', '六级/雅思', 'She explained the plan with great clarity.', '她非常清晰地解释了这个计划。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 5, 'clarification', '/ˌklærɪfɪˈkeɪʃn/', 'clarify (澄清) + ation → 澄清的说明', 'n.', '澄清；说明', '六级/雅思', 'Please provide further clarification on this point.', '请就这一点提供进一步的说明。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 6, 'declaration', '/ˌdekləˈreɪʃn/', 'declare (宣布) + ation → 正式宣布的内容', 'n.', '宣言；声明', '六级/雅思', 'The Declaration of Independence was signed in 1776.', '独立宣言于1776年签署。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 7, 'clearance', '/ˈklɪrəns/', 'clear (清除) + ance → 清除的行为或许可', 'n.', '清除；通行许可；清仓甩卖', '六级/雅思', 'The pilot received clearance for takeoff.', '飞行员获得了起飞许可。', 0, 0),
((SELECT id FROM root_units WHERE root = '-clar-'), 8, 'unclear', '/ʌnˈklɪr/', 'un (不) + clear (清楚的) → 不清楚的', 'adj.', '不清楚的；含糊的', '四级/托业', 'His intentions remain unclear to everyone.', '他的意图对所有人来说仍不清楚。', 0, 0);

-- 321. -class- (分类/等级)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-class-', '分类/等级', 'class 分类等级类别明，分类经典的分类清，解密同班同学子类在，归类归类记分明。', 321);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-class-'), 1, 'class', '/klæs/', 'class (等级/类别) → 班级；等级', 'n./v.', '班级；等级；分类', '初中/托业', 'She teaches a math class every morning.', '她每天早上教一节数学课。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 2, 'classify', '/ˈklæsɪfaɪ/', 'class (类别) + ify (使) → 按类别划分', 'v.', '分类；归类；划分密级', '四级/托业', 'Scientists classify animals into groups.', '科学家将动物分类为不同的群体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 3, 'classic', '/ˈklæsɪk/', 'class (一流等级) + ic → 属于最高等级的经典', 'adj./n.', '经典的；典型的；经典作品', '四级/托业', 'This novel is considered a literary classic.', '这部小说被认为是文学经典。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 4, 'classical', '/ˈklæsɪkl/', 'classic (经典的) + al → 古典的', 'adj.', '古典的；传统的', '四级/托业', 'She enjoys listening to classical music.', '她喜欢听古典音乐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 5, 'classification', '/ˌklæsɪfɪˈkeɪʃn/', 'classify (分类) + ation → 分类的结果', 'n.', '分类；分级', '六级/雅思', 'The library uses a strict classification system.', '图书馆使用严格的分类系统。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 6, 'declassify', '/diːˈklæsɪfaɪ/', 'de (去除) + classify (划分密级) → 解除保密级别', 'v.', '解密；取消保密等级', 'GRE', 'The government declassified the old documents.', '政府解密了这些旧文件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 7, 'classmate', '/ˈklæsmeɪt/', 'class (班级) + mate (伙伴) → 同一班级的伙伴', 'n.', '同班同学', '初中/托业', 'She still keeps in touch with old classmates.', '她仍然与老同学保持联系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-class-'), 8, 'subclass', '/ˈsʌbklæs/', 'sub (下属) + class (类别) → 大类下的子类', 'n.', '子类；亚纲', 'GRE', 'Reptiles are divided into several subclasses.', '爬行动物被分为几个亚纲。', 0, 0);

-- 322. -commun- (共同)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-commun-', '共同', 'commun 共同共有公共明，共同体交流共享清，共产主义开除教籍共有的在，公报公社记分明。', 322);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-commun-'), 1, 'common', '/ˈkɑːmən/', 'com (共同) + mun (给予/共享) → 大家共同拥有分享的', 'adj.', '普通的；共同的；常见的', '初中/托业', 'Honesty is a common value worldwide.', '诚实是全世界共同的价值观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 2, 'community', '/kəˈmjuːnəti/', 'commun (共同) + ity → 共同生活的群体', 'n.', '社区；群体；共同体', '初中/托业', 'The community came together to help victims.', '社区团结一致帮助受害者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 3, 'communicate', '/kəˈmjuːnɪkeɪt/', 'commun (共同) + icate → 共同分享信息', 'v.', '交流；沟通；传达', '四级/托业', 'They communicate daily via email.', '他们每天通过电子邮件交流。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 4, 'communion', '/kəˈmjuːniən/', 'commun (共同) + ion → 精神上的共同交流', 'n.', '交流；共融；（基督教）圣餐', '六级/雅思', 'He felt a deep communion with nature.', '他感受到与大自然深深的心灵相通。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 5, 'communism', '/ˈkɑːmjunɪzəm/', 'commun (共同/公有) + ism → 财产共有的思想体系', 'n.', '共产主义', '六级/雅思', 'The country shifted away from communism.', '这个国家逐渐摆脱了共产主义。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 6, 'excommunicate', '/ˌekskəˈmjuːnɪkeɪt/', 'ex (向外) + communicate (共享/交流) → 排除出共同体之外', 'v.', '将……逐出教会', 'GRE', 'The church excommunicated the heretic.', '教会将这名异端分子逐出教会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 7, 'communal', '/kəˈmjuːnl/', 'commun (共同) + al → 集体共有的', 'adj.', '公共的；集体的', '六级/雅思', 'They share a communal kitchen in the dorm.', '他们在宿舍共用一个公共厨房。', 0, 0),
((SELECT id FROM root_units WHERE root = '-commun-'), 8, 'communique', '/kəˈmjuːnɪkeɪ/', 'commun (共同传达) + ique → 官方共同发布的声明', 'n.', '公报；官方声明', 'GRE', 'The leaders issued a joint communique.', '领导人发布了一份联合公报。', 0, 0);

-- 323. -cumul- (堆积)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cumul-', '堆积', 'cumul 堆积积累累积明，积累累积的积累清，积云积累地积累者在，累积性堆积记分明。', 323);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cumul-'), 1, 'accumulate', '/əˈkjuːmjəleɪt/', 'ac (向) + cumul (堆积) + ate → 不断堆积起来', 'v.', '积累；聚集', '四级/托业', 'Dust tends to accumulate on shelves.', '灰尘容易在架子上堆积。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 2, 'cumulative', '/ˈkjuːmjələtɪv/', 'cumul (堆积) + ative → 不断累积而成的', 'adj.', '累积的；渐增的', '六级/雅思', 'The cumulative effect of small changes is huge.', '微小变化的累积效应是巨大的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 3, 'accumulation', '/əˌkjuːmjəˈleɪʃn/', 'accumulate (积累) + ion → 积累的结果', 'n.', '积累；堆积物', '六级/雅思', 'An accumulation of snow blocked the road.', '积雪堵住了道路。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 4, 'cumulus', '/ˈkjuːmjələs/', 'cumul (堆积) + us → 堆积成团的云', 'n.', '积云', 'GRE', 'White cumulus clouds floated across the sky.', '白色的积云飘过天空。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 5, 'cumulatively', '/ˈkjuːmjələtɪvli/', 'cumulative (累积的) + ly → 累积地', 'adv.', '累积地；渐增地', 'GRE', 'Small savings add up cumulatively over years.', '小额储蓄多年累积下来会增加不少。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 6, 'accumulator', '/əˈkjuːmjəleɪtər/', 'accumulate (积累) + or → 用来积累储存的装置', 'n.', '蓄电池；积累器', 'GRE', 'The old radio used a lead accumulator.', '这台旧收音机使用了铅蓄电池。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 7, 'cumulate', '/ˈkjuːmjəleɪt/', 'cumul (堆积) + ate → 堆积起来', 'v.', '堆积；积累（正式用语）', 'GRE', 'Evidence began to cumulate against him.', '对他不利的证据开始累积。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cumul-'), 8, 'accumulating', '/əˈkjuːmjəleɪtɪŋ/', 'accumulate (积累) + ing → 正在积累的', 'adj.', '积累中的', 'GRE', 'The accumulating debt worried the family.', '不断积累的债务让这个家庭感到担忧。', 0, 0);

-- 324. -electr- (电)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-electr-', '电', 'electr 电电流电子明，电力电子电极清，电气化电磁的电工在，电化记分明。', 324);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-electr-'), 1, 'electric', '/ɪˈlektrɪk/', 'electr (电) + ic → 用电的', 'adj.', '电的；用电的', '初中/托业', 'They bought a new electric car.', '他们买了一辆新的电动汽车。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 2, 'electricity', '/ɪˌlekˈtrɪsəti/', 'electric (电的) + ity → 电能', 'n.', '电；电力', '初中/托业', 'The storm cut off electricity to the town.', '暴风雨切断了这座小镇的电力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 3, 'electron', '/ɪˈlektrɑːn/', 'electr (电) + on (粒子) → 带电的基本粒子', 'n.', '电子', '六级/雅思', 'Electrons orbit the nucleus of an atom.', '电子围绕原子核运转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 4, 'electronic', '/ɪˌlekˈtrɑːnɪk/', 'electron (电子) + ic → 利用电子技术的', 'adj.', '电子的', '四级/托业', 'She works in the electronic industry.', '她在电子行业工作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 5, 'electrode', '/ɪˈlektroʊd/', 'electr (电) + ode (路径) → 电流进出的导体', 'n.', '电极', '六级/雅思', 'The doctor attached electrodes to his chest.', '医生在他的胸部贴上了电极。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 6, 'electrify', '/ɪˈlektrɪfaɪ/', 'electr (电) + ify (使) → 使通电/使震惊', 'v.', '使通电；使兴奋震惊', 'GRE', 'The goal electrified the entire stadium.', '这粒进球让整个体育场为之沸腾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 7, 'electromagnetic', '/ɪˌlektroʊmæɡˈnetɪk/', 'electro (电) + magnetic (磁的) → 电和磁共同产生的', 'adj.', '电磁的', 'GRE', 'Radio waves are a form of electromagnetic energy.', '无线电波是一种电磁能量形式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-electr-'), 8, 'electrician', '/ɪˌlekˈtrɪʃn/', 'electric (电的) + ian → 从事电工作的人', 'n.', '电工', '初中/托业', 'Call an electrician to fix the wiring.', '叫电工来修理电线。', 0, 0);

-- 325. -grand- (大/宏伟)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-grand-', '大/宏伟', 'grand 大宏伟壮丽明，壮丽浮夜华丽清，夸夸其谈夸大自大地在，自吹自擂地宏伟记分明。', 325);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-grand-'), 1, 'grand', '/ɡrænd/', 'grand (大/宏伟) → 宏伟壮观的', 'adj.', '宏伟的；盛大的；重要的', '初中/托业', 'The palace has a grand entrance hall.', '这座宫殿有一个宏伟的入口大厅。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 2, 'grandeur', '/ˈɡrændʒər/', 'grand (宏伟) + eur → 宏伟壮丽的气势', 'n.', '壮丽；宏伟', '六级/雅思', 'Visitors marveled at the grandeur of the castle.', '游客们对这座城堡的壮丽景象赞叹不已。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 3, 'grandiose', '/ˈɡrændioʊs/', 'grand (宏伟) + iose → 夸张浮华追求宏大的', 'adj.', '浮夸的；夸大的；宏伟的', 'GRE', 'He had grandiose plans for the company.', '他对公司有着浮夸宏大的计划。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 4, 'grandiloquent', '/ɡrænˈdɪləkwənt/', 'grand (宏大) + loqu (说话) + ent → 言辞浮夸华丽的', 'adj.', '夸夸其谈的；言辞浮华的', 'GRE', 'His grandiloquent speech bored the audience.', '他夸夸其谈的演讲让观众感到厌烦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 5, 'aggrandize', '/əˈɡrændaɪz/', 'ag (向) + grand (大) + ize → 使变得更加强大显赫', 'v.', '使增大；夸大（权力/地位）', 'GRE', 'He used the scandal to aggrandize his reputation.', '他利用这起丑闻来抬高自己的声望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 6, 'aggrandizement', '/əˈɡrændɪzmənt/', 'aggrandize (使增大) + ment → 扩大权力地位的行为', 'n.', '增大；夸大；扩权', 'GRE', 'His actions were driven by self-aggrandizement.', '他的行为是出于自我吹嘘膨胀的动机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 7, 'grandly', '/ˈɡrændli/', 'grand (宏伟的) + ly → 宏伟地；堂皇地', 'adv.', '堂皇地；夸大地', 'GRE', 'He grandly announced his retirement plans.', '他夸张地宣布了自己的退休计划。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grand-'), 8, 'self-aggrandizing', '/self əˈɡrændaɪzɪŋ/', 'self (自我) + aggrandizing (抬高地位的) → 自我吹嘘抬高身价的', 'adj.', '自我吹嘘的；自我抬高的', 'GRE', 'His self-aggrandizing remarks annoyed the team.', '他自我吹嘘的言论惹恼了团队。', 0, 0);

-- 326. -lingu- (语言/舌头)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lingu-', '语言/舌头', 'lingu 语言舌头言语明，语言学家语言学的双语的清，语言的俚语舌下的在，语言学地记分明。', 326);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lingu-'), 1, 'language', '/ˈlæŋɡwɪdʒ/', 'lingu (舌头/语言) + age → 用舌头发出的表达系统', 'n.', '语言', '初中/托业', 'She speaks three foreign languages fluently.', '她能流利地说三种外语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 2, 'linguist', '/ˈlɪŋɡwɪst/', 'lingu (语言) + ist → 研究语言的专家', 'n.', '语言学家', '六级/雅思', 'The linguist studies endangered languages.', '这位语言学家研究濒危语言。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 3, 'linguistic', '/lɪŋˈɡwɪstɪk/', 'lingu (语言) + istic → 语言学的', 'adj.', '语言的；语言学的', '六级/雅思', 'The region has great linguistic diversity.', '这个地区拥有丰富的语言多样性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 4, 'bilingual', '/baɪˈlɪŋɡwəl/', 'bi (两) + lingu (语言) + al → 会说两种语言的', 'adj.', '双语的', '六级/雅思', 'Many Canadians are fully bilingual.', '许多加拿大人完全掌握双语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 5, 'linguistics', '/lɪŋˈɡwɪstɪks/', 'linguistic (语言学的) + s → 研究语言的学科', 'n.', '语言学', '六级/雅思', 'She is pursuing a PhD in linguistics.', '她正在攻读语言学博士学位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 6, 'lingo', '/ˈlɪŋɡoʊ/', 'lingo (=lingu 语言) → 特定群体使用的行话', 'n.', '行话；术语', '六级/托业', 'Medical lingo can confuse patients.', '医学行话可能会让病人感到困惑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 7, 'linguistically', '/lɪŋˈɡwɪstɪkli/', 'linguistic (语言学的) + ally → 从语言学角度', 'adv.', '在语言学上', 'GRE', 'The two dialects are linguistically similar.', '这两种方言在语言学上相似。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lingu-'), 8, 'sublingual', '/ˌsʌbˈlɪŋɡwəl/', 'sub (在……下面) + lingu (舌头) + al → 舌头下面的', 'adj.', '舌下的', 'GRE', 'The medicine dissolves under sublingual administration.', '这种药物通过舌下给药方式溶解。', 0, 0);

-- 327. -medic- (医治)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-medic-', '医治', 'medic 医治治疗药物明，药物治疗药方治疗的清，治疗补救措施护理人员在，急救医疗人员记分明。', 327);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-medic-'), 1, 'medicine', '/ˈmedɪsn/', 'medic (医治) + ine → 用于医治的药物/学科', 'n.', '药；医学', '初中/托业', 'Take this medicine twice a day.', '这种药每天服用两次。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 2, 'medical', '/ˈmedɪkl/', 'medic (医治) + al → 医学的', 'adj.', '医学的；医疗的', '初中/托业', 'She needs urgent medical attention.', '她需要紧急医疗救治。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 3, 'medication', '/ˌmedɪˈkeɪʃn/', 'medic (医治) + ation → 用来治病的药物', 'n.', '药物；药剂', '六级/雅思', 'He takes medication for high blood pressure.', '他服用药物治疗高血压。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 4, 'remedy', '/ˈremədi/', 're (重新) + medy (=medic 医治) → 重新恢复健康的方法', 'n./v.', '补救措施；疗法；补救', '六级/雅思', 'There is no easy remedy for this problem.', '这个问题没有简单的解决办法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 5, 'medicate', '/ˈmedɪkeɪt/', 'medic (医治) + ate → 给予药物治疗', 'v.', '给……用药治疗', 'GRE', 'The doctor medicated the patient for pain.', '医生给病人用药止痛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 6, 'medicinal', '/məˈdɪsɪnl/', 'medicine (药物) + al → 有药用价值的', 'adj.', '药用的；有疗效的', '六级/雅思', 'The plant has well-known medicinal properties.', '这种植物具有广为人知的药用特性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 7, 'paramedic', '/ˌpærəˈmedɪk/', 'para (辅助) + medic (医治) → 辅助医疗的急救人员', 'n.', '护理人员；急救人员', '六级/雅思', 'Paramedics arrived within minutes of the call.', '呼叫后几分钟内急救人员就赶到了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-medic-'), 8, 'medic', '/ˈmedɪk/', 'medic (医治) → 从事医疗工作的人', 'n.', '医务人员；军医', '六级/雅思', 'The wounded soldier was treated by a medic.', '这名受伤的士兵接受了军医的治疗。', 0, 0);

-- 328. -nomin- (名字/提名)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nomin-', '名字/提名', 'nomin 名字提名命名明，提名提名命名的清，命名法提名人用词不当在，不光彩的误称记分明。', 328);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nomin-'), 1, 'nominate', '/ˈnɑːmɪneɪt/', 'nomin (名字) + ate → 把名字提出来推荐', 'v.', '提名；任命', '六级/雅思', 'The committee nominated her for the award.', '委员会提名她获得该奖项。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 2, 'nomination', '/ˌnɑːmɪˈneɪʃn/', 'nominate (提名) + ion → 提名的行为', 'n.', '提名；任命', '六级/雅思', 'The film received five Oscar nominations.', '这部电影获得了五项奥斯卡提名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 3, 'denominate', '/dɪˈnɑːmɪneɪt/', 'de (完全) + nomin (名字) + ate → 用特定名称完全标明', 'v.', '用……命名；以……为计价单位', 'GRE', 'The bond is denominated in US dollars.', '该债券以美元计价。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 4, 'nominal', '/ˈnɑːmɪnl/', 'nomin (名字/名义) + al → 名义上的', 'adj.', '名义上的；微不足道的', 'GRE', 'He is the nominal head of the organization.', '他是该组织名义上的领导人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 5, 'denomination', '/dɪˌnɑːmɪˈneɪʃn/', 'denominate (命名/计价) + ion → 以名称或数值划分的类别', 'n.', '面额；教派；名称', '六级/雅思', 'The bill comes in various denominations.', '这些纸币有不同的面额。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 6, 'ignominious', '/ˌɪɡnəˈmɪniəs/', 'ig (不) + nomin (名字/名声) + ious → 丧失好名声的', 'adj.', '不光彩的；可耻的', 'GRE', 'The team suffered an ignominious defeat.', '这支队伍遭受了可耻的失败。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 7, 'nominee', '/ˌnɑːmɪˈniː/', 'nominate (提名) + ee (被……者) → 被提名的人', 'n.', '被提名人', '六级/雅思', 'She is a nominee for best actress.', '她是最佳女主角的提名人选。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nomin-'), 8, 'misnomer', '/ˌmɪsˈnoʊmər/', 'mis (错误) + nomer (=nomin 名字) → 用词不当的名称', 'n.', '用词不当；误称', 'GRE', '"Silent film" is actually a misnomer.', '"默片"实际上是一个用词不当的误称。', 0, 0);

-- 329. -vig-/-vigil- (警醒)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vig-/-vigil-', '警醒', 'vig vigil 警醒警惕守夜明，守夜警惕的义务警察清，监考监视警惕地在，警惕地记分明。', 329);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 1, 'vigil', '/ˈvɪdʒl/', 'vigil (警醒/守夜) → 彻夜不眠的守候', 'n.', '守夜；守夜活动', '六级/雅思', 'Mourners held a candlelight vigil.', '哀悼者举行了烛光守夜活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 2, 'vigilant', '/ˈvɪdʒɪlənt/', 'vigil (警醒) + ant → 保持高度警觉的', 'adj.', '警惕的；警觉的', '六级/雅思', 'Guards must remain vigilant at all times.', '警卫必须时刻保持警惕。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 3, 'vigilante', '/ˌvɪdʒɪˈlænti/', 'vigil (警醒) + ante → 自行承担警戒执法的人', 'n.', '自警团成员；私自执法者', 'GRE', 'The movie depicts a masked vigilante.', '这部电影描绘了一位蒙面私自执法者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 4, 'vigilance', '/ˈvɪdʒɪləns/', 'vigilant (警惕的) + ce → 警惕的状态', 'n.', '警惕；警戒', '六级/雅思', 'Constant vigilance is needed near the border.', '边境附近需要持续保持警惕。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 5, 'invigilate', '/ɪnˈvɪdʒɪleɪt/', 'in (向内) + vigil (警醒) + ate → 密切盯着监考', 'v.', '监考（英式用语）', 'GRE', 'Teachers invigilate the final exam.', '老师监考期末考试。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 6, 'vigilantism', '/ˌvɪdʒɪˈlæntɪzəm/', 'vigilante (私自执法者) + ism → 私自执法的行为', 'n.', '私自执法行为', 'GRE', 'The rise in vigilantism alarmed the police.', '私自执法行为的增加让警方感到担忧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 7, 'surveillance', '/sərˈveɪləns/', 'sur (在上面) + veil (=vigil 警醒看守) + ance → 从上面密切监视', 'n.', '监视；监控', '六级/雅思', 'The building is under constant surveillance.', '这座建筑处于持续监控之下。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vig-/-vigil-'), 8, 'vigilantly', '/ˈvɪdʒɪləntli/', 'vigilant (警惕的) + ly → 警惕地', 'adv.', '警惕地；警觉地', 'GRE', 'She watched the children vigilantly at the pool.', '她在泳池边警惕地看护着孩子们。', 0, 0);

-- 330. -nutri- (营养)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nutri-', '营养', 'nutri 营养滋养养育明，营养营养素滋养营养不良清，营养丰富的营养的滋养物在，营养不足的记分明。', 330);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nutri-'), 1, 'nutrition', '/nuˈtrɪʃn/', 'nutri (营养) + tion → 摄取营养的过程', 'n.', '营养；营养学', '四级/托业', 'Good nutrition is essential for growth.', '良好的营养对成长至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 2, 'nutrient', '/ˈnuːtriənt/', 'nutri (营养) + ent → 提供营养的物质', 'n.', '营养物；养分', '六级/雅思', 'Fruits provide essential nutrients.', '水果提供必需的营养物质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 3, 'nourish', '/ˈnɜːrɪʃ/', 'nouri (=nutri 营养) + sh → 用营养滋养培育', 'v.', '滋养；培养（感情等）', '六级/雅思', 'A balanced diet nourishes the body.', '均衡的饮食滋养身体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 4, 'malnutrition', '/ˌmælnuˈtrɪʃn/', 'mal (坏) + nutrition (营养) → 营养摄取不良', 'n.', '营养不良', '六级/雅思', 'Malnutrition affects millions of children worldwide.', '营养不良影响着全世界数百万儿童。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 5, 'nutritious', '/nuˈtrɪʃəs/', 'nutrition (营养) + ous → 富含营养的', 'adj.', '有营养的；滋补的', '四级/托业', 'This soup is both tasty and nutritious.', '这道汤既美味又有营养。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 6, 'nutritional', '/nuˈtrɪʃənl/', 'nutrition (营养) + al → 营养方面的', 'adj.', '营养的；营养学的', '六级/雅思', 'Check the nutritional label before buying.', '购买前请查看营养标签。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 7, 'nourishment', '/ˈnɜːrɪʃmənt/', 'nourish (滋养) + ment → 滋养提供的养分', 'n.', '营养；养分', '六级/雅思', 'The plant needs sunlight and nourishment.', '这株植物需要阳光和养分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nutri-'), 8, 'undernourished', '/ˌʌndərˈnɜːrɪʃt/', 'under (不足) + nourish (滋养) + ed → 营养摄入不足的', 'adj.', '营养不良的；营养不足的', 'GRE', 'Many refugees arrived severely undernourished.', '许多难民到达时严重营养不良。', 0, 0);

-- ========================================================
-- Batch 19: Roots 331 to 360 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根）
-- ========================================================

-- 331. -culin-/-coqu- (烹饪)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-culin-/-coqu-', '烹饪', 'culin coqu 烹饪煮食烹调明，烹饪的厨师烹饪艺术清，饼干调制炖菜在，烹调术早熟的记分明。', 331);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 1, 'culinary', '/ˈkʌlɪneri/', 'culin (烹饪) + ary → 与烹饪相关的', 'adj.', '烹饪的；厨房的', '六级/雅思', 'She has great culinary skills.', '她有很棒的烹饪技巧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 2, 'cook', '/kʊk/', 'cook (=coqu 烹煮) → 烹饪食物', 'v./n.', '烹饪；厨师', '初中/托业', 'He loves to cook dinner for friends.', '他喜欢为朋友们做晚饭。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 3, 'cuisine', '/kwɪˈziːn/', 'cuisine (=coqu 烹饪方式) → 某地特色的烹饪风格', 'n.', '烹饪；菜肴', '六级/雅思', 'The restaurant serves authentic French cuisine.', '这家餐厅供应正宗的法国菜肴。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 4, 'biscuit', '/ˈbɪskɪt/', 'bis (两次) + cuit (=coqu 烹煮) → 烤两次的点心', 'n.', '饼干', '初中/托业', 'She dunked a biscuit in her tea.', '她把一块饼干蘸进了茶里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 5, 'concoct', '/kənˈkɑːkt/', 'con (共同) + coct (=coqu 烹煮) → 把各种材料混合调制', 'v.', '调制；编造（借口）', 'GRE', 'He concocted an excuse for being late.', '他编造了一个迟到的借口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 6, 'concoction', '/kənˈkɑːkʃn/', 'concoct (调制) + ion → 调制出的混合物', 'n.', '调制品；混合物', 'GRE', 'She served a strange fruit concoction.', '她端上了一杯奇特的水果调制饮品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 7, 'cookery', '/ˈkʊkəri/', 'cook (烹饪) + ery → 烹饪的技艺', 'n.', '烹饪（术）', '六级/雅思', 'The book covers traditional cookery methods.', '这本书涵盖了传统的烹饪方法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-culin-/-coqu-'), 8, 'precocious', '/prɪˈkoʊʃəs/', 'pre (提前) + coc (=coqu 成熟/烹熟) + ious → 提前成熟的', 'adj.', '早熟的；过早发育的', 'GRE', 'The precocious child read novels at age five.', '这个早熟的孩子五岁就能读小说了。', 0, 0);

-- 332. -arm-/-armat- (武器)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-arm-/-armat-', '武器', 'arm armat 武器装备武装明，军队手臂盔甲清，装备警报武装在，军备无武装的记分明。', 332);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 1, 'army', '/ˈɑːrmi/', 'arm (武器) + y → 装备武器的队伍', 'n.', '军队；陆军', '初中/托业', 'He joined the army after high school.', '他高中毕业后参了军。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 2, 'arm', '/ɑːrm/', 'arm (武器/手臂) → 用武器装备', 'n./v.', '手臂；武器；武装', '初中/托业', 'The soldiers were told to arm themselves.', '士兵们被告知要武装自己。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 3, 'armor', '/ˈɑːrmər/', 'arm (武器) + or → 保护身体的防护装备', 'n.', '盔甲；装甲', '六级/雅思', 'The knight wore heavy metal armor.', '骑士穿着沉重的金属盔甲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 4, 'disarm', '/dɪsˈɑːrm/', 'dis (去除) + arm (武器) → 解除武器', 'v.', '解除武装；裁军', '六级/雅思', 'Police managed to disarm the suspect.', '警方设法解除了嫌疑人的武装。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 5, 'armament', '/ˈɑːrməmənt/', 'arma (武器) + ment → 武装装备', 'n.', '军备；武器装备', 'GRE', 'The treaty limits nuclear armament.', '该条约限制了核军备。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 6, 'armistice', '/ˈɑːrmɪstɪs/', 'arm (武器) + istice (停止) → 放下武器停战', 'n.', '停战协定', '六级/雅思', 'The armistice ended years of fighting.', '停战协定结束了多年的战斗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 7, 'alarm', '/əˈlɑːrm/', 'al (=all 全部) + arm (武器/拿起武器) → 号召全体拿起武器警示', 'n./v.', '警报；惊恐；使惊慌', '初中/托业', 'The smoke alarm went off during cooking.', '做饭时烟雾报警器响了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arm-/-armat-'), 8, 'armada', '/ɑːrˈmɑːdə/', 'armat (武装) + a → 武装的大型舰队', 'n.', '舰队；无敌舰队', 'GRE', 'The Spanish Armada sailed toward England.', '西班牙无敌舰队驶向英格兰。', 0, 0);

-- 333. -bal-/-ball- (投掷)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-bal-/-ball-', '投掷', 'bal ball 投掷扔抛出明，弹道选票象征清，夸张寓言问题在，徽章新陈代谢记分明。', 333);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 1, 'ballistic', '/bəˈlɪstɪk/', 'ball (投掷) + istic → 关于投掷物飞行轨迹的', 'adj.', '弹道的；暴怒的', 'GRE', 'He went ballistic when he saw the bill.', '他看到账单时暴跳如雷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 2, 'ballot', '/ˈbælət/', 'ball (投掷/小球) + ot → 用于投票的小球或纸条', 'n./v.', '选票；投票', '六级/雅思', 'Voters cast their ballots at the polling station.', '选民们在投票站投了票。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 3, 'symbol', '/ˈsɪmbl/', 'sym (共同) + bol (=ball 投掷/放在一起) → 把标志与意义放在一起的象征', 'n.', '象征；符号', '初中/托业', 'The dove is a symbol of peace.', '鸽子是和平的象征。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 4, 'hyperbole', '/haɪˈpɜːrbəli/', 'hyper (超出) + bole (=ball 投掷) → 把话抛得过远的夸张说法', 'n.', '夸张（修辞法）', 'GRE', 'Saying "I could eat a horse" is hyperbole.', '说"我能吃下一匹马"是一种夸张说法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 5, 'parable', '/ˈpærəbl/', 'para (在旁边) + ble (=ball 投掷放置) → 放在旁边作比较的寓言故事', 'n.', '寓言；比喻故事', 'GRE', 'Jesus taught using simple parables.', '耶稣用简单的寓言进行教导。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 6, 'problem', '/ˈprɑːbləm/', 'pro (向前) + blem (=ball 投掷) → 抛到面前需要解决的事', 'n.', '问题；难题', '初中/托业', 'We need to solve this problem quickly.', '我们需要快速解决这个问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 7, 'emblem', '/ˈembləm/', 'em (在内) + blem (=ball 投掷放入) → 嵌入其中的标志', 'n.', '徽章；标志；象征', '六级/雅思', 'The eagle is the national emblem.', '鹰是国家的象征徽记。', 0, 0),
((SELECT id FROM root_units WHERE root = '-bal-/-ball-'), 8, 'metabolism', '/məˈtæbəlɪzəm/', 'meta (变化) + bol (=ball 投掷/转变) + ism → 体内物质不断转变的过程', 'n.', '新陈代谢', '六级/雅思', 'Exercise can boost your metabolism.', '运动可以促进新陈代谢。', 0, 0);

-- 334. -calc- (石头/计算)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-calc-', '石头/计算', 'calc 石头计算小石子明，钙元素计算计算器清，计算学微积分难以估量的在，结石钙化记分明。', 334);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-calc-'), 1, 'calculate', '/ˈkælkjuleɪt/', 'calc (小石子/计数用具) + ulate → 用小石子计数计算', 'v.', '计算；估算', '初中/托业', 'Please calculate the total cost.', '请计算总费用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 2, 'calcium', '/ˈkælsiəm/', 'calc (石头) + ium → 石灰石中的主要元素', 'n.', '钙（元素）', '四级/托业', 'Milk is a good source of calcium.', '牛奶是钙的良好来源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 3, 'calculus', '/ˈkælkjələs/', 'calc (小石子/计数) + ulus → 精密计算的数学分支', 'n.', '微积分；结石（医学）', '六级/雅思', 'She is studying calculus in college.', '她在大学学习微积分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 4, 'calcify', '/ˈkælsɪfaɪ/', 'calc (石头/钙) + ify (使) → 使变硬像石头一样钙化', 'v.', '钙化；使僵化', 'GRE', 'Cartilage can calcify with age.', '软骨会随着年龄增长而钙化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 5, 'calculation', '/ˌkælkjuˈleɪʃn/', 'calculate (计算) + ion → 计算的结果', 'n.', '计算；估计', '四级/托业', 'His calculation turned out to be wrong.', '他的计算结果被证明是错误的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 6, 'calculator', '/ˈkælkjuleɪtər/', 'calculate (计算) + or → 用来计算的工具', 'n.', '计算器', '初中/托业', 'Use a calculator to check your answer.', '用计算器检查你的答案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 7, 'incalculable', '/ɪnˈkælkjələbl/', 'in (不) + calculate (计算) + able → 无法计算的', 'adj.', '难以估量的；无数的', 'GRE', 'The disaster caused incalculable damage.', '这场灾难造成了难以估量的损失。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calc-'), 8, 'calcareous', '/kælˈkeriəs/', 'calc (石灰石) + areous → 含石灰质的', 'adj.', '石灰质的；含钙的', 'GRE', 'The soil here is calcareous and alkaline.', '这里的土壤是石灰质的碱性土壤。', 0, 0);

-- 335. -capit- (头/首要)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-capit-', '头/首要', 'capit 头首要首位明，首都资本人均清，屈服概括资本主义在，资本家总结记分明。', 335);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-capit-'), 1, 'capital', '/ˈkæpɪtl/', 'capit (首要/头) + al → 首要的城市/头等重要的资金', 'n./adj.', '首都；资本；大写字母；重要的', '初中/托业', 'Paris is the capital of France.', '巴黎是法国的首都。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 2, 'capitol', '/ˈkæpɪtl/', 'capit (首要) + ol → 国家首要的议会大厦', 'n.', '国会大厦（美国）', '六级/雅思', 'Protesters gathered outside the capitol.', '抗议者聚集在国会大厦外。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 3, 'per capita', '/pər ˈkæpɪtə/', 'per (每) + capita (人头) → 按每个人头计算', 'adv./adj.', '人均的', '六级/雅思', 'Per capita income has risen steadily.', '人均收入稳步增长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 4, 'capitulate', '/kəˈpɪtʃuleɪt/', 'capit (首要条款) + ulate → 按条款投降屈服', 'v.', '投降；屈服', 'GRE', 'The enemy forces finally capitulated.', '敌军最终投降了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 5, 'recapitulate', '/ˌriːkəˈpɪtʃuleɪt/', 're (重新) + capitulate (概括要点) → 重新概括要点总结', 'v.', '概括；总结要点', 'GRE', 'Let me recapitulate the main points.', '让我概括一下主要观点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 6, 'capitalize', '/ˈkæpɪtəlaɪz/', 'capital (资本/大写) + ize → 利用资本/大写化', 'v.', '利用；资本化；大写', '六级/雅思', 'The company capitalized on the new trend.', '该公司利用了这一新趋势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 7, 'capitalism', '/ˈkæpɪtəlɪzəm/', 'capital (资本) + ism → 以资本为核心的经济制度', 'n.', '资本主义', '六级/雅思', 'Capitalism relies on free markets.', '资本主义依赖于自由市场。', 0, 0),
((SELECT id FROM root_units WHERE root = '-capit-'), 8, 'capitalist', '/ˈkæpɪtəlɪst/', 'capital (资本) + ist → 拥有资本的人', 'n./adj.', '资本家；资本主义的', '六级/雅思', 'He became a wealthy capitalist investor.', '他成为了一位富有的资本家投资人。', 0, 0);

-- 336. -cert- (确定)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cert-', '确定', 'cert 确定确信肯定明，确定证明证书确认清，不确定的确定性可证实的在，证明书记分明。', 336);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cert-'), 1, 'certain', '/ˈsɜːrtn/', 'cert (确定) + ain → 确定无疑的', 'adj.', '确定的；某个', '初中/托业', 'I am certain she will come to the party.', '我确信她会来参加聚会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 2, 'certify', '/ˈsɜːrtɪfaɪ/', 'cert (确定) + ify (使) → 正式确认证明', 'v.', '证明；鉴定；发证书', '六级/雅思', 'The document certifies his qualifications.', '这份文件证明了他的资质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 3, 'certificate', '/sərˈtɪfɪkət/', 'certify (证明) + ate → 正式证明的文件', 'n.', '证书；证明书', '四级/托业', 'She received a certificate of completion.', '她获得了一份结业证书。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 4, 'ascertain', '/ˌæsərˈteɪn/', 'as (向) + certain (确定的) → 查明使确定', 'v.', '查明；确定', '六级/雅思', 'Police tried to ascertain the cause of the fire.', '警方试图查明火灾的原因。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 5, 'uncertain', '/ʌnˈsɜːrtn/', 'un (不) + certain (确定的) → 不确定的', 'adj.', '不确定的；犹豫的', '四级/托业', 'The future of the project remains uncertain.', '这个项目的未来仍不确定。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 6, 'certainty', '/ˈsɜːrtnti/', 'certain (确定的) + ty → 确定的状态', 'n.', '确定；必然的事', '六级/雅思', 'There is no certainty about the outcome.', '结果尚无确定性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 7, 'certifiable', '/ˈsɜːrtɪfaɪəbl/', 'certify (证明) + able → 可以被证明的', 'adj.', '可证实的；（非正式）疯狂的', 'GRE', 'His claims are certifiable with documents.', '他的说法可以用文件证实。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cert-'), 8, 'certification', '/ˌsɜːrtɪfɪˈkeɪʃn/', 'certify (证明) + ation → 认证的过程', 'n.', '认证；证明', '六级/雅思', 'She earned a teaching certification last year.', '她去年获得了教师资格认证。', 0, 0);

-- 337. -cit- (召唤/引用)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cit-', '召唤/引用', 'cit 召唤引用唤起明，引用激起引起清，背诵恳求兴奋在，煽动引文记分明。', 337);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cit-'), 1, 'cite', '/saɪt/', 'cit (召唤/引用) + e → 唤出某处的话引用', 'v.', '引用；引证；传唤', '六级/雅思', 'The essay cites several academic sources.', '这篇文章引用了几个学术来源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 2, 'excite', '/ɪkˈsaɪt/', 'ex (向外) + cit (召唤/唤起) + e → 把情绪唤出来', 'v.', '使兴奋；激起', '初中/托业', 'The news excited the entire team.', '这个消息让整个团队都很兴奋。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 3, 'incite', '/ɪnˈsaɪt/', 'in (向内) + cit (唤起) + e → 把内心的情绪煽动起来', 'v.', '煽动；激起', '六级/雅思', 'His speech incited the crowd to riot.', '他的演讲煽动人群发生了骚乱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 4, 'recite', '/rɪˈsaɪt/', 're (反复) + cit (召唤/唤起) + e → 反复唤起记忆背诵', 'v.', '背诵；朗诵', '六级/雅思', 'The student recited a poem from memory.', '这名学生凭记忆背诵了一首诗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 5, 'citation', '/saɪˈteɪʃn/', 'cite (引用) + ation → 引用的内容/传票', 'n.', '引文；引证；传票', '六级/雅思', 'The paper includes a list of citations.', '这篇论文包含一份引文列表。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 6, 'excitement', '/ɪkˈsaɪtmənt/', 'excite (使兴奋) + ment → 兴奋的状态', 'n.', '兴奋；激动', '初中/托业', 'The children could barely contain their excitement.', '孩子们几乎无法抑制自己的兴奋。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 7, 'solicit', '/səˈlɪsɪt/', 'sol (全部) + licit (=cit 唤起召唤) → 全力唤起请求', 'v.', '恳求；征求（意见）', 'GRE', 'The charity solicits donations year-round.', '该慈善机构全年征求捐款。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cit-'), 8, 'incitement', '/ɪnˈsaɪtmənt/', 'incite (煽动) + ment → 煽动行为', 'n.', '煽动；刺激', 'GRE', 'He was charged with incitement to violence.', '他被指控煽动暴力。', 0, 0);

-- 338. -crit-/-crise- (判断/批评)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-crit-/-crise-', '判断/批评', 'crit crise 判断批评评判明，评论家批评危机清，评判标准伪君子批判的在，批评诊断标记记分明。', 338);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 1, 'critic', '/ˈkrɪtɪk/', 'crit (判断) + ic → 做出评判的人', 'n.', '批评家；评论家', '六级/雅思', 'The film critic gave it a positive review.', '这位影评人给出了正面评价。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 2, 'criticize', '/ˈkrɪtɪsaɪz/', 'critic (批评家) + ize → 做出批评性评判', 'v.', '批评；评论', '四级/托业', 'Don''t criticize others without understanding them.', '不要在不了解他人的情况下批评他们。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 3, 'critical', '/ˈkrɪtɪkl/', 'critic (批评家) + al → 善于评判的；关键的', 'adj.', '批评的；关键的；危急的', '四级/托业', 'Clean water is critical for health.', '干净的水对健康至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 4, 'crisis', '/ˈkraɪsɪs/', 'crise (判断/转折点) + is → 需要做出关键判断的转折点', 'n.', '危机；转折点', '四级/托业', 'The country faced an economic crisis.', '这个国家面临着经济危机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 5, 'criterion', '/kraɪˈtɪriən/', 'crit (判断) + erion → 用来判断的标准', 'n.', '标准；准则（单数，复数为criteria）', '六级/雅思', 'Price is not the only criterion for choosing.', '价格并不是选择的唯一标准。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 6, 'hypocrite', '/ˈhɪpəkrɪt/', 'hypo (在……之下/假装) + crit (判断/扮演角色) → 表面评判实际在演戏的人', 'n.', '伪君子；虚伪的人', 'GRE', 'He called the politician a hypocrite.', '他称这位政客是个伪君子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 7, 'critique', '/krɪˈtiːk/', 'crit (批评/判断) + ique → 系统性的评论分析', 'n./v.', '评论；批判分析', '六级/雅思', 'The professor gave a thoughtful critique.', '教授给出了一份深思熟虑的评论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-crit-/-crise-'), 8, 'diacritic', '/ˌdaɪəˈkrɪtɪk/', 'dia (区分) + crit (判断/标记) + ic → 用来区分读音的标记符号', 'n.', '变音符号', 'GRE', 'The accent mark is a type of diacritic.', '重音符号是一种变音符号。', 0, 0);

-- 339. -cult- (耕种/培养)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cult-', '耕种/培养', 'cult 耕种培养文化明，文化栽培农业清，培养园艺亚文化在，有教养的多元文化记分明。', 339);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cult-'), 1, 'culture', '/ˈkʌltʃər/', 'cult (培养) + ure → 培养出的精神文明', 'n.', '文化；培养', '初中/托业', 'Every country has its own unique culture.', '每个国家都有自己独特的文化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 2, 'cultivate', '/ˈkʌltɪveɪt/', 'cult (耕种/培养) + ivate → 耕种培植', 'v.', '耕种；培养（关系/技能）', '六级/雅思', 'Farmers cultivate rice in these fields.', '农民在这些田地里种植水稻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 3, 'agriculture', '/ˈæɡrɪkʌltʃər/', 'agri (田地) + culture (耕种) → 在田地上耕种的产业', 'n.', '农业', '四级/托业', 'Agriculture remains vital to the economy.', '农业对经济仍然至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 4, 'cultivation', '/ˌkʌltɪˈveɪʃn/', 'cultivate (耕种) + ion → 耕种培养的过程', 'n.', '耕作；培养', '六级/雅思', 'The region is known for tea cultivation.', '该地区以茶叶种植闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 5, 'horticulture', '/ˈhɔːrtɪkʌltʃər/', 'horti (花园) + culture (耕种) → 花园式精细栽培', 'n.', '园艺学', 'GRE', 'She studied horticulture at university.', '她在大学学习园艺学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 6, 'subculture', '/ˈsʌbkʌltʃər/', 'sub (下属) + culture (文化) → 主流文化下属的小文化群体', 'n.', '亚文化', 'GRE', 'Skateboarding developed its own subculture.', '滑板运动发展出了自己的亚文化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 7, 'cultured', '/ˈkʌltʃərd/', 'culture (文化) + ed → 受过文化培养的', 'adj.', '有教养的；有文化修养的', '六级/雅思', 'She comes across as a cultured person.', '她给人一种有教养的感觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cult-'), 8, 'multiculturalism', '/ˌmʌltiˈkʌltʃərəlɪzəm/', 'multi (多) + culturalism (文化主义) → 多种文化并存的理念', 'n.', '多元文化主义', 'GRE', 'The country embraces multiculturalism.', '这个国家拥抱多元文化主义。', 0, 0);

-- 340. -cuss- (敲打/震动)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cuss-', '敲打/震动', 'cuss 敲打震动撞击明，脑震荡打击乐讨论清，反响冲击震荡讨论在，猛烈摇晃记分明。', 340);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cuss-'), 1, 'concussion', '/kənˈkʌʃn/', 'con (共同) + cuss (震动) + ion → 猛烈撞击造成的脑震荡', 'n.', '脑震荡；震动', '六级/雅思', 'He suffered a mild concussion in the game.', '他在比赛中遭受了轻微脑震荡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 2, 'percussion', '/pərˈkʌʃn/', 'per (彻底) + cuss (敲打) + ion → 彻底敲打发声的乐器', 'n.', '打击乐（器）；撞击', '六级/雅思', 'The drum is a common percussion instrument.', '鼓是一种常见的打击乐器。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 3, 'discuss', '/dɪˈskʌs/', 'dis (分开) + cuss (敲打/摇动想法) → 把想法摇散充分交流讨论', 'v.', '讨论；谈论', '初中/托业', 'Let''s discuss this matter further.', '让我们进一步讨论这个问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 4, 'repercussion', '/ˌriːpərˈkʌʃn/', 're (反复) + per (彻底) + cuss (撞击) + ion → 反复撞击产生的后续影响', 'n.', '后果；反响', '六级/雅思', 'The decision had serious repercussions.', '这个决定产生了严重的后果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 5, 'percussive', '/pərˈkʌsɪv/', 'percussion (打击乐) + ive → 具有敲击效果的', 'adj.', '打击乐的；冲击性的', 'GRE', 'The song has a strong percussive rhythm.', '这首歌有着强烈的打击乐节奏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 6, 'concuss', '/kənˈkʌs/', 'con (共同) + cuss (震动) → 猛烈撞击震荡', 'v.', '使震荡；引起脑震荡', 'GRE', 'The blow concussed him momentarily.', '这一击让他暂时性脑震荡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 7, 'discussion', '/dɪˈskʌʃn/', 'discuss (讨论) + ion → 讨论的过程', 'n.', '讨论；商议', '初中/托业', 'The discussion lasted over two hours.', '这次讨论持续了两个多小时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cuss-'), 8, 'succuss', '/səˈkʌs/', 'sub (在下方) + cuss (震动) → 从下方猛烈摇晃', 'v.', '剧烈摇晃（医学/顺势疗法用语）', 'GRE', 'The remedy is succussed before each use.', '这种药剂在每次使用前都要剧烈摇晃。', 0, 0);

-- 341. -famil- (家庭)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-famil-', '家庭', 'famil 家庭家族熟悉明，熟悉的使熟悉陌生的清，熟悉程度家族的熟悉地在，不熟悉记分明。', 341);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-famil-'), 1, 'family', '/ˈfæməli/', 'famil (家庭) + y → 家族家人', 'n.', '家庭；家族', '初中/托业', 'They are a close-knit family.', '他们是一个关系紧密的家庭。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 2, 'familiar', '/fəˈmɪliər/', 'famil (家庭) + iar → 像家人一样熟悉的', 'adj.', '熟悉的；常见的', '四级/托业', 'This song sounds familiar to me.', '这首歌听起来很熟悉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 3, 'familiarize', '/fəˈmɪliəraɪz/', 'familiar (熟悉的) + ize → 使变得熟悉', 'v.', '使熟悉', '六级/雅思', 'Please familiarize yourself with the rules.', '请熟悉一下这些规则。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 4, 'unfamiliar', '/ˌʌnfəˈmɪliər/', 'un (不) + familiar (熟悉的) → 不熟悉的', 'adj.', '不熟悉的；陌生的', '四级/托业', 'He felt lost in the unfamiliar city.', '他在这座陌生的城市里感到迷茫。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 5, 'familiarity', '/fəˌmɪliˈærəti/', 'familiar (熟悉的) + ity → 熟悉的程度', 'n.', '熟悉；精通', '六级/雅思', 'His familiarity with the subject impressed us.', '他对这个主题的熟悉程度给我们留下了深刻印象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 6, 'familial', '/fəˈmɪliəl/', 'famil (家庭) + ial → 家族的', 'adj.', '家族的；家庭的', 'GRE', 'The disease has a familial pattern.', '这种疾病具有家族遗传模式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 7, 'familiarly', '/fəˈmɪliərli/', 'familiar (熟悉的) + ly → 以熟悉随意的方式', 'adv.', '亲切熟悉地', 'GRE', 'He addressed the staff familiarly by name.', '他亲切熟悉地直呼员工的名字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-famil-'), 8, 'unfamiliarity', '/ˌʌnfəˌmɪliˈærəti/', 'un (不) + familiarity (熟悉) → 不熟悉的状态', 'n.', '不熟悉；生疏', 'GRE', 'His unfamiliarity with the software caused delays.', '他对这个软件的不熟悉导致了延误。', 0, 0);

-- 342. -gest- (携带/动作)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gest-', '携带/动作', 'gest 携带动作姿态明，手势消化建议拥挤清，妊娠消化系统消化的在，摄取记分明。', 342);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gest-'), 1, 'gesture', '/ˈdʒestʃər/', 'gest (动作) + ure → 用肢体做出的动作', 'n./v.', '手势；姿态；做手势', '四级/托业', 'She waved her hand in a friendly gesture.', '她友好地挥手打了个手势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 2, 'digest', '/daɪˈdʒest/', 'di (分散) + gest (携带/处理) → 把食物分解处理吸收', 'v./n.', '消化；领会；文摘', '四级/托业', 'It takes hours to digest a big meal.', '消化一顿大餐需要几个小时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 3, 'suggest', '/səˈdʒest/', 'sub (在下面) + gest (携带/提出) → 悄悄把想法带出来提出', 'v.', '建议；暗示', '初中/托业', 'I suggest we leave early tomorrow.', '我建议我们明天早点出发。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 4, 'congest', '/kənˈdʒest/', 'con (共同) + gest (携带/堆积) → 大量堆积在一起造成拥堵', 'v.', '使拥挤；使堵塞', '六级/雅思', 'Traffic congests the downtown area daily.', '交通每天都使市中心地区拥堵。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 5, 'ingest', '/ɪnˈdʒest/', 'in (向内) + gest (携带) → 把食物带入体内摄取', 'v.', '摄取；咽下', '六级/雅思', 'Do not ingest this chemical substance.', '请勿摄入这种化学物质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 6, 'gestation', '/dʒeˈsteɪʃn/', 'gest (携带/孕育) + ation → 体内携带孕育胎儿的过程', 'n.', '妊娠期；酝酿期', 'GRE', 'Human gestation lasts about nine months.', '人类的妊娠期大约为九个月。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 7, 'congestion', '/kənˈdʒestʃən/', 'congest (堵塞) + ion → 拥堵的状态', 'n.', '拥堵；充血', '六级/雅思', 'Traffic congestion worsens during rush hour.', '交通拥堵在高峰时段会加剧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gest-'), 8, 'digestive', '/daɪˈdʒestɪv/', 'digest (消化) + ive → 消化的', 'adj.', '消化的', '六级/雅思', 'Fiber is good for the digestive system.', '纤维对消化系统有好处。', 0, 0);

-- 343. -herit-/-hered- (继承)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-herit-/-hered-', '继承', 'herit hered 继承遗产传承明，遗产继承权遗传的清，遗传学剥夺继承权继承人在，共同继承人记分明。', 343);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 1, 'inherit', '/ɪnˈherɪt/', 'in (向内) + herit (继承) → 把财产接收到自己名下', 'v.', '继承；遗传得到', '四级/托业', 'She inherited the house from her grandmother.', '她从祖母那里继承了这栋房子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 2, 'heritage', '/ˈherɪtɪdʒ/', 'herit (继承) + age → 继承下来的遗产', 'n.', '遗产；传统', '四级/托业', 'The castle is part of the national heritage.', '这座城堡是国家遗产的一部分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 3, 'inheritance', '/ɪnˈherɪtəns/', 'inherit (继承) + ance → 继承得到的财产', 'n.', '遗产；继承', '六级/雅思', 'He received a large inheritance from his uncle.', '他从叔叔那里获得了一大笔遗产。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 4, 'hereditary', '/həˈredɪteri/', 'hered (继承) + itary → 通过继承传递的', 'adj.', '遗传的；世袭的', '六级/雅思', 'Some diseases are hereditary.', '有些疾病是遗传性的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 5, 'heredity', '/həˈredəti/', 'hered (继承) + ity → 遗传的现象', 'n.', '遗传；遗传特性', 'GRE', 'Heredity plays a role in height.', '遗传在身高方面起着作用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 6, 'disinherit', '/ˌdɪsɪnˈherɪt/', 'dis (剥夺) + inherit (继承) → 剥夺继承权', 'v.', '剥夺……的继承权', 'GRE', 'The father threatened to disinherit his son.', '父亲威胁要剥夺儿子的继承权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 7, 'inheritor', '/ɪnˈherɪtər/', 'inherit (继承) + or → 继承财产的人', 'n.', '继承人', 'GRE', 'She is the sole inheritor of the estate.', '她是这份房产的唯一继承人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herit-/-hered-'), 8, 'coheir', '/koʊˈer/', 'co (共同) + heir (=herit 继承人) → 共同继承的人', 'n.', '共同继承人', 'GRE', 'The two brothers became coheirs to the farm.', '这两兄弟成为了这座农场的共同继承人。', 0, 0);

-- 344. -host-/-hospit- (主人/客人)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-host-/-hospit-', '主人/客人', 'host hospit 主人客人招待明，主人医院好客的敌对的清，殷勤好客人质好客在，不好客的敌意记分明。', 344);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 1, 'host', '/hoʊst/', 'host (主人/招待者) → 接待客人的人', 'n./v.', '主人；主持人；主办', '初中/托业', 'She was a gracious host at the party.', '她是聚会上一位热情好客的主人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 2, 'hospital', '/ˈhɑːspɪtl/', 'hospit (接待/照顾客人) + al → 接待照顾病患的场所', 'n.', '医院', '初中/托业', 'He was rushed to the hospital after the accident.', '事故发生后他被紧急送往医院。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 3, 'hospitality', '/ˌhɑːspɪˈtæləti/', 'hospit (招待客人) + ality → 热情接待的品质', 'n.', '好客；殷勤款待', '六级/雅思', 'They showed us great hospitality during our stay.', '在我们逗留期间，他们对我们表现出了极大的热情款待。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 4, 'hostile', '/ˈhɑːstl/', 'host (陌生人/敌人) + ile → 把客人当作敌人对待的', 'adj.', '敌对的；不友好的', '六级/雅思', 'He gave a hostile response to the question.', '他对这个问题给出了敌对的回应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 5, 'hospitable', '/hɑːˈspɪtəbl/', 'hospit (接待客人) + able → 乐于接待客人的', 'adj.', '好客的；殷勤的', 'GRE', 'The villagers were warm and hospitable.', '村民们热情好客。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 6, 'hostage', '/ˈhɑːstɪdʒ/', 'host (客人/陌生人) + age → 被扣留作抵押的人', 'n.', '人质', '六级/雅思', 'The gunman took three hostages.', '持枪歹徒劫持了三名人质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 7, 'inhospitable', '/ˌɪnhɑːˈspɪtəbl/', 'in (不) + hospitable (好客的) → 不适合居住或不友好的', 'adj.', '不好客的；（环境）不适宜居住的', 'GRE', 'The desert is an inhospitable environment.', '沙漠是一个不适宜居住的环境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-host-/-hospit-'), 8, 'hostility', '/hɑːˈstɪləti/', 'hostile (敌对的) + ity → 敌对的态度', 'n.', '敌意；敌对行为', '六级/雅思', 'There is deep hostility between the two groups.', '这两个群体之间存在着深深的敌意。', 0, 0);

-- 345. -imag- (形象)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-imag-', '形象', 'imag 形象图像想象明，想象想象力虚构的清，图像栩栩如生的难以想象的在，重新想象记分明。', 345);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-imag-'), 1, 'image', '/ˈɪmɪdʒ/', 'imag (形象) + e → 脑海中或眼中的形象', 'n.', '形象；图像；印象', '初中/托业', 'The brand has a strong public image.', '该品牌拥有强大的公众形象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 2, 'imagine', '/ɪˈmædʒɪn/', 'imag (形象) + ine → 在脑海中构建形象', 'v.', '想象；设想', '初中/托业', 'Try to imagine a world without pollution.', '试着想象一个没有污染的世界。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 3, 'imagination', '/ɪˌmædʒɪˈneɪʃn/', 'imagine (想象) + ation → 想象的能力', 'n.', '想象力', '四级/托业', 'Children have vivid imaginations.', '孩子们有着丰富的想象力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 4, 'imaginary', '/ɪˈmædʒɪneri/', 'imagine (想象) + ary → 虚构想象出来的', 'adj.', '虚构的；想象中的', '四级/托业', 'The child has an imaginary friend.', '这个孩子有一个虚构的朋友。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 5, 'imagery', '/ˈɪmɪdʒri/', 'image (形象) + ry → 一系列生动的形象', 'n.', '意象；图像；比喻', 'GRE', 'The poem is rich in visual imagery.', '这首诗充满了丰富的视觉意象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 6, 'imaginative', '/ɪˈmædʒɪnətɪv/', 'imagine (想象) + ative → 富有想象力的', 'adj.', '富有想象力的；创新的', '六级/雅思', 'She came up with an imaginative solution.', '她想出了一个富有想象力的解决方案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 7, 'unimaginable', '/ˌʌnɪˈmædʒɪnəbl/', 'un (不) + imagine (想象) + able → 无法想象的', 'adj.', '难以想象的', 'GRE', 'The destruction was almost unimaginable.', '这种破坏几乎是难以想象的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imag-'), 8, 'reimagine', '/ˌriːɪˈmædʒɪn/', 're (重新) + imagine (想象) → 用新的方式重新构想', 'v.', '重新构想；再创造', 'GRE', 'The director decided to reimagine the classic story.', '导演决定重新构想这个经典故事。', 0, 0);

-- 346. -insul- (岛屿)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-insul-', '岛屿', 'insul 岛屿隔离孤立明，绝缘隔离孤立清，半岛岛屿般的绝缘体在，狭隘的孤立记分明。', 346);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-insul-'), 1, 'insulate', '/ˈɪnsəleɪt/', 'insul (岛屿/隔离) + ate → 像孤岛一样隔离开来', 'v.', '使隔绝；使绝缘；保温', '六级/雅思', 'Insulate the walls to save energy.', '给墙壁做保温处理以节约能源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 2, 'isolate', '/ˈaɪsəleɪt/', 'insul (岛屿) + ate → 使像孤岛一样与外界隔离', 'v.', '使隔离；孤立', '四级/托业', 'Doctors isolated the patient to prevent infection.', '医生隔离了病人以防止感染。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 3, 'insulation', '/ˌɪnsəˈleɪʃn/', 'insulate (隔离/绝缘) + ion → 隔离绝缘的材料或状态', 'n.', '隔离；绝缘；保温材料', '六级/雅思', 'The house has poor insulation.', '这栋房子的保温性能很差。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 4, 'peninsula', '/pəˈnɪnsələ/', 'pen (几乎) + insul (岛屿) + a → 几乎是岛屿的陆地', 'n.', '半岛', '六级/雅思', 'Korea is located on a peninsula.', '韩国位于一个半岛上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 5, 'insular', '/ˈɪnsələr/', 'insul (岛屿) + ar → 像孤岛一样狭隘封闭的', 'adj.', '孤立的；狭隘的；岛屿的', 'GRE', 'His insular views limited his worldview.', '他狭隘的观点限制了他的世界观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 6, 'insulator', '/ˈɪnsəleɪtər/', 'insulate (绝缘) + or → 起绝缘作用的物质', 'n.', '绝缘体；隔离物', '六级/雅思', 'Rubber is a good electrical insulator.', '橡胶是一种良好的电绝缘体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 7, 'insularity', '/ˌɪnsəˈlærəti/', 'insular (狭隘的) + ity → 孤立狭隘的状态', 'n.', '孤立；狭隘', 'GRE', 'The village was known for its insularity.', '这个村庄以其孤立闭塞而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-insul-'), 8, 'isolation', '/ˌaɪsəˈleɪʃn/', 'isolate (隔离) + ion → 隔离孤立的状态', 'n.', '隔离；孤立', '四级/托业', 'The remote village suffered from isolation.', '这个偏远的村庄饱受孤立之苦。', 0, 0);

-- 347. -jur- (法律/宣誓)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-jur-', '法律/宣誓', 'jur 法律宣誓誓言明，陪审团伤害宣誓权限清，法学家法官放弃召唤在，恳求记分明。', 347);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-jur-'), 1, 'jury', '/ˈdʒʊri/', 'jur (宣誓) + y → 宣誓秉公判断的人员团体', 'n.', '陪审团；评审团', '六级/雅思', 'The jury reached a unanimous verdict.', '陪审团做出了一致的裁决。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 2, 'perjury', '/ˈpɜːrdʒəri/', 'per (错误) + jur (宣誓) + y → 违背誓言作假证', 'n.', '伪证罪', '六级/雅思', 'He was convicted of perjury in court.', '他在法庭上被判犯有伪证罪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 3, 'injury', '/ˈɪndʒəri/', 'in (不) + jur (法律/公正) + y → 不公正的伤害', 'n.', '伤害；损害', '四级/托业', 'She suffered a serious injury in the accident.', '她在事故中受了重伤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 4, 'jurisdiction', '/ˌdʒʊrɪsˈdɪkʃn/', 'jur (法律) + is + diction (说/宣告) → 宣告法律效力的范围', 'n.', '管辖权；司法权', '六级/雅思', 'This case falls outside our jurisdiction.', '这起案件不在我们的管辖范围内。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 5, 'jurist', '/ˈdʒʊrɪst/', 'jur (法律) + ist → 精通法律的专家', 'n.', '法学家；法官', 'GRE', 'The jurist published a famous legal treatise.', '这位法学家出版了一部著名的法律论著。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 6, 'abjure', '/əbˈdʒʊr/', 'ab (离开) + jur (宣誓) + e → 发誓放弃', 'v.', '发誓放弃（信仰/主张）', 'GRE', 'He publicly abjured his former beliefs.', '他公开宣誓放弃了自己原来的信仰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 7, 'conjure', '/ˈkɑːndʒər/', 'con (共同) + jur (宣誓/召唤) + e → 共同宣誓召唤出神奇效果', 'v.', '变出（魔术）；使想起；恳求', '六级/雅思', 'The magician conjured a rabbit from his hat.', '魔术师从帽子里变出了一只兔子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-jur-'), 8, 'adjure', '/əˈdʒʊr/', 'ad (向) + jur (宣誓) + e → 以誓言恳切请求', 'v.', '恳求；郑重要求', 'GRE', 'She adjured him to tell the truth.', '她恳切要求他说出真相。', 0, 0);

-- 348. -angul- (角)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-angul-', '角', 'angul 角角度角落明，角度三角形四边形清，有角的三角形的长方形的在，五角星记分明。', 348);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-angul-'), 1, 'angle', '/ˈæŋɡl/', 'angul (角) + e → 两条线之间的角度', 'n./v.', '角度；角落；斜着', '初中/托业', 'Measure the angle with a protractor.', '用量角器测量这个角度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 2, 'angular', '/ˈæŋɡjələr/', 'angul (角) + ar → 有棱角的', 'adj.', '有角的；棱角分明的', '六级/雅思', 'The building has a striking angular design.', '这座建筑有着引人注目的棱角设计。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 3, 'triangle', '/ˈtraɪæŋɡl/', 'tri (三) + angul (角) + e → 三个角的图形', 'n.', '三角形', '初中/托业', 'Draw a triangle with three equal sides.', '画一个三边相等的三角形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 4, 'quadrangle', '/ˈkwɑːdræŋɡl/', 'quadr (四) + angul (角) + e → 四个角的图形或庭院', 'n.', '四边形；四方庭院', 'GRE', 'Students gathered in the college quadrangle.', '学生们聚集在学院的四方庭院里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 5, 'triangular', '/traɪˈæŋɡjələr/', 'triangle (三角形) + ar → 三角形的', 'adj.', '三角形的', '六级/雅思', 'The sandwich was cut into triangular pieces.', '三明治被切成了三角形的块状。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 6, 'angularity', '/ˌæŋɡjuˈlærəti/', 'angular (有棱角的) + ity → 有棱角的程度', 'n.', '棱角状；尖锐性', 'GRE', 'The sculpture emphasizes sharp angularity.', '这座雕塑强调了尖锐的棱角感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 7, 'rectangular', '/rekˈtæŋɡjələr/', 'rect (直/正确) + angul (角) + ar → 直角四边形状的', 'adj.', '矩形的；长方形的', '六级/雅思', 'The garden has a rectangular shape.', '这座花园呈矩形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-angul-'), 8, 'pentangle', '/ˈpentæŋɡl/', 'pent (五) + angul (角) + e → 五个角的星形', 'n.', '五角星形', 'GRE', 'The ancient symbol was shaped like a pentangle.', '这个古老的符号形状像一个五角星。', 0, 0);

-- 349. -feder- (联盟)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-feder-', '联盟', 'feder 联盟联邦条约明，联邦联邦制联邦的清，联邦制度联邦制邦联在，南方邦联记分明。', 349);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-feder-'), 1, 'federal', '/ˈfedərəl/', 'feder (联盟/条约) + al → 联邦制的', 'adj.', '联邦的；联盟的', '四级/托业', 'The federal government regulates interstate trade.', '联邦政府管理州际贸易。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 2, 'federation', '/ˌfedəˈreɪʃn/', 'feder (联盟) + ation → 联合而成的组织', 'n.', '联邦；联合会', '六级/雅思', 'The teams belong to a national federation.', '这些队伍隶属于一个全国联合会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 3, 'confederate', '/kənˈfedərət/', 'con (共同) + feder (联盟) + ate → 共同结成联盟的', 'n./adj./v.', '同盟者；同盟的；结盟', '六级/雅思', 'He was accused of being a confederate in the crime.', '他被指控是这起犯罪的同伙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 4, 'confederation', '/kənˌfedəˈreɪʃn/', 'confederate (结盟) + ion → 结盟形成的联合体', 'n.', '联盟；邦联', 'GRE', 'Switzerland is officially a confederation.', '瑞士正式名称是邦联。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 5, 'federalism', '/ˈfedərəlɪzəm/', 'federal (联邦的) + ism → 联邦制的理念', 'n.', '联邦制', 'GRE', 'Federalism divides power between levels of government.', '联邦制在各级政府间划分权力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 6, 'federalist', '/ˈfedərəlɪst/', 'federal (联邦的) + ist → 支持联邦制的人', 'n./adj.', '联邦主义者；联邦制的', 'GRE', 'The federalist argued for stronger central power.', '这位联邦主义者主张加强中央权力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 7, 'federalize', '/ˈfedərəlaɪz/', 'federal (联邦的) + ize → 使成为联邦制', 'v.', '使联邦化', 'GRE', 'The plan aims to federalize the education system.', '该计划旨在使教育系统联邦化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-feder-'), 8, 'confederacy', '/kənˈfedərəsi/', 'confederate (结盟) + cy → 结盟的联合体（历史上特指美国南方邦联）', 'n.', '邦联；同盟', 'GRE', 'Historians study the fall of the Confederacy.', '历史学家研究南方邦联的衰落。', 0, 0);

-- 350. -mix-/-misc- (混合)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mix-/-misc-', '混合', 'mix misc 混合混杂掺杂明，混合物混杂的混合物清，杂乱放纵的混杂在，不易分离的记分明。', 350);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 1, 'mix', '/mɪks/', 'mix (混合) → 混合搅拌', 'v./n.', '混合；混合物', '初中/托业', 'Mix the flour with sugar and eggs.', '把面粉和糖、鸡蛋混合在一起。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 2, 'mixture', '/ˈmɪkstʃər/', 'mix (混合) + ture → 混合而成的东西', 'n.', '混合物；混合体', '四级/托业', 'The soil is a mixture of sand and clay.', '这种土壤是沙子和粘土的混合物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 3, 'miscellaneous', '/ˌmɪsəˈleɪniəs/', 'misc (混合) + ellaneous → 各种各样混杂在一起的', 'adj.', '各种各样的；混杂的', '六级/雅思', 'The drawer is full of miscellaneous items.', '这个抽屉装满了各种各样的杂物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 4, 'admixture', '/ædˈmɪkstʃər/', 'ad (向) + mix (混合) + ture → 加入混合的少量成分', 'n.', '混合物；混合添加物', 'GRE', 'The alloy contains a small admixture of nickel.', '这种合金含有少量镍的混合成分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 5, 'intermix', '/ˌɪntərˈmɪks/', 'inter (相互) + mix (混合) → 相互混合在一起', 'v.', '使混合；混杂', 'GRE', 'Oil and water will not intermix.', '油和水不会混合在一起。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 6, 'promiscuous', '/prəˈmɪskjuəs/', 'pro (向前) + misc (混合) + uous → 不加选择混杂在一起的', 'adj.', '混杂的；滥交的；杂乱的', 'GRE', 'The data is drawn from a promiscuous mix of sources.', '这些数据来自各种混杂的来源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 7, 'miscellany', '/ˈmɪsəleɪni/', 'misc (混合) + ellany → 各种事物的混合集', 'n.', '大杂烩；杂集', 'GRE', 'The book is a miscellany of essays and poems.', '这本书是散文和诗歌的杂集。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mix-/-misc-'), 8, 'immiscible', '/ɪˈmɪsəbl/', 'im (不) + misc (混合) + ible → 无法混合的', 'adj.', '不能混合的；不互溶的', 'GRE', 'Oil and water are immiscible liquids.', '油和水是不互溶的液体。', 0, 0);

-- 351. -priv- (私人的/剥夺)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-priv-', '私人的/剥夺', 'priv 私人剥夺私有明，隐私剥夺特权清，私有化匮乏私下地在，私有化私有记分明。', 351);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-priv-'), 1, 'private', '/ˈpraɪvət/', 'priv (私人) + ate → 个人独有的', 'adj.', '私人的；私有的；秘密的', '初中/托业', 'This is a private matter between us.', '这是我们之间的私事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 2, 'privacy', '/ˈpraɪvəsi/', 'priv (私人) + acy → 个人独有的空间', 'n.', '隐私；私密', '四级/托业', 'She values her privacy highly.', '她非常重视自己的隐私。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 3, 'deprive', '/dɪˈpraɪv/', 'de (去除) + priv (私人拥有) + e → 剥夺其拥有的东西', 'v.', '剥夺；使丧失', '六级/雅思', 'Sleep deprivation can affect your health.', '睡眠剥夺会影响你的健康。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 4, 'deprivation', '/ˌdeprɪˈveɪʃn/', 'deprive (剥夺) + ation → 被剥夺的状态', 'n.', '剥夺；匮乏', '六级/雅思', 'The region suffers from economic deprivation.', '该地区正遭受经济匮乏之苦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 5, 'privilege', '/ˈprɪvəlɪdʒ/', 'priv (私人) + i + lege (法律) → 只给予个别人的特殊法律待遇', 'n./v.', '特权；荣幸', '六级/雅思', 'Education is a privilege, not a right everywhere.', '在有些地方，教育是一种特权，而非权利。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 6, 'privatize', '/ˈpraɪvətaɪz/', 'private (私有的) + ize → 使变为私有', 'v.', '使私有化', 'GRE', 'The government decided to privatize the railways.', '政府决定将铁路私有化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 7, 'privation', '/praɪˈveɪʃn/', 'priv (剥夺) + ation → 缺乏基本需求的状态', 'n.', '匮乏；贫困', 'GRE', 'The soldiers endured years of privation.', '士兵们忍受了多年的匮乏生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-priv-'), 8, 'privately', '/ˈpraɪvətli/', 'private (私人的) + ly → 私下地', 'adv.', '私下地；秘密地', '四级/托业', 'They discussed the matter privately.', '他们私下讨论了这个问题。', 0, 0);

-- 352. -publ- (公共)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-publ-', '公共', 'publ 公共公众公开明，出版公众人物公开宣传清，共和国使公开出版商在，未出版的记分明。', 352);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-publ-'), 1, 'public', '/ˈpʌblɪk/', 'publ (公共) + ic → 属于大众的', 'adj./n.', '公共的；公开的；公众', '初中/托业', 'The park is open to the public.', '这座公园对公众开放。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 2, 'publish', '/ˈpʌblɪʃ/', 'publ (公开) + ish → 向公众公开发行', 'v.', '出版；发表；公布', '四级/托业', 'The author published her first novel.', '这位作者出版了她的第一部小说。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 3, 'publicity', '/pʌbˈlɪsəti/', 'public (公开的) + ity → 公开宣传引起的关注', 'n.', '宣传；公众关注', '六级/雅思', 'The movie received a lot of publicity.', '这部电影获得了大量的宣传关注。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 4, 'republic', '/rɪˈpʌblɪk/', 're (事务) + public (公共的) → 公共事务共同治理的国家', 'n.', '共和国', '四级/托业', 'France has been a republic since 1792.', '法国自1792年以来一直是共和国。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 5, 'publicize', '/ˈpʌblɪsaɪz/', 'public (公开的) + ize → 使公开宣传', 'v.', '宣传；公布', '六级/雅思', 'The company publicized its new product.', '这家公司宣传了其新产品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 6, 'publication', '/ˌpʌblɪˈkeɪʃn/', 'publish (出版) + ation → 出版的行为或物品', 'n.', '出版；出版物', '六级/雅思', 'The journal is a monthly publication.', '该期刊是一份月刊出版物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 7, 'unpublished', '/ʌnˈpʌblɪʃt/', 'un (未) + publish (出版) + ed → 尚未出版的', 'adj.', '未出版的；未发表的', 'GRE', 'She found an unpublished manuscript in the attic.', '她在阁楼里发现了一份未出版的手稿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-publ-'), 8, 'publicist', '/ˈpʌblɪsɪst/', 'public (公开的) + ist → 从事公开宣传工作的人', 'n.', '公关人员；宣传员', 'GRE', 'Her publicist arranged interviews with the press.', '她的公关人员安排了与媒体的采访。', 0, 0);

-- 353. -ras-/-rad- (刮/擦除)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ras-/-rad-', '刮/擦除', 'ras rad 刮擦除磨掉明，擦除剃须刀刮擦擦除的清，磨损刮擦橡皮擦在，粗糙的记分明。', 353);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 1, 'erase', '/ɪˈreɪs/', 'e (向外) + ras (刮) + e → 把痕迹刮除出去', 'v.', '擦除；抹去', '初中/托业', 'Erase the mistake and write it again.', '擦掉这个错误然后重新写。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 2, 'abrasive', '/əˈbreɪsɪv/', 'ab (离开) + ras (刮) + ive → 刮磨掉表面的', 'adj./n.', '磨蚀的；粗暴刺耳的；研磨剂', '六级/雅思', 'His abrasive manner upset many colleagues.', '他粗暴刺耳的态度让很多同事感到不快。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 3, 'abrasion', '/əˈbreɪʒn/', 'abrasive (磨蚀的) + ion → 摩擦造成的损伤', 'n.', '擦伤；磨损', '六级/雅思', 'The fall left a minor abrasion on his knee.', '这次摔倒在他膝盖上留下了轻微的擦伤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 4, 'razor', '/ˈreɪzər/', 'raz (=ras 刮) + or → 用来刮毛的工具', 'n.', '剃刀；刮胡刀', '初中/托业', 'He shaved with an electric razor.', '他用电动剃须刀刮胡子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 5, 'rasp', '/ræsp/', 'rasp (=ras 刮/擦) → 用粗糙的工具刮擦', 'v./n.', '刺耳地说；锉刀；粗锉', 'GRE', 'His voice had a rough, rasping quality.', '他的声音有一种粗糙刺耳的特质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 6, 'eraser', '/ɪˈreɪsər/', 'erase (擦除) + r → 用来擦除痕迹的工具', 'n.', '橡皮擦', '初中/托业', 'She borrowed an eraser from her classmate.', '她向同学借了一块橡皮擦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 7, 'abrade', '/əˈbreɪd/', 'ab (离开) + rade (=ras 刮) → 摩擦刮掉表层', 'v.', '磨损；擦伤', 'GRE', 'The rope abraded his skin badly.', '这根绳子严重磨伤了他的皮肤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ras-/-rad-'), 8, 'rasping', '/ˈræspɪŋ/', 'rasp (刺耳地说/刮擦) + ing → 刺耳粗糙的', 'adj.', '刺耳的；粗糙的', 'GRE', 'She spoke in a low, rasping whisper.', '她用低沉刺耳的耳语说话。', 0, 0);

-- 354. -sanit- (健康)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-sanit-', '健康', 'sanit 健康卫生清洁明，卫生设施消毒精神失常的清，疗养院不卫生的理智在，清洁记分明。', 354);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-sanit-'), 1, 'sanitary', '/ˈsænɪteri/', 'sanit (健康) + ary → 保持健康卫生的', 'adj.', '卫生的；清洁的', '六级/雅思', 'The kitchen must remain sanitary at all times.', '厨房必须始终保持卫生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 2, 'sanitation', '/ˌsænɪˈteɪʃn/', 'sanit (健康) + ation → 保持公共健康卫生的设施', 'n.', '公共卫生设施；环境卫生', '六级/雅思', 'Poor sanitation leads to the spread of disease.', '卫生条件差会导致疾病传播。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 3, 'sanitize', '/ˈsænɪtaɪz/', 'sanit (健康) + ize → 使变得卫生无菌', 'v.', '消毒；净化', '六级/雅思', 'Please sanitize your hands before eating.', '用餐前请给双手消毒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 4, 'insanity', '/ɪnˈsænəti/', 'in (不) + sanit (健康/理智) + y → 精神不健康的状态', 'n.', '精神失常；疯狂', 'GRE', 'The defendant pleaded insanity in court.', '被告在法庭上以精神失常进行辩护。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 5, 'sane', '/seɪn/', 'sane (=sanit 健康理智的) → 神智清醒的', 'adj.', '神志正常的；明智的', '六级/雅思', 'No sane person would take such a risk.', '没有哪个理智的人会冒这样的险。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 6, 'sanity', '/ˈsænəti/', 'sane (理智的) + ity → 理智健全的状态', 'n.', '神志正常；理智', '六级/雅思', 'He struggled to keep his sanity under pressure.', '他在压力下努力保持理智。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 7, 'unsanitary', '/ʌnˈsænɪteri/', 'un (不) + sanitary (卫生的) → 不卫生的', 'adj.', '不卫生的；肮脏的', '六级/雅思', 'Inspectors found unsanitary conditions in the kitchen.', '检查员发现厨房存在不卫生的状况。', 0, 0),
((SELECT id FROM root_units WHERE root = '-sanit-'), 8, 'sanitarium', '/ˌsænɪˈteriəm/', 'sanit (健康) + arium (场所) → 恢复健康调养的场所', 'n.', '疗养院', 'GRE', 'He spent months recovering at a sanitarium.', '他在一家疗养院休养了数月。', 0, 0);

-- 355. -simpl- (简单)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-simpl-', '简单', 'simpl 简单简朴单纯明，简化简单性简单化的清，头脑简单的人简化过度简化在，简而言之记分明。', 355);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-simpl-'), 1, 'simple', '/ˈsɪmpl/', 'simpl (简单/单一层) + e → 不复杂的', 'adj.', '简单的；朴素的', '初中/托业', 'The instructions are simple to follow.', '这些说明很简单易懂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 2, 'simplify', '/ˈsɪmplɪfaɪ/', 'simpl (简单) + ify (使) → 使变得简单', 'v.', '简化', '六级/雅思', 'The new software simplifies the process.', '这款新软件简化了流程。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 3, 'simplicity', '/sɪmˈplɪsəti/', 'simpl (简单) + icity → 简单的特质', 'n.', '简单；朴素', '六级/雅思', 'The design is admired for its simplicity.', '这个设计因其简洁而受到赞赏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 4, 'simplistic', '/sɪmˈplɪstɪk/', 'simple (简单的) + istic → 过分简单化的', 'adj.', '过分简单化的；浅薄的', 'GRE', 'His analysis seemed overly simplistic.', '他的分析显得过于简单化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 5, 'oversimplify', '/ˌoʊvərˈsɪmplɪfaɪ/', 'over (过度) + simplify (简化) → 把事情简化得过头', 'v.', '过分简化', 'GRE', 'The report oversimplifies a complex issue.', '这份报告把一个复杂的问题过分简化了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 6, 'simpleton', '/ˈsɪmpltən/', 'simple (简单的) + ton → 头脑简单的人', 'n.', '笨蛋；头脑简单的人', 'GRE', 'He was treated like a simpleton by his peers.', '他被同龄人当作笨蛋对待。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 7, 'simplification', '/ˌsɪmplɪfɪˈkeɪʃn/', 'simplify (简化) + ation → 简化的结果', 'n.', '简化', '六级/雅思', 'The new tax code is a simplification of the old one.', '新税法是对旧税法的简化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-simpl-'), 8, 'simply', '/ˈsɪmpli/', 'simple (简单的) + ly → 简单地', 'adv.', '简单地；仅仅', '初中/托业', 'He simply wanted to help his friend.', '他只是想帮助他的朋友。', 0, 0);

-- 356. -orn- (装饰)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-orn-', '装饰', 'orn 装饰点缀华丽明，装饰华丽装饰品装饰性的清，未装饰的装饰华丽地在，装饰物记分明。', 356);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-orn-'), 1, 'ornate', '/ɔːrˈneɪt/', 'orn (装饰) + ate → 装饰华丽的', 'adj.', '装饰华丽的；华美的', '六级/雅思', 'The ceiling features ornate carvings.', '天花板上有华丽的雕刻装饰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 2, 'adorn', '/əˈdɔːrn/', 'ad (向) + orn (装饰) → 给事物加上装饰', 'v.', '装饰；点缀', '六级/雅思', 'Flowers adorned the wedding hall.', '鲜花装点了婚礼大厅。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 3, 'ornament', '/ˈɔːrnəmənt/', 'orn (装饰) + ament → 用来装饰的物品', 'n./v.', '装饰品；装饰', '四级/托业', 'They hung ornaments on the Christmas tree.', '他们在圣诞树上挂上了装饰品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 4, 'ornamental', '/ˌɔːrnəˈmentl/', 'ornament (装饰品) + al → 用于装饰的', 'adj.', '装饰性的；观赏性的', '六级/雅思', 'They planted ornamental shrubs in the garden.', '他们在花园里种植了观赏灌木。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 5, 'adornment', '/əˈdɔːrnmənt/', 'adorn (装饰) + ment → 装饰的行为或物品', 'n.', '装饰；装饰品', 'GRE', 'The dress needs no further adornment.', '这条裙子不需要再加任何装饰了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 6, 'unadorned', '/ˌʌnəˈdɔːrnd/', 'un (未) + adorn (装饰) + ed → 没有装饰的', 'adj.', '朴素的；未加装饰的', 'GRE', 'The room had plain, unadorned walls.', '这个房间的墙壁朴素，没有任何装饰。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 7, 'ornamentation', '/ˌɔːrnəmenˈteɪʃn/', 'ornament (装饰) + ation → 装饰的总体效果', 'n.', '装饰；装饰物（总称）', 'GRE', 'The palace is known for its elaborate ornamentation.', '这座宫殿以其精致的装饰而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-orn-'), 8, 'ornately', '/ɔːrˈneɪtli/', 'ornate (华丽的) + ly → 华丽地', 'adv.', '华丽地；装饰繁复地', 'GRE', 'The hall was ornately decorated for the gala.', '这个大厅为晚会装饰得富丽堂皇。', 0, 0);

-- 357. -pur- (纯净)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pur-', '纯净', 'pur 纯净纯洁净化明，纯净净化纯度不纯的清，净化论者炼狱删改在，纯粹主义者记分明。', 357);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pur-'), 1, 'pure', '/pjʊr/', 'pur (纯净) + e → 不含杂质的', 'adj.', '纯净的；纯粹的', '初中/托业', 'The spring water is clean and pure.', '这泉水干净纯净。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 2, 'purify', '/ˈpjʊrɪfaɪ/', 'pur (纯净) + ify (使) → 使变得纯净', 'v.', '净化；提纯', '六级/雅思', 'The plant purifies the water supply.', '这家工厂净化供水。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 3, 'purity', '/ˈpjʊrəti/', 'pur (纯净) + ity → 纯净的程度', 'n.', '纯净；纯度', '六级/雅思', 'The gold has a high level of purity.', '这块金子纯度很高。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 4, 'impure', '/ɪmˈpjʊr/', 'im (不) + pure (纯净的) → 不纯净的', 'adj.', '不纯的；含杂质的', '六级/雅思', 'The water was found to be impure.', '这水被发现是不纯净的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 5, 'purification', '/ˌpjʊrɪfɪˈkeɪʃn/', 'purify (净化) + ation → 净化的过程', 'n.', '净化；提纯', '六级/雅思', 'The ritual symbolizes spiritual purification.', '这个仪式象征着精神净化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 6, 'purist', '/ˈpjʊrɪst/', 'pur (纯净) + ist → 坚持纯正标准的人', 'n.', '纯粹主义者；坚持传统的人', 'GRE', 'Language purists dislike borrowed words.', '语言纯粹主义者不喜欢外来借词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 7, 'purgatory', '/ˈpɜːrɡətɔːri/', 'purg (=pur 净化) + atory → 净化灵魂的场所', 'n.', '炼狱；暂时受苦的处境', 'GRE', 'Waiting for results felt like purgatory.', '等待结果的感觉就像身处炼狱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pur-'), 8, 'expurgate', '/ˈekspərɡeɪt/', 'ex (去除) + purgate (=pur 净化) → 删去不洁净的内容', 'v.', '删改（书籍中不雅内容）', 'GRE', 'The editor expurgated offensive passages.', '编辑删改了冒犯性的段落。', 0, 0);

-- 358. -liqu- (液体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-liqu-', '液体', 'liqu 液体流动清澈明，液体液化清算流动性清，清算酒类非流动的液化在，清算人记分明。', 358);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-liqu-'), 1, 'liquid', '/ˈlɪkwɪd/', 'liqu (液体) + id → 可流动的物质形态', 'n./adj.', '液体；液态的', '初中/托业', 'Water is a liquid at room temperature.', '水在室温下是液态的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 2, 'liquefy', '/ˈlɪkwɪfaɪ/', 'liqu (液体) + efy (使) → 使变成液体', 'v.', '使液化', '六级/雅思', 'The gas liquefies under high pressure.', '这种气体在高压下会液化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 3, 'liquidate', '/ˈlɪkwɪdeɪt/', 'liqu (液体/变现) + idate → 把资产变现清算', 'v.', '清算（公司）；变卖', '六级/雅思', 'The failing company was forced to liquidate.', '这家濒临倒闭的公司被迫清算。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 4, 'liquidity', '/lɪˈkwɪdəti/', 'liquid (液态的/流动的) + ity → 资金流动的能力', 'n.', '流动性（金融）', 'GRE', 'The bank needs more liquidity to operate.', '这家银行需要更多的流动资金来运营。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 5, 'liquidation', '/ˌlɪkwɪˈdeɪʃn/', 'liquidate (清算) + ion → 清算的过程', 'n.', '清算；清偿', 'GRE', 'The company went into liquidation last year.', '这家公司去年进入了清算程序。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 6, 'illiquid', '/ɪˈlɪkwɪd/', 'il (不) + liquid (流动的) → 不易变现流动的', 'adj.', '非流动的（资产）', 'GRE', 'Real estate is often an illiquid asset.', '房地产通常是一种非流动性资产。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 7, 'liquor', '/ˈlɪkər/', 'liqu (液体) + or → 流动的烈性饮品', 'n.', '烈酒', '六级/托业', 'The bar serves a wide range of liquor.', '这家酒吧供应各种各样的烈酒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-liqu-'), 8, 'liquidize', '/ˈlɪkwɪdaɪz/', 'liquid (液态的) + ize → 使变成液态（英式用语）', 'v.', '使液化；搅拌成液状', 'GRE', 'Liquidize the fruit to make a smoothie.', '把水果打成液状做成冰沙。', 0, 0);

-- 359. -tenu- (细/薄)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tenu-', '细/薄', 'tenu 细薄稀薄纤细明，牵强使变薄使减轻清，情有可原地稀薄地变薄的在，减轻情有可原的记分明。', 359);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tenu-'), 1, 'tenuous', '/ˈtenjuəs/', 'tenu (细/薄) + ous → 细得几乎断裂的', 'adj.', '脆弱的；牵强的；稀薄的', 'GRE', 'The evidence linking them is tenuous at best.', '将他们联系起来的证据最多也只能算牵强。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 2, 'attenuate', '/əˈtenjueɪt/', 'at (向) + tenu (细/薄) + ate → 使变细变弱', 'v.', '使减弱；使变薄', 'GRE', 'The wall helps attenuate traffic noise.', '这堵墙有助于减弱交通噪音。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 3, 'extenuate', '/ɪkˈstenjueɪt/', 'ex (向外) + tenu (细/薄) + ate → 把过错说得轻微一些', 'v.', '减轻（罪责）；使情有可原', 'GRE', 'Nothing can extenuate such cruel behavior.', '没有什么能为这种残忍的行为开脱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 4, 'attenuation', '/əˌtenjuˈeɪʃn/', 'attenuate (减弱) + ion → 减弱的过程', 'n.', '衰减；减弱', 'GRE', 'Signal attenuation occurs over long distances.', '信号在长距离传输中会发生衰减。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 5, 'extenuating', '/ɪkˈstenjueɪtɪŋ/', 'extenuate (减轻) + ing → 使罪责减轻的', 'adj.', '情有可原的（情形）', 'GRE', 'The judge considered the extenuating circumstances.', '法官考虑了情有可原的情况。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 6, 'tenuously', '/ˈtenjuəsli/', 'tenuous (脆弱的) + ly → 脆弱牵强地', 'adv.', '脆弱地；牵强地', 'GRE', 'The theory is only tenuously supported by data.', '这个理论只有牵强的数据支持。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 7, 'attenuated', '/əˈtenjueɪtɪd/', 'attenuate (减弱) + ed → 已被减弱的', 'adj.', '减弱的；稀释的', 'GRE', 'The vaccine uses an attenuated virus.', '这种疫苗使用了减毒病毒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tenu-'), 8, 'extenuation', '/ɪkˌstenjuˈeɪʃn/', 'extenuate (减轻) + ion → 减轻罪责的理由', 'n.', '情有可原的理由；减轻（罪责）', 'GRE', 'He offered no extenuation for his actions.', '他没有为自己的行为提供任何开脱的理由。', 0, 0);

-- 360. -secur- (安全)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-secur-', '安全', 'secur 安全安心无忧明，安全感不安全的不安全感清，使安全保障安全化在，确保记分明。', 360);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-secur-'), 1, 'security', '/sɪˈkjʊrəti/', 'secur (安全) + ity → 安全的状态', 'n.', '安全；保障；安保', '四级/托业', 'The company improved its online security.', '该公司改进了其在线安全性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 2, 'insecure', '/ˌɪnsɪˈkjʊr/', 'in (不) + secur (安全) + e → 没有安全感的', 'adj.', '不安全的；缺乏自信的', '六级/雅思', 'She felt insecure about her new job.', '她对自己的新工作感到没有安全感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 3, 'insecurity', '/ˌɪnsɪˈkjʊrəti/', 'insecure (不安全的) + ity → 不安全感的状态', 'n.', '不安全；不安全感', '六级/雅思', 'He struggles with deep feelings of insecurity.', '他一直在与深深的不安全感作斗争。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 4, 'securely', '/sɪˈkjʊrli/', 'secure (安全的) + ly → 安全牢固地', 'adv.', '安全地；牢固地', '四级/托业', 'Make sure the ladder is securely fastened.', '确保梯子被牢固地固定住。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 5, 'unsecured', '/ˌʌnsɪˈkjʊrd/', 'un (未) + secure (使安全) + ed → 没有保障担保的', 'adj.', '无担保的；未固定的', 'GRE', 'The bank offered an unsecured loan.', '这家银行提供了无担保贷款。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 6, 'securitize', '/sɪˈkjʊrɪtaɪz/', 'security (证券/安全) + ize → 把资产转化为证券', 'v.', '使证券化', 'GRE', 'Banks securitize mortgages into bonds.', '银行将抵押贷款证券化为债券。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 7, 'securitization', '/sɪˌkjʊrɪtaɪˈzeɪʃn/', 'securitize (证券化) + ation → 证券化的过程', 'n.', '证券化', 'GRE', 'Securitization spread risk across many investors.', '证券化将风险分散到了众多投资者身上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-secur-'), 8, 'assure', '/əˈʃʊr/', 'as (向) + sure (=secur 安全确定) → 使对方确信安心', 'v.', '向……保证；使确信', '六级/雅思', 'He assured us the project was on schedule.', '他向我们保证项目进度正常。', 0, 0);

-- ========================================================
-- Batch 20: Roots 361 to 390 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根）
-- ========================================================

-- 361. -arbit-/-arbitr- (判断/仲裁)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-arbit-/-arbitr-', '判断/仲裁', 'arbit arbitr 判断仲裁裁决明，仲裁者任意的仲裁清，专横的仲裁裁判权在，随心所欲地记分明。', 361);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 1, 'arbitrary', '/ˈɑːrbɪtreri/', 'arbitr (判断) + ary → 凭个人判断随意决定的', 'adj.', '武断的；随意的', '六级/雅思', 'The rule seems completely arbitrary.', '这条规则看起来完全是武断随意的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 2, 'arbitrate', '/ˈɑːrbɪtreɪt/', 'arbitr (仲裁) + ate → 作为中立方做出裁决', 'v.', '仲裁；公断', '六级/雅思', 'A neutral party will arbitrate the dispute.', '一个中立方将对这场纠纷进行仲裁。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 3, 'arbiter', '/ˈɑːrbɪtər/', 'arbit (判断) + er → 做出最终判断的人', 'n.', '仲裁者；权威判定者', 'GRE', 'She became the arbiter of fashion trends.', '她成了时尚潮流的权威判定者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 4, 'arbitration', '/ˌɑːrbɪˈtreɪʃn/', 'arbitrate (仲裁) + ion → 仲裁的过程', 'n.', '仲裁', '六级/雅思', 'The two companies settled through arbitration.', '两家公司通过仲裁解决了纠纷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 5, 'arbitrator', '/ˈɑːrbɪtreɪtər/', 'arbitrate (仲裁) + or → 执行仲裁的人', 'n.', '仲裁员', 'GRE', 'An independent arbitrator reviewed the case.', '一位独立仲裁员审查了这起案件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 6, 'arbitrarily', '/ˈɑːrbɪtrerəli/', 'arbitrary (武断的) + ly → 随意武断地', 'adv.', '武断地；随意地', 'GRE', 'The prices seem to be set arbitrarily.', '这些价格似乎是随意制定的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 7, 'arbitrariness', '/ˈɑːrbɪtrerinəs/', 'arbitrary (武断的) + ness → 武断随意的性质', 'n.', '武断；随意性', 'GRE', 'Critics pointed out the arbitrariness of the ruling.', '评论人士指出了这项裁决的武断性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-arbit-/-arbitr-'), 8, 'arbitrable', '/ˈɑːrbɪtrəbl/', 'arbitrate (仲裁) + able → 可以交付仲裁的', 'adj.', '可仲裁的', 'GRE', 'The contract specifies which disputes are arbitrable.', '合同规定了哪些纠纷可以交付仲裁。', 0, 0);

-- 362. -aug-/-auct- (增加)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-aug-/-auct-', '增加', 'aug auct 增加增长扩大明，增加拍卖作者清，权威就职演说授权在，权威性增大记分明。', 362);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 1, 'augment', '/ɔːɡˈment/', 'aug (增加) + ment → 使增大增多', 'v.', '增加；增强', '六级/雅思', 'They hired more staff to augment the team.', '他们雇用了更多员工来壮大团队。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 2, 'auction', '/ˈɔːkʃn/', 'auct (增加) + ion → 通过竞价不断增加出价的方式', 'n./v.', '拍卖', '六级/雅思', 'The painting sold for millions at auction.', '这幅画在拍卖会上以数百万美元售出。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 3, 'author', '/ˈɔːθər/', 'auth (=aug 增加/创造) + or → 创造出作品增加知识的人', 'n./v.', '作者；创作者；创作', '初中/托业', 'She is the author of several bestselling novels.', '她是几部畅销小说的作者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 4, 'authority', '/əˈθɔːrəti/', 'auth (创造者) + ority → 拥有话语权的力量', 'n.', '权威；权力；当局', '四级/托业', 'The teacher has authority in the classroom.', '老师在课堂上拥有权威。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 5, 'augmentation', '/ˌɔːɡmenˈteɪʃn/', 'augment (增加) + ation → 增加的过程或结果', 'n.', '增加；增强', 'GRE', 'The budget augmentation pleased the department.', '预算的增加让该部门很高兴。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 6, 'inaugurate', '/ɪˈnɔːɡjəreɪt/', 'in (向内) + augur (=aug 增加/预兆) + ate → 举行仪式正式开启增添新气象', 'v.', '为……举行就职典礼；开创', '六级/雅思', 'The president will be inaugurated next month.', '总统将于下月举行就职典礼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 7, 'authorize', '/ˈɔːθəraɪz/', 'author (创造者/权威) + ize → 赋予正式权力', 'v.', '授权；批准', '六级/雅思', 'Only the manager can authorize this purchase.', '只有经理才能批准这笔采购。', 0, 0),
((SELECT id FROM root_units WHERE root = '-aug-/-auct-'), 8, 'authoritative', '/əˈθɔːrɪteɪtɪv/', 'authority (权威) + ative → 具有权威性的', 'adj.', '权威性的；命令式的', 'GRE', 'The book is an authoritative source on the subject.', '这本书是该主题的权威资料来源。', 0, 0);

-- 363. -cent- (百)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cent-', '百', 'cent 百一百世纪明，世纪百分比蜈蚣清，厘米两百周年百夫长在，摄氏度百分比记分明。', 363);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cent-'), 1, 'century', '/ˈsentʃəri/', 'cent (百) + ury → 一百年', 'n.', '世纪；百年', '初中/托业', 'The castle was built in the 12th century.', '这座城堡建于12世纪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 2, 'percent', '/pərˈsent/', 'per (每) + cent (百) → 每一百份中占的比例', 'n.', '百分之……', '初中/托业', 'Sales increased by ten percent this year.', '今年销售额增长了百分之十。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 3, 'centipede', '/ˈsentɪpiːd/', 'centi (百) + pede (足) → 像有一百只脚的虫子', 'n.', '蜈蚣', '六级/雅思', 'She was startled by a large centipede.', '她被一只大蜈蚣吓了一跳。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 4, 'centimeter', '/ˈsentɪmiːtər/', 'centi (百分之一) + meter (米) → 百分之一米', 'n.', '厘米', '初中/托业', 'The box is thirty centimeters long.', '这个盒子长三十厘米。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 5, 'bicentennial', '/ˌbaɪsenˈteniəl/', 'bi (两) + cent (百) + ennial (年的) → 两百周年的', 'n./adj.', '两百周年纪念；两百年一次的', '六级/雅思', 'The city celebrated its bicentennial last year.', '这座城市去年庆祝了建城两百周年。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 6, 'centurion', '/senˈtʊriən/', 'cent (百) + urion → 罗马军队中统领百人的军官', 'n.', '百夫长（罗马军官）', 'GRE', 'The centurion commanded a hundred soldiers.', '这位百夫长统领着一百名士兵。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 7, 'centigrade', '/ˈsentɪɡreɪd/', 'centi (百分之一) + grade (等级/刻度) → 分成一百刻度的温标', 'adj.', '摄氏的；百分度的', '六级/雅思', 'Water boils at 100 degrees centigrade.', '水在摄氏100度沸腾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cent-'), 8, 'percentage', '/pərˈsentɪdʒ/', 'percent (百分之) + age → 百分比数值', 'n.', '百分比；百分率', '四级/托业', 'A small percentage of students failed the exam.', '一小部分学生考试不及格。', 0, 0);

-- 364. -civ- (公民)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-civ-', '公民', 'civ 公民市民城邦明，公民的文明平民清，公民身份文明化不文明的在，公民权记分明。', 364);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-civ-'), 1, 'civil', '/ˈsɪvl/', 'civ (公民) + il → 公民的；文明有礼的', 'adj.', '公民的；民事的；文明有礼的', '四级/托业', 'Please remain civil during the discussion.', '讨论过程中请保持文明礼貌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 2, 'civilian', '/səˈvɪliən/', 'civ (公民) + ilian → 普通公民（非军人）', 'n./adj.', '平民；民用的', '六级/雅思', 'Many civilians were affected by the war.', '许多平民受到了战争的影响。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 3, 'civilization', '/ˌsɪvəlaɪˈzeɪʃn/', 'civil (文明的) + ization → 文明发展的社会形态', 'n.', '文明；文明社会', '四级/托业', 'Ancient Egypt was an advanced civilization.', '古埃及是一个先进的文明。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 4, 'civilize', '/ˈsɪvəlaɪz/', 'civil (文明的) + ize → 使变得文明', 'v.', '使文明化；教化', '六级/雅思', 'Education helps civilize society.', '教育有助于使社会文明化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 5, 'civic', '/ˈsɪvɪk/', 'civ (公民) + ic → 与公民责任相关的', 'adj.', '公民的；市民的', '六级/雅思', 'Voting is an important civic duty.', '投票是一项重要的公民责任。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 6, 'uncivilized', '/ʌnˈsɪvəlaɪzd/', 'un (不) + civilize (文明化) + ed → 未开化的', 'adj.', '不文明的；野蛮的', 'GRE', 'The behavior was condemned as uncivilized.', '这种行为被谴责为不文明的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 7, 'civility', '/sɪˈvɪləti/', 'civil (文明有礼的) + ity → 有礼貌的态度', 'n.', '礼貌；文明举止', 'GRE', 'They treated each other with civility.', '他们以礼相待。', 0, 0),
((SELECT id FROM root_units WHERE root = '-civ-'), 8, 'incivility', '/ˌɪnsɪˈvɪləti/', 'in (不) + civility (礼貌) → 无礼的言行', 'n.', '无礼；粗鲁的言行', 'GRE', 'The debate was marked by open incivility.', '这场辩论充斥着公开的无礼言行。', 0, 0);

-- 365. -dec- (十)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dec-', '十', 'dec 十十年十进制明，十年小数十年的清，十项全能十进制化十边形在，十分位记分明。', 365);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dec-'), 1, 'decade', '/ˈdekeɪd/', 'dec (十) + ade → 十年', 'n.', '十年', '初中/托业', 'She has lived here for over a decade.', '她在这里住了十多年。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 2, 'decimal', '/ˈdesɪml/', 'dec (十) + imal → 以十为基数的', 'adj./n.', '十进制的；小数', '四级/托业', 'Round the number to two decimal places.', '将这个数字四舍五入到两位小数。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 3, 'decathlon', '/dɪˈkæθlɑːn/', 'dec (十) + athlon (竞赛) → 十项竞赛', 'n.', '十项全能运动', '六级/雅思', 'He won gold in the Olympic decathlon.', '他在奥运会十项全能中获得了金牌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 4, 'decimate', '/ˈdesɪmeɪt/', 'dec (十) + imate → 原指罗马军队处死每十人中的一人，后指大量摧毁', 'v.', '大量毁灭；大批杀死', 'GRE', 'The disease decimated the local population.', '这场疾病大量摧毁了当地人口。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 5, 'decagon', '/ˈdekəɡɑːn/', 'dec (十) + agon (角) → 十个角的图形', 'n.', '十边形', 'GRE', 'The coin is shaped like a decagon.', '这枚硬币的形状是十边形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 6, 'decile', '/ˈdesaɪl/', 'dec (十) + ile → 把数据分成十等分的统计单位', 'n.', '十分位数（统计学）', 'GRE', 'Her score fell in the top decile.', '她的分数落在了最高的十分位区间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 7, 'decimalize', '/ˈdesɪməlaɪz/', 'decimal (十进制的) + ize → 使变为十进制', 'v.', '使十进制化', 'GRE', 'Britain decimalized its currency in 1971.', '英国于1971年对其货币实行了十进制化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dec-'), 8, 'decennial', '/dɪˈseniəl/', 'dec (十) + ennial (年的) → 每十年一次的', 'adj.', '每十年的；十年一次的', 'GRE', 'The town holds a decennial festival.', '这座小镇每十年举办一次节庆活动。', 0, 0);

-- 366. -ferv- (沸腾/热情)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ferv-', '沸腾/热情', 'ferv 沸腾热情狂热明，热情的热情狂热的清，冒泡起泡热情地冒泡的在，过度热情的记分明。', 366);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ferv-'), 1, 'fervent', '/ˈfɜːrvənt/', 'ferv (沸腾/热情) + ent → 内心如沸腾般热切的', 'adj.', '热切的；热烈的', '六级/雅思', 'She is a fervent supporter of the cause.', '她是这项事业的热烈支持者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 2, 'fervor', '/ˈfɜːrvər/', 'ferv (沸腾/热情) + or → 热切的情感', 'n.', '热情；狂热', '六级/雅思', 'He spoke with religious fervor.', '他以宗教般的热情说话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 3, 'fervid', '/ˈfɜːrvɪd/', 'ferv (沸腾/热情) + id → 热烈似火的', 'adj.', '热烈的；热情洋溢的', 'GRE', 'The crowd gave a fervid welcome to the team.', '人群对球队给予了热烈的欢迎。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 4, 'effervesce', '/ˌefərˈves/', 'ef (向外) + ferv (沸腾) + esce → 向外冒泡沸腾', 'v.', '冒泡；起泡；兴高采烈', 'GRE', 'The soda effervesces when opened.', '汽水打开时会冒泡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 5, 'effervescent', '/ˌefərˈvesnt/', 'effervesce (冒泡) + ent → 冒泡的；活力四射的', 'adj.', '冒泡的；（性格）活泼热情的', 'GRE', 'She has an effervescent personality.', '她性格活泼热情。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 6, 'fervently', '/ˈfɜːrvəntli/', 'fervent (热切的) + ly → 热切地', 'adv.', '热切地；热烈地', '六级/雅思', 'She fervently hoped for good news.', '她热切地盼望着好消息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 7, 'effervescence', '/ˌefərˈvesns/', 'effervescent (冒泡的) + ce → 冒泡的状态', 'n.', '冒泡；活力四射', 'GRE', 'The drink lost its effervescence over time.', '这种饮料随着时间推移失去了气泡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ferv-'), 8, 'perfervid', '/pərˈfɜːrvɪd/', 'per (彻底) + fervid (热烈的) → 过分热烈狂热的', 'adj.', '极度热情的；过分狂热的', 'GRE', 'His perfervid speech alarmed some listeners.', '他过分狂热的演讲让一些听众感到不安。', 0, 0);

-- 367. -glob- (球体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-glob-', '球体', 'glob 球体地球全球明，地球全球化全球的清，全球主义者全球性地环球旅行者在，全球化记分明。', 367);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-glob-'), 1, 'globe', '/ɡloʊb/', 'glob (球体) + e → 球形的地球模型', 'n.', '地球；地球仪；球体', '初中/托业', 'Travelers from around the globe visit this city.', '来自世界各地的旅行者都会参观这座城市。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 2, 'global', '/ˈɡloʊbl/', 'glob (球体/地球) + al → 全球的', 'adj.', '全球的；全面的', '四级/托业', 'Climate change is a global issue.', '气候变化是一个全球性问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 3, 'globalize', '/ˈɡloʊbəlaɪz/', 'global (全球的) + ize → 使在全球范围展开', 'v.', '使全球化', '六级/雅思', 'The internet has helped globalize commerce.', '互联网帮助了商业全球化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 4, 'globalization', '/ˌɡloʊbəlaɪˈzeɪʃn/', 'globalize (全球化) + ation → 全球化的过程', 'n.', '全球化', '六级/雅思', 'Globalization has changed how businesses operate.', '全球化改变了企业的运营方式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 5, 'globally', '/ˈɡloʊbəli/', 'global (全球的) + ly → 在全球范围', 'adv.', '全球性地；在全世界', '四级/托业', 'The brand is recognized globally.', '这个品牌在全球都受到认可。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 6, 'globular', '/ˈɡlɑːbjələr/', 'glob (球体) + ular → 呈球形的', 'adj.', '球形的', 'GRE', 'The mineral forms globular clusters.', '这种矿物形成球形的簇状结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 7, 'globetrotter', '/ˈɡloʊbtrɑːtər/', 'globe (地球) + trotter (小跑的人) → 跑遍全球的人', 'n.', '环球旅行者', 'GRE', 'She became a seasoned globetrotter after college.', '大学毕业后她成了一位经验丰富的环球旅行者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-glob-'), 8, 'globalist', '/ˈɡloʊbəlɪst/', 'global (全球的) + ist → 支持全球化理念的人', 'n./adj.', '全球主义者；全球主义的', 'GRE', 'Globalists argue for fewer trade barriers.', '全球主义者主张减少贸易壁垒。', 0, 0);

-- 368. -imper- (命令)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-imper-', '命令', 'imper 命令统治帝国明，帝国皇帝必要的帝国的清，专横的帝国主义傲慢的在，帝国主义者记分明。', 368);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-imper-'), 1, 'empire', '/ˈempaɪər/', 'imper (命令/统治) + e → 受统治号令的广大领土', 'n.', '帝国', '四级/托业', 'The Roman Empire spanned three continents.', '罗马帝国横跨三大洲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 2, 'emperor', '/ˈempərər/', 'imper (统治) + or → 统治帝国的最高统治者', 'n.', '皇帝', '四级/托业', 'The emperor ruled for over forty years.', '这位皇帝统治了四十多年。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 3, 'imperative', '/ɪmˈperətɪv/', 'imper (命令) + ative → 具有命令性质的', 'adj./n.', '必要的；紧急的；命令式（语法）', '六级/雅思', 'It is imperative that we act now.', '我们现在必须立即采取行动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 4, 'imperial', '/ɪmˈpɪriəl/', 'imper (帝国) + ial → 帝国的', 'adj.', '帝国的；帝王的', '六级/雅思', 'The imperial palace attracts many tourists.', '这座皇宫吸引了许多游客。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 5, 'imperious', '/ɪmˈpɪriəs/', 'imper (命令/统治) + ious → 以命令口吻对待他人的', 'adj.', '专横的；傲慢的', 'GRE', 'His imperious manner alienated the staff.', '他专横的态度疏远了员工。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 6, 'imperialism', '/ɪmˈpɪriəlɪzəm/', 'imperial (帝国的) + ism → 扩张统治他国的政策', 'n.', '帝国主义', '六级/雅思', 'The novel criticizes colonial imperialism.', '这部小说批判了殖民帝国主义。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 7, 'imperiously', '/ɪmˈpɪriəsli/', 'imperious (专横的) + ly → 专横傲慢地', 'adv.', '专横地；傲慢地', 'GRE', 'She spoke imperiously to the waiter.', '她对服务员说话态度专横傲慢。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imper-'), 8, 'imperialist', '/ɪmˈpɪriəlɪst/', 'imperialism (帝国主义) + ist → 推行帝国主义的人', 'n./adj.', '帝国主义者；帝国主义的', 'GRE', 'They opposed imperialist expansion abroad.', '他们反对海外的帝国主义扩张。', 0, 0);

-- 369. -long- (长)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-long-', '长', 'long 长长度延长明，长度延长经度清，长寿长方形延长的在，长期的长久以来记分明。', 369);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-long-'), 1, 'long', '/lɔːŋ/', 'long (长) → 长的', 'adj./adv.', '长的；长久地', '初中/托业', 'It was a long and tiring journey.', '这是一段漫长而疲惫的旅程。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 2, 'length', '/leŋθ/', 'long (长) + th → 长度', 'n.', '长度；时长', '初中/托业', 'Measure the length of the table.', '测量这张桌子的长度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 3, 'elongate', '/ɪˈlɔːŋɡeɪt/', 'e (向外) + long (长) + ate → 向外延伸变长', 'v.', '使拉长；伸长', '六级/雅思', 'The muscle elongates during the stretch.', '拉伸时这块肌肉会伸长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 4, 'longitude', '/ˈlɑːndʒɪtuːd/', 'long (长) + itude → 以地球长度方向测量的坐标', 'n.', '经度', '六级/雅思', 'Ships use latitude and longitude to navigate.', '船只利用纬度和经度进行导航。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 5, 'prolong', '/prəˈlɔːŋ/', 'pro (向前) + long (长) → 使向前延长', 'v.', '延长；拖延', '六级/雅思', 'The treatment may prolong his life.', '这种治疗可能会延长他的生命。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 6, 'longevity', '/lɔːnˈdʒevəti/', 'long (长) + evity (寿命) → 长寿', 'n.', '长寿；长期存在', 'GRE', 'A healthy diet contributes to longevity.', '健康的饮食有助于长寿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 7, 'oblong', '/ˈɑːblɔːŋ/', 'ob (朝向) + long (长) → 向一个方向拉长的形状', 'adj./n.', '长方形的；椭圆形的', 'GRE', 'The garden plot is oblong in shape.', '这块花园地呈长方形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-long-'), 8, 'longstanding', '/ˌlɔːŋˈstændɪŋ/', 'long (长) + standing (存在) → 长期存在的', 'adj.', '长期存在的；由来已久的', '六级/雅思', 'They have a longstanding friendship.', '他们有着长久以来的友谊。', 0, 0);

-- 370. -norm- (规范)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-norm-', '规范', 'norm 规范标准正常明，正常的不正常的使正常化清，规范化反常现象低于正常的在，异常现象记分明。', 370);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-norm-'), 1, 'normal', '/ˈnɔːrml/', 'norm (规范) + al → 符合标准规范的', 'adj./n.', '正常的；常态', '初中/托业', 'His temperature is back to normal.', '他的体温恢复正常了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 2, 'abnormal', '/æbˈnɔːrml/', 'ab (偏离) + normal (正常的) → 偏离正常标准的', 'adj.', '反常的；异常的', '六级/雅思', 'The scan revealed an abnormal growth.', '扫描显示出一处异常增生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 3, 'normalize', '/ˈnɔːrməlaɪz/', 'normal (正常的) + ize → 使恢复正常', 'v.', '使正常化', '六级/雅思', 'Relations between the two countries normalized.', '两国关系实现了正常化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 4, 'enormous', '/ɪˈnɔːrməs/', 'e (超出) + norm (规范标准) + ous → 超出常规标准的巨大', 'adj.', '巨大的；庞大的', '四级/托业', 'They live in an enormous mansion.', '他们住在一座巨大的豪宅里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 5, 'normalcy', '/ˈnɔːrmlsi/', 'normal (正常的) + cy → 正常的状态', 'n.', '常态；正常', 'GRE', 'Life slowly returned to normalcy after the storm.', '暴风雨过后生活慢慢恢复了常态。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 6, 'normalization', '/ˌnɔːrməlaɪˈzeɪʃn/', 'normalize (正常化) + ation → 正常化的过程', 'n.', '正常化', 'GRE', 'The treaty led to normalization of ties.', '该条约促成了双边关系的正常化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 7, 'subnormal', '/sʌbˈnɔːrml/', 'sub (在下面) + normal (正常的) → 低于正常标准的', 'adj.', '低于正常的', 'GRE', 'The thermostat showed a subnormal temperature.', '恒温器显示温度低于正常水平。', 0, 0),
((SELECT id FROM root_units WHERE root = '-norm-'), 8, 'enormity', '/ɪˈnɔːrməti/', 'enormous (巨大的) + ity → 极大的程度（常指坏事）', 'n.', '极大；（罪行等的）严重性', 'GRE', 'The enormity of the disaster shocked the world.', '这场灾难的严重程度震惊了世界。', 0, 0);

-- 371. -not- (标记/注意)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-not-', '标记/注意', 'not 标记注意知名明，值得注意的通知标记法清，批注暗指声名狼藉的在，公证处记分明。', 371);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-not-'), 1, 'notable', '/ˈnoʊtəbl/', 'not (标记/值得注意) + able → 值得标记记录的', 'adj./n.', '值得注意的；著名的；名人', '六级/雅思', 'The museum has several notable exhibits.', '这家博物馆有几件值得注意的展品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 2, 'notify', '/ˈnoʊtɪfaɪ/', 'not (标记/告知) + ify (使) → 使人知晓告知', 'v.', '通知；告知', '六级/雅思', 'Please notify us of any changes.', '如有任何变动，请通知我们。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 3, 'notation', '/noʊˈteɪʃn/', 'not (标记) + ation → 用符号标记的系统', 'n.', '标记法；符号', 'GRE', 'Musicians use standard musical notation.', '音乐家使用标准的乐谱标记法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 4, 'annotate', '/ˈænəteɪt/', 'an (向) + not (标记) + ate → 在文本旁添加标注', 'v.', '注释；批注', '六级/雅思', 'She annotated the manuscript with comments.', '她在手稿上添加了批注。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 5, 'denote', '/dɪˈnoʊt/', 'de (完全) + not (标记) + e → 明确标明代表的含义', 'v.', '表示；意味着', 'GRE', 'The symbol denotes a chemical element.', '这个符号代表一种化学元素。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 6, 'connote', '/kəˈnoʊt/', 'con (共同) + not (标记) + e → 除字面意义外共同暗含的意味', 'v.', '（除字面意义外）暗示；含有……意味', 'GRE', 'The word "home" connotes warmth and safety.', '"Home"这个词暗含着温暖和安全感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 7, 'notorious', '/noʊˈtɔːriəs/', 'not (知名/标记) + orious → 因坏名声而广为人知的', 'adj.', '臭名昭著的；声名狼藉的', '六级/雅思', 'The gang was notorious for violence.', '这个团伙因暴力行为而臭名昭著。', 0, 0),
((SELECT id FROM root_units WHERE root = '-not-'), 8, 'notarize', '/ˈnoʊtəraɪz/', 'notary (公证人) + ize → 由公证人正式标记认证', 'v.', '公证', 'GRE', 'The document must be notarized before filing.', '该文件在提交前必须经过公证。', 0, 0);

-- 372. -plum- (羽毛/铅)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plum-', '羽毛/铅', 'plum 羽毛铅垂直明，羽毛羽翼垂落铅垂线清，水管工管道镇定自若未探测的在，深不可测的记分明。', 372);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plum-'), 1, 'plume', '/pluːm/', 'plum (羽毛) + e → 大而美丽的羽毛', 'n./v.', '羽毛；一缕（烟/云）；以……为傲', '六级/雅思', 'A plume of smoke rose from the chimney.', '一缕烟从烟囱升起。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 2, 'plumage', '/ˈpluːmɪdʒ/', 'plum (羽毛) + age → 鸟类身上所有羽毛的总称', 'n.', '（鸟的）羽毛', 'GRE', 'The peacock displayed its colorful plumage.', '孔雀展示了它色彩斑斓的羽毛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 3, 'plummet', '/ˈplʌmɪt/', 'plumb (=plum 铅垂线) + et → 像铅锤一样垂直坠落', 'v./n.', '骤降；暴跌', '六级/雅思', 'Stock prices plummeted overnight.', '股价一夜之间暴跌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 4, 'plumb', '/plʌm/', 'plumb (铅垂线) → 用铅锤测量垂直', 'adj./adv./v./n.', '垂直的；精确地；用铅垂线测量', 'GRE', 'Use a level to check if the wall is plumb.', '用水平仪检查墙壁是否垂直。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 5, 'plumber', '/ˈplʌmər/', 'plumb (铅/铅管) + er → 过去用铅管施工的工匠', 'n.', '水管工', '初中/托业', 'Call a plumber to fix the leaking pipe.', '叫水管工来修理漏水的管道。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 6, 'plumbing', '/ˈplʌmɪŋ/', 'plumb (铅管) + ing → 铅管系统/管道工程', 'n.', '管道系统；水暖工程', '六级/雅思', 'The old house needs new plumbing.', '这栋老房子需要更换新的管道系统。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 7, 'aplomb', '/əˈplɑːm/', 'a (按照) + plomb (=plum 铅垂线) → 按照垂直线站得笔直稳重', 'n.', '镇定自若；沉着', 'GRE', 'She handled the crisis with great aplomb.', '她以极大的镇定自若应对了这场危机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plum-'), 8, 'unplumbed', '/ʌnˈplʌmd/', 'un (未) + plumb (用铅垂测量深度) + ed → 未被测量深度的', 'adj.', '未探测的；深不可测的', 'GRE', 'The cave holds unplumbed depths of mystery.', '这个洞穴蕴藏着深不可测的神秘。', 0, 0);

-- 373. -rap- (抢夺/狂喜)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-rap-', '抢夺/狂喜', 'rap 抢夺夺取狂喜明，快速的狂喜贪婪的清，入迷的狂喜快速性在，使狂喜篡夺记分明。', 373);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-rap-'), 1, 'rapid', '/ˈræpɪd/', 'rap (快速抓取般迅猛) + id → 速度极快的', 'adj.', '迅速的；快速的', '四级/托业', 'The city experienced rapid economic growth.', '这座城市经历了快速的经济增长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 2, 'rapture', '/ˈræptʃər/', 'rap (夺取/席卷) + ture → 被狂喜情绪席卷带走', 'n.', '狂喜；欣喜若狂', 'GRE', 'The audience listened to the music in rapture.', '观众如痴如醉地聆听着音乐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 3, 'rapacious', '/rəˈpeɪʃəs/', 'rap (抢夺) + acious → 贪婪掠夺成性的', 'adj.', '贪婪的；掠夺成性的', 'GRE', 'The rapacious lender charged exorbitant interest.', '这个贪婪的放贷人收取了高得离谱的利息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 4, 'rapt', '/ræpt/', 'rap (夺取/吸引) + t → 注意力被完全夺走吸引的', 'adj.', '全神贯注的；入迷的', 'GRE', 'The children listened with rapt attention.', '孩子们全神贯注地听着。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 5, 'rapidity', '/rəˈpɪdəti/', 'rapid (迅速的) + ity → 迅速的程度', 'n.', '迅速；快速', 'GRE', 'The disease spread with alarming rapidity.', '这种疾病以惊人的速度蔓延。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 6, 'raptorial', '/ræpˈtɔːriəl/', 'raptor (猛禽/掠食者) + ial → 猛禽类的；掠食性的', 'adj.', '猛禽的；掠食性的', 'GRE', 'Eagles are raptorial birds with sharp talons.', '鹰是有着锋利爪子的猛禽。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 7, 'enrapture', '/ɪnˈræptʃər/', 'en (使) + rapture (狂喜) → 使陷入狂喜状态', 'v.', '使狂喜；使心醉神迷', 'GRE', 'The dancers enraptured the entire audience.', '舞者使全场观众心醉神迷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rap-'), 8, 'usurp', '/juːˈsɜːrp/', 'usu (使用) + rp (=rap 抢夺) → 用强力夺取使用权', 'v.', '篡夺；侵占（权力）', 'GRE', 'The general tried to usurp the throne.', '这位将军试图篡夺王位。', 0, 0);

-- 374. -rot- (轮子/旋转)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-rot-', '轮子/旋转', 'rot 轮子旋转转动明，旋转旋转轮式的旋转的清，转子死记硬背旋转木马圆胖的在，旋转式记分明。', 374);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-rot-'), 1, 'rotate', '/ˈroʊteɪt/', 'rot (轮子/旋转) + ate → 像轮子一样转动', 'v.', '旋转；轮流', '四级/托业', 'The earth rotates on its axis.', '地球绕自己的轴旋转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 2, 'rotation', '/roʊˈteɪʃn/', 'rotate (旋转) + ion → 旋转的运动', 'n.', '旋转；轮流', '四级/托业', 'The moon completes a rotation in 27 days.', '月球完成一次自转需要27天。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 3, 'rotary', '/ˈroʊtəri/', 'rot (旋转) + ary → 旋转式的', 'adj./n.', '旋转的；环形交叉路', '六级/雅思', 'The old phone had a rotary dial.', '这部老式电话有一个旋转拨号盘。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 4, 'rotor', '/ˈroʊtər/', 'rot (旋转) + or → 旋转的部件', 'n.', '转子；旋翼', '六级/雅思', 'The helicopter rotor spun rapidly.', '直升机的旋翼快速旋转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 5, 'rote', '/roʊt/', 'rote (=rot 车轮般反复转动) → 机械反复的记忆方式', 'n.', '死记硬背；机械重复', 'GRE', 'She learned the poem by rote.', '她死记硬背学会了这首诗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 6, 'rotisserie', '/roʊˈtɪsəri/', 'rot (旋转) + isserie → 让食物旋转烤制的装置', 'n.', '旋转烤肉架', 'GRE', 'The chicken was cooked on a rotisserie.', '这只鸡是用旋转烤架烤制的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 7, 'rotund', '/roʊˈtʌnd/', 'rot (轮子/圆形) + und → 圆滚滚的', 'adj.', '圆胖的；（声音）洪亮圆润的', 'GRE', 'The rotund man laughed heartily.', '这位圆胖的男士开怀大笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-rot-'), 8, 'rotational', '/roʊˈteɪʃənl/', 'rotation (旋转) + al → 旋转的', 'adj.', '旋转的；轮流的', 'GRE', 'Employees work on a rotational schedule.', '员工按轮班制工作。', 0, 0);

-- 375. -semin- (种子)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-semin-', '种子', 'semin 种子播种研讨明，研讨会神学院传播的清，传播使怀孕播种的人工授精在，具有启发性的记分明。', 375);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-semin-'), 1, 'seminar', '/ˈsemɪnɑːr/', 'semin (种子) + ar → 播种思想的小型研讨会', 'n.', '研讨会；讨论课', '四级/托业', 'She attended a business seminar last week.', '她上周参加了一场商业研讨会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 2, 'seminary', '/ˈsemɪneri/', 'semin (种子) + ary → 培育神职人员的学院', 'n.', '神学院', 'GRE', 'He studied theology at a seminary.', '他在一所神学院学习神学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 3, 'disseminate', '/dɪˈsemɪneɪt/', 'dis (分散) + semin (种子) + ate → 像种子一样分散播撒', 'v.', '散布；传播（信息）', '六级/雅思', 'The report disseminates findings widely.', '这份报告广泛传播研究结果。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 4, 'dissemination', '/dɪˌsemɪˈneɪʃn/', 'disseminate (传播) + ion → 传播的过程', 'n.', '散布；传播', '六级/雅思', 'The dissemination of false news is dangerous.', '虚假新闻的传播是危险的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 5, 'inseminate', '/ɪnˈsemɪneɪt/', 'in (向内) + semin (种子) + ate → 把种子植入体内', 'v.', '使受精；播种', 'GRE', 'Farmers artificially inseminate the cattle.', '农民对牛进行人工授精。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 6, 'seminal', '/ˈsemɪnl/', 'semin (种子) + al → 像种子一样具有启发性影响的', 'adj.', '开创性的；有启发意义的', 'GRE', 'The book is a seminal work in psychology.', '这本书是心理学领域的开创性著作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 7, 'insemination', '/ɪnˌsemɪˈneɪʃn/', 'inseminate (使受精) + ion → 受精的过程', 'n.', '受精；人工授精', 'GRE', 'The clinic specializes in artificial insemination.', '这家诊所专攻人工授精。', 0, 0),
((SELECT id FROM root_units WHERE root = '-semin-'), 8, 'seminally', '/ˈsemɪnəli/', 'seminal (开创性的) + ly → 具有开创性地', 'adv.', '具有启发性地；开创性地', 'GRE', 'His theory seminally shaped the field.', '他的理论开创性地塑造了这个领域。', 0, 0);

-- 376. -stup- (惊愕/麻木)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-stup-', '惊愕/麻木', 'stup 惊愕麻木呆滞明，愚蠢的惊人的使惊呆清，麻痹状态愚蠢使目瞪口呆的在，愚蠢地记分明。', 376);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-stup-'), 1, 'stupid', '/ˈstuːpɪd/', 'stup (麻木/呆滞) + id → 头脑迟钝呆滞的', 'adj.', '愚蠢的；傻的', '初中/托业', 'That was a stupid mistake to make.', '犯这样的错误真是太愚蠢了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 2, 'stupendous', '/stuˈpendəs/', 'stup (惊愕) + endous → 让人惊愕不已的', 'adj.', '惊人的；巨大的', '六级/雅思', 'The view from the summit was stupendous.', '山顶的景色令人惊叹不已。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 3, 'stupefy', '/ˈstuːpɪfaɪ/', 'stup (麻木) + efy (使) → 使变得麻木呆滞', 'v.', '使惊呆；使麻木', 'GRE', 'The news stupefied everyone in the room.', '这个消息让房间里的每个人都惊呆了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 4, 'stupor', '/ˈstuːpər/', 'stup (麻木) + or → 麻木迟钝的状态', 'n.', '昏迷；麻痹状态', 'GRE', 'He fell into a drunken stupor.', '他陷入了醉酒的麻痹状态。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 5, 'stupidity', '/stuˈpɪdəti/', 'stupid (愚蠢的) + ity → 愚蠢的程度', 'n.', '愚蠢；蠢事', '六级/雅思', 'The plan failed due to sheer stupidity.', '这个计划因彻头彻尾的愚蠢而失败。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 6, 'stupefaction', '/ˌstuːpɪˈfækʃn/', 'stupefy (使惊呆) + action → 惊呆麻木的状态', 'n.', '惊愕；目瞪口呆', 'GRE', 'The audience watched in stupefaction.', '观众目瞪口呆地看着。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 7, 'stupidly', '/ˈstuːpɪdli/', 'stupid (愚蠢的) + ly → 愚蠢地', 'adv.', '愚蠢地', '四级/托业', 'He stupidly forgot his passport at home.', '他愚蠢地把护照忘在了家里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-stup-'), 8, 'stupefying', '/ˈstuːpɪfaɪɪŋ/', 'stupefy (使惊呆) + ing → 令人惊呆的', 'adj.', '令人震惊的；麻木人心的', 'GRE', 'The heat was stupefying in the afternoon.', '下午的高温令人昏昏沉沉。', 0, 0);

-- 377. -tac-/-tacit- (沉默)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tac-/-tacit-', '沉默', 'tac tacit 沉默无言寡言明，沉默的寡言的沉默寡言的人清，默认沉默寡言不善言辞的在，沉默地记分明。', 377);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 1, 'tacit', '/ˈtæsɪt/', 'tac (沉默) + it → 不说出口但默认的', 'adj.', '心照不宣的；默认的', 'GRE', 'They reached a tacit agreement without words.', '他们没有言语就达成了心照不宣的协议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 2, 'taciturn', '/ˈtæsɪtɜːrn/', 'tacit (沉默的) + urn → 性格沉默寡言的', 'adj.', '沉默寡言的', 'GRE', 'He was a taciturn man who rarely spoke.', '他是一个很少说话的沉默寡言的人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 3, 'reticent', '/ˈretɪsnt/', 're (加强) + ticent (=tacit 沉默) → 对某事保持沉默不愿透露的', 'adj.', '沉默寡言的；不愿谈论的', 'GRE', 'She was reticent about her personal life.', '她对自己的私生活不愿多谈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 4, 'tacitly', '/ˈtæsɪtli/', 'tacit (心照不宣的) + ly → 默默地认可', 'adv.', '心照不宣地；默认地', 'GRE', 'The plan was tacitly approved by the board.', '该计划得到了董事会的默认批准。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 5, 'taciturnity', '/ˌtæsɪˈtɜːrnəti/', 'taciturn (沉默寡言的) + ity → 沉默寡言的性格', 'n.', '沉默寡言；寡言少语', 'GRE', 'His taciturnity made him seem unfriendly.', '他的沉默寡言让他显得不太友好。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 6, 'reticence', '/ˈretɪsns/', 'reticent (沉默寡言的) + ce → 不愿多说的态度', 'n.', '沉默寡言；矜持', 'GRE', 'Her reticence made it hard to know her thoughts.', '她的沉默寡言让人很难了解她的想法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 7, 'reticently', '/ˈretɪsntli/', 'reticent (沉默寡言的) + ly → 沉默保留地', 'adv.', '沉默寡言地；有所保留地', 'GRE', 'He reticently answered the reporter questions.', '他沉默寡言地回答了记者的问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tac-/-tacit-'), 8, 'tacitness', '/ˈtæsɪtnəs/', 'tacit (心照不宣的) + ness → 心照不宣的性质', 'n.', '心照不宣；沉默的状态', 'GRE', 'The tacitness of their agreement avoided conflict.', '他们心照不宣的默契避免了冲突。', 0, 0);

-- 378. -tim- (恐惧)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tim-', '恐惧', 'tim 恐惧胆怯害怕明，胆小的胆怯恐吓清，恐吓胆怯地畏缩的恐吓的在，吓人的记分明。', 378);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tim-'), 1, 'timid', '/ˈtɪmɪd/', 'tim (恐惧) + id → 容易害怕胆小的', 'adj.', '胆小的；羞怯的', '四级/托业', 'The timid child hid behind her mother.', '这个胆小的孩子躲在母亲身后。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 2, 'timidity', '/tɪˈmɪdəti/', 'timid (胆小的) + ity → 胆小害怕的性格', 'n.', '胆怯；羞怯', '六级/雅思', 'He overcame his timidity to give the speech.', '他克服了自己的胆怯发表了演讲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 3, 'intimidate', '/ɪnˈtɪmɪdeɪt/', 'in (向内) + tim (恐惧) + idate → 使对方心生恐惧', 'v.', '恐吓；威胁；使胆怯', '六级/雅思', 'The bullies tried to intimidate the new student.', '恶霸们试图恐吓这名新生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 4, 'timorous', '/ˈtɪmərəs/', 'tim (恐惧) + orous → 充满恐惧胆怯的', 'adj.', '胆小的；畏缩的', 'GRE', 'She gave a timorous smile before leaving.', '她在离开前露出了一个胆怯的微笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 5, 'intimidation', '/ɪnˌtɪmɪˈdeɪʃn/', 'intimidate (恐吓) + ion → 恐吓的行为', 'n.', '恐吓；威胁', '六级/雅思', 'Witnesses reported acts of intimidation.', '目击者报告了恐吓行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 6, 'timidly', '/ˈtɪmɪdli/', 'timid (胆小的) + ly → 胆怯地', 'adv.', '胆怯地；羞怯地', '六级/雅思', 'She timidly raised her hand to ask a question.', '她胆怯地举手提问。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 7, 'timorously', '/ˈtɪmərəsli/', 'timorous (胆小的) + ly → 畏缩胆怯地', 'adv.', '胆怯地；畏缩地', 'GRE', 'He timorously approached the stage.', '他畏畏缩缩地走向舞台。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tim-'), 8, 'intimidating', '/ɪnˈtɪmɪdeɪtɪŋ/', 'intimidate (恐吓) + ing → 令人感到害怕的', 'adj.', '令人胆怯的；吓人的', '六级/雅思', 'The interviewer had an intimidating presence.', '这位面试官气场令人感到胆怯。', 0, 0);

-- 379. -van- (空/消失)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-van-', '空/消失', 'van 空虚无消失明，消失虚荣徒劳的清，正在消失的转瞬即逝的虚荣地在，转瞬即逝消失记分明。', 379);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-van-'), 1, 'vanish', '/ˈvænɪʃ/', 'van (空) + ish → 变空消失不见', 'v.', '消失；灭绝', '四级/托业', 'The magician made the rabbit vanish.', '魔术师让兔子消失了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 2, 'vanity', '/ˈvænəti/', 'van (空) + ity → 空虚的虚荣心', 'n.', '虚荣心；空虚；梳妆台', '六级/雅思', 'His vanity made him hard to work with.', '他的虚荣心让人很难与他共事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 3, 'vain', '/veɪn/', 'vain (=van 空虚) → 徒劳虚荣的', 'adj.', '徒劳的；自负虚荣的', '六级/雅思', 'All his efforts proved to be in vain.', '他所有的努力都证明是徒劳的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 4, 'evanescent', '/ˌevəˈnesnt/', 'e (向外) + van (空/消失) + escent → 逐渐消散消失的', 'adj.', '转瞬即逝的；易消失的', 'GRE', 'Fame can be an evanescent thing.', '名声可能是转瞬即逝的东西。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 5, 'vainly', '/ˈveɪnli/', 'vain (徒劳的) + ly → 徒劳地；虚荣地', 'adv.', '徒劳地；自负地', 'GRE', 'She vainly tried to fix the broken clock.', '她徒劳地试图修好这个坏掉的钟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 6, 'vanishing', '/ˈvænɪʃɪŋ/', 'vanish (消失) + ing → 正在消失的', 'adj.', '正在消失的；濒临绝迹的', '六级/雅思', 'There is a vanishing number of these birds left.', '这种鸟类所剩的数量正在消失减少。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 7, 'evanescence', '/ˌevəˈnesns/', 'evanescent (转瞬即逝的) + ce → 转瞬即逝的性质', 'n.', '短暂；易逝', 'GRE', 'The poem explores the evanescence of youth.', '这首诗探讨了青春的转瞬即逝。', 0, 0),
((SELECT id FROM root_units WHERE root = '-van-'), 8, 'vainglory', '/ˈveɪnɡlɔːri/', 'vain (虚荣的) + glory (荣耀) → 空虚自负的荣耀感', 'n.', '自负；虚荣（古雅用语）', 'GRE', 'His speech was full of vainglory and boasting.', '他的演讲充满了自负和吹嘘。', 0, 0);

-- 380. -cant-/-chant- (唱歌)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cant-/-chant-', '唱歌', 'cant chant 唱歌吟唱歌唱明，吟唱迷住咒语清，吟唱者迷人的魅惑的祛魅在，唱诗班记分明。', 380);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 1, 'chant', '/tʃænt/', 'chant (唱歌/吟诵) → 反复吟唱', 'n./v.', '圣歌；反复呼喊的口号；吟唱', '六级/雅思', 'The crowd began to chant the team name.', '人群开始反复高呼球队的名字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 2, 'enchant', '/ɪnˈtʃænt/', 'en (使) + chant (唱歌/施咒) → 用歌声咒语使人着迷', 'v.', '使着迷；对……施魔法', '六级/雅思', 'The fairy tale enchanted young readers.', '这个童话故事让年轻读者为之着迷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 3, 'enchantment', '/ɪnˈtʃæntmənt/', 'enchant (使着迷) + ment → 着迷的魔法状态', 'n.', '魔法；魅力；入迷', 'GRE', 'The garden had an air of enchantment.', '这座花园弥漫着一种迷人的魔力氛围。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 4, 'incantation', '/ˌɪnkænˈteɪʃn/', 'in (向内) + cant (唱歌) + ation → 口中吟唱的咒语', 'n.', '咒语；符咒', 'GRE', 'The witch muttered a strange incantation.', '女巫喃喃念出了一段奇怪的咒语。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 5, 'chanter', '/ˈtʃæntər/', 'chant (吟唱) + er → 吟唱的人', 'n.', '吟唱者；（风笛）主管', 'GRE', 'The lead chanter guided the hymn.', '主吟唱者引领着这首圣歌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 6, 'enchanting', '/ɪnˈtʃæntɪŋ/', 'enchant (使着迷) + ing → 迷人的', 'adj.', '迷人的；令人陶醉的', '六级/雅思', 'The valley offers an enchanting view.', '这个山谷呈现出一幅迷人的景色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 7, 'disenchant', '/ˌdɪsɪnˈtʃænt/', 'dis (去除) + enchant (施魔法) → 解除魔法使清醒', 'v.', '使不抱幻想；使清醒', 'GRE', 'The scandal disenchanted many loyal supporters.', '这起丑闻让许多忠实支持者清醒不再抱幻想。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cant-/-chant-'), 8, 'enchantress', '/ɪnˈtʃæntrəs/', 'enchant (施魔法) + ress → 施魔法迷惑人的女子', 'n.', '女巫；迷人的女子', 'GRE', 'In the story, an enchantress casts a spell.', '在这个故事中，一位女巫施了咒语。', 0, 0);

-- 381. -gran- (颗粒)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gran-', '颗粒', 'gran 颗粒谷粒颗粒状明，谷粒颗粒花岗岩颗粒状的清，石榴颗粒化根深蒂固的粮仓在，颗粒状记分明。', 381);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gran-'), 1, 'grain', '/ɡreɪn/', 'grain (=gran 颗粒) → 谷物的颗粒', 'n.', '谷物；颗粒', '四级/托业', 'Rice is the main grain grown here.', '大米是这里种植的主要谷物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 2, 'granule', '/ˈɡrænjuːl/', 'gran (颗粒) + ule (小) → 微小的颗粒', 'n.', '颗粒；细粒', '六级/雅思', 'Add a few granules of sugar to the mix.', '在混合物中加入几粒糖的颗粒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 3, 'granite', '/ˈɡrænɪt/', 'gran (颗粒) + ite → 呈颗粒状质地的岩石', 'n.', '花岗岩', '六级/雅思', 'The kitchen counter is made of granite.', '厨房台面是用花岗岩制成的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 4, 'granular', '/ˈɡrænjələr/', 'gran (颗粒) + ular → 呈颗粒状的', 'adj.', '颗粒状的', 'GRE', 'The soil has a coarse, granular texture.', '这种土壤质地粗糙，呈颗粒状。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 5, 'pomegranate', '/ˈpɑːmɪɡrænət/', 'pome (苹果状果实) + gran (颗粒) + ate → 内含许多籽粒的果实', 'n.', '石榴', '六级/雅思', 'She squeezed fresh pomegranate juice.', '她榨了新鲜的石榴汁。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 6, 'granulate', '/ˈɡrænjuleɪt/', 'gran (颗粒) + ulate → 使变成颗粒状', 'v.', '使成颗粒状', 'GRE', 'The sugar is granulated for easy mixing.', '这种糖被制成颗粒状以便于混合。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 7, 'ingrained', '/ɪnˈɡreɪnd/', 'in (向内) + grain (颗粒/纹理) + ed → 深深融入纹理结构中的', 'adj.', '根深蒂固的；渗入的', 'GRE', 'The habit is deeply ingrained in his daily life.', '这个习惯已经深深融入了他的日常生活。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gran-'), 8, 'granary', '/ˈɡrænəri/', 'gran (谷粒) + ary (场所) → 存放谷物的场所', 'n.', '谷仓；粮仓', 'GRE', 'The valley was once known as the granary of the region.', '这个山谷曾被称为该地区的粮仓。', 0, 0);

-- 382. -limin- (门槛)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-limin-', '门槛', 'limin 门槛阈值边界明，初步的潜意识的消除淘汰的清，边缘状态的潜意识地淘汰在，消除者记分明。', 382);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-limin-'), 1, 'preliminary', '/prɪˈlɪmɪneri/', 'pre (在……之前) + limin (门槛) + ary → 在正式进门之前的准备', 'adj./n.', '初步的；预备性的；预赛', '六级/雅思', 'They conducted a preliminary investigation.', '他们进行了一次初步调查。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 2, 'subliminal', '/sʌbˈlɪmɪnl/', 'sub (在……下面) + limin (门槛/意识阈值) + al → 低于意识阈值的', 'adj.', '潜意识的；下意识的', 'GRE', 'The ad used subliminal messaging techniques.', '这则广告使用了潜意识信息传递技巧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 3, 'eliminate', '/ɪˈlɪmɪneɪt/', 'e (向外) + limin (门槛) + ate → 推出门槛之外去除', 'v.', '消除；排除；淘汰', '四级/托业', 'The new rule will eliminate confusion.', '这项新规则将消除混乱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 4, 'liminal', '/ˈlɪmɪnl/', 'limin (门槛) + al → 处于两种状态之间门槛上的', 'adj.', '阈限的；过渡阶段的', 'GRE', 'The ceremony marks a liminal stage of life.', '这个仪式标志着人生的一个过渡阶段。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 5, 'elimination', '/ɪˌlɪmɪˈneɪʃn/', 'eliminate (消除) + ion → 消除的过程', 'n.', '消除；淘汰', '六级/雅思', 'The process of elimination narrowed the choices.', '排除法缩小了选择范围。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 6, 'preliminarily', '/prɪˈlɪmɪnerəli/', 'preliminary (初步的) + ly → 初步地', 'adv.', '初步地；预先地', 'GRE', 'The results were preliminarily confirmed.', '这些结果已初步得到确认。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 7, 'subliminally', '/sʌbˈlɪmɪnəli/', 'subliminal (潜意识的) + ly → 以潜意识方式', 'adv.', '潜意识地', 'GRE', 'The images worked subliminally on viewers.', '这些图像在潜意识层面影响了观众。', 0, 0),
((SELECT id FROM root_units WHERE root = '-limin-'), 8, 'eliminator', '/ɪˈlɪmɪneɪtər/', 'eliminate (消除) + or → 消除某事物的装置或人', 'n.', '消除器；淘汰者', 'GRE', 'The device acts as a static eliminator.', '这个装置起到静电消除器的作用。', 0, 0);

-- 383. -ov- (蛋/卵)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ov-', '蛋/卵', 'ov 蛋卵椭圆明，椭圆形的卵子卵巢卵生的清，排卵排卵卵形的蛋形的在，记分明。', 383);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ov-'), 1, 'oval', '/ˈoʊvl/', 'ov (蛋) + al → 蛋形的', 'adj./n.', '椭圆形的；椭圆形', '初中/托业', 'The table in the office has an oval shape.', '办公室里的桌子呈椭圆形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 2, 'ovum', '/ˈoʊvəm/', 'ov (蛋/卵) + um → 卵子', 'n.', '卵子；卵细胞', '六级/雅思', 'Fertilization occurs when sperm meets the ovum.', '当精子与卵子结合时就会发生受精。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 3, 'ovary', '/ˈoʊvəri/', 'ov (卵) + ary → 产生卵子的器官', 'n.', '卵巢；子房（植物学）', '六级/雅思', 'The ovary produces eggs in females.', '卵巢在女性体内产生卵子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 4, 'oviparous', '/oʊˈvɪpərəs/', 'ov (卵) + i + parous (产生的) → 通过产卵繁殖的', 'adj.', '卵生的', 'GRE', 'Birds and most reptiles are oviparous.', '鸟类和大多数爬行动物都是卵生的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 5, 'ovulate', '/ˈɑːvjuleɪt/', 'ov (卵) + ulate → 排出卵子', 'v.', '排卵', 'GRE', 'Women typically ovulate once a month.', '女性通常每月排卵一次。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 6, 'ovulation', '/ˌɑːvjuˈleɪʃn/', 'ovulate (排卵) + ion → 排卵的过程', 'n.', '排卵', 'GRE', 'Ovulation usually occurs mid-cycle.', '排卵通常发生在周期中段。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 7, 'ovoid', '/ˈoʊvɔɪd/', 'ov (蛋) + oid (像……的) → 像鸡蛋形状的', 'adj.', '卵形的；蛋形的', 'GRE', 'The seed has a smooth, ovoid shape.', '这颗种子呈光滑的卵形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ov-'), 8, 'ovate', '/ˈoʊveɪt/', 'ov (蛋/卵) + ate → 像鸡蛋形状的（多指叶片）', 'adj.', '卵形的（植物学术语）', 'GRE', 'The leaves of this plant are ovate in shape.', '这种植物的叶片呈卵形。', 0, 0);

-- 384. -pand-/-pans- (展开)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pand-/-pans-', '展开', 'pand pans 展开扩张扩大明，扩张扩张扩张的清，可扩展的可扩张的扩张地在，未扩张的记分明。', 384);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 1, 'expand', '/ɪkˈspænd/', 'ex (向外) + pand (展开) → 向外展开扩大', 'v.', '扩大；扩展；膨胀', '四级/托业', 'The company plans to expand overseas.', '公司计划向海外扩展。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 2, 'expansion', '/ɪkˈspænʃn/', 'expand (扩大) + ion → 扩大的过程', 'n.', '扩张；扩大', '六级/雅思', 'The economic expansion created new jobs.', '经济扩张创造了新的就业岗位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 3, 'expanse', '/ɪkˈspæns/', 'ex (向外) + pans (展开) + e → 展开的广阔区域', 'n.', '广阔的区域；一片', '六级/雅思', 'They gazed at the vast expanse of desert.', '他们凝望着这片辽阔的沙漠。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 4, 'expansive', '/ɪkˈspænsɪv/', 'expand (扩大) + ive → 广阔开阔的', 'adj.', '广阔的；开阔健谈的', 'GRE', 'He gave an expansive view of the city.', '他展现了这座城市的开阔景象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 5, 'expandable', '/ɪkˈspændəbl/', 'expand (扩大) + able → 可以扩展的', 'adj.', '可扩展的', 'GRE', 'The software has expandable storage options.', '这款软件有可扩展的存储选项。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 6, 'expansible', '/ɪkˈspænsəbl/', 'expand (扩大) + ible → 能够膨胀扩张的', 'adj.', '可膨胀的；可扩张的', 'GRE', 'The material is expansible under heat.', '这种材料在受热时可膨胀。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 7, 'expansively', '/ɪkˈspænsɪvli/', 'expansive (开阔的) + ly → 开阔广泛地', 'adv.', '广泛地；开阔地', 'GRE', 'He talked expansively about his travel plans.', '他畅谈了自己的旅行计划。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pand-/-pans-'), 8, 'unexpanded', '/ˌʌnɪkˈspændɪd/', 'un (未) + expand (扩大) + ed → 未经扩展的', 'adj.', '未扩展的', 'GRE', 'The unexpanded file is only a few kilobytes.', '未解压的文件只有几千字节。', 0, 0);

-- 385. -press- (压力)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-press-', '压力', 'press 压力挤压按压明，压力压缩给人印象深刻的印象清，沮丧印象压制在，表达记分明。', 385);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-press-'), 1, 'press', '/pres/', 'press (压) → 按压；挤压', 'v./n.', '按压；压制；新闻界', '初中/托业', 'Press the button to start the machine.', '按下按钮启动机器。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 2, 'pressure', '/ˈpreʃər/', 'press (压) + ure → 施加的压力', 'n./v.', '压力；压强；施压', '初中/托业', 'She is under a lot of pressure at work.', '她在工作中承受着很大的压力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 3, 'compress', '/kəmˈpres/', 'com (共同) + press (压) → 把东西压缩在一起', 'v.', '压缩；压紧', '六级/雅思', 'The software can compress large files.', '这款软件可以压缩大文件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 4, 'impress', '/ɪmˈpres/', 'im (向内) + press (压) → 在心里留下深刻印记', 'v.', '给……留下深刻印象', '四级/托业', 'Her performance impressed the judges.', '她的表演给评委留下了深刻印象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 5, 'depression', '/dɪˈpreʃn/', 'de (向下) + press (压) + ion → 被压向下的低落状态', 'n.', '抑郁；萧条；凹陷', '六级/雅思', 'He has struggled with depression for years.', '他多年来一直在与抑郁症作斗争。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 6, 'impression', '/ɪmˈpreʃn/', 'impress (留下印象) + ion → 留下的印象', 'n.', '印象；感想', '四级/托业', 'He made a good first impression.', '他给人留下了良好的第一印象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 7, 'suppress', '/səˈpres/', 'sub (在下面) + press (压) → 从下面压制住', 'v.', '压制；镇压；抑制', '六级/雅思', 'The government suppressed the protests.', '政府镇压了这些抗议活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-press-'), 8, 'express', '/ɪkˈspres/', 'ex (向外) + press (压) → 把内心想法压挤出来表达', 'v./adj./n.', '表达；快速的；快车', '初中/托业', 'She found it hard to express her feelings.', '她发现很难表达自己的感受。', 0, 0);

-- 386. -nect-/-nex- (连接)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nect-/-nex-', '连接', 'nect nex 连接联结附加明，连接连接断开附件清，相互连接重新连接断开连接的在，连接处记分明。', 386);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 1, 'connect', '/kəˈnekt/', 'con (共同) + nect (连接) → 把事物连接在一起', 'v.', '连接；联系', '初中/托业', 'Please connect the printer to the computer.', '请将打印机连接到电脑上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 2, 'connection', '/kəˈnekʃn/', 'connect (连接) + ion → 连接的关系', 'n.', '连接；关系；人脉', '四级/托业', 'There is a strong connection between diet and health.', '饮食与健康之间有着密切的联系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 3, 'disconnect', '/ˌdɪskəˈnekt/', 'dis (分开) + connect (连接) → 断开连接', 'v.', '断开连接；使分离', '六级/雅思', 'He disconnected the cable before moving the TV.', '他在移动电视之前断开了电缆连接。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 4, 'annex', '/əˈneks/', 'an (向) + nex (连接) → 连接并入', 'v./n.', '吞并；附加；附属建筑', '六级/雅思', 'The empire annexed the neighboring territory.', '这个帝国吞并了邻近的领土。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 5, 'connective', '/kəˈnektɪv/', 'connect (连接) + ive → 起连接作用的', 'adj./n.', '连接的；连接词', 'GRE', 'Connective tissue supports the body structure.', '结缔组织支撑着身体结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 6, 'interconnect', '/ˌɪntərkəˈnekt/', 'inter (相互) + connect (连接) → 相互连接起来', 'v.', '使互相连接', 'GRE', 'The highways interconnect major cities.', '这些高速公路将主要城市连接起来。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 7, 'reconnect', '/ˌriːkəˈnekt/', 're (重新) + connect (连接) → 重新连接起来', 'v.', '重新连接', '六级/雅思', 'She reconnected with an old friend online.', '她在网上和一位老朋友重新取得了联系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nect-/-nex-'), 8, 'disconnected', '/ˌdɪskəˈnektɪd/', 'disconnect (断开连接) + ed → 已经断开连接的', 'adj.', '不连贯的；断开的', 'GRE', 'His speech felt disconnected and confusing.', '他的演讲感觉不连贯，令人困惑。', 0, 0);

-- 387. -curv- (弯曲)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-curv-', '弯曲', 'curv 弯曲曲线曲率明，曲线曲率性感的弯曲的清，曲线形的弯道有曲线的曲线优美地在，记分明。', 387);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-curv-'), 1, 'curve', '/kɜːrv/', 'curv (弯曲) + e → 弯曲的线条', 'n./v.', '曲线；弯道；弯曲', '初中/托业', 'The road curves sharply to the left.', '这条路急剧向左弯曲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 2, 'curvature', '/ˈkɜːrvətʃər/', 'curv (弯曲) + ature → 弯曲的程度', 'n.', '弯曲；曲率', '六级/雅思', 'The spine curvature was corrected with surgery.', '脊柱弯曲通过手术得到了矫正。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 3, 'curvy', '/ˈkɜːrvi/', 'curv (弯曲) + y → 弯弯曲曲的', 'adj.', '弯曲的；曲线优美的', '六级/雅思', 'The mountain road is narrow and curvy.', '这条山路又窄又弯曲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 4, 'curvaceous', '/kɜːrˈveɪʃəs/', 'curv (曲线) + aceous → 曲线丰满性感的', 'adj.', '身材丰满有曲线美的', 'GRE', 'The sculpture depicts a curvaceous figure.', '这座雕塑描绘了一个曲线优美的身形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 5, 'curvilinear', '/ˌkɜːrvɪˈlɪniər/', 'curvi (弯曲) + linear (线的) → 由曲线构成的', 'adj.', '曲线的；由曲线组成的', 'GRE', 'The building has a curvilinear facade.', '这座建筑拥有曲线造型的外观。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 6, 'curving', '/ˈkɜːrvɪŋ/', 'curve (弯曲) + ing → 正在弯曲延伸的', 'adj.', '弯曲延伸的', '六级/雅思', 'They followed the curving path through the woods.', '他们沿着蜿蜒的小路穿过树林。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 7, 'recurve', '/riːˈkɜːrv/', 're (反复) + curve (弯曲) → 向后反向弯曲', 'v./adj.', '反曲；向后弯曲的', 'GRE', 'The archer used a recurve bow in competition.', '这位射手在比赛中使用了反曲弓。', 0, 0),
((SELECT id FROM root_units WHERE root = '-curv-'), 8, 'curvaceously', '/kɜːrˈveɪʃəsli/', 'curvaceous (曲线优美的) + ly → 以曲线优美的方式', 'adv.', '曲线优美地', 'GRE', 'The dress fit curvaceously around her waist.', '这条裙子优美地勾勒出她的腰部曲线。', 0, 0);

-- 388. -vuls- (抽搐/猛拉)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vuls-', '抽搐/猛拉', 'vuls 抽搐猛拉痉挛明，抽搐惊厥反感反感的清，痉挛性地反感的抗惊厥药抗惊厥的在，惊厥记分明。', 388);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-vuls-'), 1, 'convulse', '/kənˈvʌls/', 'con (完全) + vuls (抽搐) + e → 全身剧烈抽搐', 'v.', '使抽搐；使震动', 'GRE', 'The patient began to convulse violently.', '病人开始剧烈抽搐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 2, 'convulsion', '/kənˈvʌlʃn/', 'convulse (抽搐) + ion → 抽搐发作', 'n.', '惊厥；抽搐；剧变', '六级/雅思', 'The baby suffered a febrile convulsion.', '这个婴儿出现了热性惊厥。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 3, 'revulsion', '/rɪˈvʌlʃn/', 're (向后) + vuls (猛拉) + ion → 内心被猛烈拉扯产生的厌恶感', 'n.', '强烈的反感；厌恶', 'GRE', 'She felt a wave of revulsion at the sight.', '看到那一幕她感到一阵强烈的厌恶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 4, 'convulsive', '/kənˈvʌlsɪv/', 'convulse (抽搐) + ive → 痉挛性的', 'adj.', '痉挛性的；剧烈的', 'GRE', 'He broke into convulsive laughter.', '他突然爆发出剧烈的狂笑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 5, 'convulsively', '/kənˈvʌlsɪvli/', 'convulsive (痉挛性的) + ly → 痉挛剧烈地', 'adv.', '痉挛性地；剧烈地', 'GRE', 'Her body shook convulsively with sobs.', '她的身体因抽泣而剧烈颤抖。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 6, 'convulsant', '/kənˈvʌlsənt/', 'convulse (抽搐) + ant → 引起抽搐的物质', 'n./adj.', '惊厥剂；引起惊厥的', 'GRE', 'The drug acts as a convulsant in high doses.', '这种药物在高剂量下会引起惊厥。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 7, 'revulsive', '/rɪˈvʌlsɪv/', 'revulsion (反感) + ive → 引起强烈反感的', 'adj.', '引起反感的；使人厌恶的', 'GRE', 'The images had a revulsive effect on viewers.', '这些画面让观众产生了强烈的反感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-vuls-'), 8, 'anticonvulsant', '/ˌæntikənˈvʌlsənt/', 'anti (对抗) + convulsant (惊厥剂) → 对抗抽搐惊厥的药物', 'n./adj.', '抗惊厥药；抗惊厥的', 'GRE', 'Doctors prescribed an anticonvulsant medication.', '医生开了一种抗惊厥药物。', 0, 0);

-- 389. -front- (前额/面对)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-front-', '前额/面对', 'front 前额面对前方明，前面对抗前线边界清，前沿对峙前额的厚颜无耻在，当面对质记分明。', 389);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-front-'), 1, 'front', '/frʌnt/', 'front (前额/前面) → 事物的正面', 'n./adj.', '前面；正面；前线', '初中/托业', 'Please stand at the front of the line.', '请站在队伍前面。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 2, 'confront', '/kənˈfrʌnt/', 'con (共同) + front (面对) → 面对面对抗', 'v.', '面对；对抗；直面', '六级/雅思', 'She confronted him about the missing money.', '她就丢失的钱财与他当面对质。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 3, 'affront', '/əˈfrʌnt/', 'af (向) + front (面对) → 当面冒犯', 'n./v.', '侮辱；冒犯', 'GRE', 'His comment was seen as an affront to her dignity.', '他的评论被视为对她尊严的冒犯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 4, 'frontier', '/frʌnˈtɪr/', 'front (前方/边界) + ier → 国土最前方的边界', 'n.', '边境；边疆；前沿领域', '六级/雅思', 'Scientists are pushing the frontier of medicine.', '科学家们正在拓展医学的前沿领域。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 5, 'forefront', '/ˈfɔːrfrʌnt/', 'fore (在前) + front (前面) → 最前沿的位置', 'n.', '最前沿；最重要的位置', 'GRE', 'The company remains at the forefront of innovation.', '该公司始终处于创新的最前沿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 6, 'confrontation', '/ˌkɑːnfrənˈteɪʃn/', 'confront (对抗) + ation → 对抗冲突的局面', 'n.', '对抗；冲突', '六级/雅思', 'The meeting ended in a heated confrontation.', '这次会议以激烈的对抗冲突收场。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 7, 'frontal', '/ˈfrʌntl/', 'front (前面) + al → 前方的', 'adj.', '前面的；正面的；额部的', 'GRE', 'The soldiers launched a frontal attack.', '士兵们发动了正面进攻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-front-'), 8, 'effrontery', '/ɪˈfrʌntəri/', 'ef (向外) + front (前额/脸面) + ery → 厚着脸皮毫不羞愧地表现出来', 'n.', '厚颜无耻；放肆', 'GRE', 'He had the effrontery to ask for a raise.', '他厚着脸皮要求加薪。', 0, 0);

-- 390. -verg- (边缘/倾向)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-verg-', '边缘/倾向', 'verg 边缘倾向趋向明，边缘分歧汇聚趋同的清，分歧的汇聚的边缘地带正在趋向的在，趋同性记分明。', 390);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-verg-'), 1, 'verge', '/vɜːrdʒ/', 'verg (边缘) + e → 事物的边界边缘', 'n./v.', '边缘；趋向', '六级/雅思', 'The company was on the verge of bankruptcy.', '这家公司濒临破产的边缘。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 2, 'diverge', '/daɪˈvɜːrdʒ/', 'di (分开) + verg (倾向) + e → 朝不同方向分开延伸', 'v.', '分歧；分叉；偏离', '六级/雅思', 'Their opinions began to diverge sharply.', '他们的意见开始出现明显分歧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 3, 'converge', '/kənˈvɜːrdʒ/', 'con (共同) + verg (倾向) + e → 朝共同方向汇聚', 'v.', '汇聚；聚集', '六级/雅思', 'All roads converge at the city center.', '所有道路都汇聚在市中心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 4, 'convergence', '/kənˈvɜːrdʒəns/', 'converge (汇聚) + ence → 汇聚的现象', 'n.', '汇聚；趋同', 'GRE', 'The convergence of ideas sparked innovation.', '思想的汇聚激发了创新。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 5, 'divergence', '/daɪˈvɜːrdʒəns/', 'diverge (分歧) + ence → 分歧的现象', 'n.', '分歧；偏离', 'GRE', 'There is a clear divergence between the two theories.', '这两种理论之间存在明显的分歧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 6, 'divergent', '/daɪˈvɜːrdʒənt/', 'diverge (分歧) + ent → 分歧偏离的', 'adj.', '分歧的；不同的', '六级/雅思', 'The two groups have divergent interests.', '这两个群体有着不同的利益诉求。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 7, 'convergent', '/kənˈvɜːrdʒənt/', 'converge (汇聚) + ent → 汇聚趋同的', 'adj.', '汇聚的；趋同的', 'GRE', 'Scientists observed convergent evolution in species.', '科学家们观察到了物种的趋同进化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-verg-'), 8, 'verging', '/ˈvɜːrdʒɪŋ/', 'verge (趋向) + ing → 正在趋向边缘的', 'adj.', '濒临……边缘的', 'GRE', 'His mood was verging on despair.', '他的情绪已接近绝望的边缘。', 0, 0);

-- ========================================================
-- Batch 21: Roots 391 to 420 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根，
-- 部分词根已较为生僻/专业，词根资源池趋于稀缺）
-- ========================================================

-- 391. -ambul- (走)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ambul-', '走', 'ambul 走行走走动明，救护车漫步前言梦游者清，可走动的婴儿车夜游症步行的在，记分明。', 391);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ambul-'), 1, 'ambulance', '/ˈæmbjələns/', 'ambul (走/移动) + ance → 可移动的医疗救助车', 'n.', '救护车', '初中/托业', 'The ambulance arrived within minutes.', '救护车几分钟内就赶到了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 2, 'amble', '/ˈæmbl/', 'ambul (走) + e → 悠闲地走', 'v./n.', '漫步；缓行', '六级/雅思', 'They ambled along the beach at sunset.', '他们在日落时沿着海滩漫步。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 3, 'perambulate', '/pərˈæmbjuleɪt/', 'per (贯穿) + ambul (走) + ate → 走遍各处', 'v.', '漫游；巡视', 'GRE', 'He loves to perambulate the old city streets.', '他喜欢漫步在老城区的街道上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 4, 'ambulatory', '/ˈæmbjələtɔːri/', 'ambul (走) + atory → 能够走动的', 'adj.', '能走动的；门诊的', 'GRE', 'The patient is now fully ambulatory.', '病人现在已经能够完全自主走动了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 5, 'somnambulist', '/sɑːmˈnæmbjəlɪst/', 'somn (睡眠) + ambul (走) + ist → 睡着时走动的人', 'n.', '梦游者', 'GRE', 'The somnambulist walked calmly through the house.', '这位梦游者平静地走过了房子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 6, 'perambulator', '/pərˈæmbjuleɪtər/', 'perambulate (漫步) + or → 推着走动的婴儿车', 'n.', '婴儿车（英式用语，常简称pram）', 'GRE', 'The nanny pushed the perambulator through the park.', '保姆推着婴儿车穿过公园。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 7, 'preamble', '/ˈpriːæmbl/', 'pre (在……之前) + ambul (走) + e → 正文之前先行走出的引言', 'n.', '序言；前言', 'GRE', 'The preamble explains the purpose of the law.', '序言阐明了该法律的目的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambul-'), 8, 'ambulant', '/ˈæmbjələnt/', 'ambul (走) + ant → 能行走的', 'adj.', '可走动的；非卧床的', 'GRE', 'Ambulant patients do not need a wheelchair.', '可自主行走的病人不需要轮椅。', 0, 0);

-- 392. -cort- (皮/树皮)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cort-', '皮/树皮', 'cort 皮树皮外层明，皮质软木皮质的清，皮质类固醇皮质下的新皮质去皮在，皮质激素记分明。', 392);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cort-'), 1, 'cortex', '/ˈkɔːrteks/', 'cort (外层/皮) + ex → 大脑的外层组织', 'n.', '皮层；大脑皮质', '六级/雅思', 'The cerebral cortex controls higher thinking.', '大脑皮层控制着高级思维。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 2, 'cortical', '/ˈkɔːrtɪkl/', 'cort (皮质) + ical → 皮质的', 'adj.', '皮质的；外皮的', 'GRE', 'Cortical activity increases during learning.', '学习时皮质活动会增加。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 3, 'cork', '/kɔːrk/', 'cork (=cort 树皮) → 栓皮栎树的树皮', 'n.', '软木塞；软木', '六级/雅思', 'He pulled the cork out of the wine bottle.', '他拔出了酒瓶上的软木塞。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 4, 'cortisone', '/ˈkɔːrtɪzoʊn/', 'cort (皮质) + isone → 肾上腺皮质分泌的激素', 'n.', '可的松（一种激素）', 'GRE', 'The doctor prescribed a cortisone injection.', '医生开了一针可的松注射。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 5, 'subcortical', '/sʌbˈkɔːrtɪkl/', 'sub (在下面) + cortical (皮质的) → 大脑皮质下方的', 'adj.', '皮质下的', 'GRE', 'The subcortical regions regulate basic emotions.', '皮质下区域调节基本情绪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 6, 'neocortex', '/ˌniːoʊˈkɔːrteks/', 'neo (新) + cortex (皮层) → 大脑中较新进化出的皮层', 'n.', '新皮层（大脑结构）', 'GRE', 'The neocortex is responsible for complex reasoning.', '新皮层负责复杂的推理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 7, 'corticosteroid', '/ˌkɔːrtɪkoʊˈsterɔɪd/', 'cortico (皮质) + steroid (类固醇) → 肾上腺皮质分泌的类固醇激素', 'n.', '皮质类固醇', 'GRE', 'Corticosteroids help reduce inflammation.', '皮质类固醇有助于减轻炎症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cort-'), 8, 'decorticate', '/diːˈkɔːrtɪkeɪt/', 'de (去除) + cort (皮) + icate → 去除外皮', 'v.', '剥皮；去壳', 'GRE', 'Machines decorticate the rice before packaging.', '机器在包装前给大米去壳。', 0, 0);

-- 393. -fil-/-fili- (丝线)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-fil-/-fili-', '丝线', 'fil fili 丝线细丝线状明，文件灯丝使隶属档案清，隶属关系金银丝细工轮廓侧面未隶属的在，隶属公司记分明。', 393);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 1, 'file', '/faɪl/', 'fil (丝线/串起) + e → 用线串起的文件', 'n./v.', '文件；档案；归档', '初中/托业', 'Please file these documents alphabetically.', '请按字母顺序归档这些文件。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 2, 'filament', '/ˈfɪləmənt/', 'fil (丝线) + ament → 细细的丝状物', 'n.', '细丝；灯丝', '六级/雅思', 'The light bulb filament glows when heated.', '灯泡灯丝加热时会发光。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 3, 'affiliate', '/əˈfɪlieɪt/', 'af (向) + fili (丝线/子嗣) + ate → 像亲子关系般紧密联结', 'v./n.', '使隶属；使加入；附属机构', '六级/雅思', 'The local branch is affiliated with a national group.', '这个地方分支机构隶属于一个全国性组织。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 4, 'profile', '/ˈproʊfaɪl/', 'pro (向前) + fil (线条) + e → 用线条勾勒出的轮廓', 'n./v.', '轮廓；侧面像；简介；描述', '四级/托业', 'She updated her social media profile.', '她更新了自己的社交媒体简介。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 5, 'filigree', '/ˈfɪlɪɡriː/', 'fili (细丝) + gree → 用细丝制成的精致饰品', 'n.', '金银丝细工；精巧的装饰', 'GRE', 'The necklace features delicate silver filigree.', '这条项链以精致的银丝细工为特色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 6, 'filamentous', '/ˌfɪləˈmentəs/', 'filament (细丝) + ous → 丝状的', 'adj.', '丝状的', 'GRE', 'The algae has a filamentous structure.', '这种藻类具有丝状结构。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 7, 'affiliation', '/əˌfɪliˈeɪʃn/', 'affiliate (使隶属) + ion → 隶属的关系', 'n.', '隶属关系；加入', '六级/雅思', 'He has no political affiliation.', '他没有政治隶属关系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-fil-/-fili-'), 8, 'unaffiliated', '/ˌʌnəˈfɪlieɪtɪd/', 'un (不) + affiliate (隶属) + ed → 不隶属任何组织的', 'adj.', '无隶属关系的；独立的', 'GRE', 'She ran as an unaffiliated candidate.', '她以无党派隶属的候选人身份参选。', 0, 0);

-- 394. -herb- (草本植物)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-herb-', '草本植物', 'herb 草本植物草药明，草药的草药学家除草剂草本的清，草本植物学草药学药草味的在，记分明。', 394);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-herb-'), 1, 'herb', '/ɜːrb/', 'herb (草本植物) → 用于调味或药用的草本植物', 'n.', '草本植物；药草；香草', '四级/托业', 'She grows fresh herbs in her garden.', '她在花园里种植新鲜的香草。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 2, 'herbal', '/ˈɜːrbl/', 'herb (草药) + al → 草药的', 'adj.', '草药的；草本的', '六级/雅思', 'He prefers herbal tea to coffee.', '他更喜欢喝草本茶而不是咖啡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 3, 'herbicide', '/ˈɜːrbɪsaɪd/', 'herb (植物) + cide (杀) → 杀死杂草植物的化学品', 'n.', '除草剂', 'GRE', 'Farmers spray herbicide to control weeds.', '农民喷洒除草剂来控制杂草。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 4, 'herbaceous', '/ɜːrˈbeɪʃəs/', 'herb (草本植物) + aceous → 像草本植物的', 'adj.', '草本的；似草的', 'GRE', 'The garden features herbaceous perennials.', '这座花园以多年生草本植物为特色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 5, 'herbarium', '/hɜːrˈberiəm/', 'herb (植物) + arium (收藏场所) → 收藏干燥植物标本的地方', 'n.', '植物标本室（馆）', 'GRE', 'The university maintains a large herbarium.', '这所大学维护着一个大型植物标本室。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 6, 'herbology', '/hɜːrˈbɑːlədʒi/', 'herb (草药) + ology (学科) → 研究草药的学问', 'n.', '草药学', 'GRE', 'She studies traditional Chinese herbology.', '她研究传统中医草药学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 7, 'herbalist', '/ˈɜːrbəlɪst/', 'herb (草药) + alist → 研究使用草药的人', 'n.', '草药医生；草药学家', 'GRE', 'The herbalist recommended ginger for nausea.', '这位草药医生建议用姜来缓解恶心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-herb-'), 8, 'herby', '/ˈɜːrbi/', 'herb (香草) + y → 带有香草味的', 'adj.', '有药草味的（非正式用语）', 'GRE', 'The sauce has a fresh, herby flavor.', '这种酱汁有新鲜的草本风味。', 0, 0);

-- 395. -imit- (模仿)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-imit-', '模仿', 'imit 模仿仿效仿造明，模仿仿制品模仿者无法模仿的清，模仿性的模仿地可模仿的无法效仿地在，记分明。', 395);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-imit-'), 1, 'imitate', '/ˈɪmɪteɪt/', 'imit (模仿) + ate → 模仿他人的言行', 'v.', '模仿；仿效', '四级/托业', 'Children often imitate their parents behavior.', '孩子常常模仿父母的行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 2, 'imitation', '/ˌɪmɪˈteɪʃn/', 'imitate (模仿) + ion → 模仿的产物', 'n./adj.', '模仿；仿制品；人造的', '六级/雅思', 'The bag is a cheap imitation of a designer brand.', '这个包是名牌的廉价仿制品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 3, 'imitator', '/ˈɪmɪteɪtər/', 'imitate (模仿) + or → 从事模仿的人', 'n.', '模仿者；仿效者', 'GRE', 'The comedian is a skilled celebrity imitator.', '这位喜剧演员是个擅长模仿名人的高手。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 4, 'inimitable', '/ɪˈnɪmɪtəbl/', 'in (不) + imit (模仿) + able → 无法被模仿的', 'adj.', '无法效仿的；独一无二的', 'GRE', 'She performed the song in her inimitable style.', '她以自己独一无二的风格演唱了这首歌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 5, 'imitative', '/ˈɪmɪteɪtɪv/', 'imitate (模仿) + ive → 模仿性质的', 'adj.', '模仿的；仿效的', 'GRE', 'The young artist work is still largely imitative.', '这位年轻艺术家的作品在很大程度上仍是模仿性的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 6, 'imitatively', '/ˈɪmɪteɪtɪvli/', 'imitative (模仿的) + ly → 模仿性地', 'adv.', '模仿地', 'GRE', 'The young bird sang imitatively at first.', '这只小鸟一开始模仿性地歌唱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 7, 'imitable', '/ˈɪmɪtəbl/', 'imit (模仿) + able → 可以被模仿的', 'adj.', '可模仿的', 'GRE', 'His leadership style is widely imitable.', '他的领导风格被广泛效仿。', 0, 0),
((SELECT id FROM root_units WHERE root = '-imit-'), 8, 'inimitably', '/ɪˈnɪmɪtəbli/', 'inimitable (无法效仿的) + ly → 以无法效仿的方式', 'adv.', '独特地；无可比拟地', 'GRE', 'She danced inimitably, unlike anyone else.', '她的舞姿独一无二，无人能及。', 0, 0);

-- 396. -integr- (完整)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-integr-', '完整', 'integr 完整完全未受损明，整合积分完整性分裂解体清，整合的重新融入解体瓦解整合性的在，记分明。', 396);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-integr-'), 1, 'integrate', '/ˈɪntɪɡreɪt/', 'integr (完整) + ate → 使各部分融合成完整一体', 'v.', '使融合；整合', '六级/雅思', 'The new system integrates well with existing software.', '这个新系统与现有软件整合得很好。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 2, 'integral', '/ˈɪntɪɡrəl/', 'integr (完整) + al → 构成完整整体所必需的', 'adj./n.', '不可或缺的；完整的；积分（数学）', '六级/雅思', 'Trust is integral to any relationship.', '信任是任何关系中不可或缺的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 3, 'integrity', '/ɪnˈteɡrəti/', 'integr (完整) + ity → 品格或结构的完整无损', 'n.', '正直；诚信；完整性', '六级/雅思', 'He is known for his honesty and integrity.', '他以诚实正直而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 4, 'disintegrate', '/dɪsˈɪntɪɡreɪt/', 'dis (分开) + integrate (使完整) → 使完整的东西分裂瓦解', 'v.', '瓦解；解体；崩溃', '六级/雅思', 'The old building began to disintegrate over time.', '这座老建筑随着时间推移开始瓦解。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 5, 'integration', '/ˌɪntɪˈɡreɪʃn/', 'integrate (整合) + ion → 整合的过程', 'n.', '一体化；融合', '六级/雅思', 'Economic integration benefits both countries.', '经济一体化使两国都受益。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 6, 'reintegrate', '/riːˈɪntɪɡreɪt/', 're (重新) + integrate (融合) → 重新融入整体', 'v.', '使重新融入；使复原', 'GRE', 'The program helps prisoners reintegrate into society.', '该项目帮助囚犯重新融入社会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 7, 'disintegration', '/dɪsˌɪntɪˈɡreɪʃn/', 'disintegrate (瓦解) + ion → 瓦解崩溃的过程', 'n.', '瓦解；崩溃', 'GRE', 'The empire faced gradual disintegration.', '这个帝国面临着逐渐瓦解。', 0, 0),
((SELECT id FROM root_units WHERE root = '-integr-'), 8, 'integrative', '/ˈɪntɪɡreɪtɪv/', 'integrate (整合) + ive → 具有整合性质的', 'adj.', '整合性的；综合的', 'GRE', 'The clinic offers an integrative approach to health.', '这家诊所提供整合性的健康治疗方法。', 0, 0);

-- 397. -mod-/-moder- (方式/适度)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mod-/-moder-', '方式/适度', 'mod moder 方式适度模式明，模式模特修改现代的清，适应谦虚适中的调节器适度记分明。', 397);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 1, 'mode', '/moʊd/', 'mod (方式) + e → 行事的方式', 'n.', '方式；模式；样式', '四级/托业', 'Switch the phone to silent mode.', '把手机调成静音模式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 2, 'model', '/ˈmɑːdl/', 'mod (方式/样式) + el → 按一定样式制作的范本', 'n./v.', '模型；模特；榜样；模拟', '初中/托业', 'He built a model airplane from scratch.', '他从零开始制作了一架模型飞机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 3, 'modify', '/ˈmɑːdɪfaɪ/', 'mod (方式) + ify (使) → 改变方式', 'v.', '修改；更改', '四级/托业', 'They modified the plan to reduce costs.', '他们修改了计划以降低成本。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 4, 'moderate', '/ˈmɑːdərət/', 'moder (适度) + ate → 处于适度不过分的状态', 'adj./v.', '适度的；温和的；主持（会议）', '四级/托业', 'He takes a moderate amount of exercise daily.', '他每天进行适度的锻炼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 5, 'modern', '/ˈmɑːdərn/', 'mod (当前方式) + ern → 符合当前时尚方式的', 'adj.', '现代的；当代的', '初中/托业', 'The museum displays modern art.', '这家博物馆展出现代艺术作品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 6, 'modification', '/ˌmɑːdɪfɪˈkeɪʃn/', 'modify (修改) + ication → 修改的结果', 'n.', '修改；改变', '六级/雅思', 'The engine requires minor modifications.', '这台发动机需要进行小幅修改。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 7, 'accommodate', '/əˈkɑːmədeɪt/', 'ac (向) + com (共同) + mod (适度方式) + ate → 调整到彼此都合适的方式', 'v.', '容纳；使适应；为……提供便利', '六级/雅思', 'The hotel can accommodate up to 200 guests.', '这家酒店最多可容纳200位客人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mod-/-moder-'), 8, 'modest', '/ˈmɑːdɪst/', 'mod (适度) + est → 保持在适度范围内的', 'adj.', '谦虚的；适度的；朴素的', '六级/雅思', 'Despite her success, she remains modest.', '尽管取得了成功，她依然保持谦虚。', 0, 0);

-- 398. -nerv- (神经/勇气)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nerv-', '神经/勇气', 'nerv 神经勇气筋腱明，神经紧张的使衰弱使紧张清，使惊恐神经支配神经紧张地没有勇气的在，记分明。', 398);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-nerv-'), 1, 'nerve', '/nɜːrv/', 'nerv (神经/筋腱) + e → 传导信号的神经', 'n.', '神经；勇气；神经紧张', '初中/托业', 'It takes nerve to speak in public.', '在公众面前讲话需要勇气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 2, 'nervous', '/ˈnɜːrvəs/', 'nerv (神经) + ous → 神经紧张的', 'adj.', '紧张的；神经质的；神经的', '初中/托业', 'She felt nervous before the interview.', '面试前她感到很紧张。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 3, 'enervate', '/ˈenərveɪt/', 'e (去除) + nerv (勇气/力量) + ate → 抽去力量使衰弱', 'v.', '使衰弱；使失去活力', 'GRE', 'The heat enervated the hikers by noon.', '到了中午，酷热使徒步者们精疲力竭。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 4, 'nervously', '/ˈnɜːrvəsli/', 'nervous (紧张的) + ly → 紧张地', 'adv.', '紧张地', '四级/托业', 'He nervously tapped his fingers on the desk.', '他紧张地用手指敲打着桌子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 5, 'unnerve', '/ʌnˈnɜːrv/', 'un (剥夺) + nerve (勇气) → 使丧失勇气胆量', 'v.', '使胆怯；使失去信心', 'GRE', 'The sudden silence unnerved the crowd.', '突然的寂静让人群感到不安胆怯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 6, 'innervate', '/ɪˈnɜːrveɪt/', 'in (向内) + nerv (神经) + ate → 向器官输送神经', 'v.', '向……提供神经；神经支配', 'GRE', 'Nerves innervate the muscles of the arm.', '神经为手臂的肌肉提供神经支配。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 7, 'nerveless', '/ˈnɜːrvləs/', 'nerve (勇气) + less (无) → 没有勇气胆量的', 'adj.', '没有勇气的；麻木的', 'GRE', 'Fear left him nerveless and unable to move.', '恐惧让他变得麻木，无法动弹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-nerv-'), 8, 'nervy', '/ˈnɜːrvi/', 'nerve (胆量) + y → 大胆放肆的（非正式）', 'adj.', '大胆的；放肆的；神经质的', 'GRE', 'That was a nervy thing to say to your boss.', '对老板说这样的话真是太大胆放肆了。', 0, 0);

-- 399. -omen-/-omin- (预兆)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-omen-/-omin-', '预兆', 'omen omin 预兆征兆凶兆明，预兆不祥的憎恶令人厌恶的清，不祥地可憎的可憎地不祥的程度在，记分明。', 399);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 1, 'omen', '/ˈoʊmən/', 'omen (预兆) → 预示未来的征兆', 'n.', '预兆；征兆', '六级/雅思', 'Some consider a black cat a bad omen.', '有些人认为黑猫是不祥的预兆。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 2, 'ominous', '/ˈɑːmɪnəs/', 'omin (预兆) + ous → 预示凶兆的', 'adj.', '不祥的；预示凶兆的', '六级/雅思', 'Dark clouds gathered in an ominous sky.', '乌云在不祥的天空中聚集。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 3, 'abominate', '/əˈbɑːmɪneɪt/', 'ab (离开) + omin (预兆) + ate → 把它当作凶兆般厌恶避开', 'v.', '憎恶；厌恶', 'GRE', 'She abominates any form of cruelty.', '她憎恶任何形式的残忍行为。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 4, 'abomination', '/əˌbɑːmɪˈneɪʃn/', 'abominate (憎恶) + ion → 令人憎恶的事物', 'n.', '令人憎恶的事物；憎恶', 'GRE', 'The new tower was called an architectural abomination.', '这座新塔楼被称为建筑上令人憎恶的败笔。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 5, 'ominously', '/ˈɑːmɪnəsli/', 'ominous (不祥的) + ly → 不祥地', 'adv.', '不祥地；险恶地', 'GRE', 'The sky grew ominously dark before the storm.', '暴风雨来临前天空变得不祥地阴暗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 6, 'abominable', '/əˈbɑːmɪnəbl/', 'abominate (憎恶) + able → 令人厌恶可憎的', 'adj.', '可憎的；极坏的', '六级/雅思', 'The weather conditions were simply abominable.', '这种天气条件简直糟糕透顶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 7, 'abominably', '/əˈbɑːmɪnəbli/', 'abominable (可憎的) + ly → 令人厌恶地', 'adv.', '可憎地；令人厌恶地', 'GRE', 'The staff were treated abominably by management.', '员工受到了管理层极其恶劣的对待。', 0, 0),
((SELECT id FROM root_units WHERE root = '-omen-/-omin-'), 8, 'ominousness', '/ˈɑːmɪnəsnəs/', 'ominous (不祥的) + ness → 不祥的程度', 'n.', '不祥；凶兆感', 'GRE', 'The ominousness of his tone worried her.', '他语气中的不祥之感让她感到担忧。', 0, 0);

-- 400. -ag-/-act- (做/驱动)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ag-/-act-', '做/驱动', 'ag act 做行动驱动明，行动积极的反应代理人清，议程办理交易敏捷的在，办理交易记分明。', 400);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 1, 'act', '/ækt/', 'act (做/行动) → 做出行为', 'v./n.', '行动；表演；法案', '初中/托业', 'It is time to act on this issue.', '是时候针对这个问题采取行动了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 2, 'action', '/ˈækʃn/', 'act (做) + ion → 做出的行为举动', 'n.', '行动；行为', '初中/托业', 'We need immediate action to solve this.', '我们需要立即采取行动来解决这个问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 3, 'active', '/ˈæktɪv/', 'act (行动) + ive → 积极行动的', 'adj.', '积极的；活跃的；在活动中的', '初中/托业', 'She leads an active and healthy lifestyle.', '她过着积极健康的生活方式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 4, 'react', '/riˈækt/', 're (回/反) + act (做) → 对某事做出反应性行为', 'v.', '反应；回应', '四级/托业', 'How did she react to the news?', '她对这个消息有什么反应？', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 5, 'agent', '/ˈeɪdʒənt/', 'ag (做/驱动) + ent → 代表他人做事的人', 'n.', '代理人；特工；动因', '四级/托业', 'Her literary agent negotiated the book deal.', '她的文学经纪人谈成了这笔出书交易。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 6, 'agenda', '/əˈdʒendə/', 'ag (做) + enda (需要做的事) → 需要处理的事项清单', 'n.', '议程；日程安排', '六级/雅思', 'Budget cuts are high on the agenda.', '预算削减是议程上的重要事项。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 7, 'transact', '/trænˈzækt/', 'trans (跨越) + act (做) → 跨越双方完成交易行为', 'v.', '办理（事务）；交易', 'GRE', 'They transacted business over the phone.', '他们通过电话办理了业务交易。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ag-/-act-'), 8, 'agile', '/ˈædʒl/', 'ag (驱动/行动) + ile → 能够敏捷行动的', 'adj.', '敏捷的；灵活的', '六级/雅思', 'The gymnast is remarkably agile.', '这位体操运动员异常敏捷。', 0, 0);

-- 401. -mob- (移动)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mob-', '移动', 'mob 移动移动性流动明，移动的移动性不能移动的使移动清，动员使动员复员暴民在，记分明。', 401);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mob-'), 1, 'mobile', '/ˈmoʊbl/', 'mob (移动) + ile → 能够移动的', 'adj./n.', '可移动的；移动电话', '初中/托业', 'He uses a mobile phone to stay connected.', '他用手机保持联系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 2, 'mobility', '/moʊˈbɪləti/', 'mobile (移动的) + ity → 移动的能力', 'n.', '流动性；移动能力', '六级/雅思', 'Social mobility remains a key policy issue.', '社会流动性仍然是一个关键政策问题。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 3, 'immobile', '/ɪˈmoʊbl/', 'im (不) + mobile (可移动的) → 不能移动的', 'adj.', '不能移动的；固定的', '六级/雅思', 'The injury left his leg immobile for weeks.', '这次受伤让他的腿好几周无法动弹。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 4, 'mobilize', '/ˈmoʊbəlaɪz/', 'mob (移动) + ilize → 使行动起来调动', 'v.', '动员；调动', '六级/雅思', 'The government mobilized troops to the border.', '政府调动军队前往边境。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 5, 'immobilize', '/ɪˈmoʊbəlaɪz/', 'im (使不) + mobile (移动的) + ize → 使无法移动', 'v.', '使固定不动；使瘫痪', 'GRE', 'Doctors immobilized his arm with a cast.', '医生用石膏固定了他的手臂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 6, 'mobilization', '/ˌmoʊbələˈzeɪʃn/', 'mobilize (动员) + ation → 动员调动的过程', 'n.', '动员；调动', 'GRE', 'The war required full mobilization of resources.', '这场战争需要全面动员资源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 7, 'demobilize', '/diːˈmoʊbəlaɪz/', 'de (解除) + mobilize (动员) → 解除军事调动状态', 'v.', '复员；遣散（军队）', 'GRE', 'Many soldiers were demobilized after the war.', '战后许多士兵被复员遣散。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mob-'), 8, 'mobster', '/ˈmɑːbstər/', 'mob (=mobile vulgus 流动的群众/暴徒团伙) + ster → 暴徒团伙中的成员', 'n.', '暴徒；黑帮分子', 'GRE', 'The film tells the story of a notorious mobster.', '这部电影讲述了一个臭名昭著的黑帮分子的故事。', 0, 0);

-- 402. -auto- (自己)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-auto-', '自己', 'auto 自己自动自身明，自动的自动化自传自动机清，亲笔签名自动驾驶仪自身免疫的独裁的在，记分明。', 402);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-auto-'), 1, 'automatic', '/ˌɔːtəˈmætɪk/', 'auto (自己) + matic → 自己运作不需人工的', 'adj.', '自动的', '初中/托业', 'The car has an automatic transmission.', '这辆车配有自动变速箱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 2, 'automation', '/ˌɔːtəˈmeɪʃn/', 'automatic (自动的) + ion → 自动化的过程', 'n.', '自动化', '六级/雅思', 'Automation has transformed manufacturing.', '自动化改变了制造业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 3, 'autobiography', '/ˌɔːtəbaɪˈɑːɡrəfi/', 'auto (自己) + bio (生命) + graphy (书写) → 自己记述自己人生的书', 'n.', '自传', '六级/雅思', 'She wrote an autobiography about her career.', '她写了一本关于自己职业生涯的自传。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 4, 'automaton', '/ɔːˈtɑːmətən/', 'auto (自己) + maton (运转的机械) → 自主运转的机械装置', 'n.', '自动机；机器人', 'GRE', 'The ancient automaton could move its arms.', '这个古代的自动机能移动手臂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 5, 'autograph', '/ˈɔːtəɡræf/', 'auto (自己) + graph (书写) → 自己亲笔写下的签名', 'n./v.', '亲笔签名；（亲笔）签名', '四级/托业', 'Fans waited in line for the star autograph.', '粉丝们排队等待明星签名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 6, 'autopilot', '/ˈɔːtoʊpaɪlət/', 'auto (自动) + pilot (驾驶员) → 自动驾驶的装置', 'n.', '自动驾驶仪', '六级/雅思', 'The plane switched to autopilot at cruising altitude.', '飞机在巡航高度切换到了自动驾驶。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 7, 'autoimmune', '/ˌɔːtoʊɪˈmjuːn/', 'auto (自己) + immune (免疫的) → 免疫系统攻击自身的', 'adj.', '自身免疫的', 'GRE', 'She was diagnosed with an autoimmune disorder.', '她被诊断患有自身免疫性疾病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-auto-'), 8, 'autocratic', '/ˌɔːtəˈkrætɪk/', 'auto (自己) + crat (统治者) + ic → 独自一人统治的', 'adj.', '独裁的；专制的', 'GRE', 'The manager had an autocratic leadership style.', '这位经理有着独裁的领导风格。', 0, 0);

-- 403. -dys- (坏/困难)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dys-', '坏/困难', 'dys 坏困难异常明，阅读困难症肠炎消化不良情绪障碍清，吞咽困难萎缩症发育不良失调症在，记分明。', 403);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dys-'), 1, 'dyslexia', '/dɪsˈleksiə/', 'dys (困难) + lexia (词语/阅读) → 阅读理解词语有困难的状况', 'n.', '阅读障碍；诵读困难症', '六级/雅思', 'He was diagnosed with dyslexia in childhood.', '他在童年时被诊断患有阅读障碍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 2, 'dyslexic', '/dɪsˈleksɪk/', 'dyslexia (阅读障碍) + ic → 患有阅读障碍的', 'adj./n.', '诵读困难的；诵读困难症患者', '六级/雅思', 'Dyslexic students may benefit from extra reading time.', '诵读困难的学生可能从额外的阅读时间中受益。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 3, 'dysentery', '/ˈdɪsənteri/', 'dys (坏) + entery (肠道) → 肠道出现异常病变的疾病', 'n.', '痢疾', 'GRE', 'Dysentery can spread through contaminated water.', '痢疾可通过受污染的水传播。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 4, 'dyspepsia', '/dɪsˈpepsiə/', 'dys (困难) + pepsia (消化) → 消化不顺畅', 'n.', '消化不良', 'GRE', 'Spicy food gives him dyspepsia at night.', '辛辣食物会让他晚上消化不良。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 5, 'dysphoria', '/dɪsˈfɔːriə/', 'dys (坏) + phoria (情绪携带) → 承载着不适的负面情绪', 'n.', '烦躁不安；情绪障碍', 'GRE', 'The medication helped reduce her dysphoria.', '这种药物有助于缓解她的情绪障碍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 6, 'dysphagia', '/dɪsˈfeɪdʒiə/', 'dys (困难) + phagia (吞咽) → 吞咽困难', 'n.', '吞咽困难症', 'GRE', 'Dysphagia can make eating difficult.', '吞咽困难会让进食变得困难。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 7, 'dystrophy', '/ˈdɪstrəfi/', 'dys (坏) + trophy (营养/发育) → 营养或发育出现异常的疾病', 'n.', '营养障碍；萎缩症', 'GRE', 'Muscular dystrophy weakens the muscles over time.', '肌肉萎缩症会随着时间推移使肌肉变得虚弱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dys-'), 8, 'dysplasia', '/dɪsˈpleɪʒə/', 'dys (坏) + plasia (生长/形成) → 组织异常生长发育', 'n.', '发育不良；组织异常增生', 'GRE', 'The biopsy revealed early signs of dysplasia.', '活检显示出发育不良的早期迹象。', 0, 0);

-- 404. -eu- (好)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-eu-', '好', 'eu 好美好良好明，欣快感颂词委婉语安乐死清，优生学欣快的颂扬委婉的在，记分明。', 404);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-eu-'), 1, 'euphoria', '/juˈfɔːriə/', 'eu (好) + phoria (情绪携带) → 承载着美好愉悦的情绪', 'n.', '欣快感；极度幸福感', '六级/雅思', 'The victory brought a wave of euphoria.', '这场胜利带来了一阵欣快感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 2, 'eulogy', '/ˈjuːlədʒi/', 'eu (好) + logy (言辞) → 赞美逝者的美言', 'n.', '悼词；颂词', 'GRE', 'His son delivered a moving eulogy.', '他的儿子发表了一篇感人的悼词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 3, 'euphemism', '/ˈjuːfəmɪzəm/', 'eu (好) + phem (说话) + ism → 用美好的说法代替刺耳的话', 'n.', '委婉语', '六级/雅思', '"Pass away" is a euphemism for "die".', '"Pass away"是"die"（死）的委婉说法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 4, 'euthanasia', '/ˌjuːθəˈneɪʒə/', 'eu (好) + thanasia (死亡) → 没有痛苦的安详死亡', 'n.', '安乐死', 'GRE', 'The debate over euthanasia remains controversial.', '关于安乐死的辩论仍然存在争议。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 5, 'eugenics', '/juˈdʒenɪks/', 'eu (好) + genics (基因/出生) → 改善人类遗传品质的学说', 'n.', '优生学', 'GRE', 'Eugenics was widely discredited after misuse.', '优生学在被滥用后广受批判。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 6, 'euphoric', '/juˈfɔːrɪk/', 'euphoria (欣快感) + ic → 欣喜若狂的', 'adj.', '极度兴奋的；欣快的', '六级/雅思', 'Fans were euphoric after the championship win.', '夺冠后粉丝们欣喜若狂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 7, 'eulogize', '/ˈjuːlədʒaɪz/', 'eulogy (悼词/颂词) + ize → 发表赞美的言辞', 'v.', '颂扬；致悼词', 'GRE', 'Colleagues eulogized her years of service.', '同事们颂扬了她多年的工作贡献。', 0, 0),
((SELECT id FROM root_units WHERE root = '-eu-'), 8, 'euphemistic', '/ˌjuːfəˈmɪstɪk/', 'euphemism (委婉语) + istic → 委婉含蓄的', 'adj.', '委婉的；婉转的', 'GRE', 'He used euphemistic language to soften the bad news.', '他用委婉的语言来缓和这个坏消息。', 0, 0);

-- 405. -gon- (角)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gon-', '角', 'gon 角多边形角度明，多边形六边形五边形八边形清，对角线三角学七边形九边形在，记分明。', 405);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-gon-'), 1, 'polygon', '/ˈpɑːliɡɑːn/', 'poly (多) + gon (角) → 有多个角的图形', 'n.', '多边形', '六级/雅思', 'A hexagon is a six-sided polygon.', '六边形是一种六条边的多边形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 2, 'hexagon', '/ˈheksəɡɑːn/', 'hex (六) + gon (角) → 六个角的图形', 'n.', '六边形', '四级/托业', 'A beehive cell is shaped like a hexagon.', '蜂巢格呈六边形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 3, 'pentagon', '/ˈpentəɡɑːn/', 'penta (五) + gon (角) → 五个角的图形', 'n.', '五边形；（美国）五角大楼', '四级/托业', 'The building is shaped like a pentagon.', '这座建筑呈五边形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 4, 'octagon', '/ˈɑːktəɡɑːn/', 'octa (八) + gon (角) → 八个角的图形', 'n.', '八边形', '六级/雅思', 'A stop sign is shaped like an octagon.', '停车标志呈八边形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 5, 'diagonal', '/daɪˈæɡənl/', 'dia (穿过) + gon (角) + al → 穿过两个角的连线', 'adj./n.', '对角线的；对角线', '六级/雅思', 'Draw a diagonal line across the square.', '在正方形上画一条对角线。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 6, 'trigonometry', '/ˌtrɪɡəˈnɑːmətri/', 'tri (三) + gon (角) + ometry (测量学) → 研究三角形角度边长关系的学问', 'n.', '三角学', '六级/雅思', 'Trigonometry is essential for engineering.', '三角学对工程学至关重要。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 7, 'heptagon', '/ˈheptəɡɑːn/', 'hepta (七) + gon (角) → 七个角的图形', 'n.', '七边形', 'GRE', 'A heptagon has seven sides and angles.', '七边形有七条边和七个角。', 0, 0),
((SELECT id FROM root_units WHERE root = '-gon-'), 8, 'nonagon', '/ˈnɑːnəɡɑːn/', 'nona (九) + gon (角) → 九个角的图形', 'n.', '九边形', 'GRE', 'A nonagon has nine sides and nine angles.', '九边形有九条边和九个角。', 0, 0);

-- 406. -andr-/-gyn- (男人/女人)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-andr-/-gyn-', '男人/女人', 'andr gyn 男人女人性别明，机器人厌男症厌女症妇科学清，雌雄同体的厌女者妇科医生一夫多妻制在，记分明。', 406);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 1, 'android', '/ˈændrɔɪd/', 'andr (男人) + oid (像……的) → 像人一样的机器人', 'n.', '仿人机器人', '六级/雅思', 'The film features a humanlike android.', '这部电影塑造了一个像人一样的仿人机器人。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 2, 'misandry', '/mɪˈsændri/', 'mis (憎恶) + andr (男人) + y → 憎恶男性', 'n.', '厌男症；憎恶男性', 'GRE', 'The novel has been criticized for apparent misandry.', '这部小说因明显的厌男倾向而受到批评。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 3, 'misogyny', '/mɪˈsɑːdʒəni/', 'mis (憎恶) + gyn (女人) + y → 憎恶女性', 'n.', '厌女症；憎恶女性', '六级/雅思', 'The comedian faced backlash for misogyny.', '这位喜剧演员因厌女言论而遭到强烈反对。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 4, 'gynecology', '/ˌɡaɪnəˈkɑːlədʒi/', 'gyn (女人) + ecology (学科) → 研究女性生理的医学分科', 'n.', '妇科学', '六级/雅思', 'She specializes in gynecology at the hospital.', '她在医院专攻妇科学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 5, 'androgynous', '/ænˈdrɑːdʒənəs/', 'andr (男人) + gyn (女人) + ous → 兼具男女两性特征的', 'adj.', '雌雄同体的；中性的', 'GRE', 'The model has an androgynous fashion style.', '这位模特有着中性雌雄同体的时尚风格。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 6, 'misogynist', '/mɪˈsɑːdʒənɪst/', 'misogyny (厌女症) + ist → 憎恶女性的人', 'n.', '厌女者', 'GRE', 'He was labeled a misogynist after the interview.', '他在采访后被贴上了厌女者的标签。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 7, 'gynecologist', '/ˌɡaɪnəˈkɑːlədʒɪst/', 'gynecology (妇科学) + ist → 专攻妇科学的医生', 'n.', '妇科医生', '六级/雅思', 'She scheduled an appointment with her gynecologist.', '她预约了妇科医生的门诊。', 0, 0),
((SELECT id FROM root_units WHERE root = '-andr-/-gyn-'), 8, 'polyandry', '/ˈpɑːliændri/', 'poly (多) + andr (男人) + y → 一名女性拥有多位丈夫的制度', 'n.', '一妻多夫制', 'GRE', 'Polyandry is practiced in a few rare cultures.', '一妻多夫制在少数罕见的文化中存在。', 0, 0);

-- 407. -hypn- (睡眠)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hypn-', '睡眠', 'hypn 睡眠催眠入睡明，催眠使催眠催眠的催眠术清，催眠师入睡前的催眠性地自我催眠在，记分明。', 407);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hypn-'), 1, 'hypnosis', '/hɪpˈnoʊsɪs/', 'hypn (睡眠) + osis → 类似睡眠的恍惚状态', 'n.', '催眠；催眠状态', '六级/雅思', 'She was put under hypnosis to quit smoking.', '她接受催眠以戒烟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 2, 'hypnotize', '/ˈhɪpnətaɪz/', 'hypn (睡眠) + otize (使) → 使进入催眠状态', 'v.', '对……施催眠术；使入迷', '六级/雅思', 'The therapist hypnotized the patient gently.', '治疗师温和地对病人施了催眠术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 3, 'hypnotic', '/hɪpˈnɑːtɪk/', 'hypn (催眠) + otic → 催眠性质的', 'adj./n.', '催眠的；令人着迷的；安眠药', 'GRE', 'The music had a hypnotic, repetitive rhythm.', '这首音乐有着令人着迷的重复节奏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 4, 'hypnotism', '/ˈhɪpnətɪzəm/', 'hypnotize (催眠) + ism → 催眠的技艺', 'n.', '催眠术', 'GRE', 'He studied hypnotism as a stage performer.', '他作为舞台表演者研究了催眠术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 5, 'hypnotist', '/ˈhɪpnətɪst/', 'hypnotize (催眠) + ist → 施催眠术的人', 'n.', '催眠师', 'GRE', 'The hypnotist put the volunteer into a trance.', '催眠师让这位志愿者进入了恍惚状态。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 6, 'hypnagogic', '/ˌhɪpnəˈɡɑːdʒɪk/', 'hypn (睡眠) + agogic (引导的) → 引导进入睡眠前的过渡状态', 'adj.', '半睡半醒的；入睡前的', 'GRE', 'He experienced vivid hypnagogic hallucinations.', '他经历了生动的入睡前幻觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 7, 'hypnotically', '/hɪpˈnɑːtɪkli/', 'hypnotic (催眠的) + ally → 以催眠般的方式', 'adv.', '催眠般地；令人着迷地', 'GRE', 'The dancer moved hypnotically across the stage.', '这位舞者在舞台上催眠般地移动着。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypn-'), 8, 'self-hypnosis', '/self hɪpˈnoʊsɪs/', 'self (自我) + hypnosis (催眠) → 自己对自己施行的催眠', 'n.', '自我催眠', 'GRE', 'She practices self-hypnosis to manage stress.', '她通过自我催眠来缓解压力。', 0, 0);

-- 408. -physi- (自然/身体)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-physi-', '自然/身体', 'physi 自然身体物理明，身体的医生体格物理学清，生理学物理疗法生理的形而上学在，记分明。', 408);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-physi-'), 1, 'physical', '/ˈfɪzɪkl/', 'physi (身体/自然) + cal → 身体的；自然界的', 'adj.', '身体的；物理的；自然的', '初中/托业', 'Regular physical exercise improves health.', '经常进行体育锻炼能改善健康。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 2, 'physician', '/fəˈzɪʃn/', 'physi (自然/身体) + cian → 研究自然规律医治身体的人', 'n.', '医生；内科医生', '六级/雅思', 'Consult your physician before starting a diet.', '开始节食前请咨询你的医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 3, 'physique', '/fɪˈziːk/', 'physi (身体) + que → 身体的结构外形', 'n.', '体格；体形', '六级/雅思', 'He has an athletic physique from years of training.', '多年的训练让他拥有健壮的运动员体格。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 4, 'physics', '/ˈfɪzɪks/', 'physi (自然) + cs → 研究自然规律的学科', 'n.', '物理学', '初中/托业', 'She excels in physics and mathematics.', '她在物理学和数学方面都很出色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 5, 'physiology', '/ˌfɪziˈɑːlədʒi/', 'physi (身体) + ology (学科) → 研究身体机能的学科', 'n.', '生理学', '六级/雅思', 'He is studying human physiology at university.', '他在大学学习人体生理学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 6, 'physiotherapy', '/ˌfɪzioʊˈθerəpi/', 'physio (身体) + therapy (治疗) → 通过物理手段治疗身体的疗法', 'n.', '物理治疗', '六级/雅思', 'He attends physiotherapy twice a week after surgery.', '手术后他每周接受两次物理治疗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 7, 'physiological', '/ˌfɪziəˈlɑːdʒɪkl/', 'physiology (生理学) + ical → 生理学的', 'adj.', '生理的；生理学的', 'GRE', 'Stress can cause physiological changes in the body.', '压力会引起身体的生理变化。', 0, 0),
((SELECT id FROM root_units WHERE root = '-physi-'), 8, 'metaphysics', '/ˌmetəˈfɪzɪks/', 'meta (超越) + physics (物理学) → 超越物质世界探讨本质的哲学', 'n.', '形而上学', 'GRE', 'Metaphysics explores questions about existence.', '形而上学探讨关于存在的问题。', 0, 0);

-- 409. -ego- (自我)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ego-', '自我', 'ego 自我自身自尊明，自我自我主义者自我主义自我中心的清，自负的自我狂自我中心主义自私自利的在，记分明。', 409);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ego-'), 1, 'ego', '/ˈiːɡoʊ/', 'ego (自我) → 自我意识', 'n.', '自我；自尊心', '六级/雅思', 'His huge ego made teamwork difficult.', '他过大的自我意识让团队合作变得困难。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 2, 'egoist', '/ˈiːɡoʊɪst/', 'ego (自我) + ist → 以自我利益为中心的人', 'n.', '利己主义者', 'GRE', 'He behaves like a classic egoist.', '他的行为举止像个典型的利己主义者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 3, 'egoism', '/ˈiːɡoʊɪzəm/', 'ego (自我) + ism → 以自我为中心的理念', 'n.', '利己主义', 'GRE', 'Ethical egoism argues that self-interest is moral.', '伦理利己主义认为自我利益是道德的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 4, 'egocentric', '/ˌiːɡoʊˈsentrɪk/', 'ego (自我) + centric (以……为中心的) → 以自我为中心的', 'adj.', '自我中心的；利己的', 'GRE', 'His egocentric attitude alienated his friends.', '他以自我为中心的态度疏远了他的朋友们。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 5, 'egotistical', '/ˌiːɡəˈtɪstɪkl/', 'ego (自我) + tistical → 自负自大的', 'adj.', '自负的；自大的', 'GRE', 'She found his egotistical bragging annoying.', '她觉得他自负的吹嘘让人厌烦。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 6, 'egomaniac', '/ˌiːɡoʊˈmeɪniæk/', 'ego (自我) + maniac (狂热者) → 极端自我中心的人', 'n.', '极端自大狂', 'GRE', 'The director was known as an egomaniac on set.', '这位导演在片场以极端自大狂闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 7, 'egotism', '/ˈiːɡətɪzəm/', 'ego (自我) + tism → 自我夸耀的性格', 'n.', '自负；自我吹嘘', 'GRE', 'His constant egotism made him tiresome company.', '他不断的自我吹嘘让他成了令人厌烦的伙伴。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ego-'), 8, 'egotist', '/ˈiːɡətɪst/', 'ego (自我) + tist → 自吹自擂的人', 'n.', '自我吹嘘者；自负的人', 'GRE', 'Nobody wanted to work with such an egotist.', '没有人愿意和这样一个自负的人共事。', 0, 0);

-- 410. -lith- (石头)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lith-', '石头', 'lith 石头岩石石质明，新石器时代旧石器时代锂石版画清，岩石圈整体的石化作用使石化在，记分明。', 410);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-lith-'), 1, 'neolithic', '/ˌniːəˈlɪθɪk/', 'neo (新) + lith (石头) + ic → 新石器时代的', 'adj.', '新石器时代的', 'GRE', 'Archaeologists found neolithic tools at the site.', '考古学家在该遗址发现了新石器时代的工具。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 2, 'paleolithic', '/ˌpeɪliəˈlɪθɪk/', 'paleo (古老) + lith (石头) + ic → 旧石器时代的', 'adj.', '旧石器时代的', 'GRE', 'The cave paintings date back to the paleolithic era.', '这些洞穴壁画可追溯到旧石器时代。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 3, 'lithium', '/ˈlɪθiəm/', 'lith (石头) + ium → 从矿石中提取出的金属元素', 'n.', '锂（元素）', '六级/雅思', 'Lithium batteries power most modern devices.', '锂电池为大多数现代设备提供电力。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 4, 'lithograph', '/ˈlɪθəɡræf/', 'litho (石头) + graph (写/画) → 用石版印制的画作', 'n.', '石版画', 'GRE', 'The museum displays an original lithograph.', '博物馆展出了一幅原版石版画。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 5, 'lithosphere', '/ˈlɪθəsfɪr/', 'litho (石头) + sphere (球体) → 地球岩石构成的外层', 'n.', '岩石圈', 'GRE', 'The lithosphere includes the crust and upper mantle.', '岩石圈包括地壳和上地幔。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 6, 'monolithic', '/ˌmɑːnəˈlɪθɪk/', 'mono (单一) + lith (石头) + ic → 像一整块巨石般统一的', 'adj.', '巨石般的；铁板一块的', 'GRE', 'The old system was criticized as monolithic and rigid.', '旧系统因铁板一块且僵化而受到批评。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 7, 'lithify', '/ˈlɪθɪfaɪ/', 'lith (石头) + ify (使) → 使沉积物变成岩石', 'v.', '（地质）石化；成岩', 'GRE', 'Sediments lithify into rock over millions of years.', '沉积物历经数百万年石化成岩石。', 0, 0),
((SELECT id FROM root_units WHERE root = '-lith-'), 8, 'lithification', '/ˌlɪθɪfɪˈkeɪʃn/', 'lithify (石化) + ication → 石化成岩的过程', 'n.', '成岩作用；石化', 'GRE', 'Lithification compacts loose sediment into solid rock.', '成岩作用将松散的沉积物压实成坚固的岩石。', 0, 0);

-- 411. -tri- (三)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tri-', '三', 'tri 三三个三倍明，三脚架三部曲三人组三倍的清，三联画三位一体铁人三项三连胜在，记分明。', 411);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-tri-'), 1, 'tripod', '/ˈtraɪpɑːd/', 'tri (三) + pod (足) → 有三条腿支撑的架子', 'n.', '三脚架', '四级/托业', 'He set up a tripod to take a steady photo.', '他架起三脚架来拍摄一张稳定的照片。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 2, 'trilogy', '/ˈtrɪlədʒi/', 'tri (三) + logy (言语/作品) → 由三部作品组成的系列', 'n.', '三部曲', '六级/雅思', 'The film trilogy became a box office success.', '这部电影三部曲取得了票房成功。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 3, 'trio', '/ˈtriːoʊ/', 'tri (三) + o → 三人或三件组成的一组', 'n.', '三人组；三重奏', '六级/雅思', 'The jazz trio performed at the club last night.', '这个爵士三重奏昨晚在俱乐部演出。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 4, 'triplicate', '/ˈtrɪplɪkeɪt/', 'tri (三) + plicate (折叠/倍数) → 做成三份的', 'n./adj./v.', '一式三份；三倍的；使成三份', 'GRE', 'The contract was signed in triplicate.', '这份合同一式三份签署。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 5, 'trinity', '/ˈtrɪnəti/', 'tri (三) + nity → 三位一体的概念', 'n.', '三位一体；三人（物）组', 'GRE', 'The three leaders formed a powerful trinity.', '这三位领导人组成了一个强大的三人组。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 6, 'triathlon', '/traɪˈæθlɑːn/', 'tri (三) + athlon (竞赛) → 由三项运动组成的比赛', 'n.', '铁人三项', '六级/雅思', 'She trained for months before the triathlon.', '她在参加铁人三项比赛前训练了数月。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 7, 'trifecta', '/traɪˈfektə/', 'tri (三) + fecta (完成/实现) → 三项事物同时实现', 'n.', '三连胜（赛马投注）；三重成就', 'GRE', 'Winning all three awards was a rare trifecta.', '同时赢得这三个奖项是一次罕见的三重成就。', 0, 0),
((SELECT id FROM root_units WHERE root = '-tri-'), 8, 'triple', '/ˈtrɪpl/', 'tri (三) + ple (折叠/倍数) → 三倍的数量', 'adj./v./n.', '三倍的；使成三倍；三倍数', '四级/托业', 'The company tripled its profits last year.', '这家公司去年的利润增长了三倍。', 0, 0);

-- 412. -quad-/-quart- (四)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-quad-/-quart-', '四', 'quad quart 四四倍四分之一明，象限四倍四分之一四胞胎之一清，每季度的股四头肌每四年一次的求积法在，记分明。', 412);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 1, 'quadrant', '/ˈkwɑːdrənt/', 'quad (四) + rant → 圆被分成的四分之一区域', 'n.', '象限；四分之一圆', '六级/雅思', 'The map is divided into four quadrants.', '这张地图被分成了四个象限。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 2, 'quadruple', '/kwɑːˈdruːpl/', 'quad (四) + ruple (倍数) → 四倍的数量', 'adj./v.', '四倍的；使成四倍', '六级/雅思', 'Sales quadrupled after the marketing campaign.', '营销活动后销售额增长了四倍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 3, 'quarter', '/ˈkwɔːrtər/', 'quart (四分之一) + er → 整体的四分之一部分', 'n.', '四分之一；一刻钟；季度', '初中/托业', 'He finished the race in record time last quarter.', '他在上个赛季以创纪录的时间完成了比赛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 4, 'quadruplet', '/kwɑːˈdruːplət/', 'quad (四) + ruplet → 四胞胎中的一个', 'n.', '四胞胎之一', 'GRE', 'She gave birth to healthy quadruplets.', '她生下了健康的四胞胎。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 5, 'quarterly', '/ˈkwɔːrtərli/', 'quarter (季度) + ly → 每季度一次的', 'adj./adv./n.', '每季度的；季刊', '六级/雅思', 'The company publishes a quarterly financial report.', '这家公司每季度发布一次财务报告。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 6, 'quadricep', '/ˈkwɑːdrɪsep/', 'quad (四) + cep (头/部分) → 由四个肌肉头组成的肌群', 'n.', '股四头肌', 'GRE', 'Running strengthens the quadricep muscles.', '跑步能够锻炼股四头肌。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 7, 'quadrennial', '/kwɑːˈdreniəl/', 'quad (四) + rennial (年的) → 每四年一次的', 'adj.', '每四年一次的', 'GRE', 'The Olympics are a quadrennial event.', '奥运会是每四年举办一次的赛事。', 0, 0),
((SELECT id FROM root_units WHERE root = '-quad-/-quart-'), 8, 'quadrature', '/ˈkwɑːdrətʃər/', 'quad (四) + rature → 求出与图形面积相等的正方形', 'n.', '求积法（数学/天文学术语）', 'GRE', 'Astronomers observed the planet at quadrature.', '天文学家在方照位置观测了这颗行星。', 0, 0);

-- 413. -pent-/-quin- (五)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pent-/-quin-', '五', 'pent quin 五五倍五分之一明，五项全能精髓五重奏五倍的清，五胞胎之一五音步诗每五年一次的五头政治在，记分明。', 413);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 1, 'pentathlon', '/penˈtæθlɑːn/', 'penta (五) + athlon (竞赛) → 由五项运动组成的比赛', 'n.', '五项全能运动', '六级/雅思', 'The modern pentathlon includes fencing and shooting.', '现代五项全能运动包括击剑和射击。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 2, 'quintessential', '/ˌkwɪntɪˈsenʃl/', 'quint (五) + essential (本质的) → 古代哲学中的第五种精纯本质', 'adj.', '典型的；最完美本质的', 'GRE', 'He is the quintessential gentleman in every way.', '他在各方面都是典型完美的绅士。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 3, 'quintet', '/kwɪnˈtet/', 'quin (五) + tet → 由五人或五件组成的一组', 'n.', '五重奏；五人组', 'GRE', 'The string quintet performed a beautiful piece.', '这个弦乐五重奏演奏了一首优美的曲子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 4, 'quintuple', '/kwɪnˈtuːpl/', 'quin (五) + tuple (倍数) → 五倍的数量', 'adj./v.', '五倍的；使成五倍', 'GRE', 'Revenue has quintupled over the past decade.', '过去十年间收入增长了五倍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 5, 'quintuplet', '/kwɪnˈtuːplət/', 'quin (五) + tuplet → 五胞胎中的一个', 'n.', '五胞胎之一', 'GRE', 'The quintuplets celebrated their first birthday.', '这五胞胎庆祝了他们的一岁生日。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 6, 'pentameter', '/penˈtæmɪtər/', 'penta (五) + meter (韵律) → 每行有五个音步的诗体', 'n.', '五音步诗（格律）', 'GRE', 'Shakespeare often wrote in iambic pentameter.', '莎士比亚常用抑扬格五音步写作。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 7, 'quinquennial', '/kwɪnˈkweniəl/', 'quinqu (五) + ennial (年的) → 每五年一次的', 'adj.', '每五年一次的', 'GRE', 'The organization holds a quinquennial conference.', '该组织每五年举办一次大会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pent-/-quin-'), 8, 'pentarchy', '/ˈpentɑːrki/', 'pent (五) + archy (统治) → 由五方共同统治的体制', 'n.', '五头统治制', 'GRE', 'The ancient alliance operated as a pentarchy.', '这个古代联盟以五头统治制的形式运作。', 0, 0);

-- 414. -hex-/-sex- (六)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hex-/-sex-', '六', 'hex sex 六六边形六倍明，六边形的六重奏六倍的六音步诗清，六角星每六年一次的六足的十六进制的在，记分明。', 414);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 1, 'hexagonal', '/hekˈsæɡənl/', 'hexagon (六边形) + al → 六边形的', 'adj.', '六边形的', '六级/雅思', 'The tiles are arranged in a hexagonal pattern.', '这些瓷砖排列成六边形图案。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 2, 'sextet', '/sekˈstet/', 'sex (六) + tet → 由六人或六件组成的一组', 'n.', '六重奏；六人组', 'GRE', 'The brass sextet opened the concert.', '这支铜管六重奏为音乐会开场。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 3, 'sextuple', '/sekˈstuːpl/', 'sex (六) + tuple (倍数) → 六倍的数量', 'adj./v.', '六倍的；使成六倍', 'GRE', 'The investment sextupled within five years.', '这笔投资在五年内增长了六倍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 4, 'hexameter', '/hekˈsæmɪtər/', 'hexa (六) + meter (韵律) → 每行有六个音步的诗体', 'n.', '六音步诗（格律）', 'GRE', 'Homeric epics are written in dactylic hexameter.', '荷马史诗是用扬抑抑格六音步写成的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 5, 'hexagram', '/ˈheksəɡræm/', 'hexa (六) + gram (图形) → 六个角的星形图案', 'n.', '六角星形', 'GRE', 'The Star of David is a well-known hexagram.', '大卫之星是一个著名的六角星形标志。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 6, 'sexennial', '/sekˈseniəl/', 'sex (六) + ennial (年的) → 每六年一次的', 'adj.', '每六年一次的', 'GRE', 'The committee holds a sexennial review.', '该委员会每六年进行一次审查。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 7, 'hexapod', '/ˈheksəpɑːd/', 'hexa (六) + pod (足) → 有六条腿的生物', 'n./adj.', '六足动物（昆虫）；六足的', 'GRE', 'Insects are classified as hexapods.', '昆虫被归类为六足动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hex-/-sex-'), 8, 'hexadecimal', '/ˌheksəˈdesɪml/', 'hexa (六) + decimal (十进制) → 以十六为基数的计数系统', 'adj./n.', '十六进制的；十六进制', 'GRE', 'Programmers often use hexadecimal color codes.', '程序员常使用十六进制颜色代码。', 0, 0);

-- 415. -oct- (八)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-oct-', '八', 'oct 八八分之一八倍明，十月章鱼八度音阶八重奏清，八倍的八旬老人八足动物八音阶的在，记分明。', 415);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-oct-'), 1, 'October', '/ɑːkˈtoʊbər/', 'oct (八，古罗马历中原为第八个月) + ober → 十月', 'n.', '十月', '初中/托业', 'The festival takes place every October.', '这个节日每年十月举行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 2, 'octopus', '/ˈɑːktəpəs/', 'octo (八) + pus (足) → 有八条触手的海洋生物', 'n.', '章鱼', '初中/托业', 'The octopus can change its skin color instantly.', '章鱼能瞬间改变自己的皮肤颜色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 3, 'octave', '/ˈɑːktɪv/', 'oct (八) + ave → 相隔八个音级的音程', 'n.', '八度音阶', '六级/雅思', 'She sang the final note an octave higher.', '她把最后一个音高了一个八度演唱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 4, 'octet', '/ɑːkˈtet/', 'oct (八) + et → 由八人或八件组成的一组', 'n.', '八重奏；八人组', 'GRE', 'The wind octet performed a classical piece.', '这支管乐八重奏演奏了一首古典乐曲。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 5, 'octuple', '/ɑːkˈtuːpl/', 'oct (八) + uple (倍数) → 八倍的数量', 'adj./v.', '八倍的；使成八倍', 'GRE', 'Production has octupled since the factory opened.', '自工厂开业以来，产量已增长了八倍。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 6, 'octogenarian', '/ˌɑːktoʊdʒɪˈneriən/', 'octo (八) + genarian (……岁的人) → 八十多岁的人', 'n.', '八旬老人', 'GRE', 'The octogenarian still walks five miles a day.', '这位八旬老人仍然每天步行五英里。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 7, 'octopod', '/ˈɑːktəpɑːd/', 'octo (八) + pod (足) → 有八条足的头足类动物', 'n.', '八腕目动物', 'GRE', 'Octopods are known for their intelligence.', '八腕目动物以其智力而闻名。', 0, 0),
((SELECT id FROM root_units WHERE root = '-oct-'), 8, 'octachord', '/ˈɑːktəkɔːrd/', 'octa (八) + chord (弦/和弦) → 有八根弦或八个音的乐器音阶', 'n.', '八弦乐器；八音音阶', 'GRE', 'The ancient octachord had eight distinct strings.', '这件古老的八弦乐器有八根独立的琴弦。', 0, 0);

-- 416. -mill- (千)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mill-', '千', 'mill 千一千千分之一明，百万千年厘米毫克清，千足虫百万富翁千禧一代毫秒在，记分明。', 416);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-mill-'), 1, 'million', '/ˈmɪljən/', 'mill (千) + ion → 一千个一千（百万）', 'n.', '百万', '初中/托业', 'The book has sold over a million copies.', '这本书的销量已超过一百万册。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 2, 'millennium', '/mɪˈleniəm/', 'mill (千) + ennium (年) → 一千年', 'n.', '千年；千禧年', '六级/雅思', 'The old castle has stood for nearly a millennium.', '这座古老的城堡已经屹立了近一千年。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 3, 'millimeter', '/ˈmɪlɪmiːtər/', 'milli (千分之一) + meter (米) → 千分之一米', 'n.', '毫米', '初中/托业', 'The screw is only two millimeters wide.', '这颗螺丝只有两毫米宽。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 4, 'milligram', '/ˈmɪliɡræm/', 'milli (千分之一) + gram (克) → 千分之一克', 'n.', '毫克', '六级/雅思', 'The pill contains 500 milligrams of medicine.', '这颗药丸含有500毫克的药物成分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 5, 'millipede', '/ˈmɪlɪpiːd/', 'milli (千/多) + pede (足) → 有许多足的节肢动物', 'n.', '千足虫', '六级/雅思', 'A millipede curled up when touched.', '千足虫被触碰时蜷缩了起来。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 6, 'millionaire', '/ˌmɪljəˈner/', 'million (百万) + aire (拥有者) → 拥有百万财富的人', 'n.', '百万富翁', '四级/托业', 'He became a millionaire by age thirty.', '他在三十岁前就成了百万富翁。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 7, 'millennial', '/mɪˈleniəl/', 'millennium (千年) + al → 千年的；千禧一代的', 'adj./n.', '千年的；千禧一代（的人）', '六级/雅思', 'Millennials grew up with the rise of the internet.', '千禧一代伴随互联网的兴起而成长。', 0, 0),
((SELECT id FROM root_units WHERE root = '-mill-'), 8, 'millisecond', '/ˈmɪlisekənd/', 'milli (千分之一) + second (秒) → 千分之一秒', 'n.', '毫秒', '六级/雅思', 'The camera captures images in a millisecond.', '这台相机能在毫秒间捕捉图像。', 0, 0);

-- 417. -du-/-duo- (二)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-du-/-duo-', '二', 'du duo 二双重二重唱明，二重奏二元性二重性对唱清，双重人格双重身份二元的双人对话在，记分明。', 417);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 1, 'duo', '/ˈduːoʊ/', 'duo (二) → 两个一组的组合', 'n.', '二人组；二重唱', '四级/托业', 'The comedy duo performed at the theater.', '这对喜剧二人组在剧院表演。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 2, 'duet', '/duˈet/', 'du (二) + et → 两人共同的演奏或演唱', 'n.', '二重唱；二重奏', '六级/雅思', 'They sang a beautiful duet together.', '他们一起唱了一首优美的二重唱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 3, 'dual', '/ˈduːəl/', 'du (二) + al → 由两部分组成的', 'adj.', '双重的；二元的', '六级/雅思', 'The device has a dual function.', '这个设备具有双重功能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 4, 'duality', '/duˈæləti/', 'dual (二元的) + ity → 二元对立的性质', 'n.', '二元性；两重性', 'GRE', 'The film explores the duality of human nature.', '这部电影探讨了人性的两重性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 5, 'duplicitous', '/duˈplɪsɪtəs/', 'du (二) + plic (折叠) + itous → 表里不一心口不一的', 'adj.', '欺骗的；口是心非的', 'GRE', 'His duplicitous behavior finally caught up with him.', '他口是心非的行为最终遭到了报应。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 6, 'duplicity', '/duˈplɪsəti/', 'duplicitous (表里不一的) + ty → 表里不一的行为', 'n.', '欺骗；口是心非', 'GRE', 'The negotiations collapsed due to his duplicity.', '由于他的口是心非，谈判破裂了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 7, 'binary', '/ˈbaɪnəri/', 'bin (=duo 成对的) + ary → 由两个部分组成的', 'adj./n.', '二元的；二进制的', '六级/雅思', 'Computers process information in binary code.', '计算机以二进制代码处理信息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-du-/-duo-'), 8, 'duologue', '/ˈduːəlɔːɡ/', 'du (二) + ologue (说话) → 两人之间的对话', 'n.', '双人对话（戏剧）', 'GRE', 'The play is structured as a tense duologue.', '这部戏剧以一场紧张的双人对话为结构。', 0, 0);

-- 418. -ultim- (最后)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ultim-', '最后', 'ultim 最后终极最终明，最终的最终地倒数第二的最后通牒清，上个月的倒数第三的最终性继承顺序在，记分明。', 418);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ultim-'), 1, 'ultimate', '/ˈʌltɪmət/', 'ultim (最后) + ate → 处于终极最后的', 'adj./n.', '最终的；根本的；终极目标', '四级/托业', 'Her ultimate goal is to become a doctor.', '她的最终目标是成为一名医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 2, 'ultimately', '/ˈʌltɪmətli/', 'ultimate (最终的) + ly → 最终地', 'adv.', '最终；归根结底', '四级/托业', 'Ultimately, the decision is yours to make.', '归根结底，决定权在你手中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 3, 'penultimate', '/pɪˈnʌltɪmət/', 'pen (几乎) + ultim (最后) + ate → 几乎到最后倒数第二的', 'adj.', '倒数第二的', 'GRE', 'The penultimate chapter reveals a major twist.', '倒数第二章揭示了一个重大转折。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 4, 'ultimatum', '/ˌʌltɪˈmeɪtəm/', 'ultim (最后) + atum → 最后发出的通牒', 'n.', '最后通牒', '六级/雅思', 'The union issued an ultimatum to management.', '工会向管理层发出了最后通牒。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 5, 'ultimo', '/ˈʌltɪmoʊ/', 'ultim (最后) + o → 上一个月的（商业用语）', 'adj.', '上月的（商业书信用语）', 'GRE', 'We received your letter of the 5th ultimo.', '我们收到了您上月5日的来信。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 6, 'antepenultimate', '/ˌæntipɪˈnʌltɪmət/', 'ante (在……之前) + penultimate (倒数第二的) → 倒数第三的', 'adj.', '倒数第三的', 'GRE', 'Stress falls on the antepenultimate syllable.', '重音落在倒数第三个音节上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 7, 'ultimacy', '/ˈʌltɪməsi/', 'ultimate (最终的) + acy → 终极性；最终的状态', 'n.', '终极性；最后性', 'GRE', 'The philosopher questioned the ultimacy of truth.', '这位哲学家质疑了真理的终极性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultim-'), 8, 'ultimogeniture', '/ˌʌltɪmoʊˈdʒenɪtʃər/', 'ultim (最后) + o + geniture (出生/继承) → 由最小子女继承的制度', 'n.', '幼子继承制', 'GRE', 'Some cultures historically practiced ultimogeniture.', '一些文化历史上曾实行幼子继承制。', 0, 0);

-- 419. -ultra- (超出)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ultra-', '超出', 'ultra 超出极端超越明，紫外线超声波超现代的超音速的清，极端民族主义者极端保守的极端分子超精细的在，记分明。', 419);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ultra-'), 1, 'ultraviolet', '/ˌʌltrəˈvaɪələt/', 'ultra (超出) + violet (紫色) → 超出紫光波长范围的光线', 'adj./n.', '紫外的；紫外线', '六级/雅思', 'Ultraviolet rays can damage unprotected skin.', '紫外线会损害没有防护的皮肤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 2, 'ultrasound', '/ˈʌltrəsaʊnd/', 'ultra (超出) + sound (声音) → 超出人耳可听范围的声波', 'n.', '超声波；超声检查', '六级/雅思', 'The ultrasound confirmed a healthy pregnancy.', '超声检查确认了健康的妊娠状况。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 3, 'ultramodern', '/ˌʌltrəˈmɑːdərn/', 'ultra (超出) + modern (现代的) → 超越现代潮流的', 'adj.', '超现代的', 'GRE', 'The museum has an ultramodern architectural design.', '这座博物馆拥有超现代的建筑设计。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 4, 'ultrasonic', '/ˌʌltrəˈsɑːnɪk/', 'ultra (超出) + sonic (声音的) → 超出音速或听觉范围的', 'adj.', '超音速的；超声的', 'GRE', 'Bats use ultrasonic sound waves to navigate.', '蝙蝠利用超声波来导航。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 5, 'ultranationalist', '/ˌʌltrəˈnæʃnəlɪst/', 'ultra (极端) + nationalist (民族主义者) → 极端的民族主义者', 'n./adj.', '极端民族主义者；极端民族主义的', 'GRE', 'The ultranationalist party gained more seats.', '这个极端民族主义政党赢得了更多席位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 6, 'ultraconservative', '/ˌʌltrəkənˈsɜːrvətɪv/', 'ultra (极端) + conservative (保守的) → 极端保守的', 'adj./n.', '极端保守的；极端保守主义者', 'GRE', 'He holds ultraconservative political views.', '他持有极端保守的政治观点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 7, 'ultra', '/ˈʌltrə/', 'ultra (超出) → 极端的人或事物', 'n./adj.', '极端分子；极端的', 'GRE', 'Political ultras dominated the rally.', '政治极端分子主导了这场集会。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ultra-'), 8, 'ultrafine', '/ˈʌltrəfaɪn/', 'ultra (超出) + fine (精细的) → 超出一般精细程度的', 'adj.', '超精细的', 'GRE', 'The filter removes ultrafine particles from the air.', '这个过滤器能从空气中去除超精细颗粒。', 0, 0);

-- 420. -extra- (超出，额外)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-extra-', '超出，额外', 'extra 超出额外之外明，非凡的课外活动外向的无关的清，推断引渡推断法引渡在，记分明。', 420);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-extra-'), 1, 'extraordinary', '/ɪkˈstrɔːrdneri/', 'extra (超出) + ordinary (普通的) → 超出普通常规的', 'adj.', '非凡的；特别的', '四级/托业', 'She has an extraordinary talent for music.', '她在音乐方面有着非凡的才能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 2, 'extracurricular', '/ˌekstrəkəˈrɪkjələr/', 'extra (额外) + curricular (课程的) → 正式课程之外的', 'adj.', '课外的', '六级/雅思', 'He participates in several extracurricular activities.', '他参加了几项课外活动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 3, 'extrovert', '/ˈekstrəvɜːrt/', 'extra (向外) + vert (转向) → 精力向外部世界释放的人', 'n./adj.', '外向的人；性格外向的', '六级/雅思', 'She is an extrovert who loves meeting new people.', '她是个外向的人，喜欢结识新朋友。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 4, 'extraneous', '/ɪkˈstreɪniəs/', 'extra (之外) + neous → 来自外部与主题无关的', 'adj.', '无关紧要的；外来的', 'GRE', 'Remove extraneous details from your essay.', '从你的文章中删除无关紧要的细节。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 5, 'extrapolate', '/ɪkˈstræpəleɪt/', 'extra (向外) + polate (打磨推测) → 从已知数据向外推测未知', 'v.', '推断；推算', 'GRE', 'Scientists extrapolate future trends from current data.', '科学家从当前数据推断未来趋势。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 6, 'extradite', '/ˈekstrədaɪt/', 'extra (向外) + dite (=dict 交付) → 把犯人交付到境外国家', 'v.', '引渡（罪犯）', 'GRE', 'The suspect was extradited to face trial.', '这名嫌疑人被引渡接受审判。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 7, 'extrapolation', '/ɪkˌstræpəˈleɪʃn/', 'extrapolate (推断) + ion → 推断的方法或结果', 'n.', '推断；推算', 'GRE', 'The forecast is based on simple extrapolation.', '这项预测基于简单的推断。', 0, 0),
((SELECT id FROM root_units WHERE root = '-extra-'), 8, 'extradition', '/ˌekstrəˈdɪʃn/', 'extradite (引渡) + ion → 引渡的法律程序', 'n.', '引渡', 'GRE', 'The two countries signed an extradition treaty.', '两国签署了一项引渡条约。', 0, 0);

-- ========================================================
-- Batch 22: Roots 421 to 450 —— 由 Claude 直接生成并于 2026-11-02 执行到生产库（全部30个为全新词根，
-- 编号达到450，完成本轮词根扩充目标；词根池已充分挖掘，部分为专业/生僻词根）
-- ========================================================

-- 421. -neur- (神经)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-neur-', '神经', 'neur 神经神经元神经的明，神经学神经元神经质的神经痛清，神经外科医生动脉瘤神经科学神经炎在，记分明。', 421);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-neur-'), 1, 'neurology', '/nʊˈrɑːlədʒi/', 'neur (神经) + ology (学科) → 研究神经系统的学科', 'n.', '神经病学', '六级/雅思', 'She specializes in pediatric neurology.', '她专攻小儿神经病学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 2, 'neuron', '/ˈnʊrɑːn/', 'neur (神经) + on → 神经系统的基本单位', 'n.', '神经元', '六级/雅思', 'Each neuron transmits electrical signals.', '每个神经元都传递电信号。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 3, 'neurotic', '/nʊˈrɑːtɪk/', 'neur (神经) + otic → 神经质状态的', 'adj./n.', '神经质的；神经官能症患者', 'GRE', 'He became neurotic about germs after the illness.', '生病后他对细菌变得神经质起来。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 4, 'neuralgia', '/nʊˈrældʒə/', 'neur (神经) + algia (疼痛) → 神经引起的疼痛', 'n.', '神经痛', 'GRE', 'The medication helps relieve facial neuralgia.', '这种药物有助于缓解面部神经痛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 5, 'neurosurgeon', '/ˈnʊroʊsɜːrdʒən/', 'neuro (神经) + surgeon (外科医生) → 专攻神经系统手术的医生', 'n.', '神经外科医生', 'GRE', 'The neurosurgeon performed a delicate brain operation.', '这位神经外科医生进行了一场精细的脑部手术。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 6, 'aneurysm', '/ˈænjərɪzəm/', 'an (向) + eury (扩张) 变体与 neur 相关的血管术语 → 血管壁异常扩张', 'n.', '动脉瘤', 'GRE', 'An untreated aneurysm can be life-threatening.', '未经治疗的动脉瘤可能危及生命。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 7, 'neuroscience', '/ˈnʊroʊsaɪəns/', 'neuro (神经) + science (科学) → 研究神经系统的科学', 'n.', '神经科学', '六级/雅思', 'Neuroscience has advanced rapidly in recent decades.', '神经科学近几十年来发展迅速。', 0, 0),
((SELECT id FROM root_units WHERE root = '-neur-'), 8, 'neuritis', '/nʊˈraɪtɪs/', 'neur (神经) + itis (炎症) → 神经的炎症', 'n.', '神经炎', 'GRE', 'The patient was diagnosed with optic neuritis.', '这位病人被诊断患有视神经炎。', 0, 0);

-- 422. -cephal- (头)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cephal-', '头', 'cephal 头脑袋头部明，脑炎头足类脑积水头小畸形清，双头的头部的无头的脑电图在，记分明。', 422);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cephal-'), 1, 'encephalitis', '/enˌsefəˈlaɪtɪs/', 'en (在内) + cephal (头/脑) + itis (炎症) → 脑部的炎症', 'n.', '脑炎', 'GRE', 'Encephalitis can cause severe neurological damage.', '脑炎可能造成严重的神经损伤。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 2, 'cephalopod', '/ˈsefələpɑːd/', 'cephalo (头) + pod (足) → 足长在头部的海洋生物', 'n.', '头足类动物', '六级/雅思', 'Octopuses and squids are both cephalopods.', '章鱼和鱿鱼都是头足类动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 3, 'hydrocephalus', '/ˌhaɪdroʊˈsefələs/', 'hydro (水) + cephal (头) + us → 头部积水的病症', 'n.', '脑积水', 'GRE', 'Hydrocephalus requires careful medical monitoring.', '脑积水需要仔细的医学监测。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 4, 'microcephaly', '/ˌmaɪkroʊˈsefəli/', 'micro (小) + cephaly (头部状态) → 头部异常小的状况', 'n.', '小头畸形', 'GRE', 'The infection can lead to microcephaly in infants.', '这种感染可能导致婴儿小头畸形。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 5, 'bicephalous', '/baɪˈsefələs/', 'bi (二) + cephal (头) + ous → 有两个头的', 'adj.', '双头的', 'GRE', 'The ancient myth describes a bicephalous beast.', '这个古老的神话描述了一个双头怪兽。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 6, 'cephalic', '/səˈfælɪk/', 'cephal (头) + ic → 头部的', 'adj.', '头部的；头的', 'GRE', 'The baby was in the cephalic position before birth.', '出生前婴儿处于头位。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 7, 'acephalous', '/eɪˈsefələs/', 'a (无) + cephal (头/首领) + ous → 没有首领的', 'adj.', '无头的；无首领的', 'GRE', 'The movement was deliberately acephalous in structure.', '这场运动的结构有意设计为无领导者的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cephal-'), 8, 'encephalogram', '/enˈsefələɡræm/', 'en (在内) + cephalo (头/脑) + gram (记录图) → 记录脑部活动的图像', 'n.', '脑电图', 'GRE', 'The encephalogram showed abnormal brain activity.', '脑电图显示出异常的脑部活动。', 0, 0);

-- 423. -plasm-/-plast- (形成)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-plasm-/-plast-', '形成', 'plasm plast 形成塑造构造明，血浆塑料原生质细胞质清，叶绿体可塑性内质网肿瘤在，记分明。', 423);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 1, 'plasma', '/ˈplæzmə/', 'plasm (形成/构造物) + a → 血液中形成血细胞的液态部分', 'n.', '血浆；等离子体', '六级/雅思', 'Blood plasma carries nutrients throughout the body.', '血浆将营养物质输送到全身。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 2, 'plastic', '/ˈplæstɪk/', 'plast (塑造) + ic → 可被塑造成形的材料', 'adj./n.', '塑料的；可塑的；塑料', '初中/托业', 'The toy is made of durable plastic.', '这个玩具是用耐用塑料制成的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 3, 'protoplasm', '/ˈproʊtəplæzəm/', 'proto (最初) + plasm (构造物) → 细胞内最初构成生命的物质', 'n.', '原生质', 'GRE', 'Protoplasm contains the essential components of a cell.', '原生质包含细胞的基本组成部分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 4, 'cytoplasm', '/ˈsaɪtəplæzəm/', 'cyto (细胞) + plasm (构造物) → 细胞内除细胞核外的物质', 'n.', '细胞质', '六级/雅思', 'Organelles float within the cytoplasm of a cell.', '细胞器漂浮在细胞的细胞质中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 5, 'chloroplast', '/ˈklɔːrəplæst/', 'chloro (绿色) + plast (构造物) → 植物细胞中进行光合作用的绿色结构', 'n.', '叶绿体', '六级/雅思', 'Chloroplasts convert sunlight into chemical energy.', '叶绿体将阳光转化为化学能。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 6, 'plasticity', '/plæˈstɪsəti/', 'plastic (可塑的) + ity → 可塑的性质', 'n.', '可塑性', 'GRE', 'The brain shows remarkable plasticity after injury.', '大脑在受伤后表现出惊人的可塑性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 7, 'endoplasm', '/ˈendoʊplæzəm/', 'endo (内部) + plasm (构造物) → 细胞内部核心区域的物质', 'n.', '内质（细胞学）', 'GRE', 'The endoplasm is denser than the outer cytoplasm.', '内质比外层细胞质更为致密。', 0, 0),
((SELECT id FROM root_units WHERE root = '-plasm-/-plast-'), 8, 'neoplasm', '/ˈniːəplæzəm/', 'neo (新) + plasm (构造物) → 异常新生的组织肿块', 'n.', '肿瘤；新生物', 'GRE', 'The scan revealed a small neoplasm in the lung.', '扫描显示肺部有一个小肿瘤。', 0, 0);

-- 424. -naut- (航海)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-naut-', '航海', 'naut 航海水手船明，宇航员航海的宇航员探险家清，鹦鹉螺航空的恶心的想吐的在，记分明。', 424);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-naut-'), 1, 'astronaut', '/ˈæstrənɔːt/', 'astro (星) + naut (航海者) → 在星际间航行的人', 'n.', '宇航员', '初中/托业', 'The astronaut spent six months on the space station.', '这位宇航员在空间站里待了六个月。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 2, 'nautical', '/ˈnɔːtɪkl/', 'naut (航海) + ical → 与航海相关的', 'adj.', '航海的；海上的', '六级/雅思', 'The ship travels at twenty nautical miles per hour.', '这艘船以每小时二十海里的速度航行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 3, 'cosmonaut', '/ˈkɑːzmənɔːt/', 'cosmo (宇宙) + naut (航行者) → 苏联/俄罗斯的宇航员', 'n.', '宇航员（俄语体系）', 'GRE', 'The cosmonaut trained for years before the mission.', '这位宇航员在执行任务前训练了多年。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 4, 'nautilus', '/ˈnɔːtɪləs/', 'naut (航海/船) + ilus → 外形像小船的螺壳生物', 'n.', '鹦鹉螺', 'GRE', 'The nautilus has a beautifully spiraled shell.', '鹦鹉螺有着美丽的螺旋状外壳。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 5, 'aeronaut', '/ˈeərənɔːt/', 'aero (空气) + naut (航行者) → 在空中航行的人', 'n.', '气球驾驶员；飞行家', 'GRE', 'The early aeronaut flew a hot air balloon across the channel.', '这位早期飞行家驾驶热气球飞越了海峡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 6, 'argonaut', '/ˈɑːrɡənɔːt/', 'argo (希腊神话船名) + naut (航海者) → 跟随阿尔戈号航行的人（喻为冒险者）', 'n.', '探险家；寻金者', 'GRE', 'The gold rush argonauts traveled west by ship.', '淘金热时代的探险者们乘船向西而行。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 7, 'nausea', '/ˈnɔːziə/', 'naut/naus (船) + ia → 乘船引起的不适感', 'n.', '恶心；反胃', '四级/托业', 'The rough sea caused waves of nausea.', '汹涌的海面引起了阵阵恶心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-naut-'), 8, 'nauseous', '/ˈnɔːʃəs/', 'nausea (恶心) + ous → 引起或感到恶心的', 'adj.', '令人作呕的；感到恶心的', '四级/托业', 'She felt nauseous after the long bus ride.', '长途坐车后她感到恶心想吐。', 0, 0);

-- 425. -scind-/-schis- (分裂)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-scind-/-schis-', '分裂', 'scind schis 分裂切割分开明，剪刀废除分裂裂开清，精神分裂症分裂的分裂脱离的脱离教会在，记分明。', 425);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 1, 'scissors', '/ˈsɪzərz/', 'scind/scis (切割) + sors → 用来切割的双刃工具', 'n.', '剪刀', '初中/托业', 'She used scissors to cut the paper.', '她用剪刀剪纸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 2, 'rescind', '/rɪˈsɪnd/', 're (回) + scind (切割) → 把已定的事切断撤回', 'v.', '废除；撤销', 'GRE', 'The company decided to rescind the job offer.', '公司决定撤销这份工作录用通知。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 3, 'schism', '/ˈsɪzəm/', 'schis (分裂) + m → 团体内部的分裂', 'n.', '分裂；派系分立', 'GRE', 'The schism divided the church into two factions.', '这次分裂使教会分成了两派。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 4, 'schizophrenia', '/ˌskɪtsəˈfriːniə/', 'schizo (分裂) + phrenia (心智) → 心智分裂的精神疾病', 'n.', '精神分裂症', '六级/雅思', 'Schizophrenia affects how a person perceives reality.', '精神分裂症会影响一个人对现实的感知。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 5, 'schizoid', '/ˈskɪtsɔɪd/', 'schiz (分裂) + oid (像……的) → 性格分裂疏离的', 'adj.', '精神分裂型的；孤僻的', 'GRE', 'He displayed schizoid tendencies in social settings.', '他在社交场合中表现出孤僻疏离的倾向。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 6, 'scission', '/ˈsɪʒn/', 'sciss (切割) + ion → 切割分开的行为', 'n.', '切断；分裂', 'GRE', 'The chemical bond undergoes scission under heat.', '这种化学键在高温下会发生断裂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 7, 'abscission', '/əbˈsɪʒn/', 'ab (离开) + sciss (切割) + ion → 组织脱落分离', 'n.', '脱落（植物学）；切除', 'GRE', 'Leaf abscission occurs naturally in autumn.', '秋季树叶会自然脱落。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scind-/-schis-'), 8, 'prescind', '/prɪˈsɪnd/', 'pre (在前面) + scind (切割) → 事先切断区分开', 'v.', '暂且撇开；抽象出来考虑', 'GRE', 'Let us prescind from emotion and examine the facts.', '让我们暂且撇开情绪来审视事实。', 0, 0);

-- 426. -grad- (步/等级)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-grad-', '步/等级', 'grad 步等级逐渐明，年级逐渐的毕业升级降级清，倒退的坡度百分度在，记分明。', 426);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-grad-'), 1, 'grade', '/ɡreɪd/', 'grad (等级) + e → 划分出的等级层次', 'n./v.', '等级；年级；评分', '初中/托业', 'She received a high grade on the exam.', '她在考试中得到了高分。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 2, 'gradual', '/ˈɡrædʒuəl/', 'grad (步) + ual → 一步一步前进的', 'adj.', '逐渐的；渐进的', '四级/托业', 'There has been a gradual improvement in sales.', '销售情况已经逐渐好转。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 3, 'graduate', '/ˈɡrædʒueɪt/', 'grad (等级) + uate → 完成某一学业等级', 'v./n.', '毕业；毕业生', '初中/托业', 'She will graduate from college next spring.', '她明年春天将从大学毕业。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 4, 'upgrade', '/ˈʌpɡreɪd/', 'up (向上) + grade (等级) → 提升到更高等级', 'v./n.', '升级；提升', '四级/托业', 'The airline upgraded her to first class.', '航空公司将她升级到了头等舱。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 5, 'downgrade', '/ˈdaʊnɡreɪd/', 'down (向下) + grade (等级) → 降到更低等级', 'v./n.', '降级；降低', '六级/雅思', 'The analyst downgraded the company stock rating.', '这位分析师下调了该公司的股票评级。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 6, 'retrograde', '/ˈretrəɡreɪd/', 'retro (向后) + grad (步) + e → 向后退步的', 'adj./v.', '倒退的；逆行的', 'GRE', 'Critics called the policy a retrograde step.', '批评者称这项政策是一种倒退。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 7, 'gradient', '/ˈɡreɪdiənt/', 'grad (步/等级) + ient → 数值逐步变化的程度', 'n.', '坡度；梯度', 'GRE', 'The road has a steep gradient near the summit.', '这条路在山顶附近坡度很陡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-grad-'), 8, 'centigrade', '/ˈsentɪɡreɪd/', 'centi (百) + grade (等级) → 分为一百等级的温标', 'adj./n.', '摄氏度的；百分度', '六级/雅思', 'Water boils at 100 degrees centigrade.', '水在摄氏100度沸腾。', 0, 0);

-- 427. -ten-/-tenac- (持有)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ten-/-tenac-', '持有', 'ten tenac 持有握住坚持明，信条租户坚韧的任期清，可支撑的中尉站不住脚的坚韧性在，记分明。', 427);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 1, 'tenet', '/ˈtenɪt/', 'ten (持有) + et → 坚持持守的信念', 'n.', '信条；原则', 'GRE', 'Equality is a core tenet of the movement.', '平等是这场运动的核心信条。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 2, 'tenant', '/ˈtenənt/', 'ten (持有) + ant → 持有租赁权居住的人', 'n.', '租户；佃户', '六级/雅思', 'The tenant signed a one-year lease.', '这位租户签署了一年期的租约。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 3, 'tenacious', '/təˈneɪʃəs/', 'tenac (坚持) + ious → 紧紧抓住不放的', 'adj.', '坚韧的；顽强的', 'GRE', 'She is a tenacious negotiator who never gives up.', '她是一位从不放弃的顽强谈判者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 4, 'tenure', '/ˈtenjər/', 'ten (持有) + ure → 持有职位的期限', 'n.', '任期；终身职位', 'GRE', 'He was granted tenure after years of research.', '经过多年研究，他获得了终身教职。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 5, 'tenable', '/ˈtenəbl/', 'ten (持守) + able → 能够坚持住的', 'adj.', '站得住脚的；可维持的', 'GRE', 'His argument is no longer tenable given the evidence.', '鉴于这些证据，他的论点已站不住脚了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 6, 'lieutenant', '/luˈtenənt/', 'lieu (位置) + ten (持有) + ant → 持有代理职位的人', 'n.', '中尉；副官', 'GRE', 'The lieutenant led the platoon into battle.', '这位中尉带领排队进入战斗。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 7, 'untenable', '/ʌnˈtenəbl/', 'un (不) + tenable (站得住脚的) → 无法站得住脚的', 'adj.', '站不住脚的；无法维持的', 'GRE', 'The company position became untenable after the scandal.', '丑闻之后，公司的立场变得站不住脚。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ten-/-tenac-'), 8, 'tenacity', '/təˈnæsəti/', 'tenac (坚持) + ity → 坚持不懈的性质', 'n.', '坚韧；顽强', 'GRE', 'Her tenacity helped her overcome every obstacle.', '她的坚韧帮助她克服了每一个障碍。', 0, 0);

-- 428. -poly- (多)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-poly-', '多', 'poly 多多种多样明，一夫多妻制多语言者博学者聚合物清，多音的多面手一神论多项式在，记分明。', 428);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-poly-'), 1, 'polygamy', '/pəˈlɪɡəmi/', 'poly (多) + gamy (婚姻) → 拥有多个配偶的婚姻制度', 'n.', '一夫多妻（或一妻多夫）制', '六级/雅思', 'Polygamy is illegal in most Western countries.', '在大多数西方国家，多配偶制是违法的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 2, 'polyglot', '/ˈpɑːliɡlɑːt/', 'poly (多) + glot (语言) → 掌握多种语言的人', 'n./adj.', '通晓多种语言的人；多种语言的', 'GRE', 'The polyglot could converse fluently in six languages.', '这位通晓多国语言的人能用六种语言流利交谈。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 3, 'polymath', '/ˈpɑːlimæθ/', 'poly (多) + math (学问) → 精通多个学科领域的人', 'n.', '博学者；通才', 'GRE', 'Leonardo da Vinci was a true polymath.', '达·芬奇是一位真正的博学多才者。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 4, 'polymer', '/ˈpɑːlɪmər/', 'poly (多) + mer (部分/单元) → 由多个重复单元组成的大分子', 'n.', '聚合物', '六级/雅思', 'Plastic is made from synthetic polymers.', '塑料是由合成聚合物制成的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 5, 'polyphony', '/pəˈlɪfəni/', 'poly (多) + phony (声音) → 多个声部同时进行的音乐', 'n.', '复调音乐', 'GRE', 'Renaissance composers were masters of polyphony.', '文艺复兴时期的作曲家是复调音乐的大师。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 6, 'polygraph', '/ˈpɑːliɡræf/', 'poly (多) + graph (记录) → 同时记录多项生理指标的仪器', 'n.', '测谎仪', 'GRE', 'He agreed to take a polygraph test.', '他同意接受测谎测试。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 7, 'polytheism', '/ˈpɑːliθiɪzəm/', 'poly (多) + theism (神论) → 信仰多个神的宗教体系', 'n.', '多神论', 'GRE', 'Ancient Greek religion was based on polytheism.', '古希腊宗教以多神论为基础。', 0, 0),
((SELECT id FROM root_units WHERE root = '-poly-'), 8, 'polynomial', '/ˌpɑːliˈnoʊmiəl/', 'poly (多) + nomial (项的) → 由多个项组成的代数式', 'n./adj.', '多项式；多项式的', 'GRE', 'Students learned to factor a polynomial equation.', '学生们学习了如何对多项式方程进行因式分解。', 0, 0);

-- 429. -therm- (热)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-therm-', '热', 'therm 热温度热量明，温度计热的热水瓶恒温器清，体温过低地热的热力学放热的在，记分明。', 429);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-therm-'), 1, 'thermometer', '/θərˈmɑːmɪtər/', 'therm (热/温度) + meter (测量仪) → 测量温度的仪器', 'n.', '温度计', '初中/托业', 'The thermometer showed a high fever.', '温度计显示出高烧。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 2, 'thermal', '/ˈθɜːrml/', 'therm (热) + al → 与热量相关的', 'adj.', '热的；保温的', '六级/雅思', 'She wore thermal underwear in the cold.', '天冷时她穿了保暖内衣。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 3, 'thermos', '/ˈθɜːrməs/', 'therm (热) + os → 能保持液体温度的容器', 'n.', '保温瓶', '四级/托业', 'He filled the thermos with hot coffee.', '他把保温瓶装满了热咖啡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 4, 'thermostat', '/ˈθɜːrməstæt/', 'thermo (热) + stat (保持稳定) → 保持温度稳定的装置', 'n.', '恒温器', '六级/雅思', 'She adjusted the thermostat before bed.', '睡前她调整了恒温器。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 5, 'hypothermia', '/ˌhaɪpoʊˈθɜːrmiə/', 'hypo (不足) + therm (热) + ia → 体温过低的状态', 'n.', '体温过低；失温症', 'GRE', 'Hikers risk hypothermia in freezing conditions.', '徒步者在严寒条件下有体温过低的风险。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 6, 'geothermal', '/ˌdʒiːoʊˈθɜːrml/', 'geo (地球) + thermal (热的) → 来自地球内部的热能', 'adj.', '地热的', '六级/雅思', 'Iceland relies heavily on geothermal energy.', '冰岛严重依赖地热能源。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 7, 'thermodynamics', '/ˌθɜːrmoʊdaɪˈnæmɪks/', 'thermo (热) + dynamics (动力学) → 研究热与能量关系的学科', 'n.', '热力学', 'GRE', 'The engine design relies on thermodynamics.', '这台发动机的设计依赖于热力学原理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-therm-'), 8, 'exothermic', '/ˌeksoʊˈθɜːrmɪk/', 'exo (向外) + therm (热) + ic → 向外释放热量的', 'adj.', '放热的（化学反应）', 'GRE', 'Combustion is a classic exothermic reaction.', '燃烧是典型的放热反应。', 0, 0);

-- 430. -pod- (足，希腊语)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pod-', '足（希腊语）', 'pod 足希腊语足部明，讲台节肢动物腹足类假足清，足病医生对跖点足病学蜥脚类恐龙在，记分明。', 430);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-pod-'), 1, 'podium', '/ˈpoʊdiəm/', 'pod (足/基座) + ium → 立于其上发言的台座', 'n.', '讲台；领奖台', '六级/雅思', 'The winner stood proudly on the podium.', '获胜者自豪地站在领奖台上。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 2, 'arthropod', '/ˈɑːrθrəpɑːd/', 'arthro (关节) + pod (足) → 有分节足肢的动物', 'n.', '节肢动物', '六级/雅思', 'Insects and spiders are both arthropods.', '昆虫和蜘蛛都是节肢动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 3, 'gastropod', '/ˈɡæstrəpɑːd/', 'gastro (胃/腹部) + pod (足) → 用腹部移动的软体动物', 'n.', '腹足类动物（如蜗牛）', 'GRE', 'Snails and slugs are classified as gastropods.', '蜗牛和鼻涕虫都被归类为腹足类动物。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 4, 'pseudopod', '/ˈsuːdəpɑːd/', 'pseudo (假的) + pod (足) → 临时伸出用于移动的假足', 'n.', '伪足', 'GRE', 'The amoeba moves using a temporary pseudopod.', '变形虫利用临时的伪足移动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 5, 'podiatrist', '/pəˈdaɪətrɪst/', 'pod (足) + iatrist (医生) → 治疗足部疾病的医生', 'n.', '足病医生', 'GRE', 'She visited a podiatrist for her foot pain.', '她因脚痛去看了足病医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 6, 'antipode', '/ˈæntɪpoʊd/', 'anti (相反) + pod (足) → 地球上脚对着脚的相反位置', 'n.', '对跖点；对立面', 'GRE', 'New Zealand is roughly the antipode of Spain.', '新西兰大致是西班牙的对跖点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 7, 'podiatry', '/pəˈdaɪətri/', 'pod (足) + iatry (医学/治疗) → 足部疾病的医学分科', 'n.', '足病学', 'GRE', 'He is studying podiatry at medical school.', '他正在医学院学习足病学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-pod-'), 8, 'sauropod', '/ˈsɔːrəpɑːd/', 'sauro (蜥蜴) + pod (足) → 长着粗壮四足的巨型蜥脚类恐龙', 'n.', '蜥脚类恐龙', 'GRE', 'The sauropod was one of the largest land animals ever.', '这种蜥脚类恐龙是有史以来最大的陆生动物之一。', 0, 0);

-- 431. -helio- (太阳)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-helio-', '太阳', 'helio 太阳日光明，向日性太阳中心说氦日光浴场清，近日点远日点定日镜太阳层在，记分明。', 431);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-helio-'), 1, 'heliocentric', '/ˌhiːlioʊˈsentrɪk/', 'helio (太阳) + centric (以……为中心的) → 以太阳为中心的学说', 'adj.', '以太阳为中心的', '六级/雅思', 'Copernicus proposed the heliocentric model of the solar system.', '哥白尼提出了太阳系的日心说模型。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 2, 'heliotrope', '/ˈhiːliətroʊp/', 'helio (太阳) + trope (转向) → 随太阳转动的植物', 'n.', '向日性植物；淡紫色', 'GRE', 'The heliotrope flowers turned to follow the sun.', '这种向日性花朵随着太阳转动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 3, 'helium', '/ˈhiːliəm/', 'heli (太阳，因最初在太阳光谱中发现) + um → 一种化学元素', 'n.', '氦（元素）', '六级/雅思', 'The balloon was filled with helium gas.', '这个气球里充满了氦气。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 4, 'heliport', '/ˈhelɪpɔːrt/', 'heli (=helicopter 直升机，与helio词形巧合) + port (港口) → 直升机的起降场地', 'n.', '直升机停机坪', 'GRE', 'The hospital built a heliport on its roof.', '这家医院在屋顶建了一个直升机停机坪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 5, 'heliosphere', '/ˈhiːlioʊsfɪr/', 'helio (太阳) + sphere (球体) → 太阳风所及的空间区域', 'n.', '太阳层；日球层', 'GRE', 'The spacecraft finally exited the heliosphere.', '这艘航天器终于飞出了太阳层。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 6, 'aphelion', '/æˈfiːliən/', 'ap (远离) + helio (太阳) + n → 行星轨道上离太阳最远的点', 'n.', '远日点', 'GRE', 'The comet reaches aphelion far beyond Pluto.', '这颗彗星在远日点时远在冥王星之外。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 7, 'perihelion', '/ˌperɪˈhiːliən/', 'peri (周围/靠近) + helio (太阳) + n → 行星轨道上离太阳最近的点', 'n.', '近日点', 'GRE', 'Earth reaches perihelion in early January.', '地球在一月初到达近日点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-helio-'), 8, 'heliostat', '/ˈhiːliəstæt/', 'helio (太阳) + stat (保持稳定) → 持续反射太阳光的定日装置', 'n.', '定日镜', 'GRE', 'The heliostat reflects sunlight onto the solar tower.', '定日镜将阳光反射到太阳能塔上。', 0, 0);

-- 432. -satis- (足够)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-satis-', '足够', 'satis 足够满足充分明，满意满足的令人满意的贪得无厌的清，使满足满足感不满意的不令人满意的在，记分明。', 432);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-satis-'), 1, 'satisfy', '/ˈsætɪsfaɪ/', 'satis (足够) + fy (使) → 使达到足够满意的程度', 'v.', '使满意；满足', '初中/托业', 'The meal did not satisfy his hunger.', '这顿饭没能满足他的饥饿感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 2, 'satisfaction', '/ˌsætɪsˈfækʃn/', 'satisfy (满足) + action → 满足后的状态', 'n.', '满意；满足', '四级/托业', 'She smiled with satisfaction at her results.', '她对自己的成绩满意地笑了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 3, 'satisfactory', '/ˌsætɪsˈfæktəri/', 'satisfy (满足) + actory → 足以令人满意的', 'adj.', '令人满意的', '四级/托业', 'His work was deemed satisfactory by the manager.', '经理认为他的工作令人满意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 4, 'insatiable', '/ɪnˈseɪʃəbl/', 'in (不) + satis (足够) + able → 无法被满足的', 'adj.', '贪得无厌的；无法满足的', 'GRE', 'He has an insatiable curiosity about the world.', '他对世界有着无法满足的好奇心。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 5, 'satiate', '/ˈseɪʃieɪt/', 'satis (足够) + ate → 使完全满足', 'v.', '使充分满足；使饱足', 'GRE', 'Nothing could satiate his thirst for success.', '没有什么能满足他对成功的渴望。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 6, 'satiety', '/səˈtaɪəti/', 'satiate (使满足) + ty → 完全满足饱足的状态', 'n.', '饱足感；满足感', 'GRE', 'Fiber-rich foods promote a feeling of satiety.', '富含纤维的食物能促进饱腹感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 7, 'dissatisfied', '/dɪsˈsætɪsfaɪd/', 'dis (不) + satisfy (满足) + ed → 没有感到满足的', 'adj.', '不满意的', '四级/托业', 'Many customers were dissatisfied with the service.', '许多顾客对这项服务感到不满意。', 0, 0),
((SELECT id FROM root_units WHERE root = '-satis-'), 8, 'unsatisfactory', '/ˌʌnsætɪsˈfæktəri/', 'un (不) + satisfactory (令人满意的) → 不够令人满意的', 'adj.', '不令人满意的；不合格的', '六级/雅思', 'The report was rejected as unsatisfactory.', '这份报告因不合格而被驳回。', 0, 0);

-- 433. -cata- (向下)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cata-', '向下', 'cata 向下彻底完全明，大灾难目录弹射器催化剂清，大变动地下墓穴白内障范畴在，记分明。', 433);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-cata-'), 1, 'catastrophe', '/kəˈtæstrəfi/', 'cata (向下/彻底) + strophe (转/翻转) → 局面彻底向下翻转', 'n.', '大灾难；惨祸', '四级/托业', 'The flood was a catastrophe for local farmers.', '这场洪水对当地农民来说是一场灾难。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 2, 'catalog', '/ˈkætəlɔːɡ/', 'cata (完全/彻底) + log (记录/言辞) → 完整详尽地记录条目', 'n./v.', '目录；编目', '四级/托业', 'The library keeps a catalog of all its books.', '图书馆保存着所有藏书的目录。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 3, 'catapult', '/ˈkætəpʌlt/', 'cata (向下/猛烈) + pult (投掷) → 猛力投掷的装置', 'n./v.', '弹射器；投石器；猛力弹射', 'GRE', 'The catapult launched the ball across the field.', '这台弹射器把球弹射到了场地另一端。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 4, 'catalyst', '/ˈkætəlɪst/', 'cata (向下/彻底) + lyst (分解) → 促使反应彻底发生的物质', 'n.', '催化剂；促进因素', '六级/雅思', 'The scandal acted as a catalyst for reform.', '这起丑闻成为了改革的催化剂。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 5, 'cataclysm', '/ˈkætəklɪzəm/', 'cata (向下) + clysm (洪水/冲刷) → 彻底冲毁一切的灾变', 'n.', '大灾变；大变动', 'GRE', 'The war brought a social cataclysm to the region.', '这场战争给该地区带来了社会大动荡。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 6, 'catacomb', '/ˈkætəkoʊm/', 'cata (向下) + comb (=tomb 墓穴) → 向下延伸的地下墓穴', 'n.', '地下墓穴', 'GRE', 'Tourists explored the ancient catacombs of Rome.', '游客们探索了罗马古老的地下墓穴。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 7, 'cataract', '/ˈkætərækt/', 'cata (向下) + ract (冲/流) → 像瀑布般向下倾泻的病变，也指眼部浑浊', 'n.', '大瀑布；白内障', 'GRE', 'The surgery successfully removed her cataracts.', '手术成功切除了她的白内障。', 0, 0),
((SELECT id FROM root_units WHERE root = '-cata-'), 8, 'category', '/ˈkætəɡɔːri/', 'cata (向下/彻底) + gory (宣称/分类) → 彻底清晰划分出的类别', 'n.', '类别；范畴', '四级/托业', 'Books are organized into several categories.', '书籍被分成了几个类别。', 0, 0);

-- 434. -para- (旁)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-para-', '旁', 'para 旁边超越明，悖论典范平行的麻痹清，意译医护人员寄生虫超常的在，记分明。', 434);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-para-'), 1, 'paradox', '/ˈpærədɑːks/', 'para (旁/相悖) + dox (意见) → 与常见看法相悖的说法', 'n.', '悖论；自相矛盾的说法', '六级/雅思', 'It is a paradox that haste often causes delay.', '欲速则不达，这是个悖论。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 2, 'paradigm', '/ˈpærədaɪm/', 'para (旁/并列) + digm (展示) → 并列展示出来作为范例的模式', 'n.', '范例；范式', '六级/雅思', 'The discovery created a new scientific paradigm.', '这项发现创造了一种新的科学范式。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 3, 'parallel', '/ˈpærəlel/', 'para (旁边) + allel (彼此) → 彼此沿着旁边延伸永不相交', 'adj./n.', '平行的；相似之处', '初中/托业', 'The two roads run parallel to each other.', '这两条路彼此平行延伸。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 4, 'paralysis', '/pəˈræləsɪs/', 'para (旁/偏离) + lysis (松解) → 身体机能松解失效', 'n.', '瘫痪；麻痹', '六级/雅思', 'The injury caused partial paralysis of his legs.', '这次受伤导致他双腿部分瘫痪。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 5, 'paraphrase', '/ˈpærəfreɪz/', 'para (旁/并列) + phrase (措辞) → 用另一种措辞并列表达同一意思', 'v./n.', '释义；改述', '六级/雅思', 'Please paraphrase the passage in your own words.', '请用你自己的话复述这段文字。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 6, 'paramedic', '/ˌpærəˈmedɪk/', 'para (辅助/旁) + medic (医疗的) → 在正式医生旁协助的医疗人员', 'n.', '护理人员；医务辅助人员', '六级/雅思', 'The paramedics arrived quickly at the accident scene.', '医护人员迅速赶到了事故现场。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 7, 'parasite', '/ˈpærəsaɪt/', 'para (旁边) + site (食物/寄居) → 依附在旁边摄取他者养分的生物', 'n.', '寄生虫；寄生动植物', '六级/雅思', 'The parasite lives inside its host undetected.', '这种寄生虫隐藏在宿主体内不被察觉。', 0, 0),
((SELECT id FROM root_units WHERE root = '-para-'), 8, 'paranormal', '/ˌpærəˈnɔːrml/', 'para (超出) + normal (正常的) → 超出正常范畴的', 'adj.', '超自然的；反常的', 'GRE', 'She claims to have had a paranormal experience.', '她声称自己有过一次超自然的经历。', 0, 0);

-- 435. -epi- (之上)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-epi-', '之上', 'epi 之上外部附加明，流行病表皮墓志铭尾声清，一集插曲震中顿悟外号在，记分明。', 435);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-epi-'), 1, 'epidemic', '/ˌepɪˈdemɪk/', 'epi (之上/遍及) + dem (人民) + ic → 疾病遍及人群之上蔓延', 'n./adj.', '流行病；流行的', '六级/雅思', 'The city struggled to contain the epidemic.', '这座城市努力控制这场流行病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 2, 'epidermis', '/ˌepɪˈdɜːrmɪs/', 'epi (之上) + derm (皮肤) + is → 皮肤最外层的结构', 'n.', '表皮', '六级/雅思', 'The epidermis protects the body from infection.', '表皮保护身体免受感染。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 3, 'epitaph', '/ˈepɪtæf/', 'epi (之上) + taph (坟墓) → 刻在墓碑之上的文字', 'n.', '墓志铭', 'GRE', 'The epitaph read a simple, touching message.', '墓志铭上写着一句简单而动人的话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 4, 'epilogue', '/ˈepɪlɔːɡ/', 'epi (之后/附加) + logue (言辞) → 正文之后附加的结语', 'n.', '尾声；后记', 'GRE', 'The novel epilogue reveals what happened years later.', '小说的尾声揭示了多年后发生的事情。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 5, 'episode', '/ˈepɪsoʊd/', 'epi (附加) + sode (进入/插入) → 插入主线之中的一段情节', 'n.', '一集；事件；插曲', '四级/托业', 'The final episode of the show aired last night.', '这部剧的最后一集昨晚播出了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 6, 'epicenter', '/ˈepɪsentər/', 'epi (之上) + center (中心) → 地震震源正上方的地面中心点', 'n.', '震中；中心', '六级/雅思', 'The village was close to the earthquake epicenter.', '这个村庄靠近地震震中。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 7, 'epiphany', '/ɪˈpɪfəni/', 'epi (之上/显现) + phany (显示) → 真理忽然向上显现出来', 'n.', '顿悟；启示', 'GRE', 'She had a sudden epiphany about her career path.', '她突然对自己的职业道路有了顿悟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-epi-'), 8, 'epithet', '/ˈepɪθet/', 'epi (附加) + thet (放置) → 附加在人名之上的描述性称号', 'n.', '称号；绰号（常含贬义）', 'GRE', 'The dictator was given a scornful epithet by historians.', '这位独裁者被历史学家冠以蔑称。', 0, 0);

-- 436. -hyper- (过度)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hyper-', '过度', 'hyper 过度超越过分明，活跃过度的夸张高血压超链接清，敏感的过度通气过度膨胀萎缩在，记分明。', 436);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hyper-'), 1, 'hyperactive', '/ˌhaɪpərˈæktɪv/', 'hyper (过度) + active (活跃的) → 活跃得超出正常程度的', 'adj.', '过度活跃的', '六级/雅思', 'The hyperactive child could not sit still in class.', '这个过度活跃的孩子上课时无法安静坐着。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 2, 'hyperbole', '/haɪˈpɜːrbəli/', 'hyper (过度) + bole (投掷/表达) → 过度夸张地表达', 'n.', '夸张手法', 'GRE', 'Saying "I could eat a horse" is clear hyperbole.', '说"我能吃下一匹马"显然是夸张手法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 3, 'hypertension', '/ˌhaɪpərˈtenʃn/', 'hyper (过度) + tension (紧张/压力) → 血压过高的病症', 'n.', '高血压', '六级/雅思', 'He was diagnosed with hypertension last year.', '他去年被诊断患有高血压。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 4, 'hyperlink', '/ˈhaɪpərlɪŋk/', 'hyper (超越) + link (链接) → 超越文本本身的链接', 'n.', '超链接', '六级/雅思', 'Click the hyperlink to visit the website.', '点击超链接访问该网站。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 5, 'hypersensitive', '/ˌhaɪpərˈsensətɪv/', 'hyper (过度) + sensitive (敏感的) → 反应过度敏感的', 'adj.', '过度敏感的', 'GRE', 'She is hypersensitive to criticism of her work.', '她对别人批评她的工作过度敏感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 6, 'hyperventilate', '/ˌhaɪpərˈventɪleɪt/', 'hyper (过度) + ventilate (通气) → 呼吸过度急促', 'v.', '换气过度', 'GRE', 'She began to hyperventilate during the panic attack.', '她在惊恐发作时开始换气过度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 7, 'hyperinflation', '/ˌhaɪpərɪnˈfleɪʃn/', 'hyper (过度) + inflation (通货膨胀) → 极端严重的通货膨胀', 'n.', '恶性通货膨胀', 'GRE', 'Hyperinflation destroyed the value of the currency.', '恶性通货膨胀摧毁了该货币的价值。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hyper-'), 8, 'hypertrophy', '/haɪˈpɜːrtrəfi/', 'hyper (过度) + trophy (营养/生长) → 组织过度生长肥大', 'n.', '肥大（医学术语）', 'GRE', 'Weightlifting can cause muscle hypertrophy.', '举重可能导致肌肉肥大。', 0, 0);

-- 437. -hypo- (不足)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-hypo-', '不足', 'hypo 不足之下假设明，假设皮下注射的低血糖低温症清，虚伪伪君子低血压过敏原的在，记分明。', 437);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-hypo-'), 1, 'hypothesis', '/haɪˈpɑːθəsɪs/', 'hypo (在……之下) + thesis (论点) → 作为论证基础放在下面的假定', 'n.', '假设；假说', '六级/雅思', 'The scientist tested her hypothesis through experiments.', '这位科学家通过实验检验了她的假设。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 2, 'hypodermic', '/ˌhaɪpəˈdɜːrmɪk/', 'hypo (之下) + derm (皮肤) + ic → 注射到皮肤之下的', 'adj.', '皮下注射的', 'GRE', 'The nurse prepared a hypodermic needle.', '护士准备了一支皮下注射针。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 3, 'hypoallergenic', '/ˌhaɪpoʊˌælərˈdʒenɪk/', 'hypo (不足/较少) + allergenic (过敏性的) → 引起过敏反应较少的', 'adj.', '低过敏性的', 'GRE', 'She uses hypoallergenic skincare products.', '她使用低过敏性的护肤产品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 4, 'hypothermia', '/ˌhaɪpoʊˈθɜːrmiə/', 'hypo (不足) + therm (热) + ia → 体温低于正常水平的状态', 'n.', '体温过低；失温症', 'GRE', 'The lost hikers suffered from hypothermia.', '迷路的徒步者患上了体温过低症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 5, 'hypoglycemia', '/ˌhaɪpoʊɡlaɪˈsiːmiə/', 'hypo (不足) + glyc (糖) + emia (血液状态) → 血糖低于正常水平', 'n.', '低血糖症', 'GRE', 'Skipping meals can trigger hypoglycemia.', '不吃饭可能引发低血糖症。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 6, 'hypocrisy', '/hɪˈpɑːkrəsi/', 'hypo (不足/虚假) + crisy (判断/表演) → 言行不一的虚假表演', 'n.', '虚伪；伪善', '六级/雅思', 'Critics accused the politician of hypocrisy.', '批评者指责这位政客言行不一。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 7, 'hypocrite', '/ˈhɪpəkrɪt/', 'hypo (虚假) + crite (判断者/表演者) → 言行不一的虚伪之人', 'n.', '伪君子；虚伪的人', '六级/雅思', 'He was called a hypocrite for breaking his own rules.', '他因违反自己定下的规矩而被称为伪君子。', 0, 0),
((SELECT id FROM root_units WHERE root = '-hypo-'), 8, 'hypotension', '/ˌhaɪpoʊˈtenʃn/', 'hypo (不足) + tension (压力) → 血压低于正常水平', 'n.', '低血压', 'GRE', 'Hypotension can cause dizziness upon standing.', '低血压会导致站立时头晕。', 0, 0);

-- 438. -meta- (之后/超越)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-meta-', '之后/超越', 'meta 之后超越变化明，隐喻新陈代谢元数据超越自身清，转移虚拟空间元认知元语言形态变化的在，记分明。', 438);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-meta-'), 1, 'metaphor', '/ˈmetəfər/', 'meta (变化/转移) + phor (携带) → 把意义转移到另一事物上', 'n.', '隐喻；暗喻', '四级/托业', 'Life is often described using the metaphor of a journey.', '人生常被用旅程这一隐喻来描述。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 2, 'metabolism', '/məˈtæbəlɪzəm/', 'meta (变化) + bolism (投掷/转变) → 体内物质不断转变的过程', 'n.', '新陈代谢', '六级/雅思', 'Exercise can boost your metabolism.', '运动可以促进你的新陈代谢。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 3, 'metadata', '/ˈmetədeɪtə/', 'meta (超越/关于) + data (数据) → 描述数据本身的数据', 'n.', '元数据', '六级/雅思', 'The photo metadata includes the date and location.', '这张照片的元数据包括日期和地点。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 4, 'metastasis', '/məˈtæstəsɪs/', 'meta (变化/转移) + stasis (位置) → 病变位置发生转移', 'n.', '转移（癌症术语）', 'GRE', 'The scan showed no signs of metastasis.', '扫描显示没有转移的迹象。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 5, 'metaverse', '/ˈmetəvɜːrs/', 'meta (超越) + verse (=universe 宇宙) → 超越现实宇宙的虚拟空间', 'n.', '元宇宙', '六级/雅思', 'Several tech companies are investing in the metaverse.', '多家科技公司正在投资元宇宙。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 6, 'metacognition', '/ˌmetəkɑːɡˈnɪʃn/', 'meta (超越/关于) + cognition (认知) → 对自身认知过程的认知', 'n.', '元认知', 'GRE', 'Metacognition helps students monitor their own learning.', '元认知帮助学生监控自己的学习过程。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 7, 'metalanguage', '/ˈmetəlæŋɡwɪdʒ/', 'meta (关于) + language (语言) → 用来描述语言本身的语言', 'n.', '元语言', 'GRE', 'Linguists use a metalanguage to analyze grammar.', '语言学家使用元语言来分析语法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-meta-'), 8, 'metamorphic', '/ˌmetəˈmɔːrfɪk/', 'meta (变化) + morphic (形态的) → 经历形态转变的', 'adj.', '变质的（地质学）；变形的', 'GRE', 'Marble is a type of metamorphic rock.', '大理石是一种变质岩。', 0, 0);

-- 439. -peri- (周围)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-peri-', '周围', 'peri 周围环绕附近明，周长潜望镜周期性的外围的清，围产期的近地点心包膜周边地区在，记分明。', 439);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-peri-'), 1, 'perimeter', '/pəˈrɪmɪtər/', 'peri (周围) + meter (测量) → 测量物体周围边界的长度', 'n.', '周长；周边', '六级/雅思', 'Guards patrolled the perimeter of the base.', '警卫在基地周边巡逻。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 2, 'periscope', '/ˈperɪskoʊp/', 'peri (周围) + scope (观察) → 观察周围环境的装置', 'n.', '潜望镜', 'GRE', 'The submarine crew used a periscope to spot the ship.', '潜艇船员用潜望镜发现了那艘船。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 3, 'periodic', '/ˌpɪriˈɑːdɪk/', 'peri (周围/循环) + od (道路) + ic → 按一定周期循环发生的', 'adj.', '周期性的；定期的', '六级/雅思', 'He receives periodic updates on the project.', '他定期收到关于这个项目的最新进展。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 4, 'peripheral', '/pəˈrɪfərəl/', 'peri (周围) + pher (携带) + al → 处于主体周围边缘的', 'adj./n.', '外围的；次要的；外围设备', 'GRE', 'She noticed movement in her peripheral vision.', '她在余光中注意到了动静。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 5, 'perinatal', '/ˌperɪˈneɪtl/', 'peri (周围/前后) + natal (出生的) → 围绕出生前后的时期', 'adj.', '围产期的', 'GRE', 'The clinic specializes in perinatal care.', '这家诊所专攻围产期护理。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 6, 'perigee', '/ˈperɪdʒiː/', 'peri (周围/靠近) + gee (地球) → 卫星轨道上离地球最近的点', 'n.', '近地点', 'GRE', 'The moon appeared larger near its perigee.', '月球接近近地点时看起来更大。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 7, 'pericardium', '/ˌperɪˈkɑːrdiəm/', 'peri (周围) + cardi (心脏) + um → 包裹在心脏周围的膜', 'n.', '心包膜', 'GRE', 'The pericardium protects and lubricates the heart.', '心包膜保护并润滑心脏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-peri-'), 8, 'periphery', '/pəˈrɪfəri/', 'peri (周围) + phery (携带/边界) → 事物的边缘地带', 'n.', '边缘；周边地区', 'GRE', 'The new factory is located on the periphery of the city.', '这家新工厂位于城市的边缘地带。', 0, 0);

-- 440. -anti- (反对)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-anti-', '反对', 'anti 反对对抗相反明，解药抗体对手抗菌的清，反感反论题反病毒的反社会的在，记分明。', 440);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-anti-'), 1, 'antidote', '/ˈæntidoʊt/', 'anti (对抗) + dote (给予) → 给予以对抗毒性的药物', 'n.', '解药；解毒剂', '六级/雅思', 'Doctors administered the antidote immediately.', '医生立即给他服用了解药。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 2, 'antibody', '/ˈæntibɑːdi/', 'anti (对抗) + body (物体) → 对抗病原体的免疫物质', 'n.', '抗体', '六级/雅思', 'The vaccine helps the body produce antibodies.', '这种疫苗有助于身体产生抗体。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 3, 'antagonist', '/ænˈtæɡənɪst/', 'anti (对抗) + agon (斗争) + ist → 与主角对抗斗争的人', 'n.', '对手；反派角色', '六级/雅思', 'The film villain is a compelling antagonist.', '这部电影的反派是一个引人入胜的对手角色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 4, 'antiseptic', '/ˌæntiˈseptɪk/', 'anti (对抗) + septic (腐败的/感染的) → 对抗细菌感染的', 'adj./n.', '抗菌的；消毒剂', '六级/雅思', 'She applied antiseptic cream to the wound.', '她在伤口上涂抹了抗菌药膏。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 5, 'antipathy', '/ænˈtɪpəθi/', 'anti (相反) + pathy (情感) → 对某事物的强烈反感', 'n.', '反感；厌恶', 'GRE', 'She has a deep antipathy toward dishonesty.', '她对不诚实的行为深恶痛绝。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 6, 'antithesis', '/ænˈtɪθəsɪs/', 'anti (相反) + thesis (论点) → 与原论点完全相反的论点', 'n.', '对立面；反论题', 'GRE', 'His calm demeanor is the antithesis of panic.', '他镇定的举止与恐慌截然相反。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 7, 'antivirus', '/ˌæntiˈvaɪrəs/', 'anti (对抗) + virus (病毒) → 对抗计算机病毒的软件', 'n./adj.', '杀毒软件；反病毒的', '六级/雅思', 'Install antivirus software to protect your computer.', '安装杀毒软件来保护你的电脑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-anti-'), 8, 'antisocial', '/ˌæntiˈsoʊʃl/', 'anti (反对) + social (社会的) → 反对社会规范或疏远社交的', 'adj.', '反社会的；不合群的', '六级/雅思', 'His antisocial behavior worried his teachers.', '他反社会的行为让老师们感到担忧。', 0, 0);

-- 441. -dia- (穿过)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-dia-', '穿过', 'dia 穿过横贯之间明，诊断对话直径隔膜清，方言糖尿病方言的透析周期在，记分明。', 441);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-dia-'), 1, 'diagnosis', '/ˌdaɪəɡˈnoʊsɪs/', 'dia (穿过/彻底) + gnosis (了解) → 透彻了解病情后得出的判断', 'n.', '诊断', '六级/雅思', 'The doctor confirmed the diagnosis with further tests.', '医生通过进一步的检查确认了诊断。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 2, 'dialogue', '/ˈdaɪəlɔːɡ/', 'dia (之间) + logue (言语) → 两者之间的交谈', 'n.', '对话', '四级/托业', 'The two leaders engaged in a constructive dialogue.', '两位领导人进行了富有建设性的对话。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 3, 'diameter', '/daɪˈæmɪtər/', 'dia (穿过) + meter (测量) → 穿过圆心测量出的直线长度', 'n.', '直径', '六级/雅思', 'The circle has a diameter of ten centimeters.', '这个圆的直径是十厘米。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 4, 'diaphragm', '/ˈdaɪəfræm/', 'dia (横贯) + phragm (围栏/隔断) → 横贯胸腔的隔膜', 'n.', '膈膜；隔膜', 'GRE', 'Breathing deeply engages the diaphragm.', '深呼吸会用到膈膜。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 5, 'dialect', '/ˈdaɪəlekt/', 'dia (之间) + lect (说话方式) → 不同地区之间说话方式的差异', 'n.', '方言', '六级/雅思', 'She speaks a regional dialect at home.', '她在家说一种地方方言。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 6, 'diabetes', '/ˌdaɪəˈbiːtiːz/', 'dia (穿过) + betes (流经/传递) → 体液异常流经排出的疾病', 'n.', '糖尿病', '六级/雅思', 'He manages his diabetes with insulin injections.', '他通过注射胰岛素来控制糖尿病。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 7, 'diaspora', '/daɪˈæspərə/', 'dia (穿过/分散) + spora (播种) → 像种子般分散到各处的族群', 'n.', '大流散；散居族群', 'GRE', 'The Jewish diaspora spread across many countries.', '犹太人的大流散遍布许多国家。', 0, 0),
((SELECT id FROM root_units WHERE root = '-dia-'), 8, 'dialysis', '/daɪˈæləsɪs/', 'dia (穿过) + lysis (分解) → 让物质穿过膜进行分离的过程', 'n.', '透析', 'GRE', 'He undergoes dialysis three times a week.', '他每周接受三次透析治疗。', 0, 0);

-- 442. -syn-/-sym- (共同)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-syn-/-sym-', '共同', 'syn sym 共同一起同时明，交响乐合成综合对称清，同步共生综合征合成的在，记分明。', 442);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 1, 'symphony', '/ˈsɪmfəni/', 'sym (共同) + phony (声音) → 多种声音共同演奏出的乐曲', 'n.', '交响乐', '四级/托业', 'The orchestra performed a beautiful symphony.', '管弦乐团演奏了一首优美的交响乐。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 2, 'synthesis', '/ˈsɪnθəsɪs/', 'syn (共同) + thesis (放置) → 把不同部分共同放在一起形成整体', 'n.', '合成；综合', '六级/雅思', 'The chemist completed the synthesis of the compound.', '这位化学家完成了该化合物的合成。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 3, 'symmetry', '/ˈsɪmətri/', 'sym (共同) + metry (测量) → 两边共同测量出相等的比例', 'n.', '对称', '六级/雅思', 'The building design shows perfect symmetry.', '这座建筑的设计呈现出完美的对称性。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 4, 'synchronize', '/ˈsɪŋkrənaɪz/', 'syn (共同) + chron (时间) + ize → 使时间共同一致', 'v.', '使同步；使一致', '六级/雅思', 'Please synchronize your watches before the mission.', '请在执行任务前把手表调成同步。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 5, 'symbiosis', '/ˌsɪmbaɪˈoʊsɪs/', 'sym (共同) + biosis (生活) → 两种生物共同生活的关系', 'n.', '共生关系', 'GRE', 'The relationship between bees and flowers is symbiosis.', '蜜蜂和花朵之间的关系是一种共生关系。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 6, 'syndrome', '/ˈsɪndroʊm/', 'syn (共同) + drome (奔跑/发生) → 一同发生出现的一组症状', 'n.', '综合征', '六级/雅思', 'The doctor identified symptoms of a rare syndrome.', '医生发现了一种罕见综合征的症状。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 7, 'synthetic', '/sɪnˈθetɪk/', 'synthesis (合成) + etic → 人工合成而成的', 'adj.', '合成的；人造的', '六级/雅思', 'The jacket is made from synthetic fibers.', '这件夹克是由合成纤维制成的。', 0, 0),
((SELECT id FROM root_units WHERE root = '-syn-/-sym-'), 8, 'syndicate', '/ˈsɪndɪkət/', 'syn (共同) + dicate (宣称/代表) → 共同代表利益行事的团体', 'n./v.', '辛迪加；企业联合组织；联合经营', 'GRE', 'A crime syndicate controlled the city port.', '一个犯罪集团控制着这座城市的港口。', 0, 0);

-- 443. -ana- (向上/重新)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ana-', '向上/重新', 'ana 向上重新彻底明，分析解剖类比字谜清，时代错误无氧的合成代谢的过敏反应在，记分明。', 443);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ana-'), 1, 'analysis', '/əˈnæləsɪs/', 'ana (彻底) + lysis (分解) → 把事物彻底拆解考察', 'n.', '分析', '初中/托业', 'The report provides a detailed analysis of sales data.', '这份报告对销售数据进行了详细分析。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 2, 'anatomy', '/əˈnætəmi/', 'ana (彻底) + tomy (切割) → 彻底切割开来研究身体结构', 'n.', '解剖学；结构', '六级/雅思', 'Medical students must study human anatomy.', '医学生必须学习人体解剖学。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 3, 'analogy', '/əˈnælədʒi/', 'ana (重新/相应) + logy (言辞/关系) → 用相应关系重新类比说明', 'n.', '类比；类推', '六级/雅思', 'The teacher used an analogy to explain the concept.', '老师用一个类比来解释这个概念。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 4, 'anagram', '/ˈænəɡræm/', 'ana (重新) + gram (字母/文字) → 把字母重新排列组成的新词', 'n.', '字谜；变位词', 'GRE', '"Listen" is an anagram of "silent".', '"Listen"（听）是"silent"（寂静）的变位词。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 5, 'anachronism', '/əˈnækrənɪzəm/', 'ana (违反/错位) + chron (时间) + ism → 与所处时代不符的事物', 'n.', '时代错误；不合时宜的事物', 'GRE', 'The castle with electric lights seemed an anachronism.', '装有电灯的城堡显得与时代格格不入。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 6, 'anaerobic', '/ˌænəˈroʊbɪk/', 'an (无) + aer (空气) + obic → 不需要空气（氧气）的', 'adj.', '厌氧的；无氧的', 'GRE', 'Sprinting is a form of anaerobic exercise.', '短跑是一种无氧运动。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 7, 'anabolic', '/ˌænəˈbɑːlɪk/', 'ana (向上) + bolic (投掷/建造) → 向上构建组织的代谢过程', 'adj.', '合成代谢的', 'GRE', 'Anabolic steroids are banned in professional sports.', '合成代谢类固醇在职业体育中被禁止使用。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ana-'), 8, 'anaphylaxis', '/ˌænəfəˈlæksɪs/', 'ana (违反) + phylaxis (保护) → 身体对保护机制的过度违常反应', 'n.', '过敏性休克', 'GRE', 'The peanut allergy triggered severe anaphylaxis.', '花生过敏引发了严重的过敏性休克。', 0, 0);

-- 444. -ambi- (两者)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ambi-', '两者/周围', 'ambi 两者周围环绕明，模棱两可的矛盾心理的气氛雄心清，范围模糊性矛盾心态埋伏地在，记分明。', 444);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-ambi-'), 1, 'ambiguous', '/æmˈbɪɡjuəs/', 'ambi (两者/周围) + gu (驱动) + ous → 可以朝两个方向理解的', 'adj.', '模棱两可的；含糊的', '六级/雅思', 'His answer was deliberately ambiguous.', '他的回答故意含糊其辞。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 2, 'ambivalent', '/æmˈbɪvələnt/', 'ambi (两者) + val (力量/价值) + ent → 同时拥有两种相反力量的', 'adj.', '矛盾心理的；犹豫不决的', 'GRE', 'She felt ambivalent about moving abroad.', '她对出国这件事感到矛盾。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 3, 'ambiance', '/ˈæmbiəns/', 'ambi (周围) + ance → 围绕四周营造出的气氛', 'n.', '气氛；环境', '六级/雅思', 'The restaurant has a romantic ambiance.', '这家餐厅有一种浪漫的氛围。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 4, 'ambition', '/æmˈbɪʃn/', 'ambi (周围) + ition (行走，原指绕场拉票) → 四处争取以实现抱负', 'n.', '雄心；抱负', '四级/托业', 'Her ambition is to become a surgeon.', '她的志向是成为一名外科医生。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 5, 'ambit', '/ˈæmbɪt/', 'ambi (周围) + t → 围绕划定出的范围', 'n.', '范围；界限', 'GRE', 'The issue falls within the ambit of local law.', '这个问题属于地方法律的管辖范围。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 6, 'ambiguity', '/ˌæmbɪˈɡjuːəti/', 'ambiguous (模棱两可的) + ity → 模糊不清的性质', 'n.', '模糊性；歧义', 'GRE', 'The contract wording left room for ambiguity.', '合同措辞留下了产生歧义的空间。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 7, 'ambivalence', '/æmˈbɪvələns/', 'ambivalent (矛盾心理的) + ce → 矛盾心态的状态', 'n.', '矛盾心态；矛盾情绪', 'GRE', 'He expressed ambivalence about the new policy.', '他对这项新政策表达了矛盾的态度。', 0, 0),
((SELECT id FROM root_units WHERE root = '-ambi-'), 8, 'ambuscade', '/ˈæmbəskeɪd/', 'ambi (周围) + scade (=cache 隐藏，词源相关) → 埋伏在四周的伏击', 'n.', '埋伏；伏击', 'GRE', 'The soldiers were caught in an ambuscade.', '士兵们遭遇了一场埋伏。', 0, 0);

-- 445. -contra-/-counter- (反对/相反)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-contra-/-counter-', '反对/相反', 'contra counter 反对相反对立明，相反的对比违反反驳清，假币禁运反制命令反语的避孕的在，记分明。', 445);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 1, 'contrary', '/ˈkɑːntreri/', 'contra (相反) + ry → 处于相反方向立场的', 'adj./n.', '相反的；相反的事物', '四级/托业', 'Contrary to expectations, the plan succeeded.', '与预期相反，这个计划成功了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 2, 'contrast', '/ˈkɑːntræst/', 'contra (相反) + st (站立) → 相反地立于对照之中', 'n./v.', '对比；形成对照', '四级/托业', 'The dark curtains contrast with the white walls.', '深色窗帘与白色墙壁形成了对比。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 3, 'contravene', '/ˌkɑːntrəˈviːn/', 'contra (相反) + vene (到来) → 做出与规定相反的行为', 'v.', '违反；违背', 'GRE', 'The new rule contravenes international law.', '这项新规则违反了国际法。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 4, 'counterfeit', '/ˈkaʊntərfɪt/', 'counter (相反/仿造) + feit (制造) → 仿造出的假冒品', 'adj./n./v.', '伪造的；假货；伪造', '六级/雅思', 'Police seized a shipment of counterfeit bags.', '警方查获了一批假冒手提包。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 5, 'contraband', '/ˈkɑːntrəbænd/', 'contra (违反) + band (法令，源自ban) → 违反法令而禁运的货物', 'n.', '违禁品；走私货', 'GRE', 'Customs officials confiscated the contraband.', '海关官员没收了这些违禁品。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 6, 'countermand', '/ˌkaʊntərˈmænd/', 'counter (相反) + mand (命令) → 发布相反的命令以取消原命令', 'v.', '撤销命令；反命令', 'GRE', 'The general countermanded the earlier order.', '将军撤销了之前的命令。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 7, 'contraception', '/ˌkɑːntrəˈsepʃn/', 'contra (反对/阻止) + ception (接受/怀孕) → 阻止怀孕发生', 'n.', '避孕', '六级/雅思', 'The clinic offers free contraception advice.', '这家诊所提供免费的避孕咨询。', 0, 0),
((SELECT id FROM root_units WHERE root = '-contra-/-counter-'), 8, 'contrapuntal', '/ˌkɑːntrəˈpʌntl/', 'contra (相对) + puntal (点，音符) → 多个旋律声部相对独立进行', 'adj.', '对位法的（音乐术语）', 'GRE', 'Bach is famous for his contrapuntal compositions.', '巴赫以他的对位法作品而闻名。', 0, 0);

-- 446. -punct- (点/刺)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-punct-', '点/刺', 'punct 点刺穿刺破明，刺破准时的加标点符号针灸清，标点符号自责一丝不苟的斑点状的在，记分明。', 446);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-punct-'), 1, 'puncture', '/ˈpʌŋktʃər/', 'punct (刺) + ure → 刺穿后留下的小孔', 'n./v.', '刺破；穿孔', '六级/雅思', 'A nail caused a puncture in the tire.', '一根钉子把轮胎刺破了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 2, 'punctual', '/ˈpʌŋktʃuəl/', 'punct (点) + ual → 准确命中时间点的', 'adj.', '准时的', '四级/托业', 'He is always punctual for meetings.', '他开会总是很准时。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 3, 'punctuate', '/ˈpʌŋktʃueɪt/', 'punct (点) + uate → 用标点符号把句子分出点来', 'v.', '加标点符号；不时打断', '六级/雅思', 'Remember to punctuate your sentences correctly.', '记得正确地给你的句子加上标点符号。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 4, 'acupuncture', '/ˈækjupʌŋktʃər/', 'acu (尖锐) + punct (刺) + ure → 用针尖刺入穴位的疗法', 'n.', '针灸', '六级/雅思', 'She tried acupuncture to relieve her back pain.', '她尝试用针灸来缓解背痛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 5, 'punctuation', '/ˌpʌŋktʃuˈeɪʃn/', 'punctuate (加标点) + ion → 标点符号的使用', 'n.', '标点符号', '六级/雅思', 'Correct punctuation makes writing easier to read.', '正确的标点符号能让文章更易读。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 6, 'compunction', '/kəmˈpʌŋkʃn/', 'com (加强) + punct (刺) + ion → 良心被刺痛的感觉', 'n.', '内疚；自责', 'GRE', 'He showed no compunction about lying.', '他对撒谎毫无愧疚之感。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 7, 'punctilious', '/pʌŋkˈtɪliəs/', 'punct (点) + ilious → 注重每一个细节点的', 'adj.', '一丝不苟的；拘泥细节的', 'GRE', 'She is punctilious about following every rule.', '她对遵守每一条规则都一丝不苟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-punct-'), 8, 'punctate', '/ˈpʌŋkteɪt/', 'punct (点) + ate → 布满小点的', 'adj.', '有斑点的；点状的', 'GRE', 'The leaf surface is finely punctate.', '这片叶子的表面布满了细小的斑点。', 0, 0);

-- 447. -scrut-/-scrupul- (仔细查看/顾虑)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-scrut-/-scrupul-', '仔细查看/顾虑', 'scrut scrupul 仔细查看顾虑小石子明，仔细检查审查不可理解的一丝不苟的清，无所顾忌的顾虑顾虑重重监票人在，记分明。', 447);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 1, 'scrutinize', '/ˈskruːtənaɪz/', 'scrut (仔细查看) + inize → 仔细彻底地检查', 'v.', '仔细审查；细查', '六级/雅思', 'Auditors scrutinize every financial record.', '审计人员仔细审查每一份财务记录。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 2, 'scrutiny', '/ˈskruːtəni/', 'scrut (仔细查看) + iny → 仔细查看的行为', 'n.', '详细审查；监视', '六级/雅思', 'The proposal came under intense scrutiny.', '这项提案受到了严格的审查。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 3, 'inscrutable', '/ɪnˈskruːtəbl/', 'in (不) + scrut (仔细查看) + able → 无法被仔细查明的', 'adj.', '难以理解的；高深莫测的', 'GRE', 'His inscrutable expression gave nothing away.', '他高深莫测的表情没有透露任何信息。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 4, 'scrupulous', '/ˈskruːpjələs/', 'scrupul (小石子/顾虑) + ous → 像有小石子硌脚般小心谨慎的', 'adj.', '一丝不苟的；审慎的', 'GRE', 'She is scrupulous about checking her work.', '她对检查自己的工作一丝不苟。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 5, 'unscrupulous', '/ʌnˈskruːpjələs/', 'un (无) + scrupulous (审慎的) → 毫无顾忌道德底线的', 'adj.', '不择手段的；无道德顾忌的', 'GRE', 'The unscrupulous dealer sold fake antiques.', '这个不择手段的商贩出售假古董。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 6, 'scruple', '/ˈskruːpl/', 'scrupul (小石子/顾虑) + e → 心中硌人的道德顾虑', 'n./v.', '顾虑；疑虑；犹豫', 'GRE', 'He had no scruples about breaking the rules.', '他对违反规则毫无顾虑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 7, 'scrupulosity', '/ˌskruːpjəˈlɑːsəti/', 'scrupulous (审慎的) + ity → 过度谨慎顾虑的状态', 'n.', '过度顾虑；极度谨慎', 'GRE', 'His religious scrupulosity bordered on obsession.', '他对宗教的过度顾虑近乎痴迷。', 0, 0),
((SELECT id FROM root_units WHERE root = '-scrut-/-scrupul-'), 8, 'scrutineer', '/ˌskruːtəˈnɪr/', 'scrutiny (详细审查) + eer (从事……的人) → 负责仔细核查投票的人', 'n.', '监票人；审查员', 'GRE', 'The scrutineer verified every ballot carefully.', '这位监票人仔细核实了每一张选票。', 0, 0);

-- 448. -calor- (热，拉丁语)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-calor-', '热（拉丁语）', 'calor 热拉丁语热量明，卡路里热量的热量计烫伤清，大锅不热情的烤热司机加热过程在，记分明。', 448);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-calor-'), 1, 'calorie', '/ˈkæləri/', 'calor (热) + ie → 衡量热量的单位', 'n.', '卡路里（热量单位）', '四级/托业', 'This dessert contains far too many calories.', '这份甜点的卡路里含量太高了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 2, 'caloric', '/kəˈlɔːrɪk/', 'calor (热量) + ic → 热量的', 'adj.', '热量的；卡路里的', '六级/雅思', 'He reduced his daily caloric intake.', '他减少了每日的卡路里摄入量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 3, 'calorimeter', '/ˌkæləˈrɪmɪtər/', 'calori (热量) + meter (测量仪) → 测量热量的仪器', 'n.', '热量计', 'GRE', 'Scientists used a calorimeter to measure the reaction heat.', '科学家们用热量计测量了反应释放的热量。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 4, 'scald', '/skɔːld/', 'calor (热) 变体演化 → 被热液体烫伤', 'v./n.', '烫伤；烫煮', 'GRE', 'Be careful not to scald yourself with the hot tea.', '小心别被热茶烫伤了。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 5, 'cauldron', '/ˈkɔːldrən/', 'calor (热) 变体 + on → 用于加热烹煮的大锅', 'n.', '大锅；大釜', 'GRE', 'The witch stirred a bubbling cauldron.', '女巫搅动着一口沸腾的大锅。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 6, 'chafe', '/tʃeɪf/', 'calor (使热) 变体演化而来 → 摩擦生热', 'v.', '擦痛；因摩擦而不适；恼怒', 'GRE', 'The tight collar chafed against his neck.', '紧绷的衣领磨得他脖子生疼。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 7, 'chauffeur', '/ˈʃoʊfər/', 'calor (使热) 变体，原指为蒸汽车加热生火的人 → 驾驶员', 'n.', '（私人）司机', '六级/雅思', 'A chauffeur drove them to the airport.', '一名司机开车送他们去机场。', 0, 0),
((SELECT id FROM root_units WHERE root = '-calor-'), 8, 'calefaction', '/ˌkæləˈfækʃn/', 'cale (=calor 热) + faction (制造) → 产生热量的过程', 'n.', '加热；致热过程', 'GRE', 'The process of calefaction raises the liquid temperature.', '加热过程会升高液体的温度。', 0, 0);

-- 449. -alt- (高)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-alt-', '高', 'alt 高高度崇高明，海拔高度使升高祭坛女低音清，女低音歌手欢欣鼓舞的海拔的高傲的在，记分明。', 449);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-alt-'), 1, 'altitude', '/ˈæltɪtuːd/', 'alt (高) + itude → 距地面的高度', 'n.', '海拔；高度', '六级/雅思', 'The plane cruised at a high altitude.', '飞机在高空巡航。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 2, 'exalt', '/ɪɡˈzɔːlt/', 'ex (向外) + alt (高) → 把某人向外高高举起', 'v.', '使升高；颂扬', 'GRE', 'The poem exalts the beauty of nature.', '这首诗颂扬了自然之美。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 3, 'altar', '/ˈɔːltər/', 'alt (高) + ar → 高高立起用于祭祀的台子', 'n.', '祭坛；圣坛', '六级/雅思', 'The couple exchanged vows at the altar.', '这对新人在圣坛前交换了誓言。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 4, 'contralto', '/kənˈtræltoʊ/', 'contra (对照) + alto (高音) → 与高音相对照的女低音声部', 'n.', '女低音', 'GRE', 'She sang the contralto part in the choir.', '她在合唱团中演唱女低音声部。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 5, 'alto', '/ˈæltoʊ/', 'alt (高) + o → 相对较高的声部（义大利语借词）', 'n.', '中音；女低音歌手', 'GRE', 'He plays the alto saxophone in the band.', '他在乐队中吹中音萨克斯。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 6, 'exaltation', '/ˌeɡzɔːlˈteɪʃn/', 'exalt (颂扬/使升高) + ation → 极度高昂的情绪状态', 'n.', '欢欣鼓舞；升高', 'GRE', 'The crowd felt a sense of exaltation after the victory.', '胜利之后，人群感到一阵欢欣鼓舞。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 7, 'altitudinal', '/ˌæltɪˈtuːdɪnl/', 'altitude (海拔) + inal → 与海拔高度相关的', 'adj.', '海拔的；高度的', 'GRE', 'The plants show altitudinal variation in growth.', '这些植物的生长表现出随海拔变化的差异。', 0, 0),
((SELECT id FROM root_units WHERE root = '-alt-'), 8, 'haughty', '/ˈhɔːti/', 'alt (高) 经古法语 haut 演化而来 → 自视甚高的', 'adj.', '高傲的；傲慢的', 'GRE', 'Her haughty attitude alienated her coworkers.', '她高傲的态度疏远了同事。', 0, 0);

-- 450. -domin- (统治)
INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-domin-', '统治', 'domin 统治主宰支配明，统治支配性的盛气凌人的占优势的清，统治权不可征服的公寓式产权骨牌在，记分明。', 450);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn, word_has_audio, example_has_audio) VALUES
((SELECT id FROM root_units WHERE root = '-domin-'), 1, 'dominate', '/ˈdɑːmɪneɪt/', 'domin (统治) + ate → 对……行使统治般的控制', 'v.', '支配；统治；在……中占主导', '四级/托业', 'The team dominated the match from start to finish.', '这支球队从头到尾都主宰着比赛。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 2, 'dominant', '/ˈdɑːmɪnənt/', 'domin (统治) + ant → 占据统治地位的', 'adj.', '占优势的；主导的', '六级/雅思', 'English is the dominant language in business.', '英语是商业领域的主导语言。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 3, 'domineering', '/ˌdɑːmɪˈnɪrɪŋ/', 'domin (统治) + eering → 像统治者般专横的', 'adj.', '盛气凌人的；专横的', 'GRE', 'His domineering boss made the office miserable.', '他专横的老板让整个办公室氛围很压抑。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 4, 'predominant', '/prɪˈdɑːmɪnənt/', 'pre (在前) + dominant (占优势的) → 在众多因素中占据首要统治地位的', 'adj.', '占主导地位的；最主要的', 'GRE', 'Blue is the predominant color in the painting.', '蓝色是这幅画中最主要的颜色。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 5, 'dominion', '/dəˈmɪnjən/', 'domin (统治) + ion → 统治所及的范围或权力', 'n.', '统治权；领地', 'GRE', 'The king claimed dominion over the entire valley.', '国王宣称对整个山谷拥有统治权。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 6, 'indomitable', '/ɪnˈdɑːmɪtəbl/', 'in (不) + domit (被统治/被驯服) + able → 无法被征服驯服的', 'adj.', '不屈不挠的；不可征服的', 'GRE', 'She faced the crisis with indomitable courage.', '她以不屈不挠的勇气面对这场危机。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 7, 'condominium', '/ˌkɑːndəˈmɪniəm/', 'con (共同) + domin (统治/所有权) + ium → 共同拥有所有权的公寓', 'n.', '共管公寓（产权）', '六级/雅思', 'They bought a condominium near the beach.', '他们在海滩附近买了一套共管公寓。', 0, 0),
((SELECT id FROM root_units WHERE root = '-domin-'), 8, 'domino', '/ˈdɑːmɪnoʊ/', 'domin (统治者/贵族) 原指贵族所戴的连帽斗篷，后转为牌具名 → 骨牌游戏', 'n.', '多米诺骨牌', '六级/雅思', 'The economic collapse triggered a domino effect.', '经济崩溃引发了多米诺骨牌效应。', 0, 0);

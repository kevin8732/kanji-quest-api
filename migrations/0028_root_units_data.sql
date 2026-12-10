-- 词根词缀种子数据：这次会话已经从 PDF 完整读取并在设计稿评审时反复核对过的 27 个词根单元。
-- 剩下约 15 个未读单元不在此次导入范围，留给后台"+新增词根"逐个录入。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0028_root_units_data.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0028_root_units_data.sql

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-voc-', '喊叫', 'voc- 来自拉丁语 vox（声音），核心是"喊、叫"。前缀决定了喊的方向和对象：ad-（向）→对着人群喊→提倡（advocate）；pro-（向前/向外）→冲别人喊→挑衅、激怒（provoke）；in-（向内/向神）→对神喊→祈求、援引（invoke）；re-（回）→喊回来→撤回、取消（revoke）；e-（向外）→喊出来→唤起、引起（evoke）。记住"喊"这个核心，加上方向前缀，8个词的词义都能推理出来。

voc 喊叫方向定，ad 提倡 pro 挑衅，in 祈求 re 撤销，e 唤起记分明。', 1);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-voc-'), 1, 'vocal', '/ˈvəʊkəl/', 'voc（喊）+ al（形容词）→ 和喊叫有关', 'adj.', '嗓音的；发声的', '六级', 'She has a beautiful vocal voice.', '她有一副优美的嗓音。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 2, 'vocabulary', '/vəˈkæbjələri/', 'voc（喊）+ abulary（集合）→ 喊出来的话的集合', 'n.', '词汇；词汇量', '高考', 'Reading can enlarge your vocabulary.', '阅读可以扩大你的词汇量。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 3, 'vocation', '/vəˈkeɪʃən/', 'voc（喊）+ ation（名词）→ 被召唤去做的事', 'n.', '职业；使命感', '四级', 'Teaching is her true vocation.', '教书是她真正的职业。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 4, 'advocate', '/ˈædvəkət/', 'ad（向）+ voc（喊）+ ate → 对着人群喊', 'v.', '提倡；拥护；支持', '高考', 'Many people advocate healthy eating.', '很多人提倡健康饮食。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 5, 'provoke', '/prəˈvəʊk/', 'pro（向前/向外）+ voc（喊）+ e → 冲别人喊', 'v.', '挑衅；激怒；引起', '四级', 'Don''t provoke the dog.', '别去招惹那只狗。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 6, 'invoke', '/ɪnˈvəʊk/', 'in（向内/向神）+ voc（喊）+ e → 向内（对神）喊', 'v.', '祈求；调用；援引', '考研', 'He invoked God for help.', '他祈求上帝帮助。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 7, 'revoke', '/rɪˈvəʊk/', 're（回）+ voc（喊）+ e → 喊回来', 'v.', '撤回；取消；吊销', '考研', 'The police revoked his license.', '警察吊销了他的驾照。'),
  ((SELECT id FROM root_units WHERE root = '-voc-'), 8, 'evoke', '/ɪˈvəʊk/', 'e（向外）+ voc（喊）+ e → 喊出来 → 唤起、使人想起', 'v.', '唤起；引起；使人想起', '六级', 'The song evoked happy memories.', '这首歌唤起了快乐的回忆。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mot-', '移动', 'mot- 来自拉丁语 movere（移动），所有单词围绕"动"展开：move 本身就是移动；re-（回/重新）+ move → 移回去 → 移除（remove）；mot + ion（名词）→ 移动的状态 → 运动（motion）；mot + or（器物）→ 使东西移动的器物 → 发动机（motor）；pro-（向前）+ mote → 向前推 → 促进、提升（promote）；re-（离）+ mote → 离得远的 → 遥远的（remote）；e-（向外）+ mot + ion → 内心向外涌动 → 情绪（emotion）；mot + ive（名词）→ 推动人内在移动的念头 → 动机（motive）。

mot 移动含义深，remove 移除 motion 运，promote 促进 remote 远，emotion 涌动 motive 因。', 2);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-mot-'), 1, 'move', '/muːv/', '原形词，直接表示移动', 'v.', '移动；搬动', '初中', 'Please move your chair.', '请把你的椅子挪一下。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 2, 'remove', '/rɪˈmuːv/', 're（重新/回）+ move → 移回去', 'v.', '移除；去掉', '高考', 'Please remove your shoes.', '请把鞋脱掉。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 3, 'motion', '/ˈməʊʃən/', 'mot（移动）+ ion（名词）→ 移动的状态', 'n.', '运动；移动', '四级', 'The motion of the ship made me sick.', '船的运动让我感到恶心。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 4, 'motor', '/ˈməʊtə/', 'mot（移动）+ or（物）→ 使东西移动的器物', 'n.', '发动机；马达', '高考', 'The motor is very quiet.', '这台发动机很安静。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 5, 'promote', '/prəˈməʊt/', 'pro（向前）+ mote（变体）→ 向前推', 'v.', '促进；提升；推广', '高考', 'Exercise can promote good health.', '锻炼可以促进健康。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 6, 'remote', '/rɪˈməʊt/', 're（回/离）+ mote → 离得远的', 'adj.', '遥远的；偏僻的', '高考', 'He lives in a remote village.', '他住在一个偏远的村庄。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 7, 'emotion', '/ɪˈməʊʃən/', 'e（向外）+ mot（移动）+ ion → 内心向外涌动', 'n.', '情感；情绪', '四级', 'She tried to control her emotions.', '她努力控制自己的情绪。'),
  ((SELECT id FROM root_units WHERE root = '-mot-'), 8, 'motive', '/ˈməʊtɪv/', 'mot（移动）+ ive（名词）→ 推动人内在移动的东西', 'n.', '动机；目的', '四级', 'What was his motive for lying?', '他撒谎的动机是什么？');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nat-', '出生/产出', 'nat- 来自拉丁语 nasci（出生），词义从"出生"这个原点辐射出去：nat + ure（名词）→ 与生俱来的东西 → 天性、自然（nature）；natural → 天性的、自然的、天生的；nat + ive（形容词）→ 出生在某地的 → 本地的、土生土长的（native）；nat + ion（表群体的名词）→ 出生在同一片土地上的人 → 民族、国家（nation）；national → 国家的；in-（内）+ nat + e → 从内部出生的 → 天生的、固有的（innate）；inter-（之间）+ national → 国家之间的 → 国际的（international）；nat + ivity（名词）→ 出生的状态 → 诞生（nativity）。从"出生"到"天性"、"本地"、"民族"、"国家"，再到"天生"和"国际"，一条清晰的派生链。记住 nat = 出生，这些词就能串联起来。

nat 出生是根源，nature 天性 natural 然，native 本地 nation 国，innate 天生国际联。', 3);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-nat-'), 1, 'nature', '/ˈnætʃər/', 'nat（出生）+ ure（名词）→ 与生俱来的东西', 'n.', '自然；天性', '初中', 'We should protect nature.', '我们应该保护大自然。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 2, 'natural', '/ˈnætʃrəl/', 'natur(e)（自然）+ al（形容词）→ 天性的；自然的', 'adj.', '自然的；天生的', '初中', 'She has natural curly hair.', '她天生卷发。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 3, 'native', '/ˈneɪtɪv/', 'nat（出生）+ ive（形容词）→ 出生在某地的', 'adj.', '本地的；土生土长的', '高考', 'He is a native speaker of English.', '他的母语是英语。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 4, 'nation', '/ˈneɪʃn/', 'nat（出生）+ ion（名词，表群体）→ 出生在同一片土地上的人', 'n.', '国家；民族', '高考', 'China is a great nation.', '中国是一个伟大的国家。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 5, 'national', '/ˈnæʃnəl/', 'nation（国家）+ al（形容词）→ 国家的', 'adj.', '国家的；民族的', '初中', 'Today is a national holiday.', '今天是全国性假日。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 6, 'innate', '/ɪˈneɪt/', 'in（内）+ nat（出生）+ e → 从内部出生的', 'adj.', '天生的；固有的', '考研', 'She has an innate talent for music.', '她有天生的音乐才能。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 7, 'international', '/ˌɪntəˈnæʃnəl/', 'inter（之间）+ national（国家的）→ 国家之间的', 'adj.', '国际的', '初中', 'This is an international airport.', '这是一个国际机场。'),
  ((SELECT id FROM root_units WHERE root = '-nat-'), 8, 'nativity', '/nəˈtɪvəti/', 'nat（出生）+ ivity（名词）→ 出生的状态', 'n.', '出生；诞生', '考研', 'The Nativity is a famous Christmas story.', '耶稣诞生是一个著名的圣诞故事。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-mal-', '坏的/不好', 'mal- 来自拉丁语 malus（坏的、不好）。所以后面接什么，都是让那个东西变坏：功能坏掉（malfunction）、操守坏（malpractice）、营养坏（malnutrition）、对待坏（maltreatment）、适应坏（maladjusted）、心坏（malicious）、性质坏（malignant）、满足坏（malcontent）。一个"坏"字贯穿全部，碰到 mal- 开头的词，基本可以判断是负面含义。

mal 坏，malfunction 故障，malpractice 渎职，malnutrition 营养不良，maltreatment 虐待，maladjusted 失调，malicious 恶意，malignant 恶性，malcontent 不满。', 4);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-mal-'), 1, 'malfunction', '/ˌmælˈfʌŋkʃn/', 'mal（坏）+ function（功能）→ 功能坏掉', 'n./v.', '故障；失灵', '考研', 'The machine had a malfunction.', '这台机器发生了故障。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 2, 'malpractice', '/ˌmælˈpræktɪs/', 'mal（坏）+ practice（实践、操守）→ 坏的操守', 'n.', '渎职；不当行为', '六级', 'The doctor was sued for malpractice.', '那位医生因渎职被起诉。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 3, 'malnutrition', '/ˌmælnjuːˈtrɪʃn/', 'mal（坏）+ nutrition（营养）→ 坏的营养', 'n.', '营养不良', '考研', 'Many children suffer from malnutrition.', '许多孩子营养不良。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 4, 'maltreatment', '/ˌmælˈtriːtmənt/', 'mal（坏）+ treatment（对待）→ 坏的对待', 'n.', '虐待；粗暴对待', '考研', 'The report revealed the maltreatment of animals.', '报告揭露了对动物的虐待。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 5, 'maladjusted', '/ˌmæləˈdʒʌstɪd/', 'mal（坏）+ adjusted（调整好的）→ 没调整好', 'adj.', '适应不良的；失调的', '考研', 'He was a maladjusted teenager.', '他曾是个适应不良的少年。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 6, 'malicious', '/məˈlɪʃəs/', 'mal（坏）+ ic + ious（形容词）→ 带坏心的', 'adj.', '恶意的；恶毒的', '六级', 'She spread malicious rumors about him.', '她散布关于他的恶意谣言。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 7, 'malignant', '/məˈlɪɡnənt/', 'mal（坏）+ ign + ant（形容词）→ 性质坏的', 'adj.', '恶性的；恶毒的', '六级', 'The doctor found a malignant tumor.', '医生发现了一个恶性肿瘤。'),
  ((SELECT id FROM root_units WHERE root = '-mal-'), 8, 'malcontent', '/ˌmælkənˈtent/', 'mal（坏）+ content（满足）→ 不满意', 'n./adj.', '不满', '考研', 'The malcontents complained about the new rules.', '不满分子抱怨新规定。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-bene-', '好的', 'bene- 来自拉丁语 bene（好的），与 mal-（坏的）正好相反。这组词全跟"好"有关：好处（benefit）、有益的（beneficial）、受益人（beneficiary）、恩人（benefactor）、善意（benevolent）、祝福（benediction）、善行（beneficence）、良性（benign）。记住"好"这根主线，8个词就能串起来。bene- 与 mal- 是一对反义词根，对照记忆效果更佳。

bene 好，benefit 益处，beneficial 有益，beneficiary 受益人，benefactor 恩人，benevolent 仁慈，benediction 祝福，beneficence 善行，benign 良性。', 5);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-bene-'), 1, 'benefit', '/ˈbenɪfɪt/', 'bene（好）+ fit（做得好带来的东西）', 'n./v.', '好处；益处；有益于', '高考', 'Exercise has many benefits.', '锻炼有很多好处。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 2, 'beneficial', '/ˌbenɪˈfɪʃl/', 'bene（好）+ fic（做）+ ial（形容词）→ 做了有好处的', 'adj.', '有益的；有利的', '高考', 'Reading is beneficial to your mind.', '阅读对你的头脑有益。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 3, 'beneficiary', '/ˌbenɪˈfɪʃəri/', 'bene（好）+ fic + iary（名词，表人）→ 得到好处的人', 'n.', '受益人；受惠人', '四级', 'She is the main beneficiary of the will.', '她是这份遗嘱的主要受益人。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 4, 'benefactor', '/ˈbenɪfæktər/', 'bene（好）+ factor（做者）→ 做好事的人', 'n.', '捐助者；恩人', '考研', 'A rich benefactor donated the library.', '一位富有的捐助者捐建了这座图书馆。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 5, 'benevolent', '/bəˈnevələnt/', 'bene（好）+ vol（意愿）+ ent（形容词）→ 有好意愿的', 'adj.', '仁慈的；善意的', '六级', 'The benevolent old man helped the poor.', '那位仁慈的老人帮助穷人。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 6, 'benediction', '/ˌbenɪˈdɪkʃən/', 'bene（好）+ dict（说）+ ion（名词）→ 说好话', 'n.', '祝福；赐福', '考研', 'The priest gave the final benediction.', '牧师做了最后的祝福。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 7, 'beneficence', '/bəˈnefɪsns/', 'bene（好）+ fic（做）+ ence（名词）→ 做好事的状态', 'n.', '仁慈；善行', '考研', 'Her beneficence helped many poor families.', '她的善行帮助了许多贫困家庭。'),
  ((SELECT id FROM root_units WHERE root = '-bene-'), 8, 'benign', '/bɪˈnaɪn/', 'ben（好）+ ign（出生/性质）→ 性质好的', 'adj.', '良性的；和谐的；慈祥的', '六级', 'The tumor is benign.', '这个肿瘤是良性的。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-liber-', '自由', 'liber- 来自拉丁语 liber（自由的）。这组词的核心就是"自由"：自由本身（liberty）、自由的（liberal）、使自由（liberate）、解放（liberation）、自由主义（liberalism）、使自由化（liberalize）、不自由的（illiberal，加否定前缀il-）、自由意志主义者（libertarian）。记住 liber=自由，这串词迎刃而解。它的反义前缀是 il-，所以 illiberal 就是不自由、狭隘的意思。

liber 自由是根本，liberty 自由 liberal 论，liberate 解放 liberalism 义，illiberal 不自由记心间。', 6);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-liber-'), 1, 'liberty', '/ˈlɪbəti/', 'liber（自由）+ ty（名词）→ 自由的状态', 'n.', '自由', '高考', 'We must defend our liberty.', '我们必须捍卫我们的自由。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 2, 'liberal', '/ˈlɪbərəl/', 'liber（自由）+ al（形容词）→ 自由的', 'adj.', '自由的；开明的；慷慨的', '四级', 'He has liberal views on education.', '他对教育持开明观点。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 3, 'liberate', '/ˈlɪbəreɪt/', 'liber（自由）+ ate（动词）→ 使自由', 'v.', '解放；释放', '四级', 'The army liberated the city.', '军队解放了这座城市。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 4, 'liberation', '/ˌlɪbəˈreɪʃn/', 'liber（自由）+ ation（名词）→ 解放的行动', 'n.', '解放', '高考', 'They fought for the liberation of their country.', '他们为国家的解放而战。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 5, 'liberalism', '/ˈlɪbərəlɪzəm/', 'liberal（自由的）+ ism（主义）→ 自由主义', 'n.', '自由主义', '考研', 'Liberalism values individual freedom.', '自由主义重视个人自由。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 6, 'liberalize', '/ˈlɪbərəlaɪz/', 'liberal（自由的）+ ize（动词，使……化）→ 使自由化', 'v.', '使自由化；放宽限制', '考研', 'The government decided to liberalize trade.', '政府决定放宽贸易限制。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 7, 'illiberal', '/ɪˈlɪbərəl/', 'il（不）+ liberal（自由的）→ 不自由的', 'adj.', '不自由的；狭隘的', '考研', 'His illiberal attitude surprised us.', '他狭隘的态度让我们吃惊。'),
  ((SELECT id FROM root_units WHERE root = '-liber-'), 8, 'libertarian', '/ˌlɪbəˈteəriən/', 'libert(y)（自由）+ arian（……主义者）→ 自由意志主义者', 'n.', '自由意志主义者', '六级', 'He is a libertarian who hates big government.', '他是个讨厌大政府的自由意志主义者。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-aqua-', '水', 'aqua- 来自拉丁语 aqua（水）。这组词的核心就是"水"：装水的地方（水族馆）、水里的（水生的）、引水的管道（导水管）、带水的土层（含水层）、含水的（aqueous）、水里养（水产养殖）、海水般的颜色（海蓝宝石）、水下探索的人（aquanaut）。记住 aqua=水，这8个词就全部串起来了。

aqua 水，用处广，装水养鱼在水里，导水管、含水层，水下作业蓝宝石。', 7);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 1, 'aquarium', '/əˈkweəriəm/', 'aqua（水）+ rium（场所）→ 放水的地方', 'n.', '水族馆；养鱼缸', '考研', 'We visited the aquarium last Sunday.', '上周日我们参观了水族馆。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 2, 'aquatic', '/əˈkwætɪk/', 'aqua（水）+ tic（形容词）→ 和水有关的', 'adj.', '水生的；水中的', '考研', 'Fish are aquatic animals.', '鱼是水生动物。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 3, 'aqueduct', '/ˈækwɪdʌkt/', 'aque（水）+ duct（引导/管道）→ 引导水的管道', 'n.', '沟渠；导水管', '考研', 'The old aqueduct still carries water.', '古老的引水渠仍在输水。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 4, 'aquifer', '/ˈækwɪfər/', 'aqui（水）+ fer（带来）→ 带来水的土层', 'n.', '含水层；地下蓄水层', '考研', 'The aquifer supplies water to the whole town.', '含水层为整个城镇供水。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 5, 'aqueous', '/ˈeɪkwiəs/', 'aque（水）+ ous（形容词）→ 水的；含水的', 'adj.', '水的；含水的', '考研', 'This is an aqueous solution.', '这是一种水溶液。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 6, 'aquaculture', '/ˈækwəkʌltʃər/', 'aqua（水）+ culture（养殖）→ 在水中养殖', 'n.', '水产养殖', '考研', 'Aquaculture is growing fast in this area.', '水产养殖在该地区发展迅速。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 7, 'aquamarine', '/ˌækwəməˈriːn/', 'aqua（水）+ marine（海洋的）→ 海水般的颜色', 'n.', '海蓝宝石；蓝绿色', '考研', 'She wore an aquamarine ring.', '她戴了一枚海蓝宝石戒指。'),
  ((SELECT id FROM root_units WHERE root = '-aqua-'), 8, 'aquanaut', '/ˈækwənɔːt/', 'aqua（水）+ naut（航行/探索者）→ 水下探索的人', 'n.', '水下作业人', '考研', 'The aquanaut spent hours under the sea.', '那位水下作业人员在海底待了好几个小时。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-terr-', '土地/地球', 'terr- 来自拉丁语 terra（土地、地球）。这组词的核心就是"土地"：土地的样子（地形）、土地上的台地（露台/梯田）、土地所属的范围（领土）、土地的（陆地的）、地球外的（extraterrestrial）、地下的（subterranean）、装土的容器（terrarium）。记住 terr=土地/地球，这8个词就全部串起来了。

terr 土地是根本，地形露台领土分，地球陆地地下藏，外星人在地球外。', 8);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-terr-'), 1, 'terrain', '/tereɪn/', 'terr（土地）+ ain（名词）→ 土地的样子', 'n.', '地形；地势', '六级', 'The terrain here is very rough.', '这里的地形非常崎岖。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 2, 'terrace', '/ˈterəs/', 'terr（土地）+ ace（名词）→ 和土地有关的台地', 'n.', '露台；平台；梯田', '六级', 'We had coffee on the terrace.', '我们在露台上喝了咖啡。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 3, 'territory', '/ˈterətri/', 'terr（土地）+ itory（地点）→ 土地所属的地方', 'n.', '领土；版图；领域', '四级', 'This island is part of our territory.', '这个岛是我国领土的一部分。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 4, 'territorial', '/ˌterəˈtɔːriəl/', 'territor(y)（领土）+ ial（形容词）→ 领土的', 'adj.', '领土的；领域的', '四级', 'They have a territorial dispute.', '他们有一场领土争端。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 5, 'terrestrial', '/təˈrestriəl/', 'terr（土地）+ estrial（形容词）→ 陆地的', 'adj.', '地球的；陆地的', '考研', 'Terrestrial animals live on land.', '陆生动物生活在陆地上。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 6, 'extraterrestrial', '/ˌekstrətəˈrestriəl/', 'extra（外）+ terrestrial（地球的）→ 地球外的', 'adj.', '地球外的；外星人的', '考研', 'Scientists search for extraterrestrial life.', '科学家寻找外星生命。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 7, 'subterranean', '/ˌsʌbtəˈreɪniən/', 'sub（下）+ terr（土地）+ anean（形容词）→ 地面下的', 'adj.', '地下的；地表下的', '考研', 'They explored a subterranean cave.', '他们探索了一个地下洞穴。'),
  ((SELECT id FROM root_units WHERE root = '-terr-'), 8, 'terrarium', '/təˈreəriəm/', 'terr（土地）+ arium（容器/场所）→ 装土的容器', 'n.', '玻璃容器；陆栖动物饲养箱', '考研', 'She keeps a small snake in a terrarium.', '她把一条小蛇养在饲养箱里。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-equ-', '相等/平等', 'equ- 来自拉丁语 aequus（相等、平等）。这组词的核心是"相等"：相等的（equal）、相等状态（平等）、使相等（等同）、等式、价值相等的（equivalent）、平等平衡（均衡）、公平的（即"可相等的"）、等距离的。注意 equ- 还有"公平"的引申义，因为公平就是"平等对待"。记住 equ=相等，这8个词就能轻松掌握。

equ 相等含义多，平等等式与平衡，等价公平等距离，一个词根全串通。', 9);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-equ-'), 1, 'equal', '/ˈiːkwəl/', 'equ（相等）+ al（形容词）→ 相等的', 'adj.', '相等的；平等的', '高考', 'Everyone should have equal rights.', '每个人都应该享有平等的权利。'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 2, 'equality', '/ɪˈkwɒləti/', 'equal（相等的）+ ity（名词）→ 相等的状态', 'n.', '平等；相等', '高考', 'We are fighting for equality.', '我们正在为平等而奋斗。'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 3, 'equate', '/ɪˈkweɪt/', 'equ（相等）+ ate（动词）→ 使相等', 'v.', '使相等；等同', '六级', 'People often equate money with happiness.', '人们常把金钱等同于幸福。'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 4, 'equation', '/ɪˈkweɪʒn/', 'equat(e)（使相等）+ ion（名词）→ 相等的关系式', 'n.', '方程；式；相等', '六级', 'Can you solve this equation?', '你能解这个方程吗？'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 5, 'equivalent', '/ɪˈkwɪvələnt/', 'equ（相等）+ val（价值）+ ent（形容词）→ 价值相等的', 'adj.', '相等的；等价的', '四级', 'One dollar is equivalent to about seven yuan.', '一美元约等于七元人民币。'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 6, 'equilibrium', '/ˌiːkwɪˈlɪbriəm/', 'equ（相等）+ libra（平衡）+ ium（名词）→ 平等平衡', 'n.', '平衡；均衡', '考研', 'The market is in equilibrium.', '市场处于均衡状态。'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 7, 'equitable', '/ˈekwɪtəbl/', 'equ（相等）+ itable（可…的）→ 可相等的 → 公平的', 'adj.', '公平的；公正的', '六级', 'We need an equitable solution.', '我们需要一个公平的解决方案。'),
  ((SELECT id FROM root_units WHERE root = '-equ-'), 8, 'equidistant', '/ˌiːkwɪˈdɪstənt/', 'equ（相等）+ distant（距离）→ 距离相等的', 'adj.', '等距离的', '考研', 'The two points are equidistant from the center.', '这两点到中心的距离相等。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-nav-', '船/航行', 'nav- 来自拉丁语 navis（船）。这组词的核心是"船"和"航行"：船队（navy）、和船有关的（海军的）、开船（航行）、开船行为（导航）、开船的人（航海者）、可以开船的（可航行的）、航行相关的（航海）、绕着地球开船（环球航行）。记住 nav = 船，这8个词就全部串起来了。

nav 船是源头，海军船队 naval 有，开船航行导航用，航海环球全不愁。', 10);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-nav-'), 1, 'navy', '/ˈneɪvi/', 'nav（船）+ y（名词）→ 船队', 'n.', '海军；船队', '高考', 'He joined the navy last year.', '他去年加入了海军。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 2, 'naval', '/ˈneɪvl/', 'nav（船）+ al（形容词）→ 和船有关的', 'adj.', '海军的；军舰的', '四级', 'The country has a strong naval force.', '这个国家有强大的海军力量。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 3, 'navigate', '/ˈnævɪgeɪt/', 'nav（船）+ ig + ate（动词）→ 驾驶船', 'v.', '导航；航行', '六级', 'Sailors must learn to navigate by the stars.', '水手必须学会靠星星导航。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 4, 'navigation', '/ˌnævɪˈgeɪʃn/', 'navigat(e)（航行）+ ion（名词）→ 航行行为', 'n.', '导航；航行', '六级', 'The ship''s navigation system is very advanced.', '这艘船的导航系统非常先进。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 5, 'navigator', '/ˈnævɪgeɪtər/', 'navigat(e)（航行）+ or（人）→ 航行的人', 'n.', '航海者；导航员', '考研', 'The navigator plotted the course.', '导航员标绘了航线。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 6, 'navigable', '/ˈnævɪgəbl/', 'navigat(e)（航行）+ able（可…的）→ 可航行的', 'adj.', '可通航的；可航行的', '考研', 'This river is navigable in summer.', '这条河在夏天可以通航。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 7, 'navigational', '/ˌnævɪˈgeɪʃənl/', 'navigation（航行）+ al（形容词）→ 航行的', 'adj.', '航海的；导航的', '考研', 'The map shows navigational hazards.', '这张图标示了航行障碍。'),
  ((SELECT id FROM root_units WHERE root = '-nav-'), 8, 'circumnavigate', '/ˌsɜːkəmˈnævɪgeɪt/', 'circum（环绕）+ navigate（航行）→ 环绕航行', 'v.', '环球航行', '考研', 'Magellan was the first to circumnavigate the globe.', '麦哲伦是第一个环球航行的人。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cred-', '相信/信任', 'cred- 来自拉丁语 credere（相信）。这组词的核心是"相信"：相信的结果（信用/学分）、可以相信的（可信的）、不可以相信的（难以置信的）、让人相信的东西（凭证）、不相信（怀疑/败坏名声）、提供信用的人（债权人）、容易相信的（轻信的）。记住 cred = 相信，这7个词就全部串起来了。

cred 信是根，可信不可信，凭证怀疑与轻信，信用债权记在心。', 11);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-cred-'), 1, 'credit', '/ˈkredɪt/', 'cred（相信）+ it（名词）→ 相信→信用', 'n.', '信用；学分；相信；归功于', '高考', 'I bought this car on credit.', '我赊账买了这辆车。'),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 2, 'credible', '/ˈkredəbl/', 'cred（相信）+ ible（可…的）→ 可以相信的', 'adj.', '可信的', '六级', 'She gave a credible explanation.', '她给出了一个可信的解释。'),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 3, 'incredible', '/ɪnˈkredəbl/', 'in（不）+ cred（相信）+ ible（可…的）→ 不可相信的', 'adj.', '难以置信的', '四级', 'The view was incredible.', '那景色令人难以置信。'),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 4, 'credential', '/krɪˈdenʃl/', 'cred（相信）+ ential（名词）→ 让人相信的东西 → 凭证', 'n.', '凭证；资质', '六级', 'Please show your credentials.', '请出示您的证件。'),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 5, 'discredit', '/dɪsˈkredɪt/', 'dis（不/相反）+ credit（相信）→ 不相信 → 怀疑', 'v.', '使怀疑；败坏…的名声', '考研', 'The scandal discredited the government.', '丑闻败坏了政府的名声。'),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 6, 'creditor', '/ˈkredɪtər/', 'credit（信用）+ or（人）→ 提供信用的一方 → 债权人', 'n.', '债权人', '考研', 'The company owes money to its creditors.', '公司欠债权人钱。'),
  ((SELECT id FROM root_units WHERE root = '-cred-'), 7, 'credulous', '/ˈkredjələs/', 'cred（相信）+ ulous（形容词，容易…的）→ 容易相信的', 'adj.', '轻信的', '考研', 'He is too credulous to see the truth.', '他太轻信了，看不清真相。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-anthrop-', '人类', 'anthrop- 来自希腊语 anthropos（人类）。这组词的核心是"人类"：研究人类的学科（人类学）、研究人类的人（人类学家）、像人的（类人猿）、以人为中心的（人类中心主义）、具有人形的（拟人化）。加上 phil（爱）就是爱人类 → 慈善家；加上 mis（恨）就是恨人类 → 厌世。记住 anthrop = 人类，再加上"爱"和"恨"两个前缀，整串词一目了然。

anthrop 是人类，学问学者类人猿，爱是慈善恨厌世，人类中心拟人化。', 12);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 1, 'anthropology', '/ˌænθrəˈpɒlədʒi/', 'anthrop（人类）+ ology（学科）→ 研究人类的学科', 'n.', '人类学', '考研', 'She studies anthropology at university.', '她在大学学习人类学。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 2, 'anthropologist', '/ˌænθrəˈpɒlədʒɪst/', 'anthrop（人类）+ ologist（学者）→ 研究人类的学者', 'n.', '人类学家', '考研', 'The anthropologist lived with the tribe.', '那位人类学家与部落一起生活。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 3, 'anthropological', '/ˌænθrəpəˈlɒdʒɪkl/', 'anthrop（人类）+ ological（学科的）→ 人类学的', 'adj.', '人类学的', '考研', 'This is an anthropological study.', '这是一项人类学研究。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 4, 'anthropoid', '/ˈænθrəpɔɪd/', 'anthrop（人类）+ oid（像…的）→ 像人的', 'adj.', '类人的；类人猿的', '考研', 'The anthropoid ape looks like a human.', '类人猿看起来像人。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 5, 'anthropocentric', '/ˌænθrəpəˈsentrɪk/', 'anthrop（人类）+ centric（中心的）→ 以人类为中心的', 'adj.', '人类中心主义的', '考研', 'This view is too anthropocentric.', '这种观点太以人类为中心了。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 6, 'anthropomorphic', '/ˌænθrəpəˈmɔːfɪk/', 'anthrop（人类）+ morph（形状）+ ic（形容词）→ 具有人形的', 'adj.', '拟人化的；人格化的', '考研', 'The story uses anthropomorphic animals.', '这个故事用了拟人化的动物。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 7, 'philanthropist', '/fɪˈlænθrəpɪst/', 'phil（爱）+ anthrop（人类）+ ist（人）→ 爱人类的人', 'n.', '慈善家', '考研', 'The philanthropist donated a hospital.', '那位慈善家捐建了一所医院。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 8, 'misanthropic', '/ˌmɪsənˈθrɒpɪk/', 'mis（恨）+ anthrop（人类）+ ic（形容词）→ 恨人类的', 'adj.', '厌世的；憎恨人类的', '考研', 'He has a misanthropic attitude.', '他有一种厌世的态度。'),
  ((SELECT id FROM root_units WHERE root = '-anthrop-'), 9, 'misanthropy', '/mɪˈsænθrəpi/', 'mis（恨）+ anthrop（人类）+ y（名词）→ 恨人类的状态', 'n.', '厌世；憎恨人类', '考研', 'His misanthropy made him avoid people.', '他的厌世使他回避人群。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-ped-', '脚/足', 'ped- 来自拉丁语 pes/pedis（脚）。这组词的核心是"脚"：用脚踩的（踏板）、用脚走路的人（行人）、两只脚（两足动物）、百只脚（蜈蚣）、四只脚（四足动物）。注意 impede 字面是"脚陷进去"，引申为阻碍；expedition 字面是"出脚"，引申为出发远征。记住 ped=脚，这8个词就全部串起来了。

ped 脚是根本，踏板行人脚踩稳，两足百足四足分，脚陷阻碍出脚远征。', 13);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-ped-'), 1, 'pedal', '/ˈpedl/', 'ped（脚）+ al（名词）→ 用脚踩的东西', 'n.', '踏板；脚蹬', '六级', 'Press the pedal to stop the bike.', '踩踏板让自行车停下。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 2, 'pedestrian', '/pəˈdestriən/', 'ped（脚）+ estrian（人）→ 用脚走路的人', 'n.', '行人；步行者', '高考', 'The pedestrian waited for the green light.', '那个行人等待绿灯。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 3, 'biped', '/ˈbaɪped/', 'bi（二）+ ped（脚）→ 两只脚', 'n.', '两足动物（如人或鸟）', '考研', 'Humans are bipeds.', '人类是两足动物。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 4, 'centipede', '/ˈsentɪpiːd/', 'centi（百）+ ped（脚）→ 百足', 'n.', '蜈蚣', '考研', 'A centipede has many legs.', '蜈蚣有很多条腿。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 5, 'quadruped', '/ˈkwɒdruped/', 'quadru（四）+ ped（脚）→ 四只脚', 'n.', '四足动物', '考研', 'Dogs are quadrupeds.', '狗是四足动物。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 6, 'impede', '/ɪmˈpiːd/', 'im（入/陷）+ pede（脚）→ 脚陷进去 → 阻碍', 'v.', '阻碍；妨碍', '考研', 'Bad weather impeded the rescue.', '恶劣天气阻碍了救援。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 7, 'impediment', '/ɪmˈpedɪmənt/', 'im（入/陷）+ ped（脚）+ iment（名词）→ 脚被绊住的东西', 'n.', '障碍；阻碍物', '考研', 'Lack of money is an impediment to study.', '缺钱是学习的障碍。'),
  ((SELECT id FROM root_units WHERE root = '-ped-'), 8, 'expedition', '/ˌekspəˈdɪʃn/', 'ex（出）+ ped（脚）+ ition（名词）→ 出脚出发 → 远征', 'n.', '远征；探险；考察', '六级', 'They went on an expedition to the South Pole.', '他们去南极探险。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-chron-', '时间', 'chron- 来自希腊语 chronos（时间）。这组词的核心是"时间"：时间长的（慢性的/长期的）、按时间记录（编年史）、研究时间的学问（年代学）、按时间顺序的、测量时间的仪器（精密计时器）。加上 syn-（共同）就是时间共同 → 同步；加上 ana-（向上/相反）就是与时间相悖 → 时代错误。记住 chron=时间，这8个词就全部串起来了。

chron 时间是根本，慢性编年年代分，计时顺序同步准，时代错误记在心。', 14);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-chron-'), 1, 'chronic', '/ˈkrɒnɪk/', 'chron（时间）+ ic（形容词）→ 时间长的', 'adj.', '慢性的；长期的', '六级', 'He has chronic back pain.', '他有慢性背痛。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 2, 'chronicle', '/ˈkrɒnɪkl/', 'chron（时间）+ icle（名词）→ 按时间记录', 'n.', '编年史；记录', '六级', 'The book is a chronicle of the war.', '这本书是那场战争的编年史。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 3, 'chronology', '/krəˈnɒlədʒi/', 'chron（时间）+ ology（学科）→ 研究时间的学科', 'n.', '年代学；年表', '考研', 'The chronology of events is unclear.', '事件的时间顺序不清楚。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 4, 'chronological', '/ˌkrɒnəˈlɒdʒɪkl/', 'chron（时间）+ ological（学科的）→ 按时间顺序的', 'adj.', '按时间顺序排列的', '考研', 'Put the photos in chronological order.', '把照片按时间顺序排好。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 5, 'chronometer', '/krəˈnɒmɪtə/', 'chron（时间）+ meter（测量）→ 测量时间的仪器', 'n.', '精密计时器', '考研', 'The chronometer is very accurate.', '这个精密计时器非常准确。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 6, 'anachronism', '/əˈnækrənɪzəm/', 'ana（向上/相反）+ chron（时间）+ ism（名词）→ 与时间相悖', 'n.', '时代错误；不合时代的人或事', '考研', 'A knight with a phone is an anachronism.', '带手机的骑士是个时代错误。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 7, 'synchronize', '/ˈsɪŋkrənaɪz/', 'syn（共同）+ chron（时间）+ ize（动词）→ 时间共同的', 'v.', '同步；使同时发生', '考研', 'Please synchronize your watch with mine.', '请把你的表和我的对一下时间。'),
  ((SELECT id FROM root_units WHERE root = '-chron-'), 8, 'synchronous', '/ˈsɪŋkrənəs/', 'syn（共同）+ chron（时间）+ ous（形容词）→ 时间共同的', 'adj.', '同步的；同时发生的', '考研', 'The two events were synchronous.', '这两个事件是同时发生的。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-phon-', '声音', 'phon- 来自希腊语 phone（声音、噪音）。这组词的核心是"声音"：传递声音的设备（电话）、声音的（语音的）、研究声音的学科（语音学/音系学）、小的声音变大的设备（麦克风）、远距离传声（电话）、发出大声的设备（扩音器）、多种声音共同演奏（交响乐）。记住 phon=声音，这8个词就全部串起来了。

phon 声音核心点，电话语音学的全，麦克风与扩音器，交响乐在身边。', 15);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-phon-'), 1, 'phone', '/fəʊn/', 'phon（声音）+ e → 传递声音的设备', 'n.', '电话；打电话', '初中', 'I called her on the phone.', '我打电话给她。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 2, 'phonetic', '/fəˈnetɪk/', 'phon（声音）+ etic（形容词）→ 声音的；表示声音的', 'adj.', '语音的；表示声音的', '考研', 'This is a phonetic symbol.', '这是一个语音符号。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 3, 'phonetics', '/fəˈnetɪks/', 'phon（声音）+ etics（学科）→ 研究声音的学科', 'n.', '语音学', '考研', 'She teaches phonetics.', '她教语音学。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 4, 'phonology', '/fəˈnɒlədʒi/', 'phon（声音）+ ology（学科）→ 研究声音系统的学科', 'n.', '音系学；音韵学', '考研', 'Phonology studies sound systems.', '音系学研究声音系统。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 5, 'microphone', '/ˈmaɪkrəfəʊn/', 'micro（小）+ phone（声音）→ 把小的声音放大', 'n.', '麦克风；扩音器', '四级', 'Please speak into the microphone.', '请对着麦克风说话。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 6, 'telephone', '/ˈtelɪfəʊn/', 'tele（远）+ phone（声音）→ 远距离传递声音', 'n.', '电话', '初中', 'The telephone is ringing.', '电话在响。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 7, 'megaphone', '/ˈmegəfəʊn/', 'mega（大）+ phone（声音）→ 大的声音设备', 'n.', '扩音器；喇叭', '考研', 'He spoke through a megaphone.', '他用扩音器讲话。'),
  ((SELECT id FROM root_units WHERE root = '-phon-'), 8, 'symphony', '/ˈsɪmfəni/', 'sym（共同）+ phony（声音）→ 共同的声音', 'n.', '交响乐', '高考', 'We went to a symphony concert.', '我们去听交响乐音乐会。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-bio-', '生命/生物', 'bio- 来自希腊语 bios（生命）。这组词的核心是"生命"：研究生命的学科（生物学）、记录生命（传记）、生命的化学（生物化学）、生命与医学的（生物医学）、对抗生命的（抗生素-杀病菌）、共同生活（共生）、研究微小生命（微生物学）、可被生命降解的。记住 bio=生命，这8个词就全部串起来了。

bio 生命是根源，生物传记化学连，医学抗生素抗，共生微生物降解全。', 16);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-bio-'), 1, 'biology', '/baɪˈɒlədʒi/', 'bio（生命）+ logy（学科）→ 研究生命的学科', 'n.', '生物学', '高考', 'She is good at biology.', '她擅长生物学。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 2, 'biography', '/baɪˈɒgrəfi/', 'bio（生命）+ graphy（书写/记录）→ 记录生命的文字', 'n.', '传记', '高考', 'I read a biography of Einstein.', '我读了一本爱因斯坦传记。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 3, 'biochemistry', '/ˌbaɪəʊˈkemɪstri/', 'bio（生命）+ chemistry（化学）→ 生命的化学', 'n.', '生物化学', '高考', 'He studies biochemistry.', '他学生物化学。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 4, 'biomedical', '/ˌbaɪəʊˈmedɪkl/', 'bio（生命）+ medical（医学的）→ 生命与医学的', 'adj.', '生物医学的', '考研', 'Biomedical research is important.', '生物医学研究很重要。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 5, 'antibiotic', '/ˌæntibaɪˈɒtɪk/', 'anti（抗）+ bio（生命）+ tic（名词）→ 对抗生命的（病菌）→ 抗生素', 'n.', '抗生素；抗菌药', '六级', 'The doctor gave him antibiotics.', '医生给他开了抗生素。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 6, 'symbiosis', '/ˌsɪmbaɪˈəʊsɪs/', 'sym（共同）+ bio（生命）+ sis（名词）→ 两个生命共同生活', 'n.', '共生；合作关系', '考研', 'The two species live in symbiosis.', '这两个物种共生。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 7, 'microbiology', '/ˌmaɪkrəʊbaɪˈɒlədʒi/', 'micro（微小）+ bio（生命）+ logy（学科）→ 研究微小生命的学科', 'n.', '微生物学', '考研', 'Microbiology studies tiny organisms.', '微生物学研究微小生物。'),
  ((SELECT id FROM root_units WHERE root = '-bio-'), 8, 'biodegradable', '/ˌbaɪəʊdɪˈɡreɪdəbl/', 'bio（生命）+ degradable（可降解的）→ 可被生命降解的', 'adj.', '可生物降解的', '考研', 'This bag is biodegradable.', '这个袋子是可生物降解的。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tract-', '拉/拖/引', 'tract- 来自拉丁语 trahere（拉、拖）。这组词的核心是"拉"：向自己拉（吸引）、向外拉（提取）、拉到一起（合同）、向不同方向拉（分散）、向下拉（减去）、用来拉的机器（拖拉机）、拉的力量（牵引力）、从具体中拉出来的（抽象的）、往回拉（收回）。记住 tract = 拉，这9个词就能轻松掌握。

tract 拉是关键，吸引提取与合同，分散减去拖拉机，抽象撤回记心中。', 17);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-tract-'), 1, 'attract', '/əˈtrækt/', 'at（向）+ tract（拉）→ 向自己拉', 'v.', '吸引；引起', '高考', 'The show attracted many people.', '这场演出吸引了许多人。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 2, 'extract', '/ɪkˈstrækt/', 'ex（向外）+ tract（拉）→ 向外拉', 'v.', '提取；拔出', '四级', 'They extract oil from the seeds.', '他们从种子中提取油。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 3, 'contract', '/ˈkɒntrækt/', 'con（一起）+ tract（拉）→ 拉到一起 → 合同', 'n.', '合同；契约', '四级', 'Please sign the contract.', '请在合同上签字。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 4, 'distract', '/dɪˈstrækt/', 'dis（分开）+ tract（拉）→ 向不同方向拉', 'v.', '分散；使分心', '六级', 'Don''t distract me while I study.', '我学习时别让我分心。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 5, 'subtract', '/səbˈtrækt/', 'sub（下）+ tract（拉）→ 向下拉 → 减去', 'v.', '减去；扣除', '四级', 'Subtract 5 from 10.', '从10中减去5。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 6, 'tractor', '/ˈtræktə/', 'tract（拉）+ or（物）→ 用来拉的东西', 'n.', '拖拉机；牵引机', '高考', 'The farmer drives a tractor.', '农民开拖拉机。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 7, 'traction', '/ˈtrækʃn/', 'tract（拉）+ ion（名词）→ 拉的力量', 'n.', '牵引力；附着力', '考研', 'The tires have good traction.', '这些轮胎附着力很好。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 8, 'abstract', '/ˈæbstrækt/', 'abs（离开）+ tract（拉）→ 从具体中拉出来的', 'adj./n.', '抽象的；摘要', '四级', 'This is an abstract idea.', '这是一个抽象的概念。'),
  ((SELECT id FROM root_units WHERE root = '-tract-'), 9, 'retract', '/rɪˈtrækt/', 're（回）+ tract（拉）→ 往回拉', 'v.', '收回；撤回', '考研', 'He refused to retract his statement.', '他拒绝收回自己的声明。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-tain-', '拿/持/握', 'tain- 来自拉丁语 tenere（拿住、保持）。这组词的核心是"拿"：拿在一起（包含）、拿回来（保留）、拿到（获得）、在下面托住（维持/支撑）。sustainable 是 sustain 的形容词形式，意为"可持续的"。拿住不放（拘留）、拿住人心（娱乐招待）、拿在手里（保养）。记住 tain=拿/保持，这8个词就全部串起来了。

tain 拿住含义多，包含保留与获得，维持拘留招待好，保养牢记不迷惑。', 18);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-tain-'), 1, 'contain', '/kənˈteɪn/', 'con（一起）+ tain（拿）→ 拿在一起', 'v.', '包含；容纳；控制', '高考', 'This box contains old photos.', '这个盒子装着旧照片。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 2, 'retain', '/rɪˈteɪn/', 're（回）+ tain（拿）→ 拿回来', 'v.', '保留；保持', '六级', 'The company retains its best staff.', '公司保留了最优秀的员工。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 3, 'obtain', '/əbˈteɪn/', 'ob（加强）+ tain（拿）→ 拿到', 'v.', '获得', '高考', 'She obtained a scholarship.', '她获得了奖学金。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 4, 'sustain', '/səˈsteɪn/', 'sus（下）+ tain（拿）→ 在下面托住', 'v.', '维持；支撑', '四级', 'The bridge can sustain heavy trucks.', '这座桥能承受重型卡车。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 5, 'sustainable', '/səˈsteɪnəbl/', 'sustain（维持）+ able（可…的）→ 可维持的', 'adj.', '可持续的', '四级', 'We need sustainable development.', '我们需要可持续发展。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 6, 'detain', '/dɪˈteɪn/', 'de（向下/加强）+ tain（拿）→ 拿住不让走', 'v.', '拘留；扣押', '考研', 'The police detained the suspect.', '警方拘留了嫌疑人。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 7, 'entertain', '/ˌentəˈteɪn/', 'enter（之间/加强）+ tain（拿）→ 拿住人心', 'v.', '招待；娱乐；使快乐', '高考', 'The clown entertained the children.', '小丑逗乐了孩子们。'),
  ((SELECT id FROM root_units WHERE root = '-tain-'), 8, 'maintain', '/meɪnˈteɪn/', 'main（手）+ tain（拿）→ 拿在手里', 'v.', '维持；保养', '高考', 'He maintains his car well.', '他把车保养得很好。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-cast-', '投/扔', 'cast- 来自古北欧语 kasta（投、扔）。这组词的核心是"投/扔"：广泛地投出去（广播）、预先地投出判断（预测）、用播放器投出的音频（播客）、云层投满天空（阴天的）、被投出去的人（被抛弃的人）、向下投（沮丧的）。记住 cast = 投/扔。

cast 投扔是核心，广播预测播客随，阴天弃儿沮丧者，一个词根全连缀。', 19);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-cast-'), 1, 'broadcast', '/ˈbrɔːdkɑːst/', 'broad（宽广）+ cast（投）→ 广泛地投出去', 'v./n.', '广播；播送', '高考', 'The interview will be broadcast tonight.', '采访将于今晚播出。'),
  ((SELECT id FROM root_units WHERE root = '-cast-'), 2, 'forecast', '/ˈfɔːkɑːst/', 'fore（预先）+ cast（投）→ 预先投出判断', 'v./n.', '预测；预报', '高考', 'The weather forecast says it will rain.', '天气预报说会下雨。'),
  ((SELECT id FROM root_units WHERE root = '-cast-'), 3, 'podcast', '/ˈpɒdkɑːst/', 'pod（播放器/胶囊）+ cast（投）→ 用播放器投出的音频', 'n.', '播客', '四级', 'I listen to a podcast on my way to work.', '我上班路上听播客。'),
  ((SELECT id FROM root_units WHERE root = '-cast-'), 4, 'overcast', '/ˌəʊvəˈkɑːst/', 'over（在上/覆盖）+ cast（投）→ 云层投满天空', 'adj.', '阴天的；多云的', '考研', 'The sky was overcast all day.', '天空一整天都是阴的。'),
  ((SELECT id FROM root_units WHERE root = '-cast-'), 5, 'outcast', '/ˈaʊtkɑːst/', 'out（出/外）+ cast（投）→ 被投出去的人', 'n.', '被抛弃的人；流浪者', '考研', 'He felt like an outcast at school.', '他在学校感觉像个被抛弃的人。'),
  ((SELECT id FROM root_units WHERE root = '-cast-'), 6, 'downcast', '/ˈdaʊnkɑːst/', 'down（向下）+ cast（投）→ 向下投 → 情绪低落', 'adj.', '垂头丧气的；沮丧的', '考研', 'She looked downcast after the exam.', '考试后她看起来很沮丧。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-serve-', '服务/保持/看', 'serve- 来自拉丁语 servire（服务、保持）和 servare（保持、看）。这组词的核心是"服务/保持/看"：服务本身（serve）、应得服务/回报（值得）、一直看着（观察）、保留起来（预订）、预先保持好（保存）、一直保持（节约）、服务的人（仆人）、服务的行为（服务）。记住 serv=服务/保持/看，这8个词就全部串起来了。

serve 服务又保持，值得观察与预订，保存节约仆人忙，服务行为记心上。', 20);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-serve-'), 1, 'serve', '/sɜːv/', 'serv（服务/保持）+ e → 基础词', 'v.', '服务；提供', '初中', 'She served us coffee.', '她给我们端上了咖啡。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 2, 'deserve', '/dɪˈzɜːv/', 'de（加强）+ serve（服务）→ 应得服务/回报', 'v.', '值得；应得', '高考', 'You deserve a reward.', '你应该得到奖励。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 3, 'observe', '/əbˈzɜːv/', 'ob（向/加强）+ serve（保持/看）→ 一直看着', 'v.', '观察；遵守', '高考', 'We observed the stars last night.', '昨晚我们观察了星星。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 4, 'reserve', '/rɪˈzɜːv/', 're（回/加强）+ serve（保持）→ 保留起来', 'v.', '预订；保留', '高考', 'I''d like to reserve a table for two.', '我想预订一张两人桌。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 5, 'preserve', '/prɪˈzɜːv/', 'pre（预先）+ serve（保持好）→ 预先保持好', 'v.', '保存；保鲜', '高考', 'We must preserve the old buildings.', '我们必须保护老建筑。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 6, 'conserve', '/kənˈsɜːv/', 'con（一起/加强）+ serve（保持）→ 一直保持', 'v.', '节约；保护', '六级', 'We should conserve water.', '我们应该节约用水。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 7, 'servant', '/ˈsɜːvənt/', 'serv（服务）+ ant（人）→ 服务的人', 'n.', '仆人；雇员', '高考', 'The servant opened the door.', '仆人打开了门。'),
  ((SELECT id FROM root_units WHERE root = '-serve-'), 8, 'service', '/ˈsɜːvɪs/', 'serv（服务）+ ice（名词）→ 服务的行为', 'n.', '服务；维修', '初中', 'The food and service were great.', '食物和服务都很棒。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-gress-', '走/步', 'gress- 来自拉丁语 gradi（走、步）。这组词的核心是"走"：向前走（进步）、向前走的（进步的）、走到一起开会（国会）、步步紧逼的（侵略的）、步步紧逼的行为（侵略）、走开去（离题）。记住 gress = 走，这6个词就全部串起来了。

gress 走是根本，进步向前国会跟，侵略离题步步走，一个词根记在心。', 21);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-gress-'), 1, 'progress', '/ˈprəʊgres/', 'pro（向前）+ gress（走）→ 向前走', 'n./v.', '进步；前进', '初中', 'You have made great progress.', '你取得了很大的进步。'),
  ((SELECT id FROM root_units WHERE root = '-gress-'), 2, 'progressive', '/prəˈgresɪv/', 'pro（向前）+ gress（走）+ ive（形容词）→ 向前走的', 'adj.', '进步的；渐进的', '四级', 'She has progressive views.', '她持进步的观点。'),
  ((SELECT id FROM root_units WHERE root = '-gress-'), 3, 'congress', '/ˈkɒŋgres/', 'con（一起）+ gress（走）→ 走到一起开会', 'n.', '国会；代表大会', '四级', 'The Congress passed a new law.', '国会通过了一项新法律。'),
  ((SELECT id FROM root_units WHERE root = '-gress-'), 4, 'aggressive', '/əˈgresɪv/', 'ag（向/加强）+ gress（走）+ ive（形容词）→ 步步紧逼的', 'adj.', '侵略的；好斗的', '高考', 'The dog is very aggressive.', '这只狗很好斗。'),
  ((SELECT id FROM root_units WHERE root = '-gress-'), 5, 'aggression', '/əˈgreʃn/', 'ag（向/加强）+ gress（走）+ ion → 步步紧逼的行为', 'n.', '侵略；攻击', '四级', 'They condemned the aggression.', '他们谴责了这次侵略。'),
  ((SELECT id FROM root_units WHERE root = '-gress-'), 6, 'digress', '/daɪˈgres/', 'di（分开）+ gress（走）→ 走开去 → 离题', 'v.', '离题；偏离', '考研', 'Don''t digress from the main point.', '不要偏离主题。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-pose-', '放/放置', 'pose- 来自拉丁语 ponere（放、放置）。这组词的核心是"放"：放到一起（组成/创作）、放出来（暴露）、放在对面（反对）、向前放（提议）、放在心里（假设）、向下放（存放）、放的地方（位置）、放在前面的目标（目的）。记住 pose = 放，这8个词就全部串起来了。

pose 放是核心，组成暴露与反对，提议假设存放钱，位置目的记心间。', 22);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-pose-'), 1, 'compose', '/kəmˈpəʊz/', 'com（一起）+ pose（放）→ 放到一起', 'v.', '组成；创作', '四级', 'He composed a new song.', '他创作了一首新歌。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 2, 'expose', '/ɪkˈspəʊz/', 'ex（向外）+ pose（放）→ 放出来', 'v.', '暴露；揭露', '高考', 'The report exposed the truth.', '报告揭露了真相。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 3, 'oppose', '/əˈpəʊz/', 'op（相反）+ pose（放）→ 放在对面', 'v.', '反对；对抗', '高考', 'Many people oppose the plan.', '很多人反对这个计划。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 4, 'propose', '/prəˈpəʊz/', 'pro（向前）+ pose（放）→ 向前放 → 提议', 'v.', '提议；求婚', '四级', 'He proposed a new idea.', '他提出了一个新想法。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 5, 'suppose', '/səˈpəʊz/', 'sup（下/加强）+ pose（放）→ 放在心里 → 假设', 'v.', '假设；认为', '初中', 'I suppose you are right.', '我想你是对的。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 6, 'deposit', '/dɪˈpɒzɪt/', 'de（向下）+ posit（放）→ 向下放', 'v./n.', '存放；沉淀物；押金', '高考', 'Please deposit the money in the bank.', '请把钱存入银行。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 7, 'position', '/pəˈzɪʃn/', 'posit（放）+ ion（名词）→ 放的地方', 'n.', '位置；职位', '高考', 'Please take your position.', '请就位。'),
  ((SELECT id FROM root_units WHERE root = '-pose-'), 8, 'purpose', '/ˈpɜːpəs/', 'pur（向前/加强）+ pose（放）→ 放在前面的目标', 'n.', '目的；意图', '初中', 'What is the purpose of your visit?', '你来访的目的是什么？');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-way-', '路/方式', 'way- 来自古英语 weg（路）。这组词的核心是"路/方式"：基础路（way）、地下的路（地铁）、主要的路（公路）、铁轨的路（铁路）、跑的路（跑道）、所有方式（总是）、在路上（离开）、向旁边的方式（斜着）。记住 way = 路/方式，这8个词就全部串起来了。

way 路是根本，地铁公路铁路分，跑道总是离开去，斜着侧身记在心。', 23);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-way-'), 1, 'way', '/weɪ/', 'way（路/方法/方式）→ 基础词', 'n.', '路；方法；方式', '初中', 'Can you show me the way?', '你能给我指路吗？'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 2, 'subway', '/ˈsʌbweɪ/', 'sub（下）+ way（路）→ 地下的路', 'n.', '地铁；地下通道', '四级', 'I take the subway to work.', '我坐地铁上班。'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 3, 'highway', '/ˈhaɪweɪ/', 'high（高/主要）+ way（路）→ 主要的路', 'n.', '公路；高速公路', '高考', 'The highway is busy today.', '今天高速公路上很繁忙。'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 4, 'railway', '/ˈreɪlweɪ/', 'rail（铁轨）+ way（路）→ 铁轨的路', 'n.', '铁路；铁道', '初中', 'The railway connects the two cities.', '这条铁路连接两座城市。'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 5, 'runway', '/ˈrʌnweɪ/', 'run（跑）+ way（路）→ 跑的路', 'n.', '跑道', '四级', 'The plane is on the runway.', '飞机在跑道上。'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 6, 'always', '/ˈɔːlweɪz/', 'al（全）+ ways（方式）→ 所有方式 → 总是', 'adv.', '总是；一直', '初中', 'She is always happy.', '她总是很开心。'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 7, 'away', '/əˈweɪ/', 'a（在）+ way（路）→ 在路上 → 离开', 'adv.', '离开；远离', '初中', 'He walked away.', '他走开了。'),
  ((SELECT id FROM root_units WHERE root = '-way-'), 8, 'sideways', '/ˈsaɪdweɪz/', 'side（旁边）+ ways（方式）→ 向旁边的方式', 'adv.', '向侧面地；斜着', '高考', 'He looked at me sideways.', '他斜着眼看我。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-lect-', '选/读/收集', 'lect- 来自拉丁语 legere（选、读、收集）。这组词的核心是"选/读/收集"：选到一起（收集）、选出来（选举）、分开挑选（挑选）、读出来的内容（讲座）、不选不理（忽视）、地方之间说的话（方言）、有选择阅读能力的（智力的）、选出来的行为（选举）。记住 lect = 选/读/收集，这8个词就全部串起来了。

lect 选读收集全，收集选举挑不难，讲座忽视方言在，智力选举记心间。', 24);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-lect-'), 1, 'collect', '/kəˈlekt/', 'col（一起）+ lect（选/收集）→ 选到一起', 'v.', '收集；聚集', '初中', 'He likes to collect stamps.', '他喜欢收集邮票。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 2, 'elect', '/ɪˈlekt/', 'e（向外）+ lect（选）→ 选出来', 'v.', '选举；选择', '高考', 'We elect a new leader.', '我们选举一位新领导。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 3, 'select', '/sɪˈlekt/', 'se（分开）+ lect（选）→ 分开挑选', 'v.', '挑选；选拔', '高考', 'Please select a color.', '请选择一种颜色。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 4, 'lecture', '/ˈlektʃə/', 'lect（读）+ ure（名词）→ 读出来的内容', 'n.', '讲座；讲课', '高考', 'I attended a lecture on history.', '我参加了一个历史讲座。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 5, 'neglect', '/nɪˈglekt/', 'neg（不）+ lect（选/读）→ 不选不理', 'v.', '忽视；疏忽', '四级', 'Don''t neglect your health.', '不要忽视你的健康。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 6, 'dialect', '/ˈdaɪəlekt/', 'dia（之间）+ lect（读/说）→ 地方之间说的话', 'n.', '方言', '四级', 'She speaks a local dialect.', '她说一种当地方言。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 7, 'intellectual', '/ˌɪntəˈlektʃuəl/', 'inter（之间）+ lect（选/读）+ ual（形容词）→ 有选择阅读能力的', 'adj.', '智力的；知识的', '四级', 'He is an intellectual person.', '他是个有才智的人。'),
  ((SELECT id FROM root_units WHERE root = '-lect-'), 8, 'election', '/ɪˈlekʃn/', 'e（向外）+ lect（选）+ ion（名词）→ 选出来的行为', 'n.', '选举', '四级', 'The election is next month.', '选举在下个月。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-duc-', '引导/带领', 'duc- 来自拉丁语 ducere（引导、带领）。这组词的核心是"引导"：引导进来（介绍/引进）、向前引出（生产）、引回去（减少）、一起引导（实施）、向下引出（推断）、引导出来（教育）、引开去（引诱）、引进来（引起）。记住 duc = 引导，这8个词就全部串起来了。

duc 引导是核心，介绍生产减少跟，实施推断教育好，引诱引起记在心。', 25);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-duc-'), 1, 'introduce', '/ˌɪntrəˈdjuːs/', 'intro（向内）+ duc（引导）+ e → 引导进来', 'v.', '介绍；引进', '初中', 'Let me introduce my friend.', '让我介绍一下我的朋友。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 2, 'produce', '/prəˈdjuːs/', 'pro（向前）+ duc（引导）+ e → 向前引出', 'v.', '生产；产生', '初中', 'This factory produces cars.', '这家工厂生产汽车。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 3, 'reduce', '/rɪˈdjuːs/', 're（回/向下）+ duc（引导）+ e → 引回去 → 减少', 'v.', '减少；缩小', '高考', 'We need to reduce costs.', '我们需要降低成本。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 4, 'conduct', '/kənˈdʌkt/', 'con（一起）+ duct（引导）→ 一起引导', 'v.', '实施；进行', '高考', 'They conducted a survey.', '他们进行了一项调查。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 5, 'deduce', '/dɪˈdjuːs/', 'de（向下）+ duc（引导）+ e → 向下引出', 'v.', '演绎；推断', '六级', 'We can deduce the answer.', '我们可以推断出答案。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 6, 'educate', '/ˈedʒukeɪt/', 'e（向外）+ duc（引导）+ ate（动词）→ 引导出来', 'v.', '教育；培养', '高考', 'Parents should educate their children.', '父母应该教育孩子。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 7, 'seduce', '/sɪˈdjuːs/', 'se（分开）+ duc（引导）+ e → 引开去', 'v.', '引诱；诱惑', '六级', 'He tried to seduce her.', '他试图引诱她。'),
  ((SELECT id FROM root_units WHERE root = '-duc-'), 8, 'induce', '/ɪnˈdjuːs/', 'in（向内）+ duc（引导）+ e → 引进来', 'v.', '引起；诱导', '四级', 'Nothing could induce him to change.', '没什么能让他改变。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-rupt-', '破/断', 'rupt- 来自拉丁语 rumpere（破、断）。这组词的核心是"破"：在中间破开（打断）、银行破了（破产）、全破了（腐败）、向外破开（喷发）、破开分散（扰乱）、突然破开（突然的）、破裂的行为（破裂）。记住 rupt = 破/断，这7个词就全部串起来了。

rupt 破断是核心，打断破产腐败跟，喷发扰乱突然破，破裂断裂记在心。', 26);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 1, 'interrupt', '/ˌɪntəˈrʌpt/', 'inter（之间）+ rupt（破）→ 在中间破开', 'v.', '打断；中断', '高考', 'Don''t interrupt me.', '别打断我。'),
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 2, 'bankrupt', '/ˈbæŋkrʌpt/', 'bank（银行）+ rupt（破）→ 银行破了', 'adj.', '破产的', '四级', 'The company went bankrupt.', '公司破产了。'),
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 3, 'corrupt', '/kəˈrʌpt/', 'cor（一起/加强）+ rupt（破）→ 全破了', 'adj.', '腐败的；堕落的', '高考', 'The official is corrupt.', '那个官员很腐败。'),
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 4, 'erupt', '/ɪˈrʌpt/', 'e（向外）+ rupt（破）→ 向外破开', 'v.', '喷发；爆发', '高考', 'The volcano erupted.', '火山喷发了。'),
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 5, 'disrupt', '/dɪsˈrʌpt/', 'dis（分开）+ rupt（破）→ 破开分散', 'v.', '扰乱；使中断', '四级', 'The storm disrupted traffic.', '暴风雨扰乱了交通。'),
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 6, 'abrupt', '/əˈbrʌpt/', 'ab（离开/加强）+ rupt（破）→ 突然破开', 'adj.', '突然的；唐突的', '高考', 'The car made an abrupt turn.', '汽车突然转弯。'),
  ((SELECT id FROM root_units WHERE root = '-rupt-'), 7, 'rupture', '/ˈrʌptʃə/', 'rupt（破）+ ure（名词）→ 破裂的行为', 'n.', '破裂；断裂', '考研', 'The rupture of the pipe caused a leak.', '管道破裂导致了泄漏。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-vent-', '来', 'vent- 来自拉丁语 venire（来）。这组词的核心是"来"：预先来到（阻止/预防）、来到脑中（发明）、出来的事（事件）、来到未知之地（冒险）、一起来开会（大会/惯例）、一起来（方便的）、来的路（大街）、随身带来的东西（纪念品）。记住 vent=来，这8个词就全部串起来了。

vent 来是核心，阻止发明事件跟，冒险大会方便路，纪念品来记在心。', 27);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-vent-'), 1, 'prevent', '/prɪˈvent/', 'pre（预先）+ vent（来）→ 预先来到', 'v.', '阻止；预防', '高考', 'We must prevent the spread of the disease.', '我们必须防止疾病传播。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 2, 'invent', '/ɪnˈvent/', 'in（向内/加强）+ vent（来）→ 来到脑中', 'v.', '发明；创造', '初中', 'He invented a new machine.', '他发明了一台新机器。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 3, 'event', '/ɪˈvent/', 'e（向外）+ vent（来）→ 出来的事', 'n.', '事件；大事', '高考', 'The event was a great success.', '这次活动非常成功。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 4, 'adventure', '/ədˈventʃə/', 'ad（向）+ vent（来）+ ure（名词）→ 来到未知之地', 'n.', '冒险；奇遇', '高考', 'They went on an adventure in the forest.', '他们在森林里冒险。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 5, 'convention', '/kənˈvenʃn/', 'con（一起）+ vent（来）+ ion（名词）→ 一起来开会', 'n.', '大会；惯例；习俗', '四级', 'The convention was held in Tokyo.', '大会在东京举行。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 6, 'convenient', '/kənˈviːniənt/', 'con（一起）+ veni（来）+ ent（形容词）→ 一起来到 → 方便的', 'adj.', '方便的；便利的', '高考', 'The hotel is convenient for the station.', '这家酒店去车站很方便。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 7, 'avenue', '/ˈævənjuː/', 'a（向）+ ven（来）+ ue（名词）→ 来的路', 'n.', '大街', '高考', 'They walked down the avenue.', '他们沿着大街走。'),
  ((SELECT id FROM root_units WHERE root = '-vent-'), 8, 'souvenir', '/ˌsuːvəˈnɪə/', 'sou（下/副）+ ven（来）+ ir（名词）→ 随身带来的东西', 'n.', '纪念品', '高考', 'I bought a souvenir for my friend.', '我给朋友买了一个纪念品。');

INSERT INTO root_units (root, meaning_cn, memory_tip, sort_order) VALUES ('-scrib-/-script-', '写', 'scrib-/script- 来自拉丁语 scribere（写）。这组词的核心是"写"：写下来（描述）、预先写下来（开药方/规定）、写在下面（订阅/同意）、写进去（题写/刻写）、写到另一边（转录/抄写）、手写的东西（手稿）、写出来的东西（经文/经典/脚本）。记住 scrib/script = 写，这8个词就全部串起来了。

scrib 写是根本，描述开方订阅跟，题写转录手稿在，经文脚本记在心。', 28);
INSERT INTO root_words (root_id, sort_order, word, phonetic, breakdown, pos, meaning_cn, level, example_en, example_cn) VALUES
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 1, 'describe', '/dɪˈskraɪb/', 'de（向下）+ scrib（写）+ e → 写下来', 'v.', '描述；描绘', '初中', 'Can you describe the man?', '你能描述一下那个人吗？'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 2, 'prescribe', '/prɪˈskraɪb/', 'pre（预先）+ scrib（写）+ e → 预先写下来', 'v.', '开药方；规定', '四级', 'The doctor prescribed some medicine.', '医生开了一些药。'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 3, 'subscribe', '/səbˈskraɪb/', 'sub（下）+ scrib（写）+ e → 写在下面 → 订阅/同意', 'v.', '订阅；同意；赞成', '高考', 'I subscribe to a monthly magazine.', '我订阅了一本月刊。'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 4, 'inscribe', '/ɪnˈskraɪb/', 'in（向内）+ scrib（写）+ e → 写进去', 'v.', '题写；刻写', '考研', 'He inscribed his name on the book.', '他在书上题了名。'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 5, 'transcribe', '/trænˈskraɪb/', 'trans（跨越）+ scrib（写）+ e → 写到另一边', 'v.', '转录；抄写', '考研', 'She transcribed the interview.', '她转录了采访内容。'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 6, 'manuscript', '/ˈmænjuskrɪpt/', 'manu（手）+ script（写）→ 手写的东西', 'n.', '手稿', '六级', 'The manuscript is very old.', '这份手稿很古老。'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 7, 'scripture', '/ˈskrɪptʃə/', 'script（写）+ ure（名词）→ 写出来的东西', 'n.', '经文；经典', '四级', 'He reads the scriptures every day.', '他每天读经文。'),
  ((SELECT id FROM root_units WHERE root = '-scrib-/-script-'), 8, 'script', '/skrɪpt/', 'script（写）→ 写出来的东西', 'n.', '脚本；手迹', '四级', 'The actor learned his script.', '演员背了他的脚本。');


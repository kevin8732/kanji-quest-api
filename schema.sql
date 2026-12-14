-- 用户表
-- disabled=1 表示该学习者账号被后台管理员封禁，登录时会被拦下（已经登出的旧 token 在过期前仍然有效）
CREATE TABLE IF NOT EXISTS users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  username      TEXT NOT NULL UNIQUE,
  password      TEXT NOT NULL,
  nickname      TEXT,
  avatar        TEXT,
  gender        INTEGER,
  age           INTEGER,
  email         TEXT UNIQUE,
  phone         TEXT UNIQUE,
  device_id     TEXT,
  user_agent    TEXT,
  disabled      INTEGER NOT NULL DEFAULT 0,
  created_at    TEXT DEFAULT (datetime('now')),
  last_login_at TEXT
);

-- 管理员账号表（kanji-quest-admin 独立工程专用，跟上面的普通用户表完全分开）
-- role_id 指向下面的 roles 表——角色是权限的命名集合，账号只是被分配到某个角色，
-- 权限规则本身不写死在代码里，后台可以自己新建角色/调整权限。
-- 旧的 role 字符串列留着当废弃字段（避免 DROP COLUMN 的版本兼容风险），代码不再读写它。
-- disabled=1 表示账号被禁用，即使 token 没过期也立刻失效
CREATE TABLE IF NOT EXISTS admin_users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  email         TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  nickname      TEXT,
  role          TEXT NOT NULL DEFAULT 'super_admin',
  role_id       INTEGER,
  disabled      INTEGER NOT NULL DEFAULT 0,
  created_at    TEXT DEFAULT (datetime('now')),
  last_login_at TEXT
);

-- 权限：固定的能力清单，只允许分配给角色，不给后台动态增删这份清单本身
CREATE TABLE IF NOT EXISTS permissions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  key         TEXT NOT NULL UNIQUE,
  label       TEXT NOT NULL,
  description TEXT
);

-- 角色：权限的命名集合。is_system=1 是内置角色（super_admin/editor/viewer），
-- 不可改名/删除，但权限可以调；后台可以自己新建别的角色
CREATE TABLE IF NOT EXISTS roles (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  name       TEXT NOT NULL UNIQUE,
  is_system  INTEGER NOT NULL DEFAULT 0,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS role_permissions (
  role_id       INTEGER NOT NULL,
  permission_id INTEGER NOT NULL,
  PRIMARY KEY (role_id, permission_id)
);

INSERT OR IGNORE INTO permissions (key, label, description) VALUES
  ('content:read',    '查看内容',     '查看单词/句子/文章/日语单词/分类/统计'),
  ('content:write',   '编辑内容',     '增删改单词/句子/文章/日语单词/分类，AI 辅助生成，音频生成'),
  ('learners:read',   '查看学习者',   '查看学习者账号列表'),
  ('learners:write',  '管理学习者',   '封禁/解封学习者账号'),
  ('admins:manage',   '管理管理员',   '管理管理员账号、角色、权限分配');

INSERT OR IGNORE INTO roles (name, is_system) VALUES
  ('super_admin', 1), ('editor', 1), ('viewer', 1);

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p WHERE r.name = 'super_admin';

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'editor' AND p.key IN ('content:read', 'content:write', 'learners:read', 'learners:write');

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'viewer' AND p.key IN ('content:read', 'learners:read');

-- 菜单树（人人开源模式）：catalog（目录，纯分组）/ menu（导航项，path 对应前端 sec 值）/
-- button（不出现在导航里的功能权限，比如"编辑内容"，只在角色编辑页作为独立勾选项出现）。
-- 菜单是否显示看 role_menus 是否直接勾了这个节点，permission_key 只用于后端接口鉴权。
-- role_permissions/permissions 表仍然保留，permission_key 的可选值就来自 permissions.key。
CREATE TABLE IF NOT EXISTS menus (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  parent_id      INTEGER NOT NULL DEFAULT 0,
  name           TEXT NOT NULL,
  type           TEXT NOT NULL,
  icon           TEXT,
  path           TEXT,
  permission_key TEXT,
  sort_order     INTEGER NOT NULL DEFAULT 0,
  hidden         INTEGER NOT NULL DEFAULT 0,
  created_at     TEXT DEFAULT (datetime('now')),
  UNIQUE(parent_id, name, type)
);

CREATE TABLE IF NOT EXISTS role_menus (
  role_id INTEGER NOT NULL,
  menu_id INTEGER NOT NULL,
  PRIMARY KEY (role_id, menu_id)
);

-- 账号与角色多对多——一个账号可以同时挂多个角色，权限取所有角色的并集
CREATE TABLE IF NOT EXISTS admin_user_roles (
  admin_user_id INTEGER NOT NULL,
  role_id       INTEGER NOT NULL,
  PRIMARY KEY (admin_user_id, role_id)
);

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order) VALUES
  (0, '总览', 'catalog', NULL, NULL, NULL, 1),
  (0, '英语内容', 'catalog', NULL, NULL, NULL, 2),
  (0, '日语内容', 'catalog', NULL, NULL, NULL, 3),
  (0, '用户管理', 'catalog', NULL, NULL, NULL, 4),
  (0, '系统管理', 'catalog', NULL, NULL, NULL, 5);

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '概览', 'menu', 'dash', 'dash', 'content:read', 1 FROM menus WHERE name = '总览' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '单词', 'menu', 'book', 'vocab', 'content:read', 1 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '听写句子', 'menu', 'listen', 'listen', 'content:read', 2 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '口语句子', 'menu', 'speak', 'speak', 'content:read', 3 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '美文鉴赏', 'menu', 'read', 'read', 'content:read', 4 FROM menus WHERE name = '英语内容' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '英语语法', 'menu', 'grammar', 'en-grammar', 'content:read', 5 FROM menus WHERE name = '英语内容' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '单词', 'menu', 'book', 'jvocab', 'content:read', 1 FROM menus WHERE name = '日语内容' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '学员账号', 'menu', 'learners', 'learners', 'learners:read', 1 FROM menus WHERE name = '用户管理' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '账号管理', 'menu', 'admins', 'admins', 'admins:manage', 1 FROM menus WHERE name = '系统管理' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '角色权限', 'menu', 'roles', 'roles', 'admins:manage', 2 FROM menus WHERE name = '系统管理' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '菜单管理', 'menu', 'menu', 'menus', 'admins:manage', 3 FROM menus WHERE name = '系统管理' AND type = 'catalog';
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '功能开关', 'menu', 'modules', 'modules', 'admins:manage', 4 FROM menus WHERE name = '系统管理' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order, hidden) VALUES
  (0, '编辑内容', 'button', NULL, NULL, 'content:write', 100, 1),
  (0, '管理学习者', 'button', NULL, NULL, 'learners:write', 101, 1);

-- 把每个系统角色原来勾的权限 key，映射到所有带这个 key 的菜单/按钮节点上
INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT rp.role_id, m.id FROM role_permissions rp
JOIN permissions p ON p.id = rp.permission_id
JOIN menus m ON m.permission_key = p.key;

-- 每个账号原来的单一角色变成它的第一个角色
INSERT OR IGNORE INTO admin_user_roles (admin_user_id, role_id)
SELECT id, role_id FROM admin_users WHERE role_id IS NOT NULL;

-- 词库表（日语单词）
-- has_audio 只代表"单词本身"的发音是否已生成；has_example_audio 单独代表例句发音是否
-- 完整生成——两者分开是因为例句可能有好几条，其中一条 TTS 失败不该让整条记录还被当成
-- "已生成"，管理后台"音频"列要能准确区分"单词有、例句缺"这种半成品状态
CREATE TABLE IF NOT EXISTS words (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  word              TEXT NOT NULL,
  reading           TEXT NOT NULL,
  meaning           TEXT NOT NULL,
  meaning_en        TEXT,
  sheet             TEXT NOT NULL,
  pos               TEXT,
  example           TEXT,
  extr              TEXT,
  sort_order        INTEGER DEFAULT 0,
  has_audio         INTEGER DEFAULT 0,
  has_example_audio INTEGER DEFAULT 0,
  updated_at        TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_words_sheet ON words(sheet);

CREATE TABLE IF NOT EXISTS word_categories (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE, -- 对应 words.sheet 的值，如 "N5单词"
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now'))
);

-- 用户进度表
CREATE TABLE IF NOT EXISTS user_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  word_id     INTEGER NOT NULL,
  mastered    INTEGER DEFAULT 0,
  error_count INTEGER DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, word_id)
);

CREATE INDEX IF NOT EXISTS idx_progress_user ON user_progress(user_id);

-- ── English learning content ───────────────────────────────────────────

CREATE TABLE IF NOT EXISTS en_sentences (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  sentence    TEXT NOT NULL,
  meaning_cn  TEXT,
  phonetic    TEXT,
  difficulty  TEXT,
  category    TEXT,
  mode        TEXT NOT NULL DEFAULT 'listen',
  has_audio   INTEGER DEFAULT 0,
  frequency   TEXT,   -- AI 预测的日常使用频率：高/中/低，新增句子时自动生成
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS en_articles (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT NOT NULL,
  author      TEXT,
  level       TEXT,
  genre       TEXT,
  paragraphs  TEXT,
  has_audio   INTEGER DEFAULT 0,
  audio_url   TEXT,
  audio_intro_sec REAL DEFAULT 0, -- audio_url 有些录音开头会念"Lesson N. 标题。"，这段没在
                                  -- 正文 paragraphs 里，逐句高亮估算要从这个偏移之后才开始摊时间，
                                  -- 不然全篇估算都会系统性提前——只有没有 lrc_data 时才用这个兜底
  lrc_data    TEXT, -- 有些 audio_url 文章有配套的 .lrc 逐行歌词时间轴（真实时间戳，不是估的），
                     -- JSON 数组 [{start,end,text}]；有这份数据就优先用它做高亮，比音节数估算准得多
  dictation_enabled INTEGER DEFAULT 0, -- 是不是要在"美文听写"里出现——独立于 lrc_data 是否存在的
                     -- 后台开关，默认关闭；后台管理员配好 lrc_data、确认质量没问题后手动开启，
                     -- 不是只要有 lrc_data 就自动出现（配好了但还没检查过，不该直接暴露给用户）
  visible     INTEGER NOT NULL DEFAULT 1, -- 前台显示开关：0 = 前台完全不出现（后台仍可编辑），见 migrations/0045
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);

-- 文章"类型"分类管理表，跟 en_word_categories 一个模式：enabled 只影响前台"筛选类型"
-- 入口里出不出现这个选项，不影响文章本身
CREATE TABLE IF NOT EXISTS en_article_genres (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now'))
);

-- 日语版"美文鉴赏"，字段跟 en_articles 一个模式，paragraphs 存的是 [{jp, cn}]
CREATE TABLE IF NOT EXISTS jp_articles (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT NOT NULL,
  author      TEXT,
  level       TEXT,
  genre       TEXT,
  paragraphs  TEXT,
  has_audio   INTEGER DEFAULT 0,
  audio_url   TEXT,
  audio_intro_sec REAL DEFAULT 0,
  lrc_data    TEXT,
  dictation_enabled INTEGER DEFAULT 0,
  visible     INTEGER NOT NULL DEFAULT 1,
  furigana_data TEXT, -- 注音数据：JSON，扁平数组，下标对应前台实际渲染的"行"——有 lrc_data 就是
                       -- lrc 行的顺序，没有就是按段落切句（splitJpSentences，跟前台 sentencesOf()
                       -- 同一套规则）摊平后的顺序；每行是 [{t:片段文字, r:读音}, ...]；
                       -- admin 后台手动触发生成
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS jp_article_genres (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS en_words (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  word        TEXT NOT NULL,
  phonetic    TEXT,
  pos         TEXT,
  meaning_cn  TEXT,
  example_en  TEXT,
  example_cn  TEXT,
  level       TEXT,
  word_forms  TEXT, -- JSON: [{name:"第三人称单数", value:"comes"}, ...]（动词变位/名词复数/形容词比较级等）
  etymology   TEXT, -- 词源故事（有道词典网页接口自带，免费）
  prefix      TEXT, -- 前缀及含义，如 "ab-(离开)"（AI 辅助生成）
  root        TEXT, -- 词根及含义，如 "vid/vis(看)"（AI 辅助生成）
  mnemonic    TEXT, -- 一句话记忆法（AI 辅助生成）
  category    TEXT, -- 单词分类，管理员自由输入（如"日常""商务""旅行"），前台可按分类背诵
  scenario    TEXT, -- 分类下的场景子标签（如 category="托业" 时的"办公日常""会议沟通"），只用于筛选/展示，
                     -- 不是独立的学习池——前台每日新词/复习额度和进度环仍然按 category 一个整体计算
  has_audio   INTEGER DEFAULT 0,
  frequency   TEXT, -- 考试/场景出现频率：高/中/低（跟 root_units.frequency、en_sentences.frequency 同一套三档），
                     -- 目前只给"托业"分类的词打了标，别的分类暂时没有
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);

-- 句子"类别"分类表——按 scope 分成两套，互不影响：scope='en' 给 en_sentences（听写+口语
-- 两种 mode）用，scope='jp' 给 jp_sentences（日语口语）用（之前两边共用一份，日语套用英语
-- 场景分类不贴切，拆开后日语是独立的"课堂/旅游/心情/健康/购物"）
CREATE TABLE IF NOT EXISTS sentence_categories (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1,
  scope       TEXT NOT NULL DEFAULT 'en',
  created_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS en_word_categories (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL UNIQUE,
  enabled     INTEGER DEFAULT 1, -- 只有启用的分类才会在前台分类背诵里出现
  created_at  TEXT DEFAULT (datetime('now'))
);

-- en_words.scenario 的注册表，结构仿照 en_word_categories，只是多了个 category 父字段
-- （同一个场景名在不同分类下可以重名，所以唯一约束是 category+name 这一对，不是单独 name）
CREATE TABLE IF NOT EXISTS en_word_scenarios (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  category    TEXT NOT NULL,
  name        TEXT NOT NULL,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(category, name)
);

CREATE INDEX IF NOT EXISTS idx_en_sentences_mode ON en_sentences(mode);

-- 英语单词/句子的间隔重复进度（跨设备同步用）——之前一直只存在浏览器 localStorage 里，
-- 换设备/换浏览器就是全新记录，这两张表让进度真正跟着账号走
CREATE TABLE IF NOT EXISTS en_word_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  word_id     INTEGER NOT NULL,
  streak      INTEGER DEFAULT 0,
  wrong_count INTEGER DEFAULT 0,
  stage       INTEGER DEFAULT 0,
  due_at      INTEGER DEFAULT 0,   -- 毫秒时间戳，跟前端 Date.now() 直接对应
  mastered    INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0, -- 客户端写入时的毫秒时间戳，多设备合并时"谁更新"就用它判断
  first_seen_at INTEGER DEFAULT 0, -- 这条记录第一次产生的毫秒时间戳，只在创建时写一次、之后不变；
                                    -- 前端用它区分"今天新学"和"复习"，算每日新词/复习额度
  stability   REAL DEFAULT 0,   -- FSRS 算法状态：记忆稳定性
  difficulty  REAL DEFAULT 0,   -- FSRS 算法状态：卡片难度
  reps        INTEGER DEFAULT 0, -- FSRS 算法状态：复习次数
  fsrs_state  INTEGER DEFAULT 0, -- FSRS 算法状态：New/Learning/Review/Relearning
  last_review INTEGER DEFAULT 0, -- FSRS 算法状态：上次复习的毫秒时间戳
  day_start_at INTEGER NOT NULL DEFAULT 0,      -- 见 migrations/0047
  day_start_stability REAL NOT NULL DEFAULT 0,
  last_practiced_at INTEGER NOT NULL DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, word_id)
);
CREATE INDEX IF NOT EXISTS idx_en_word_progress_user ON en_word_progress(user_id);

CREATE TABLE IF NOT EXISTS en_dict_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  sentence_id INTEGER NOT NULL,
  streak      INTEGER DEFAULT 0,
  wrong_count INTEGER DEFAULT 0,
  stage       INTEGER DEFAULT 0,
  due_at      INTEGER DEFAULT 0,
  mastered    INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at INTEGER DEFAULT 0,
  stability   REAL DEFAULT 0,
  difficulty  REAL DEFAULT 0,
  reps        INTEGER DEFAULT 0,
  fsrs_state  INTEGER DEFAULT 0,
  last_review INTEGER DEFAULT 0,
  day_start_at INTEGER NOT NULL DEFAULT 0,      -- 当天第一次作答时间（见 migrations/0046）
  day_start_stability REAL NOT NULL DEFAULT 0,  -- 当天第一次作答前的稳定性，判断"今天才升进快掌握"
  last_practiced_at INTEGER NOT NULL DEFAULT 0, -- 最近一次摸过（含提前练答对），跨设备算"今天练过"
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, sentence_id)
);

-- 英语语法练习：160个语法点(G001-G160)，源自PDF课件的规则讲解+例句，不导入现成练习题——
-- 题目全部由AI生成（见 en_grammar_questions），因为没有原题打底，审核队列的 status 字段
-- 就是题库质量的唯一关卡
CREATE TABLE IF NOT EXISTS en_grammar_points (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  code          TEXT NOT NULL,          -- G001-G160
  title         TEXT NOT NULL,
  level         TEXT NOT NULL,          -- 零基础/初级/中级/高级
  chapter       TEXT,                   -- 章节分组，比如"初级 · 第4组"，前端按它折叠展示
  sort_order    INTEGER NOT NULL DEFAULT 0,
  rule_text     TEXT,                   -- 规则讲解，喂给AI出题当上下文，也给前端当"速记卡"展示
  examples      TEXT,                   -- JSON数组: ["She has lived here since 2019.", ...]
  source_file   TEXT,
  source_page   INTEGER,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now'))
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_en_grammar_points_code ON en_grammar_points(code);
CREATE INDEX IF NOT EXISTS idx_en_grammar_points_level ON en_grammar_points(level);

-- AI生成的练习题，status 默认 pending——只有 approved 的题才会发给学员练习；
-- quality_flag 是AI自检或人工驳回时给的提示文本（比如"干扰项区分度低"），不是必填
CREATE TABLE IF NOT EXISTS en_grammar_questions (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  grammar_id    INTEGER NOT NULL,
  type          TEXT NOT NULL,          -- choice(选择) / fill(填空) / judge(判断对错) / correct(改错)
  stem          TEXT NOT NULL,
  options       TEXT,                   -- JSON数组，choice类型专用，其他类型为 NULL
  answer        TEXT NOT NULL,
  explanation   TEXT,
  status        TEXT NOT NULL DEFAULT 'pending',  -- pending / approved / rejected
  quality_flag  TEXT,
  reviewed_by   INTEGER,
  reviewed_at   TEXT,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_en_grammar_questions_grammar ON en_grammar_questions(grammar_id);
CREATE INDEX IF NOT EXISTS idx_en_grammar_questions_status ON en_grammar_questions(status);

-- 跟 en_dict_progress 同一套间隔重复字段（跨设备走账号同步）。这里是按"语法点"记忆状态，
-- 不是按单条题目——同一个语法点下 approved 的题可能有好几道，复习时随机换题，练的是
-- 这个语法点本身熟不熟，不是背下某一道题的答案
CREATE TABLE IF NOT EXISTS en_grammar_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  grammar_id  INTEGER NOT NULL,
  due_at      INTEGER DEFAULT 0,
  mastered    INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at INTEGER DEFAULT 0,
  stability   REAL DEFAULT 0,
  difficulty  REAL DEFAULT 0,
  reps        INTEGER DEFAULT 0,
  fsrs_state  INTEGER DEFAULT 0,
  last_review INTEGER DEFAULT 0,
  day_start_at INTEGER NOT NULL DEFAULT 0,      -- 见 migrations/0047
  day_start_stability REAL NOT NULL DEFAULT 0,
  last_practiced_at INTEGER NOT NULL DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, grammar_id)
);
CREATE INDEX IF NOT EXISTS idx_en_grammar_progress_user ON en_grammar_progress(user_id);

-- 美文听写（文章逐句盲填）的进度——跟上面 en_dict_progress 的间隔重复语义不一样，这里只是
-- 平面记录"这篇文章第几句听写对/错/看过原文"，不需要 streak/due_at 那一整套
CREATE TABLE IF NOT EXISTS en_article_dict_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  article_id  INTEGER NOT NULL,
  sent_idx    INTEGER NOT NULL,   -- 对应 lrc_data 数组下标，从0开始
  status      TEXT NOT NULL,      -- 'correct' | 'wrong' | 'viewed'（查看原文，不计入对错）
  hint_words  INTEGER DEFAULT 0,  -- 这句用了几次"提示"，可选字段，先加上，暂时不用也没关系
  client_updated_at INTEGER DEFAULT 0,  -- 客户端毫秒时间戳，多设备合并时用
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, article_id, sent_idx)
);
CREATE INDEX IF NOT EXISTS idx_en_article_dict_progress_user ON en_article_dict_progress(user_id, article_id);
CREATE INDEX IF NOT EXISTS idx_en_dict_progress_user ON en_dict_progress(user_id);

-- 口语评分进度：同一套间隔重复字段，"答对"判定用分数是否过及格线（见后端 speak-progress 路由），
-- 额外存 best_score——用来在英语中心首页算"口语均分"，跟"答没答对"这个二元信号是两回事
CREATE TABLE IF NOT EXISTS en_speak_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  sentence_id INTEGER NOT NULL,
  streak      INTEGER DEFAULT 0,
  wrong_count INTEGER DEFAULT 0,
  stage       INTEGER DEFAULT 0,
  due_at      INTEGER DEFAULT 0,
  mastered    INTEGER DEFAULT 0,
  best_score  INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at INTEGER DEFAULT 0,
  stability   REAL DEFAULT 0,
  difficulty  REAL DEFAULT 0,
  reps        INTEGER DEFAULT 0,
  fsrs_state  INTEGER DEFAULT 0,
  last_review INTEGER DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, sentence_id)
);
CREATE INDEX IF NOT EXISTS idx_en_speak_progress_user ON en_speak_progress(user_id);

-- 日语口语进度，结构跟 en_speak_progress 一模一样
CREATE TABLE IF NOT EXISTS jp_speak_progress (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  sentence_id INTEGER NOT NULL,
  streak      INTEGER DEFAULT 0,
  wrong_count INTEGER DEFAULT 0,
  stage       INTEGER DEFAULT 0,
  due_at      INTEGER DEFAULT 0,
  mastered    INTEGER DEFAULT 0,
  best_score  INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at INTEGER DEFAULT 0,
  stability   REAL DEFAULT 0,
  difficulty  REAL DEFAULT 0,
  reps        INTEGER DEFAULT 0,
  fsrs_state  INTEGER DEFAULT 0,
  last_review INTEGER DEFAULT 0,
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, sentence_id)
);
CREATE INDEX IF NOT EXISTS idx_jp_speak_progress_user ON jp_speak_progress(user_id);

CREATE TABLE IF NOT EXISTS en_review_settings (
  user_id         INTEGER PRIMARY KEY,
  new_per_day     INTEGER DEFAULT 20,
  review_per_day  INTEGER DEFAULT 100,
  updated_at      TEXT DEFAULT (datetime('now'))
);

-- 功能模块开关——哪些学习模块（单词听写/词根词缀/听写句子/语法练习/口语评分/美文鉴赏/
-- 美文听写）对学员开放。user_id=0 是"全局默认"这一档的约定值（不用 NULL，SQLite 的
-- UNIQUE 约束认为多个 NULL 互不相等，没法用它保证"每个 module_key 只有一条全局默认"）；
-- 以后如果要针对某个具体学员单独开放/关闭某个模块，往这张表插一条 user_id=该学员id 的
-- 覆盖记录就行，查有效状态时先看有没有这个用户的专属覆盖，没有才退回全局默认，
-- 两边都没有就按"没配置=默认开启"处理，不会因为这张表刚上线就突然把所有人的功能都隐藏掉
CREATE TABLE IF NOT EXISTS module_access (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  module_key  TEXT NOT NULL,
  user_id     INTEGER NOT NULL DEFAULT 0,
  enabled     INTEGER NOT NULL DEFAULT 1,
  label       TEXT,                    -- 后台自定义的显示名，不填就用代码里的默认名
  icon        TEXT,                    -- 后台挑的图标 key（图标库见前台 moduleIcons.js），不填用默认图标
  sort_order  INTEGER,                 -- 同一语种内的显示顺序，不填按代码默认顺序
  updated_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(module_key, user_id)
);
CREATE TABLE IF NOT EXISTS grammar_points (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  level         TEXT NOT NULL DEFAULT 'N4',
  unit          INTEGER NOT NULL,
  sort_order    INTEGER NOT NULL DEFAULT 0,
  pattern       TEXT NOT NULL,
  gloss         TEXT NOT NULL,
  setsuzoku     TEXT,
  example       TEXT,
  example_cn    TEXT,
  has_audio     INTEGER NOT NULL DEFAULT 0,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_grammar_level ON grammar_points(level);
CREATE UNIQUE INDEX IF NOT EXISTS idx_grammar_pattern_unique ON grammar_points(pattern, gloss);

CREATE TABLE IF NOT EXISTS jp_sentences (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  sentence    TEXT NOT NULL,
  reading     TEXT,
  meaning_cn  TEXT,
  difficulty  TEXT,
  category    TEXT,
  mode        TEXT NOT NULL DEFAULT 'speak',
  has_audio   INTEGER NOT NULL DEFAULT 0,
  frequency   TEXT,   -- AI 预测的日常使用频率：高/中/低，新增句子时自动生成
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_jp_sentences_mode ON jp_sentences(mode);

-- 菜单：挂在"日语内容"目录下，跟"单词"平级
INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '语法', 'menu', 'grammar', 'grammar', 'content:read', 2 FROM menus WHERE name = '日语内容' AND type = 'catalog';

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '口语', 'menu', 'speak', 'jspeak', 'content:read', 3 FROM menus WHERE name = '日语内容' AND type = 'catalog';

-- 谁已经能看见别的 content:read 菜单（比如单词），就自动把这些新菜单也加进去
INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'grammar')
FROM role_menus rm
JOIN menus m ON m.id = rm.menu_id
WHERE m.permission_key = 'content:read' AND m.path != 'grammar';

INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'jspeak')
FROM role_menus rm
JOIN menus m ON m.id = rm.menu_id
WHERE m.permission_key = 'content:read' AND m.path != 'jspeak';

INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'en-grammar')
FROM role_menus rm
JOIN menus m ON m.id = rm.menu_id
WHERE m.permission_key = 'content:read' AND m.path != 'en-grammar';

INSERT INTO grammar_points (unit, sort_order, pattern, gloss, setsuzoku, example, example_cn) VALUES
(1, 1, '～ができる／～ことができる', '能够…、可以…', 'N＋ができる ／ V辞書形＋ことができる', '私は日本語を話す【ことができます】。', '我会说日语。'),
(1, 2, '～る／られる（可能形）', '可能形：能…', 'V可能形（書く→書ける、食べる→食べられる、する→できる、来る→来られる）', 'キムさんは日本語の新聞が【読めます】か。', '小金能读日语报纸吗？'),
(1, 3, '～ようになる', '变得能…了、开始…了（变化的结果）', 'V可能形／V辞書形＋ようになる', '毎日練習して、50メートル泳げる【ようになりました】。', '每天练习，变得能游50米了。'),
(1, 4, '～つもり', '打算…（说话前已有的计划）', 'V辞書形／Vない形＋つもりだ', '来年、日本へ留学する【つもり】です。', '我打算明年去日本留学。'),
(1, 5, '～う／よう（意志形）', '意志形：想…吧、…吧', 'V意志形（行く→行こう、食べる→食べよう、する→しよう）', '明日から早く【起きよう】。', '从明天开始早点起吧。'),
(1, 6, '意志形＋と思う', '我想要…（当下的打算，比つもり随意）', 'V意志形＋と思う', '週末は映画を【見ようと思います】。', '周末我想去看电影。'),
(1, 7, '～かた', '…的方法', 'Vます形＋かた', 'この漢字の【読み方】を教えてください。', '请教我这个汉字的读法。'),
(1, 8, '～とか', '…啦…啦（列举其中几个例子）', 'N／V辞書形＋とか', '休みの日は本を読む【とか】音楽を聞く【とか】します。', '休息日就读读书听听音乐什么的。'),
(1, 9, '～の／こと（名詞化）', '把动词/句子变成名词', '普通形＋の／こと', '私は歌を歌う【の】が好きです。', '我喜欢唱歌。'),
(2, 10, '～ため（に）', '为了…（目的）', 'V辞書形＋ために ／ N＋のために', '車を買う【ために】お金をためています。', '为了买车在存钱。'),
(2, 11, '～たことがある', '曾经…过（经验）', 'Vた形＋ことがある', '富士山に登った【ことがあります】。', '我登过富士山。'),
(2, 12, '比較の表現', '比较：A比B…／不如…', 'AはBより～ ／ AはBほど～ない ／ ～のほうが～', '東京は大阪【より】人が多いです。', '东京比大阪人多。'),
(2, 13, '～は…が＋形容詞／状態動詞', '大主语＋小主语的描述句', 'Nは Nが＋形容詞／わかる・できる等', '象は鼻【が】長いです。', '大象鼻子长。'),
(2, 14, '～にする', '（我）决定要…（从选项中选）', 'N＋にする', '飲み物はコーヒー【にします】。', '饮料我要咖啡。'),
(2, 15, '～だろう／（～だろう）と思う', '大概…吧（推测）', '普通形＋だろう（な形容詞・名詞は語幹）', '明日は雨が降る【だろうと思います】。', '我想明天大概会下雨。'),
(2, 16, '～と言う／聞く／書く など', '引用：说…、听说…', '普通形＋と言う／聞く／書く', '田中さんは明日来る【と言いました】。', '田中说他明天来。'),
(2, 17, '～ほうがいい', '最好…（建议）', 'Vた形＋ほうがいい ／ Vない形＋ほうがいい', '早く寝た【ほうがいい】ですよ。', '你最好早点睡。'),
(2, 18, '疑問詞＋でも', '无论…都（全面肯定）', '何／誰／どこ／いつ＋でも', '私は何【でも】食べられます。', '我什么都能吃。'),
(3, 19, '～かどうか', '是否…（无疑问词的嵌入疑问）', '普通形＋かどうか（な形容詞・名詞は語幹）', '彼が来る【かどうか】わかりません。', '不知道他来不来。'),
(3, 20, '～か（疑問詞疑問文の埋め込み）', '…什么/谁/哪里（有疑问词的嵌入疑问）', '疑問詞…普通形＋か', '誰が来る【か】知っていますか。', '你知道谁会来吗？'),
(3, 21, '～そうだ（伝聞）', '听说…（转述别人的话）', '普通形＋そうだ', '天気予報によると、明日は雪が降る【そうです】。', '据天气预报说明天要下雪。'),
(3, 22, '～ので', '因为…（客观、柔和的理由）', '普通形＋ので（な形容詞・名詞は「な」＋ので）', '頭が痛い【ので】、早く帰ります。', '因为头疼，我早点回去。'),
(3, 23, '～のに', '明明…却…（意外、不满）', '普通形＋のに（な形容詞・名詞は「な」＋のに）', '薬を飲んだ【のに】、熱が下がりません。', '明明吃了药，烧却没退。'),
(3, 24, '～てしまう', '做完了／不小心…了（遗憾）', 'Vて形＋しまう', '財布を落として【しまいました】。', '把钱包弄丢了。'),
(3, 25, '～てみる', '试着做…', 'Vて形＋みる', '新しい店で食べて【みます】。', '去新开的店试着吃吃看。'),
(3, 26, '～やすい／にくい', '容易…／难以…', 'Vます形＋やすい／にくい', 'この本は字が大きくて読み【やすい】です。', '这本书字大，好读。'),
(3, 27, '～がする', '（感官上）感觉到…（味道・声音・气味）', 'N（音・におい・味・感じ）＋がする', '台所からいいにおい【がします】。', '厨房飘来香味。'),
(4, 28, '～（よ）うか／ましょうか', '要不要我…？／…吧？（提议、帮忙）', 'V意志形＋か ／ Vます形＋ましょうか', '重そうですね。荷物を【持ちましょうか】。', '看着挺重，我帮你拿行李吧？'),
(4, 29, '～てはいけない', '不可以…（禁止）', 'Vて形＋はいけない', 'ここでたばこを吸って【はいけません】。', '这里不可以抽烟。'),
(4, 30, '～なければならない／なくてはいけない', '必须…（义务）', 'Vない形の「ない」→なければならない', '明日までに出さ【なければなりません】。', '必须在明天之前交。'),
(4, 31, '～てもいい／～なくてもいい', '可以…／不必…', 'Vて形＋もいい ／ Vない形＋なくてもいい', 'ここに座って【もいい】ですか。', '我可以坐这里吗？'),
(4, 32, '命令の表現', '命令形／なさい／～な（禁止）', 'V命令形（行け）／Vます形＋なさい／V辞書形＋な', '早く【しなさい】。', '快点做。'),
(4, 33, '～こと／ということ', '…这件事（名词化、定义）', '普通形＋こと／ということ', '日本語を勉強する【こと】は楽しいです。', '学日语这件事很快乐。'),
(4, 34, 'あげる／もらう／くれる', '给出去／得到／别人给我', 'AはBに～をあげる／もらう／くれる', '私は友だちに本を【あげました】。', '我送了朋友一本书。'),
(4, 35, 'さしあげる／やる／いただく／くださる', '授受动词的敬语・自谦形', '目上にはさしあげる・いただく、目下・動植物にはやる', '先生に花を【さしあげました】。', '我献给老师一束花。'),
(5, 36, '～そうだ（様態）', '看起来…（外观判断）', 'Vます形／形容詞語幹＋そうだ（いい→よさそう）', 'このケーキはおいし【そうです】。', '这蛋糕看起来很好吃。'),
(5, 37, '～ため（に）', '因为…（原因、书面）', '普通形＋ため ／ N＋のため', '病気の【ため】、会社を休みました。', '因为生病向公司请假了。'),
(5, 38, '～すぎる', '太过…（过度、负面）', 'Vます形／形容詞語幹＋すぎる', '昨日は飲み【すぎました】。', '昨天喝太多了。'),
(5, 39, '～ておく', '事先做好…／保持原样', 'Vて形＋おく（口语：～とく）', '明日の会議の資料を準備して【おきます】。', '先把明天开会的资料准备好。'),
(5, 40, '（～も）…し、～も', '又…又…（并列理由）', '普通形＋し', 'この店は安い【し】、おいしいです。', '这家店又便宜又好吃。'),
(5, 41, '～でも（例示・勧誘）', '…之类的（委婉举例、邀约）', 'N＋でも', 'お茶【でも】飲みませんか。', '要不要喝个茶什么的？'),
(5, 42, '～のようだ', '好像…一样（比喻）', 'N＋のようだ／のような＋N／のように＋V', '彼はまるで子ども【のようだ】。', '他简直像个小孩。'),
(5, 43, '～ことが（も）ある', '有时会…（偶尔发生）', 'V辞書形／Vない形＋ことがある', 'たまに朝ごはんを食べない【ことがあります】。', '偶尔会不吃早饭。'),
(5, 44, '～のだ／～んです', '（说明・强调理由、背景）', '普通形＋のだ（な形容詞・名詞は「な」＋のだ）', '頭が痛い【んです】。だから帰ります。', '（因为）我头疼，所以要回去。'),
(5, 45, '～も（強調）', '竟然…、多达…（数量之多）', '数量詞＋も', '昨日は10時間【も】寝ました。', '昨天竟然睡了10个小时。'),
(6, 46, '～ようだ', '好像…（根据自身感觉判断）', '普通形＋ようだ（な形容詞は「な」、名詞は「の」）', '山田さんは風邪をひいた【ようです】。', '山田好像感冒了。'),
(6, 47, '～らしい', '好像…（根据外部信息判断）', '普通形＋らしい（な形容詞・名詞は語幹）', '田中さんは来ない【らしい】です。', '听说田中好像不来。'),
(6, 48, '～かもしれない', '也许…（可能性低）', '普通形＋かもしれない（な形容詞・名詞は語幹）', '明日は雨が降る【かもしれません】。', '明天也许会下雨。'),
(6, 49, '～ところだ', '正要／正在／刚刚…', 'V辞書形＋／Vている＋／Vた形＋ところだ', '今から出かける【ところ】です。', '我正要出门。'),
(6, 50, '～ばかり', '净是…／刚…（数量或状态偏多）', 'N＋ばかり ／ Vて形＋ばかりいる', '弟はゲーム【ばかり】しています。', '弟弟净是在打游戏。'),
(6, 51, '～がる／たがる', '（第三者）显得想…、表现出…', '形容詞語幹＋がる ／ Vたい→たがる', '子どもが外へ【行きたがって】います。', '孩子想去外面。'),
(6, 52, '～だす／はじめる／おわる／つづける', '开始／结束／持续（复合动词）', 'Vます形＋だす・はじめる・おわる・つづける', '急に雨が降り【だしました】。', '突然下起雨来了。'),
(6, 53, '～でも（極端な例）', '就连…也…（举极端例子）', 'N＋でも', 'そんなことは子ども【でも】わかります。', '那种事连小孩都懂。'),
(6, 54, '～の（名詞の代用）', '代替名词的の', '普通形＋の', '私【の】は赤いのです。', '我的是红的那个。'),
(6, 55, '～かな（あ）', '…吧？（自言自语的疑问、期待）', '普通形＋かな（な形容詞・名詞は語幹）', '明日は晴れる【かなあ】。', '明天会晴吗……'),
(7, 56, '～と', '一…就…（必然、自然的结果）', 'V辞書形／Vない形＋と', '春になる【と】、桜が咲きます。', '一到春天樱花就开。'),
(7, 57, '～たら', '如果…／…之后（最通用的条件）', 'Vた形＋ら', '雨が降っ【たら】、行きません。', '如果下雨就不去。'),
(7, 58, '～ば（仮定形）', '如果…（一般条件、假设）', 'V仮定形（行く→行けば）／形容詞：安ければ', '安けれ【ば】買います。', '便宜的话我就买。'),
(7, 59, '～なら', '如果是…的话（承接对方话题）', '普通形＋なら（な形容詞・名詞は語幹）', '日本へ行く【なら】、京都がいいですよ。', '要去日本的话，京都不错哦。'),
(7, 60, '疑問詞＋～たら／ば＋いいですか', '该怎么…才好呢？（请教）', '疑問詞…＋たら／ば＋いいですか', 'この場合、どうすれ【ば】いいですか。', '这种情况该怎么办才好？'),
(7, 61, '～と／たら／ば＋いい', '…就好了（愿望）', 'V辞書形＋と／たら／ば＋いい', '早く春が来る【といい】ですね。', '春天早点来就好了。'),
(7, 62, '～と／たら／ば＋いいです（助言）', '…的话会比较好（给建议）', 'V条件形＋いいです（よ）', '一度医者に行っ【たらいい】ですよ。', '你去看一次医生比较好哦。'),
(7, 63, '～ても／でも', '即使…也…（逆接条件）', 'Vて形＋も ／ 形容詞：安くても ／ N：雨でも', '雨が降っ【ても】行きます。', '即使下雨我也去。'),
(7, 64, 'こんな／そんな／あんな＋名詞', '这样的／那样的＋名词', 'こんな・そんな・あんな＋N', '【そんな】ことは知りません。', '那种事我不知道。'),
(7, 65, 'こう／そう／ああ＋動詞', '这样／那样地（做）', 'こう・そう・ああ＋V', '【こう】してください。', '请这样做。'),
(8, 66, '～てあげる／もらう／くれる', '为别人做／请别人做／别人为我做', 'Vて形＋あげる・もらう・くれる', '友だちに日本語を教えて【あげました】。', '我教了朋友日语。'),
(8, 67, '～てさしあげる／やる／いただく／くださる', '行为授受的敬语・自谦形', 'Vて形＋さしあげる・やる・いただく・くださる', '先生に推薦状を書いて【いただきました】。', '请老师帮我写了推荐信。'),
(8, 68, '～ことにする', '（我自己）决定…', 'V辞書形／Vない形＋ことにする', '毎朝走る【ことにしました】。', '我决定每天早上跑步。'),
(8, 69, '～ことになる', '（被安排）决定…了', 'V辞書形／Vない形＋ことになる', '来月大阪へ転勤する【ことになりました】。', '（公司决定）我下个月调去大阪。'),
(8, 70, '～（よ）うとする', '正要…／试图…', 'V意志形＋とする', '出かけ【ようとした】とき、電話が鳴りました。', '正要出门时电话响了。'),
(8, 71, '～ようにする', '努力做到…（持续的意志）', 'V辞書形／Vない形＋ようにする', '毎日野菜を食べる【ようにして】います。', '我尽量每天吃蔬菜。'),
(8, 72, '～てくる／～ていく', '（变化）越来越…／（动作）去做…', 'Vて形＋くる／いく', 'だんだん寒くなって【きました】。', '天渐渐冷起来了。'),
(9, 73, '受身', '被动：被…', 'V受身形（書く→書かれる、見る→見られる、する→される）', '先生に【ほめられました】。', '被老师表扬了。'),
(9, 74, '使役', '使役：让…、叫…', 'V使役形（行く→行かせる、食べる→食べさせる）', '部長は私に残業【させました】。', '部长让我加了班。'),
(9, 75, '使役受身', '被迫…（被逼着做）', 'V使役受身形（飲む→飲まされる、食べる→食べさせられる）', '母に野菜を【食べさせられました】。', '被妈妈逼着吃了蔬菜。'),
(9, 76, '～（さ）せてください', '请让我…', 'V使役形のて形＋ください', '私に【やらせてください】。', '请让我来做。'),
(9, 77, '～まで', '到…为止（持续到那个时点）', 'V辞書形／N＋まで', '雨がやむ【まで】待ちます。', '等到雨停为止。'),
(9, 78, '～までに', '在…之前（期限，一次性动作）', 'V辞書形／N＋までに', '5時【までに】帰ってください。', '请在5点前回来。'),
(9, 79, '～あいだ（は）', '在…期间一直（持续动作）', 'Vている／N＋の＋あいだ', '母が寝ている【あいだ】、静かにしていました。', '妈妈睡觉期间我一直很安静。'),
(9, 80, '～あいだに', '趁…期间（其中某个时点做了）', 'Vている／N＋の＋あいだに', '母が寝ている【あいだに】、出かけました。', '趁妈妈睡着的时候出门了。'),
(9, 81, '～ように（と）言う／伝える／注意する', '转达要求：叫（某人）…', 'V辞書形／Vない形＋ように＋言う等', '田中さんに早く来る【ように】言ってください。', '请转告田中早点来。'),
(9, 82, '～さ', '形容词名词化：…度', '形容詞語幹＋さ（高い→高さ、便利→便利さ）', 'この山の【高さ】は3000メートルです。', '这座山的高度是3000米。'),
(10, 83, '尊敬表現', '尊敬语：抬高对方', 'お＋Vます形＋になる ／ V受身形 ／ 特殊形（いらっしゃる等）', '先生はもう【お帰りになりました】。', '老师已经回去了。'),
(10, 84, '謙譲表現', '谦让语：压低自己', 'お＋Vます形＋する ／ 特殊形（申す・伺う等）', '荷物は私が【お持ちします】。', '行李我来拿。'),
(10, 85, 'そのほかのていねいな言い方', 'ございます・でございます等郑重语', 'です→でございます、あります→ございます', '受付は2階【でございます】。', '接待处在二楼。'),
(10, 86, '～まま', '保持…的状态（就那样）', 'Vた形／Vない形／N＋の／この＋まま', '電気をつけた【まま】寝てしまいました。', '开着灯就睡着了。'),
(10, 87, '～ずに', '不…（而做别的事，书面）', 'Vない形の「ない」→ずに（する→せずに）', '朝ごはんを食べ【ずに】出かけました。', '没吃早饭就出门了。'),
(10, 88, '～はず', '按理应该…（有根据的推断）', '普通形＋はず（な形容詞は「な」、名詞は「の」）', '彼はもう着いている【はず】です。', '他应该已经到了。'),
(10, 89, '～たばかり', '刚刚…（时间上感觉很近）', 'Vた形＋ばかり', '日本に来た【ばかり】です。', '我刚来日本。'),
(10, 90, '～ちゃ／ちゃう（縮約形）', '口语缩约：てしまう→ちゃう 等', 'てしまう→ちゃう、でしまう→じゃう、ては→ちゃ', 'ケーキを全部【食べちゃいました】。', '把蛋糕全吃光了。');

-- 语法练习进度：跟 en_word_progress 是同一套间隔重复字段（跨设备走账号同步），
-- 多出来的 step 是"看/听/写"三步学习的完成度（0-3），跟 SRS 到期与否是两回事——
-- 一条语法哪怕已经到期该复习了，也得先走完这三步才算"学过"，之后才进正式复习轮转
CREATE TABLE IF NOT EXISTS grammar_progress (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id           INTEGER NOT NULL,
  grammar_id        INTEGER NOT NULL,
  step              INTEGER DEFAULT 0,
  streak            INTEGER DEFAULT 0,
  wrong_count       INTEGER DEFAULT 0,
  stage             INTEGER DEFAULT 0,
  due_at            INTEGER DEFAULT 0,
  mastered          INTEGER DEFAULT 0,
  client_updated_at INTEGER DEFAULT 0,
  first_seen_at     INTEGER DEFAULT 0,
  stability         REAL DEFAULT 0,
  difficulty        REAL DEFAULT 0,
  reps              INTEGER DEFAULT 0,
  fsrs_state        INTEGER DEFAULT 0,
  last_review       INTEGER DEFAULT 0,
  updated_at        TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, grammar_id)
);
CREATE INDEX IF NOT EXISTS idx_grammar_progress_user ON grammar_progress(user_id);

-- 例句本：写语法练习"写"这一步时，AI 批改通过的句子存一份下来，供"复习"环节
-- 随机抽出来考自己——跟 grammar_points.example 是两回事，这是用户自己写的真实句子
CREATE TABLE IF NOT EXISTS grammar_sentences (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  grammar_id  INTEGER NOT NULL,
  jp          TEXT NOT NULL,
  cn          TEXT,
  created_at  TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_grammar_sentences_user_grammar ON grammar_sentences(user_id, grammar_id);

-- 日语口语练习句子：60 条原创例句，从初级到高级三档难度（简单/中等/困难）×
-- 四个场景分类（Daily Life/Business/Travel/Academic）各 5 条，供"口语（日语）"CMS 页面使用
INSERT INTO jp_sentences (sentence, reading, meaning_cn, difficulty, category, mode, has_audio) VALUES
('毎朝七時に起きます。', 'まいあさしちじにおきます。', '我每天早上七点起床。', '简单', 'Daily Life', 'speak', 0),
('すみません、塩を取ってください。', 'すみません、しおをとってください。', '不好意思，请把盐递给我。', '简单', 'Daily Life', 'speak', 0),
('雨が降っているから、傘を持って行って。', 'あめがふっているから、かさをもっていって。', '在下雨，带把伞去吧。', '简单', 'Daily Life', 'speak', 0),
('今週末は洗濯をしなければなりません。', 'こんしゅうまつはせんたくをしなければなりません。', '这周末必须洗衣服。', '简单', 'Daily Life', 'speak', 0),
('映画の前にコーヒーを飲みましょう。', 'えいがのまえにコーヒーをのみましょう。', '看电影前喝杯咖啡吧。', '简单', 'Daily Life', 'speak', 0),
('前からクローゼットを片付けようと思っているのに、つい後回しにしてしまう。', 'まえからクローゼットをかたづけようとおもっているのに、ついあとまわしにしてしまう。', '我早就想收拾衣柜了，但总是一拖再拖。', '中等', 'Daily Life', 'speak', 0),
('旅行中、隣の人が植木に水をやってくれた。', 'りょこうちゅう、となりのひとがうえきにみずをやってくれた。', '旅行期间，邻居帮我浇了花。', '中等', 'Daily Life', 'speak', 0),
('店が閉まる前に、買い物に行ったほうがいいと思う。', 'みせがしまるまえに、かいものにいったほうがいいとおもう。', '我觉得应该在商店关门前去买东西。', '中等', 'Daily Life', 'speak', 0),
('今日の午後、天気がこんなに急に変わるとは思わなかった。', 'きょうのごご、てんきがこんなにきゅうにかわるとはおもわなかった。', '没想到今天下午天气会变得这么快。', '中等', 'Daily Life', 'speak', 0),
('彼女は甘いものを控えようとしているが、思ったより難しいらしい。', 'かのじょはあまいものをひかえようとしているが、おもったよりむずかしいらしい。', '她想少吃甜食，但好像比想的要难。', '中等', 'Daily Life', 'speak', 0),
('外で食べるより家で食べたほうが、体にいいし安上がりだと思う。', 'そとでたべるよりいえでたべたほうが、からだにいいしやすあがりだとおもう。', '我觉得在家吃比出去吃更健康也更省钱。', '困难', 'Daily Life', 'speak', 0),
('考えれば考えるほど、今日は家にいたほうがいい気がしてきた。', 'かんがえればかんがえるほど、きょうはいえにいたほうがいいきがしてきた。', '越想越觉得今天还是待在家里比较好。', '困难', 'Daily Life', 'speak', 0),
('雨が降るとわかっていたら、傘を持ってきたのに。', 'あめがふるとわかっていたら、かさをもってきたのに。', '要是知道会下雨，我就带伞了。', '困难', 'Daily Life', 'speak', 0),
('朝は苦手だったが、最近は早起きが意外と楽しく感じられる。', 'あさはにがてだったが、さいきんははやおきがいがいとたのしくかんじられる。', '我以前不擅长早起，但最近觉得早起意外地挺开心的。', '困难', 'Daily Life', 'speak', 0),
('疲れていたけれど、それでも走りに行くことにした。', 'つかれていたけれど、それでもはしりにいくことにした。', '虽然很累，但我还是决定去跑步了。', '困难', 'Daily Life', 'speak', 0),
('金曜日までに報告書を送ってください。', 'きんようびまでにほうこくしょをおくってください。', '请在周五之前把报告发给我。', '简单', 'Business', 'speak', 0),
('明日十時に会議があります。', 'あしたじゅうじにかいぎがあります。', '明天十点有个会议。', '简单', 'Business', 'speak', 0),
('電話会議を来週に変更できますか。', 'でんわかいぎをらいしゅうにへんこうできますか。', '我们能把电话会议改到下周吗？', '简单', 'Business', 'speak', 0),
('お客様は新しい提案に同意しました。', 'おきゃくさまはあたらしいていあんにどういしました。', '客户同意了新的提案。', '简单', 'Business', 'speak', 0),
('決める前に予算を確認しましょう。', 'きめるまえによさんをかくにんしましょう。', '我们先确认一下预算再做决定。', '简单', 'Business', 'speak', 0),
('今四半期が終わる前に契約をまとめる必要がある。', 'こんしはんきがおわるまえにけいやくをまとめるひつようがある。', '我们需要在本季度结束前把合同定下来。', '中等', 'Business', 'speak', 0),
('マーケティングチームは予定通りキャンペーンを始めるために残業している。', 'マーケティングチームはよていどおりキャンペーンをはじめるためにざんぎょうしている。', '市场团队为了按计划推出活动一直在加班。', '中等', 'Business', 'speak', 0),
('数字をもう一度説明してもらえますか。正しく理解しているか確認したいので。', 'すうじをもういちどせつめいしてもらえますか。ただしくりかいしているかかくにんしたいので。', '你能再讲一遍这些数字吗？我想确认自己理解得对不对。', '中等', 'Business', 'speak', 0),
('先月売上が少し落ちたが、すぐに回復すると思う。', 'せんげつうりあげがすこしおちたが、すぐにかいふくするとおもう。', '上个月销售额有点下降，但我觉得会很快恢复。', '中等', 'Business', 'speak', 0),
('チームが提案を確認したら、フォローアップの会議を設定しましょう。', 'チームがていあんをかくにんしたら、フォローアップのかいぎをせっていしましょう。', '等团队确认过提案后，我们安排一次后续会议吧。', '中等', 'Business', 'speak', 0),
('もし私があなたの立場だったら、もっとデータが揃うまで待つと思う。', 'もしわたしがあなたのたちばだったら、もっとデータがそろうまでまつとおもう。', '如果我是你，我会等数据更充分再决定。', '困难', 'Business', 'speak', 0),
('私が見る限り、コストを削るか値上げするかの二つしかないと思う。', 'わたしがみるかぎり、コストをけずるかねあげするかのふたつしかないとおもう。', '依我看，我们基本上只有削减成本或涨价这两个选择。', '困难', 'Business', 'speak', 0),
('私の知る限りでは、この件はまだ決まっていないはずだ。', 'わたしのしるかぎりでは、このけんはまだきまっていないはずだ。', '据我所知，这件事应该还没定下来。', '困难', 'Business', 'speak', 0),
('売上が落ちた理由ははっきりしないが、いくつか考えられる原因はある。', 'うりあげがおちたりゆうははっきりしないが、いくつかかんがえられるげんいんはある。', '销售下滑的原因还不太清楚，但有几个可能的原因。', '困难', 'Business', 'speak', 0),
('状況が変わったことを考えると、やり方を見直したほうがいいかもしれない。', 'じょうきょうがかわったことをかんがえると、やりかたをみなおしたほうがいいかもしれない。', '考虑到情况已经变化，或许该重新考虑一下我们的做法。', '困难', 'Business', 'speak', 0),
('一番近い駅はどこですか。', 'いちばんちかいえきはどこですか。', '最近的车站在哪里？', '简单', 'Travel', 'speak', 0),
('二泊で部屋を予約したいです。', 'にはくでへやをよやくしたいです。', '我想订一间两晚的房间。', '简单', 'Travel', 'speak', 0),
('空港までタクシーでいくらぐらいかかりますか。', 'くうこうまでタクシーでいくらぐらいかかりますか。', '到机场坐出租车大概多少钱？', '简单', 'Travel', 'speak', 0),
('すみません、写真を撮っていただけますか。', 'すみません、しゃしんをとっていただけますか。', '不好意思，能帮我们拍张照吗？', '简单', 'Travel', 'speak', 0),
('美術館は何時に開きますか。', 'びじゅつかんはなんじにひらきますか。', '美术馆几点开门？', '简单', 'Travel', 'speak', 0),
('旧市街に行くもっと景色のいい道はないかと思っている。', 'きゅうしがいにいくもっとけしきのいいみちはないかとおもっている。', '我在想有没有一条风景更好的路能去老城区。', '中等', 'Travel', 'speak', 0),
('飛行機が遅れて、結局空港で一晩過ごすことになった。', 'ひこうきがおくれて、けっきょくくうこうでひとばんすごすことになった。', '飞机延误了，我们最后在机场过了一夜。', '中等', 'Travel', 'speak', 0),
('この電車は中央駅に止まるかどうか知っていますか。', 'このでんしゃはちゅうおうえきにとまるかどうかしっていますか。', '你知道这趟电车会不会在中央车站停吗？', '中等', 'Travel', 'speak', 0),
('ガイドツアーはやめて、自分たちで街を回ることにした。', 'ガイドツアーはやめて、じぶんたちでまちをまわることにした。', '我们决定不参加导游团，自己去逛。', '中等', 'Travel', 'speak', 0),
('観光している間は、パスポートを安全な場所に置いておいてください。', 'かんこうしているあいだは、パスポートをあんぜんなばしょにおいておいてください。', '观光的时候，请把护照放在安全的地方。', '中等', 'Travel', 'speak', 0),
('予約しておいたほうがいいと思う。特にハイシーズンは。', 'よやくしておいたほうがいいとおもう。とくにハイシーズンは。', '我觉得最好提前预订，尤其是在旺季。', '困难', 'Travel', 'speak', 0),
('天気のせいで、結局最後の最後に予定を変えることになった。', 'てんきのせいで、けっきょくさいごのさいごによていをかえることになった。', '因为天气原因，我们最后临时改了计划。', '困难', 'Travel', 'speak', 0),
('ちゃんと計画すれば、みんなが思っているほど高くはない。', 'ちゃんとけいかくすれば、みんながおもっているほどたかくはない。', '只要好好规划，其实没有大家想的那么贵。', '困难', 'Travel', 'speak', 0),
('あちこち急いで回るより、もっとゆっくり見て回りたかった。', 'あちこちいそいでまわるより、もっとゆっくりみてまわりたかった。', '比起匆匆忙忙地赶场，我更希望能慢慢逛。', '困难', 'Travel', 'speak', 0),
('前に来た時と比べて、この街はずいぶん混んでいる気がする。', 'まえにきたときとくらべて、このまちはずいぶんこんでいるきがする。', '跟上次来比，这座城市感觉拥挤多了。', '困难', 'Travel', 'speak', 0),
('試験は一章から五章までです。', 'しけんはいっしょうからごしょうまでです。', '考试范围是第一章到第五章。', '简单', 'Academic', 'speak', 0),
('月曜日までにレポートを出さなければなりません。', 'げつようびまでにレポートをださなければなりません。', '我必须在周一之前交报告。', '简单', 'Academic', 'speak', 0),
('その公式をもう一度説明してもらえますか。', 'そのこうしきをもういちどせつめいしてもらえますか。', '你能再讲一遍那个公式吗？', '简单', 'Academic', 'speak', 0),
('今週、先生がグループ課題を出しました。', 'こんしゅう、せんせいがグループかだいをだしました。', '这周老师布置了一个小组作业。', '简单', 'Academic', 'speak', 0),
('図書館は平日夜九時に閉まります。', 'としょかんはへいじつよるくじにしまります。', '图书馆工作日晚上九点关门。', '简单', 'Academic', 'speak', 0),
('先生は二つの理論を比較して、どちらがより説得力があるか説明するように言った。', 'せんせいはふたつのりろんをひかくして、どちらがよりせっとくりょくがあるかせつめいするようにいった。', '老师让我们比较两个理论，说明哪个更有说服力。', '中等', 'Academic', 'speak', 0),
('指導教員に論文の穴を指摘されて、週末はほとんど直すのに使った。', 'しどうきょういんにろんぶんのあなをしてきされて、しゅうまつはほとんどなおすのにつかった。', '导师指出了论文里的漏洞后，我几乎一整个周末都在修改。', '中等', 'Academic', 'speak', 0),
('出典はちゃんと書かないと、盗作だと見なされる可能性がある。', 'しゅってんはちゃんとかかないと、とうさくだとみなされるかのうせいがある。', '如果不好好标注出处，可能会被当成抄袭。', '中等', 'Academic', 'speak', 0),
('結果が仮説とあまり一致しなかったので、考察を書くのが難しかった。', 'けっかがかせつとあまりいっちしなかったので、こうさつをかくのがむずかしかった。', '结果和假设不太吻合，所以讨论部分很难写。', '中等', 'Academic', 'speak', 0),
('クラスの前で研究結果を発表して、質疑応答にも答えなければならない。', 'クラスのまえでけんきゅうけっかをはっぴょうして、しつぎおうとうにもこたえなければならない。', '需要在全班面前展示研究成果，并回答提问。', '中等', 'Academic', 'speak', 0),
('正直、あの研究は交絡変数を十分考慮していないと思うので、結論には少し懐疑的だ。', 'しょうじき、あのけんきゅうはこうらくへんすうをじゅうぶんこうりょしていないとおもうので、けつろんにはすこしかいぎてきだ。', '说实话，我觉得那项研究没有充分考虑混杂变量，所以对结论有点怀疑。', '困难', 'Academic', 'speak', 0),
('あの理論が、最初に提唱された狭い文脈の外でも通用するかどうかは、今でも議論が分かれている。', 'あのりろんが、さいしょにていしょうされたせまいぶんみゃくのそとでもつうようするかどうかは、いまでもぎろんがわかれている。', '那个理论离开最初提出的狭窄背景是否还站得住脚，至今仍有争议。', '困难', 'Academic', 'speak', 0),
('彼女の主張は、経済成長が必ず社会的な流動性の向上につながるという考え方に疑問を投げかけている。', 'かのじょのしゅちょうは、けいざいせいちょうがかならずしゃかいてきなりゅうどうせいのこうじょうにつながるというかんがえかたにぎもんをなげかけている。', '她的论点对经济增长必然带来社会流动性提高这一观点提出了质疑。', '困难', 'Academic', 'speak', 0),
('サンプルの数が少なすぎて、結果を再現できるか委員会は心配していた。', 'サンプルのかずがすくなすぎて、けっかをさいげんできるかいいんかいはしんぱいしていた。', '委员会担心样本量太小，导致结果难以重现。', '困难', 'Academic', 'speak', 0),
('一つの原因のせいにするのは単純すぎる気がする。明らかにいくつもの要因が絡んでいたはずだから。', 'ひとつのげんいんのせいにするのはたんじゅんすぎるきがする。あきらかにいくつものよういんがからんでいたはずだから。', '把这归结为单一原因感觉太简化了，明明有好几个因素在起作用。', '困难', 'Academic', 'speak', 0);

-- 课程词表：老师课文里要背的单词。两层结构——课程（如"王老师 · 口语课"）→ 课（如"第 3 课 Health"）。
-- 跟"分类"(en_words.category) 是两回事：分类是单词本身的唯一归属（一个词只能在一个分类），
-- 课程词表只是"引用"已有单词，同一个词可以同时在某个分类里、也在任意多个课里，不搬动单词本身。
-- 学习进度仍然只按单词算（en_word_progress），课里背熟了，在分类里也算熟。

CREATE TABLE IF NOT EXISTS en_word_courses (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL,
  enabled     INTEGER NOT NULL DEFAULT 1, -- 停用后前台看不到这门课程（单词和进度都不受影响）
  sort_order  INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS en_word_lessons (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  course_id   INTEGER NOT NULL,
  name        TEXT NOT NULL,
  enabled     INTEGER NOT NULL DEFAULT 1,
  sort_order  INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_en_word_lessons_course ON en_word_lessons(course_id);

-- sort_order 保留导入时粘贴的顺序（= 课文里出现的顺序），前台按这个顺序学
CREATE TABLE IF NOT EXISTS en_word_lesson_items (
  lesson_id   INTEGER NOT NULL,
  word_id     INTEGER NOT NULL,
  sort_order  INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now')),
  PRIMARY KEY (lesson_id, word_id)
);
CREATE INDEX IF NOT EXISTS idx_en_word_lesson_items_word ON en_word_lesson_items(word_id);

-- 课程句子：老师课文里的句子，跟课程单词（0048）共用同一套"课程 → 课"。一课里同时有单词和句子。
-- 跟单词一样只"引用"句子：只能从听写句子库（en_sentences, mode = 'listen'）里搜索勾选，
-- 课程里不新建句子；库里没有的先去"听写句子"新增。听写进度、口语进度各算各的，都按句子 id。

-- sort_order 保留课文里的顺序
CREATE TABLE IF NOT EXISTS en_lesson_sentences (
  lesson_id    INTEGER NOT NULL,
  sentence_id  INTEGER NOT NULL,
  sort_order   INTEGER NOT NULL DEFAULT 0,
  created_at   TEXT DEFAULT (datetime('now')),
  PRIMARY KEY (lesson_id, sentence_id)
);
CREATE INDEX IF NOT EXISTS idx_en_lesson_sentences_sentence ON en_lesson_sentences(sentence_id);

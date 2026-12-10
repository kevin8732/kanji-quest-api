-- 通用的"用户偏好/轻量进度"键值表——分类筛选、文章排序、译文开关、已读文章列表、学习语种偏好、
-- JLPT等级偏好这些原来全部只存在浏览器 localStorage 里，换设备/浏览器就都丢了。这些值形状五花八门
-- （字符串/数组/布尔），不值得每个都单独开一张表，统一存成 user_id+key -> 原始字符串（调用方自己
-- JSON.stringify/parse），跟 user_streak 走专门表是同一个"按数据形状选存储方式"的判断，只是这批
-- 数量多、形状杂，用通用键值表更省事
CREATE TABLE IF NOT EXISTS user_prefs (
  user_id     INTEGER NOT NULL,
  pref_key    TEXT NOT NULL,
  pref_value  TEXT,
  updated_at  TEXT DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, pref_key)
);

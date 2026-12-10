-- 学习打卡连续天数——原来 en_streak 只存在英语首页自己的浏览器 localStorage 里，日语首页完全没有，
-- 换个设备/浏览器也从零开始。改成一个用户只有一份、不分语种、后端记账的连续打卡天数，
-- 日语/英语两个首页共用同一个数字，一台设备打卡之后另一台设备也能看到。
CREATE TABLE IF NOT EXISTS user_streak (
  user_id     INTEGER PRIMARY KEY,
  count       INTEGER DEFAULT 0,
  last_date   TEXT DEFAULT '',
  updated_at  TEXT DEFAULT (datetime('now'))
);

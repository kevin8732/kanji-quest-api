-- 把单词的"分类"拆成两层：category（大分类，如"托业"）+ scenario（分类下的场景子标签，
-- 如"办公日常""会议沟通"）。场景只用于筛选/展示，不是独立的学习池——前台每日新词/复习
-- 额度和进度环仍然按 category 一个整体计算（照搬"新概念英语1-4合并成一个池子"那次的思路）。
-- 这次要处理的是此前导入托业词汇时顺手建的10个"托业·XXX"复合分类，拆回 category='托业' +
-- 对应的 scenario，而不是让它们继续在分类列表里占10行。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0036_en_words_category_scenario.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0036_en_words_category_scenario.sql

ALTER TABLE en_words ADD COLUMN scenario TEXT;

CREATE TABLE IF NOT EXISTS en_word_scenarios (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  category    TEXT NOT NULL,
  name        TEXT NOT NULL,
  enabled     INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now')),
  UNIQUE(category, name)
);

UPDATE en_words SET category = '托业', scenario = '办公日常' WHERE category = '托业·办公日常';
UPDATE en_words SET category = '托业', scenario = '会议沟通' WHERE category = '托业·会议沟通';
UPDATE en_words SET category = '托业', scenario = '商务差旅' WHERE category = '托业·商务差旅';
UPDATE en_words SET category = '托业', scenario = '人事招聘' WHERE category = '托业·人事招聘';
UPDATE en_words SET category = '托业', scenario = '财务合同' WHERE category = '托业·财务合同';
UPDATE en_words SET category = '托业', scenario = '邮件沟通' WHERE category = '托业·邮件沟通';
UPDATE en_words SET category = '托业', scenario = '银行'   WHERE category = '托业·银行';
UPDATE en_words SET category = '托业', scenario = '客服'   WHERE category = '托业·客服';
UPDATE en_words SET category = '托业', scenario = '物流'   WHERE category = '托业·物流';
UPDATE en_words SET category = '托业', scenario = '采购'   WHERE category = '托业·采购';

INSERT OR IGNORE INTO en_word_categories (name) VALUES ('托业');
DELETE FROM en_word_categories WHERE name IN (
  '托业·办公日常', '托业·会议沟通', '托业·商务差旅', '托业·人事招聘', '托业·财务合同',
  '托业·邮件沟通', '托业·银行', '托业·客服', '托业·物流', '托业·采购'
);

INSERT OR IGNORE INTO en_word_scenarios (category, name) VALUES
  ('托业', '办公日常'), ('托业', '会议沟通'), ('托业', '商务差旅'), ('托业', '人事招聘'), ('托业', '财务合同'),
  ('托业', '邮件沟通'), ('托业', '银行'), ('托业', '客服'), ('托业', '物流'), ('托业', '采购');

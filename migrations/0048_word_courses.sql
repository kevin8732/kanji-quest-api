-- 课程词表：老师课文里要背的单词。两层结构——课程（如"王老师 · 口语课"）→ 课（如"第 3 课 Health"）。
-- 跟"分类"(en_words.category) 是两回事：分类是单词本身的唯一归属（一个词只能在一个分类），
-- 课程词表只是"引用"已有单词，同一个词可以同时在某个分类里、也在任意多个课里，不搬动单词本身。
-- 学习进度仍然只按单词算（en_word_progress），课里背熟了，在分类里也算熟。
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0048_word_courses.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0048_word_courses.sql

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

INSERT OR IGNORE INTO menus (parent_id, name, type, icon, path, permission_key, sort_order)
SELECT id, '课程词表', 'menu', 'book', 'courses', 'content:read', 1 FROM menus WHERE name = '英语内容' AND type = 'catalog';

INSERT OR IGNORE INTO role_menus (role_id, menu_id)
SELECT DISTINCT rm.role_id, (SELECT id FROM menus WHERE path = 'courses')
FROM role_menus rm
JOIN menus m ON m.id = rm.menu_id
WHERE m.path = 'vocab';

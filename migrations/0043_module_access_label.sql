-- 功能开关里语言/模块的显示名允许后台自定义（不填就还是用代码里的默认名）
ALTER TABLE module_access ADD COLUMN label TEXT;

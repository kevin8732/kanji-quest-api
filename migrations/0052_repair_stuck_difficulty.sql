-- 难度死循环修复（2026-12）：FSRS 默认参数下答错难度涨得多、答对几乎不降，难度>=9 的未掌握
-- 记录答对几十次也涨不到掌握。把这些记录的难度重置到中间值 5（稳定性/到期时间不动），
-- client_updated_at +1ms 让各设备下次同步时以服务器这份为准（不跨天，不影响"今天练过"判断）
UPDATE en_dict_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;
UPDATE en_speak_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;
UPDATE en_word_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;
UPDATE grammar_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;
UPDATE jp_speak_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;
UPDATE root_word_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;
UPDATE en_grammar_progress SET difficulty = 5, client_updated_at = client_updated_at + 1, updated_at = datetime('now') WHERE difficulty >= 9 AND stability < 14;

-- 英语语法稳定性塌缩修复（2026-12-16）：以前每答一题记一次 FSRS 复习，同一天后面的答对不加
-- 稳定性、答错却继续往下压，学过的点复习几十上百次稳定性还是 0.03~1.6 天。前端已改成"一个点
-- 练一轮 = 一次复习、按正确率评分"。这里把已学过（reps>0）、稳定性低于"第一次答对"水平
-- （2.3065 天，FSRS 新卡 Good 的初始稳定性）的点拉回这个水平，难度回到中间值 5；到期时间不动。
-- client_updated_at +1ms 让各设备下次同步以服务器为准（不跨天，不影响"今天练过"判断）
UPDATE en_grammar_progress
SET stability = 2.3065, difficulty = 5, fsrs_state = 2,
    client_updated_at = client_updated_at + 1, updated_at = datetime('now')
WHERE reps > 0 AND stability < 2.3065;

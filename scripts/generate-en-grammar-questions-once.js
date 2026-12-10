// 一次性任务：给 en_grammar_points 全库（160个语法点）用 AI 批量出题，每点10道，
// 全部落 status='pending'，等后台审核队列过一遍再放出去给学员。
// 走 /api/admin/en-grammar/batch-generate-questions?onlyMissing=1 这个新接口，用 id 游标
// （afterId）分批推进，进度存在本地 progress 文件里——Workers AI 免费额度有限，一次可能跑不完，
// 中断/额度用尽都能从上次的游标继续，重复运行本脚本即可。
//
// 用法：node scripts/generate-en-grammar-questions-once.js
// 需要能访问生产环境：npx wrangler d1 execute kanji-quest-db --remote（本机已登录 wrangler）
// 退出码：0 = 正常完成或额度用尽提前停止；1 = 出现意外错误

const { execSync } = require('child_process');
const { webcrypto } = require('node:crypto');
const path = require('path');
const fs = require('fs');

const API_BASE = 'https://kanji-quest-api.kanjiquest.workers.dev';
const DB_NAME = 'kanji-quest-db';
const BATCH_SIZE = 5; // 每次调用处理几个语法点（每点内部再调一次AI生成10道题，比较耗时）
const PER_POINT = 10;
const LOG_FILE = path.join(__dirname, '..', 'generate-en-grammar-questions.log');
const PROGRESS_FILE = path.join(__dirname, '..', 'generate-en-grammar-questions.progress.json');
const TEMP_EMAIL = 'gen-en-grammar-automation-temp@kanjiquest.local';

function log(msg) {
  const line = `[${new Date().toISOString()}] ${msg}`;
  console.log(line);
  fs.appendFileSync(LOG_FILE, line + '\n');
}

function d1(sql, { json = true } = {}) {
  const flag = json ? '--json' : '';
  const out = execSync(
    `npx wrangler d1 execute ${DB_NAME} --remote --command=${JSON.stringify(sql)} ${flag}`,
    { cwd: path.join(__dirname, '..'), encoding: 'utf8', maxBuffer: 20 * 1024 * 1024 }
  );
  if (!json) return out;
  const parsed = JSON.parse(out);
  return parsed[0]?.results || [];
}

async function hashPasswordPBKDF2(password) {
  const crypto = webcrypto;
  const salt = crypto.getRandomValues(new Uint8Array(16));
  const keyMaterial = await crypto.subtle.importKey('raw', new TextEncoder().encode(password), 'PBKDF2', false, ['deriveBits']);
  const bits = await crypto.subtle.deriveBits({ name: 'PBKDF2', salt, iterations: 100000, hash: 'SHA-256' }, keyMaterial, 256);
  return { hash: Buffer.from(bits).toString('base64'), salt: Buffer.from(salt).toString('base64') };
}

async function cleanupTempAdmin() {
  try {
    const rows = d1(`SELECT id FROM admin_users WHERE email = '${TEMP_EMAIL}'`);
    for (const r of rows) {
      d1(`DELETE FROM admin_user_roles WHERE admin_user_id = ${r.id}`, { json: false });
      d1(`DELETE FROM admin_users WHERE id = ${r.id}`, { json: false });
    }
  } catch (e) {
    log(`WARN: cleanup query failed, trying unconditional delete: ${e.message}`);
    try {
      d1(`DELETE FROM admin_user_roles WHERE admin_user_id IN (SELECT id FROM admin_users WHERE email = '${TEMP_EMAIL}')`, { json: false });
      d1(`DELETE FROM admin_users WHERE email = '${TEMP_EMAIL}'`, { json: false });
    } catch (e2) {
      log(`ERROR: could not clean up temp admin, MANUAL CLEANUP NEEDED for email ${TEMP_EMAIL}: ${e2.message}`);
    }
  }
}

function loadProgress() {
  try {
    return JSON.parse(fs.readFileSync(PROGRESS_FILE, 'utf8'));
  } catch {
    return { afterId: 0 };
  }
}
function saveProgress(p) {
  fs.writeFileSync(PROGRESS_FILE, JSON.stringify(p));
}

async function callBatch(afterId, token) {
  const url = `${API_BASE}/api/admin/en-grammar/batch-generate-questions?limit=${BATCH_SIZE}&perPoint=${PER_POINT}&afterId=${afterId}&onlyMissing=1`;
  const res = await fetch(url, { method: 'POST', headers: { Authorization: `Bearer ${token}` } });
  const data = await res.json();
  if (data.code !== 200) {
    const quotaExhausted = /neuron|额度已用完|quota/i.test(data.msg || '');
    return { ok: false, fatal: res.status === 401 || res.status === 403 || quotaExhausted, msg: data.msg };
  }
  return { ok: true, data: data.data };
}

async function main() {
  log('=== generate-en-grammar-questions run start ===');
  const progress = loadProgress();
  let afterId = progress.afterId || 0;

  const totalRow = d1('SELECT COUNT(*) n FROM en_grammar_points');
  const total = totalRow[0]?.n || 0;
  log(`total grammar points: ${total}; resuming from afterId=${afterId}`);

  const password = 'Tmp' + Math.random().toString(36).slice(2) + 'Xq9!';
  const { hash, salt } = await hashPasswordPBKDF2(password);
  await cleanupTempAdmin();
  d1(
    `INSERT INTO admin_users (email, password_hash, password_salt, nickname, role_id) VALUES ('${TEMP_EMAIL}', '${hash}', '${salt}', '临时自动化账号-英语语法AI出题-用完即删', 2)`,
    { json: false }
  );
  const idRow = d1(`SELECT id FROM admin_users WHERE email = '${TEMP_EMAIL}'`);
  const adminId = idRow[0]?.id;
  d1(`INSERT INTO admin_user_roles (admin_user_id, role_id) VALUES (${adminId}, 2)`, { json: false });

  let token;
  try {
    const loginRes = await fetch(`${API_BASE}/api/admin-auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: TEMP_EMAIL, password }),
    });
    const loginData = await loginRes.json();
    if (loginData.code !== 200) throw new Error('login failed: ' + loginData.msg);
    token = loginData.data.token;
  } catch (e) {
    log(`FATAL: could not log in as temp admin: ${e.message}`);
    await cleanupTempAdmin();
    log('=== run end (login failure) ===');
    process.exitCode = 1;
    return;
  }

  let totalOk = 0, totalFail = 0, totalProcessed = 0;
  let stoppedEarly = false, stopReason = '';

  while (true) {
    const r = await callBatch(afterId, token);
    if (!r.ok) {
      stoppedEarly = true; stopReason = r.msg;
      log(`Stopping early at afterId=${afterId}: ${r.msg}`);
      break;
    }
    const { processed, ok: batchOk, fail: batchFail, lastId } = r.data;
    totalOk += batchOk; totalFail += batchFail; totalProcessed += processed;
    afterId = lastId;
    saveProgress({ afterId });
    log(`batch done: processed=${processed} ok=${batchOk} fail=${batchFail} afterId=${afterId}`);
    if (processed < BATCH_SIZE) {
      log('reached end of table — all grammar points have been processed.');
      break;
    }
  }

  await cleanupTempAdmin();

  log(`SUMMARY: thisRun processed=${totalProcessed} ok=${totalOk} fail=${totalFail}` +
    (stoppedEarly ? ` | stopped early: ${stopReason}` : '') + ` | resume afterId=${afterId} of total ${total}`);
  log('=== run end ===');
}

main().catch(async (e) => {
  log(`UNCAUGHT ERROR: ${e.stack || e.message}`);
  await cleanupTempAdmin();
  process.exitCode = 1;
});

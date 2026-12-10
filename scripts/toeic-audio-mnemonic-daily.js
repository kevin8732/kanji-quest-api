// 每日自动补全"托业"分类单词缺失的音频/记忆法——一次性批量导入后台没有触发 AI 调用，
// 这两样都要调 Cloudflare Workers AI（音频的 Aura 兜底 + 记忆法），而免费额度是每天 1万
// neurons，一次性跑 1282 个词在第260个左右就把当天额度打空了，所以拆成"每天一批"，
// 用临时的最小权限管理员账号（跑完立刻删除，不留在生产库里）调用后台接口。
//
// 用法：node scripts/toeic-audio-mnemonic-daily.js
// 需要能访问生产环境：npx wrangler d1 execute kanji-quest-db --remote（本机已登录 wrangler）
// 退出码：0 = 正常完成或额度用尽提前停止（这两种都算"今天该做的做了"）；1 = 出现意外错误

const { execSync } = require('child_process');
const { webcrypto } = require('node:crypto');
const path = require('path');
const fs = require('fs');

const API_BASE = 'https://kanji-quest-api.kanjiquest.workers.dev';
const DB_NAME = 'kanji-quest-db';
const DAILY_CAP = 250;
const LOG_FILE = path.join(__dirname, '..', 'toeic-audio-mnemonic-daily.log');
const TEMP_EMAIL = 'toeic-automation-temp@kanjiquest.local';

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

async function callWithRetry(url, token, tries = 3) {
  let lastErr;
  for (let i = 0; i < tries; i++) {
    try {
      const res = await fetch(url, { method: 'POST', headers: { Authorization: `Bearer ${token}` } });
      const data = await res.json();
      if (data.code === 200) return { ok: true };
      if (res.status === 401 || res.status === 403) return { ok: false, fatal: true, msg: data.msg };
      const quotaExhausted = /neuron|额度已用完|quota/i.test(data.msg || '');
      if (quotaExhausted) return { ok: false, fatal: true, msg: data.msg, quota: true };
      lastErr = data.msg || `HTTP ${res.status}`;
    } catch (e) {
      lastErr = e.message;
    }
    await new Promise(r => setTimeout(r, 1000 * (i + 1)));
  }
  return { ok: false, msg: lastErr };
}

async function main() {
  log('=== daily run start ===');

  const CATEGORIES = ['托业', '日常生活', '阅读积累', 'New concept English'];
  const categoryList = CATEGORIES.map((c) => `'${c}'`).join(',');

  const remainingRows = d1(
    `SELECT id, has_audio, (mnemonic IS NULL OR mnemonic='') as needs_mnemonic FROM en_words WHERE category IN (${categoryList}) AND (has_audio=0 OR mnemonic IS NULL OR mnemonic='') LIMIT ${DAILY_CAP}`
  );
  const totalRemainingRow = d1(
    `SELECT COUNT(*) n FROM en_words WHERE category IN (${categoryList}) AND (has_audio=0 OR mnemonic IS NULL OR mnemonic='')`
  );
  const totalRemaining = totalRemainingRow[0]?.n || 0;

  if (totalRemaining === 0) {
    log('All words in ' + CATEGORIES.join('/') + ' already have audio + mnemonic. Nothing to do — backfill is complete.');
    log('=== daily run end (complete) ===');
    return;
  }

  log(`${totalRemaining} words still need audio/mnemonic; processing up to ${remainingRows.length} today.`);

  // 创建临时最小权限自动化账号（editor 角色，只有 content:write 等必要权限，没有 admins:manage）
  const password = 'Tmp' + Math.random().toString(36).slice(2) + 'Xq9!';
  const { hash, salt } = await hashPasswordPBKDF2(password);
  await cleanupTempAdmin(); // 以防上次异常退出留下了旧的，先清一次
  d1(
    `INSERT INTO admin_users (email, password_hash, password_salt, nickname, role_id) VALUES ('${TEMP_EMAIL}', '${hash}', '${salt}', '临时自动化账号-托业音频记忆法批量生成-用完即删', 2)`,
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
    log('=== daily run end (login failure) ===');
    process.exitCode = 1;
    return;
  }

  let audioOk = 0, audioFail = 0, mnemonicOk = 0, mnemonicFail = 0;
  let stoppedEarly = false, stopReason = '';

  for (const row of remainingRows) {
    if (!row.has_audio) {
      const r = await callWithRetry(`${API_BASE}/api/admin/words/${row.id}/audio`, token);
      if (r.ok) audioOk++;
      else {
        audioFail++;
        if (r.fatal) { stoppedEarly = true; stopReason = r.msg; log(`Stopping early (audio, id=${row.id}): ${r.msg}`); break; }
      }
    }
    if (row.needs_mnemonic) {
      const r = await callWithRetry(`${API_BASE}/api/admin/words/${row.id}/mnemonic`, token);
      if (r.ok) mnemonicOk++;
      else {
        mnemonicFail++;
        if (r.fatal) { stoppedEarly = true; stopReason = r.msg; log(`Stopping early (mnemonic, id=${row.id}): ${r.msg}`); break; }
      }
    }
  }

  await cleanupTempAdmin();

  const afterRow = d1(`SELECT COUNT(*) n FROM en_words WHERE category IN (${categoryList}) AND (has_audio=0 OR mnemonic IS NULL OR mnemonic='')`);
  const stillRemaining = afterRow[0]?.n || 0;

  log(`SUMMARY: audioOk=${audioOk} audioFail=${audioFail} mnemonicOk=${mnemonicOk} mnemonicFail=${mnemonicFail}` +
    (stoppedEarly ? ` | stopped early: ${stopReason}` : '') + ` | still remaining: ${stillRemaining}`);
  log('=== daily run end ===');
}

main().catch(async (e) => {
  log(`UNCAUGHT ERROR: ${e.stack || e.message}`);
  await cleanupTempAdmin();
  process.exitCode = 1;
});

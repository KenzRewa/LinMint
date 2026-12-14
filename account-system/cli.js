#!/usr/bin/env node
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const readline = require('node:readline/promises');
const { stdin: input, stdout: output } = require('node:process');
const BASE = process.env.LINMINT_URL || 'http://127.0.0.1:8787';
const CONFIG = path.join(os.homedir(), '.config', 'linmint');
const SESSION = path.join(CONFIG, 'session.json');
async function askHidden(prompt) {
 output.write(prompt);
 if (!input.isTTY) { const rl = readline.createInterface({ input, output }); const v = await rl.question(''); rl.close(); return v; }
 const stdin = input; const wasRaw = stdin.isRaw; stdin.setRawMode(true); stdin.resume();
 return await new Promise(resolve => {
  let value = '';
  const onData = ch => {
   const s = ch.toString();
   if (s === '\r' || s === '\n') { stdin.off('data', onData); stdin.setRawMode(wasRaw || false); output.write('\n'); resolve(value); }
   else if (s === '\u0003') { stdin.off('data', onData); stdin.setRawMode(wasRaw || false); process.exit(130); }
   else if (s === '\u007f') { value = value.slice(0, -1); }
   else if (s >= ' ') value += s;
  };
  stdin.on('data', onData);
 });
}
async function request(route, data, token) {
 const response = await fetch(BASE + route, { method: 'POST', headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: 'Bearer ' + token } : {}) }, body: JSON.stringify(data) });
 const json = await response.json().catch(() => ({}));
 if (!response.ok) throw new Error(json.error || 'Server error ' + response.status);
 return json;
}
async function main() {
 const cmd = process.argv[2] || 'login';
 if (cmd === 'logout') {
  try { if (fs.existsSync(SESSION)) fs.unlinkSync(SESSION); } catch {}
  console.log('LinMint: sesi lokal di perangkat ini sudah dihapus.');
  return;
 }
 if (cmd === 'status') {
  if (!fs.existsSync(SESSION)) { console.log('Belum login. Jalankan linmint-login.'); return; }
  const saved = JSON.parse(fs.readFileSync(SESSION, 'utf8'));
  const r = await fetch(BASE + '/api/me', { headers: { Authorization: 'Bearer ' + saved.token } });
  if (!r.ok) { console.log('Sesi tidak aktif. Jalankan linmint-login.'); return; }
  const j = await r.json(); console.log('Login sebagai ' + j.user.username); return;
 }
 const rl = readline.createInterface({ input, output });
 const username = await rl.question('Username atau email: ');
 rl.close();
 const password = await askHidden('Password: ');
 const result = await request('/api/cli/login', { username, password });
 fs.mkdirSync(CONFIG, { recursive: true, mode: 0o700 });
 fs.writeFileSync(SESSION, JSON.stringify({ token: result.token, username: result.user.username, savedAt: new Date().toISOString() }), { mode: 0o600 });
 console.log('[OK] Login berhasil. Selamat datang, ' + result.user.username + '!');
}
main().catch(e => { console.error('[GAGAL] ' + e.message); console.error('Pastikan server LinMint aktif: npm start di folder account-system.'); process.exitCode = 1; });

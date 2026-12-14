const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const Database = require('better-sqlite3');

const HOST = '127.0.0.1';
const PORT = Number(process.env.LINMINT_PORT || 8787);
const ROOT = __dirname;
const DATA_DIR = path.join(process.env.HOME || process.cwd(), '.local', 'share', 'linmint');
fs.mkdirSync(DATA_DIR, { recursive: true, mode: 0o700 });
const db = new Database(path.join(DATA_DIR, 'accounts.sqlite'));
db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');
db.exec(`
CREATE TABLE IF NOT EXISTS users (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 username TEXT NOT NULL UNIQUE COLLATE NOCASE,
 email TEXT NOT NULL UNIQUE COLLATE NOCASE,
 salt TEXT NOT NULL,
 password_hash TEXT NOT NULL,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS sessions (
 token_hash TEXT PRIMARY KEY,
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 expires_at INTEGER NOT NULL,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS sessions_expiry ON sessions(expires_at);
`);

const rate = new Map();
function limited(ip) {
 const now = Date.now();
 const entry = rate.get(ip) || { count: 0, start: now };
 if (now - entry.start > 60_000) { entry.count = 0; entry.start = now; }
 entry.count++;
 rate.set(ip, entry);
 return entry.count > 20;
}
function send(res, status, data, headers = {}) {
 res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff', ...headers });
 res.end(JSON.stringify(data));
}
function readBody(req) {
 return new Promise((resolve, reject) => {
  let body = '';
  req.on('data', chunk => { body += chunk; if (body.length > 16_384) reject(new Error('Request too large')); });
  req.on('end', () => { try { resolve(JSON.parse(body || '{}')); } catch { reject(new Error('Invalid JSON')); } });
  req.on('error', reject);
 });
}
function validUsername(v) { return typeof v === 'string' && /^[a-zA-Z0-9_-]{3,24}$/.test(v); }
function validEmail(v) { return typeof v === 'string' && v.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v); }
function hashPassword(password, salt) {
 return crypto.scryptSync(password, salt, 64).toString('hex');
}
function makeSession(userId) {
 const token = crypto.randomBytes(32).toString('base64url');
 const tokenHash = crypto.createHash('sha256').update(token).digest('hex');
 db.prepare('INSERT INTO sessions(token_hash,user_id,expires_at) VALUES(?,?,?)')
   .run(tokenHash, userId, Date.now() + 7 * 24 * 60 * 60 * 1000);
 return token;
}
function tokenFrom(req) {
 const auth = req.headers.authorization || '';
 if (auth.startsWith('Bearer ')) return auth.slice(7);
 const cookie = req.headers.cookie || '';
 const match = cookie.match(/(?:^|; )linmint_session=([^;]+)/);
 return match ? decodeURIComponent(match[1]) : '';
}
function currentUser(req) {
 const token = tokenFrom(req);
 if (!token) return null;
 const tokenHash = crypto.createHash('sha256').update(token).digest('hex');
 const row = db.prepare(`SELECT users.id, users.username, users.email
  FROM sessions JOIN users ON users.id=sessions.user_id
  WHERE sessions.token_hash=? AND sessions.expires_at>?`).get(tokenHash, Date.now());
 return row || null;
}
function cookie(token) {
 return `linmint_session=${encodeURIComponent(token)}; HttpOnly; SameSite=Strict; Path=/; Max-Age=604800`;
}
const server = http.createServer(async (req, res) => {
 const ip = req.socket.remoteAddress || 'local';
 if (ip !== '127.0.0.1' && ip !== '::1' && ip !== '::ffff:127.0.0.1') return send(res, 403, { error: 'Local access only' });
 if (req.method === 'GET' && req.url === '/api/health') return send(res, 200, { ok: true, service: 'LinMint Account', localOnly: true });
 if (req.method === 'GET' && req.url === '/api/me') {
  const user = currentUser(req);
  return user ? send(res, 200, { authenticated: true, user }) : send(res, 401, { authenticated: false });
 }
 if (req.method === 'POST' && req.url.startsWith('/api/')) {
  if (limited(ip)) return send(res, 429, { error: 'Terlalu banyak percobaan. Coba lagi satu menit.' });
  let body;
  try { body = await readBody(req); } catch (e) { return send(res, 400, { error: e.message }); }
  if (req.url === '/api/register') {
   const { username, email, password } = body;
   if (!validUsername(username)) return send(res, 400, { error: 'Username 3-24 karakter: huruf, angka, _ atau -.' });
   if (!validEmail(email)) return send(res, 400, { error: 'Format email tidak valid.' });
   if (typeof password !== 'string' || password.length < 10 || password.length > 128) return send(res, 400, { error: 'Password harus 10-128 karakter.' });
   const salt = crypto.randomBytes(16).toString('hex');
   try {
    const result = db.prepare('INSERT INTO users(username,email,salt,password_hash) VALUES(?,?,?,?)')
      .run(username, email, salt, hashPassword(password, salt));
    const token = makeSession(Number(result.lastInsertRowid));
    return send(res, 201, { ok: true, message: 'Akun LinMint berhasil dibuat. Sekarang buka terminal dan jalankan linmint-login.' }, { 'Set-Cookie': cookie(token) });
   } catch (e) {
    if (String(e.code).startsWith('SQLITE_CONSTRAINT')) return send(res, 409, { error: 'Username atau email sudah terdaftar.' });
    return send(res, 500, { error: 'Tidak dapat membuat akun.' });
   }
  }
  if (req.url === '/api/cli/login' || req.url === '/api/login') {
   const { username, password } = body;
   if (typeof username !== 'string' || typeof password !== 'string') return send(res, 400, { error: 'Username dan password wajib diisi.' });
   const user = db.prepare('SELECT id,username,email,salt,password_hash FROM users WHERE username=? COLLATE NOCASE OR email=? COLLATE NOCASE').get(username, username);
   const supplied = user ? hashPassword(password, user.salt) : hashPassword(password, 'constant-time-fake-salt');
   const good = user && crypto.timingSafeEqual(Buffer.from(supplied, 'hex'), Buffer.from(user.password_hash, 'hex'));
   if (!good) return send(res, 401, { error: 'Username/email atau password salah.' });
   const token = makeSession(user.id);
   return send(res, 200, { ok: true, token, user: { username: user.username, email: user.email } }, req.url === '/api/login' ? { 'Set-Cookie': cookie(token) } : {});
  }
  if (req.url === '/api/logout') {
   const token = tokenFrom(req);
   if (token) db.prepare('DELETE FROM sessions WHERE token_hash=?').run(crypto.createHash('sha256').update(token).digest('hex'));
   return send(res, 200, { ok: true }, { 'Set-Cookie': 'linmint_session=; HttpOnly; SameSite=Strict; Path=/; Max-Age=0' });
  }
 }
 if (req.method === 'GET' && (req.url === '/' || req.url === '/index.html')) {
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
  return fs.createReadStream(path.join(ROOT, 'public', 'index.html')).pipe(res);
 }
 if (req.method === 'GET' && req.url === '/style.css') {
  res.writeHead(200, { 'Content-Type': 'text/css; charset=utf-8' });
  return fs.createReadStream(path.join(ROOT, 'public', 'style.css')).pipe(res);
 }
 if (req.method === 'GET' && req.url === '/app.js') {
  res.writeHead(200, { 'Content-Type': 'text/javascript; charset=utf-8' });
  return fs.createReadStream(path.join(ROOT, 'public', 'app.js')).pipe(res);
 }
 send(res, 404, { error: 'Not found' });
});
server.listen(PORT, HOST, () => console.log(`LinMint Account ready at http://localhost:${PORT}`));
function shutdown() { console.log('Stopping LinMint Account...'); server.close(() => { db.close(); process.exit(0); }); }
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

// سيرفر اللعبة: حسابات، حفظ، ترتيب، دوري، وماتشات مباشرة بين لاعبين
import http from 'node:http';
import { scryptSync, randomBytes, timingSafeEqual, createHmac, randomInt } from 'node:crypto';
import { WebSocketServer } from 'ws';

const FILE = 'db.json', DAY = 864e5, MAXU = 1500;
const now = () => Date.now();
const INST = randomBytes(3).toString('hex'); // رقم نسخة السيرفر

// ---------- التخزين: ملف واحد خاص، وكل الكتابات اللي في نفس اللحظة بتتجمع في كتابة واحدة
const hasBlob = !!(process.env.BLOB_STORE_ID || process.env.BLOB_READ_WRITE_TOKEN);
let db = null, etag = null, at = 0, jobs = [], busy = false;
const fresh = () => ({ v: 1, sec: randomBytes(32).toString('hex'), users: {}, lg: {} });
async function pull(force) {
  if (db && (!hasBlob || (!force && now() - at < 2e4))) return db;
  if (!hasBlob) return (db = fresh());
  const { get } = await import('@vercel/blob');
  const r = await get(FILE, { access: 'private', useCache: false, ...(db && etag ? { ifNoneMatch: etag } : {}) });
  at = now();
  if (r && r.statusCode === 304) return db;
  if (!r) { db = fresh(); etag = null; return db; }
  db = JSON.parse(await new Response(r.stream).text());
  etag = r.blob.etag;
  return db;
}
async function push() {
  if (!hasBlob) return;
  const { put } = await import('@vercel/blob');
  const r = await put(FILE, JSON.stringify(db), { access: 'private', contentType: 'application/json', addRandomSuffix: false, ...(etag ? { allowOverwrite: true, ifMatch: etag } : {}) });
  etag = r.etag; at = now();
}
function mut(fn) { return new Promise((ok, no) => { jobs.push({ fn, ok, no }); drain(); }); }
async function drain() {
  if (busy) return; busy = true;
  await new Promise(r => setTimeout(r, 120));
  while (jobs.length) {
    const j = jobs; jobs = [];
    for (let i = 0; ; i++) {
      try {
        await pull(i > 0);
        const out = j.map(x => { try { return [1, x.fn(db)]; } catch (e) { return [0, e]; } });
        if (out.some(o => o[0])) await push();
        out.forEach((o, k) => o[0] ? j[k].ok(o[1]) : j[k].no(o[1]));
        break;
      } catch (e) {
        db = null; etag = null; // حد تاني كتب قبلنا: نقرا من جديد ونعيد
        if (i >= 4) { console.error('save', e?.name, e?.message); j.forEach(x => x.no(err('save'))); break; }
        await new Promise(r => setTimeout(r, 80 * (i + 1) + randomInt(80)));
      }
    }
  }
  busy = false;
}
const err = c => Object.assign(new Error(c), { code: c });

// ---------- الحسابات
const key = u => String(u).trim().toLowerCase();
const okName = u => /^[\p{L}\p{N}_]{3,16}$/u.test(String(u || '').trim());
const hash = (p, s) => scryptSync(String(p), s, 32).toString('hex');
const same = (a, b) => a.length === b.length && timingSafeEqual(Buffer.from(a), Buffer.from(b));
const sign = (d, s) => createHmac('sha256', s).update(d).digest('base64url');
const token = (D, k) => { const d = Buffer.from(JSON.stringify([k, now() + 90 * DAY])).toString('base64url'); return d + '.' + sign(d, D.sec); };
function who(D, t) {
  const [d, g] = String(t || '').split('.');
  if (!d || !g || !same(sign(d, D.sec), g)) throw err('auth');
  const [k, x] = JSON.parse(Buffer.from(d, 'base64url'));
  if (x < now() || !D.users[k]) throw err('auth');
  return k;
}
const tries = new Map();
function gate(k, max, ms) { const l = (tries.get(k) || []).filter(t => now() - t < ms); if (l.length >= max) throw err('slow'); l.push(now()); tries.set(k, l); if (tries.size > 5000) tries.clear(); }
// تنضيف أي بيانات جاية من اللاعب
function clean(x, d = 0) {
  if (typeof x === 'number') return Number.isFinite(x) ? Math.max(-1e9, Math.min(1e9, x)) : 0;
  if (typeof x === 'string') return x.replace(/[\u0000-\u001f<>\u202a-\u202e\u2066-\u2069]/g, '').slice(0, 48);
  if (typeof x === 'boolean' || x === null) return x;
  if (d > 6) return null;
  if (Array.isArray(x)) return x.slice(0, 900).map(i => clean(i, d + 1));
  if (typeof x === 'object') { const o = {}; for (const k of Object.keys(x).slice(0, 400)) if (!/^__/.test(k)) o[k.slice(0, 32)] = clean(x[k], d + 1); return o; }
  return null;
}
const DS = d => d === 'r' ? 'r' : 'g';
const me = (u, ds) => ({ n: u.n, rp: u.rp, w: u.w, d: u.d, l: u.l, prof: u.p?.[ds] || null });
const pub = (u, ds) => ({ n: u.n, rp: u.rp, sq: u.s?.[ds] || null });
function score(u, r, big) { // نقط التنافسي
  const g = r > 0 ? (big ? 25 : 10) : r < 0 ? (big ? -15 : -8) : (big ? 5 : 2);
  u.rp = Math.max(0, u.rp + g); u[r > 0 ? 'w' : r < 0 ? 'l' : 'd']++; return g;
}

// ---------- الدوري الأونلاين: 8 أماكن، كل واحد يلعب 7 ماتشات
const code = () => { let s = ''; const A = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; for (let i = 0; i < 5; i++) s += A[randomInt(A.length)]; return s; };
function seat(D, L) {
  return { id: L.id, priv: L.priv, end: L.ct + 7 * DAY, seed: L.seed, slots: Array.from({ length: 8 }, (_, i) => {
    const u = L.m[i] && D.users[L.m[i]];
    return u ? { n: u.n, rp: u.rp, sq: u.s?.[L.ds] || null, res: L.r[L.m[i]] || {} } : { bot: i };
  }) };
}
const API = {
  async hi() { await pull(); return { t: now() }; },
  async reg(b, ip) {
    gate('r' + ip, 12, 36e5);
    if (!okName(b.u)) throw err('name');
    if (String(b.p || '').length < 6 || String(b.p).length > 64) throw err('pass');
    const s = randomBytes(16).toString('hex'), h = hash(b.p, s), k = key(b.u);
    return mut(D => {
      if (D.users[k]) throw err('taken');
      if (Object.keys(D.users).length >= MAXU) throw err('full');
      D.users[k] = { n: String(b.u).trim(), s1: s, h, ct: now(), rp: 0, w: 0, d: 0, l: 0, p: {}, s: {} };
      return { tk: token(D, k), me: me(D.users[k], DS(b.ds)) };
    });
  },
  async in(b, ip) {
    gate('i' + ip, 30, 6e5); gate('u' + key(b.u), 10, 6e5);
    const D = await pull(), k = key(b.u), u = D.users[k];
    const h = hash(b.p || '', u ? u.s1 : 'x');
    if (!u || !same(h, u.h)) throw err('bad');
    return { tk: token(D, k), me: me(u, DS(b.ds)) };
  },
  async del(b, ip) { // صاحب الحساب بيمسحه بالباسورد
    gate('x' + ip, 10, 6e5);
    const D = await pull(), k = who(D, b.tk);
    if (!same(hash(b.p || '', D.users[k].s1), D.users[k].h)) throw err('bad');
    return mut(D => { delete D.users[k]; for (const i in D.lg) { const L = D.lg[i]; if (L.m.length === 1 && L.m[0] === k) delete D.lg[i]; } return { ok: 1 }; });
  },
  async get(b) { const D = await pull(), k = who(D, b.tk); return { me: me(D.users[k], DS(b.ds)) }; },
  async save(b) {
    const D0 = await pull(), k = who(D0, b.tk), ds = DS(b.ds); gate('s' + k, 40, 6e5);
    if (JSON.stringify(b.prof || {}).length > 4e4 || JSON.stringify(b.sq || {}).length > 2e4) throw err('size');
    const P = clean(b.prof), Q = clean(b.sq);
    return mut(D => {
      const u = D.users[k], o = u.p[ds];
      if (o && P && o.v > P.v) return { old: 1, me: me(u, ds) };
      const cap = (o?.co ?? 4000) + 12000 + (now() - (u.st || now())) / 6e4 * 900; // حد أقصى معقول للعملات
      if (P) { P.co = Math.max(0, Math.min(P.co | 0, cap)); u.p[ds] = P; }
      if (Q) u.s[ds] = Q;
      u.st = now();
      return { ok: 1 };
    });
  },
  async rivals(b) {
    const D = await pull(), k = who(D, b.tk), ds = DS(b.ds);
    const l = Object.entries(D.users).filter(([n, u]) => n !== k && u.s?.[ds]).sort(() => Math.random() - .5).slice(0, Math.min(7, b.n | 0 || 7));
    return { l: l.map(([, u]) => pub(u, ds)) };
  },
  async top(b) {
    const D = await pull(), k = who(D, b.tk), l = Object.entries(D.users).sort((a, c) => c[1].rp - a[1].rp);
    return { l: l.slice(0, 30).map(([, u]) => ({ n: u.n, rp: u.rp, w: u.w, d: u.d, l: u.l })), i: l.findIndex(x => x[0] === k) + 1, t: l.length };
  },
  async rank(b) { // تنافسي ضد فريق لاعب تاني والكمبيوتر بيلعب بيه: نقط أقل
    const k = who(await pull(), b.tk); gate('k' + k, 1, 12e4);
    return mut(D => { const g = score(D.users[k], Math.sign(+b.r || 0), false); return { g, me: me(D.users[k], DS(b.ds)) }; });
  },
  async lgj(b) {
    const k = who(await pull(), b.tk), ds = DS(b.ds); gate('l' + k, 10, 36e5);
    return mut(D => {
      for (const i in D.lg) if (D.lg[i].ct + 9 * DAY < now()) delete D.lg[i];
      let L;
      if (b.code) { L = D.lg[String(b.code).toUpperCase()]; if (!L || L.ds !== ds) throw err('code'); if (!L.m.includes(k) && L.m.length >= 8) throw err('fullroom'); }
      else if (!b.mk) L = Object.values(D.lg).find(x => !x.priv && x.ds === ds && !x.m.includes(k) && x.m.length < 8 && x.ct + 2 * DAY > now());
      if (!L) { const id = code(); L = D.lg[id] = { id, ds, priv: !!b.mk, ct: now(), seed: randomInt(1e6), m: [], r: {} }; }
      if (!L.m.includes(k)) L.m.push(k);
      return { l: seat(D, L), i: L.m.indexOf(k) };
    });
  },
  async lgg(b) { const D = await pull(), k = who(D, b.tk), L = D.lg[b.id]; if (!L || !L.m.includes(k)) throw err('code'); return { l: seat(D, L), i: L.m.indexOf(k) }; },
  async lgr(b) {
    const k = who(await pull(), b.tk);
    return mut(D => {
      const L = D.lg[b.id], i = L ? L.m.indexOf(k) : -1, v = b.vs | 0;
      if (i < 0 || v < 0 || v > 7 || v === i) throw err('code');
      const r = (L.r[k] ||= {});
      if (!r[v]) r[v] = [Math.min(30, Math.max(0, b.gf | 0)), Math.min(30, Math.max(0, b.ga | 0))];
      return { l: seat(D, L), i };
    });
  },
};
const server = http.createServer(async (q, r) => {
  const send = (c, o) => { r.writeHead(c, { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store', 'access-control-allow-origin': '*', 'access-control-allow-headers': 'content-type' }); r.end(JSON.stringify(o)); };
  if (q.method === 'OPTIONS') return send(200, {});
  if (q.method !== 'POST') return send(200, { ok: 1, t: now() });
  try {
    let s = ''; for await (const c of q) { s += c; if (s.length > 8e4) return send(413, { e: 'size' }); }
    const b = JSON.parse(s || '{}');
    if (!Object.hasOwn(API, b.a)) return send(400, { e: 'what' });
    send(200, await API[b.a](b, String(q.headers['x-forwarded-for'] || q.socket.remoteAddress).split(',')[0]));
  } catch (e) { if (!e.code || e instanceof SyntaxError) console.error(e); send(200, { e: typeof e.code === 'string' && e.code.length < 12 ? e.code : 'err' }); }
});

// ---------- الماتشات المباشرة
const wss = new WebSocketServer({ server, maxPayload: 65536 });
const rooms = new Map(); let wait = null;
const tx = (w, o) => { if (w && w.readyState === 1) w.send(JSON.stringify(o)); };
const mate = (R, i) => R.s[R.type === 2 ? (i + 2) % 4 : 1 - i]; // الأماكن: 0 و1 فريق، 2 و3 فريق
function lobby(R) { R.s.forEach((p, i) => tx(p.w, { a: 'room', code: R.code, type: R.type, i, l: R.s.map(x => x.n) })); }
function ticket(R) { const d = Buffer.from(JSON.stringify({ c: R.code, t: R.type, r: !!R.rank, s: R.s.map(p => [p.k, p.n]), x: now() + 72e5 })).toString('base64url'); return d + '.' + sign(d, db.sec); }
function revive(t) { // نفس الماتش على نسخة تانية من السيرفر، بتذكرة ممضية
  const [d, g] = String(t || '').split('.'); if (!d || !g || !same(sign(d, db.sec), g)) return null;
  const o = JSON.parse(Buffer.from(d, 'base64url')); if (o.x < now()) return null;
  const R = { code: o.c, type: o.t, rank: o.r, s: o.s.map(([k, n]) => ({ k, n, w: null, gone: now() })), on: now(), ct: now(), res: {} };
  rooms.set(R.code, R); return R;
}
function kick(R) {
  R.on = now(); R.res = {}; const tic = ticket(R);
  const seed = randomInt(1e6);
  R.s.forEach((p, i) => { const o = mate(R, i); tx(p.w, { a: 'go', code: R.code, i, side: i < R.s.length / 2 ? 0 : 1, rank: !!R.rank, type: R.type, seed, tic, op: { n: o.n, rp: o.rp, sq: o.sq } }); });
}
function enter(R, w) {
  const i = R.s.length; R.s.push({ k: w.k, n: w.n, rp: w.rp, sq: w.sq, w }); w.R = R; w.i = i;
  lobby(R); if (R.s.length === (R.type === 2 ? 4 : 2)) kick(R);
}
function quit(w) {
  if (wait === w) wait = null;
  const R = w.R; if (!R) return; w.R = null;
  if (!R.on) { R.s = R.s.filter(p => p.w !== w); R.s.forEach((p, i) => p.w.i = i); if (R.s.length) lobby(R); else rooms.delete(R.code); }
}
async function done(R, i, sc, why) { // نتيجة ماتش واحد من وجهة نظر i
  const g = R.type === 2 ? i % 2 : 0, host = i < R.s.length / 2, v = host ? sc : [sc[1], sc[0]];
  if (R.res[g]) return; R.res[g] = v;
  const idx = R.type === 2 ? [g, g + 2] : [0, 1];
  let pts = [0, 0];
  if (R.rank) try { pts = await mut(D => { const l = (D.dn ||= []); if (l.includes(R.code)) return [0, 0]; l.push(R.code); if (l.length > 200) l.shift(); return idx.map((j, s) => D.users[R.s[j].k] ? score(D.users[R.s[j].k], Math.sign(v[s] - v[1 - s]), true) : 0); }); } catch {}
  idx.forEach((j, s) => tx(R.s[j].w, { a: 'res', sc: [v[s], v[1 - s]], g: pts[s], why: why || '' }));
  if (R.type === 2 && R.res[0] && R.res[1]) { const t = [R.res[0][0] + R.res[1][0], R.res[0][1] + R.res[1][1]]; R.s.forEach((p, j) => tx(p.w, { a: 'team', sc: j < 2 ? t : [t[1], t[0]] })); }
  if (R.type !== 2 || (R.res[0] && R.res[1])) setTimeout(() => rooms.delete(R.code), 6e4);
}
wss.on('connection', w => {
  w.t0 = now(); w.n = null;
  w.on('error', () => {});
  w.on('message', async (d, bin) => {
    if (bin) { const R = w.R; if (R && R.on) { const o = mate(R, w.i); if (o.w?.readyState === 1 && o.w.bufferedAmount < 2e5) o.w.send(d, { binary: true }); } return; }
    let b; try { b = JSON.parse(d); } catch { return; }
    try {
      if (b.a === 'auth') {
        const D = await pull(), k = who(D, b.tk), u = D.users[k];
        w.k = k; w.n = u.n; w.rp = u.rp; w.ds = DS(b.ds);
        if (JSON.stringify(b.sq || {}).length > 2e4) throw err('size');
        w.sq = clean(b.sq); return tx(w, { a: 'in', n: u.n, inst: INST });
      }
      if (!w.n) return tx(w, { a: 'e', e: 'auth' });
      const R = w.R;
      const seatIn = r => { const i = r.s.findIndex(p => p.k === w.k); if (i < 0) return false; const o = r.s[i].w; r.s[i].w = w; r.s[i].sq = w.sq; w.R = r; w.i = i; if (o && o !== w) { o.R = null; o.close(); } lobby(r); return true; };
      if (b.a === 'mk') {
        const c = /^[A-Z2-9]{5}$/.test(b.code || '') ? b.code : code(), ex = rooms.get(c);
        if (ex && !ex.on && seatIn(ex)) return; if (ex) return tx(w, { a: 'e', e: 'code' });
        quit(w); const r = { code: c, type: b.type === 2 ? 2 : 1, s: [], ct: now() }; rooms.set(c, r); enter(r, w);
      }
      else if (b.a === 'jn') { const r = rooms.get(String(b.code || '').toUpperCase()); if (!r || r.on) return tx(w, { a: 'e', e: 'code' }); if (w.R === r || seatIn(r)) return; quit(w); enter(r, w); }
      else if (b.a === 'q') {
        quit(w);
        if (wait && wait.readyState === 1 && wait.k !== w.k) { const o = wait; wait = null; const r = { code: code(), type: 1, rank: true, s: [], ct: now() }; rooms.set(r.code, r); enter(r, o); enter(r, w); }
        else { wait = w; tx(w, { a: 'wait' }); }
      }
      else if (b.a === 'cx') { quit(w); tx(w, { a: 'cx' }); }
      else if (b.a === 're') { // رجوع بعد قطع أو تجديد الاتصال
        const r = rooms.get(b.code) || (b.soft ? null : revive(b.tic)), i = r ? r.s.findIndex(p => p.k === w.k) : -1;
        if (i < 0) return tx(w, { a: 'lost' });
        const old = r.s[i].w; r.s[i].w = w; w.R = r; w.i = i; r.s[i].gone = 0;
        if (old && old !== w) { old.R = null; old.close(); }
        tx(w, { a: 'back' }); tx(mate(r, i).w, { a: 'peer', on: 1 });
      }
      else if (b.a === 'd' && R?.on) tx(mate(R, w.i).w, { a: 'd', d: b.d });
      else if (b.a === 'end' && R?.on && Array.isArray(b.sc)) {
        const p = R.s[w.i], o = mate(R, w.i); p.sc = [b.sc[0] | 0, b.sc[1] | 0];
        if (o.sc) { if (o.sc[0] === p.sc[1] && o.sc[1] === p.sc[0]) done(R, w.i, p.sc); else done(R, w.i < R.s.length / 2 ? w.i : R.s.indexOf(o), w.i < R.s.length / 2 ? p.sc : o.sc); }
        else setTimeout(() => { if (!o.sc) done(R, w.i, p.sc); }, 8000);
      }
      else if (b.a === 'quit' && R?.on) { done(R, w.i, [0, 3], 'quit'); }
      else if (b.a === 'ping') tx(w, { a: 'pong', t: b.t });
    } catch (e) { tx(w, { a: 'e', e: e.code || 'err' }); if (!e.code) console.error(e); }
  });
  w.on('close', () => {
    const R = w.R; if (wait === w) wait = null;
    if (!R) return;
    if (!R.on) return quit(w);
    const i = w.i, p = R.s[i]; if (p.w !== w) return;
    p.gone = now(); tx(mate(R, i).w, { a: 'peer', on: 0 });
    setTimeout(() => { if (p.gone && now() - p.gone >= 39e3 && mate(R, i).w?.readyState === 1) done(R, i, [0, 3], 'gone'); }, 4e4);
  });
});
setInterval(() => { for (const [k, r] of rooms) if (now() - r.ct > 36e5) rooms.delete(k); }, 6e5).unref?.();
export default server;
if (process.env.LOCAL_PORT) server.listen(+process.env.LOCAL_PORT);

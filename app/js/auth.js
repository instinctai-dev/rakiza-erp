import { CONFIG } from './config.js';
import { ROLES } from './schema.js';
import { cloud, supabaseRepo, localRepo } from './data.js';

const SK = 'rk.session.v1';
let session = null; // { role, email, token?, userId?, demo }
const IDLE_MS = 30 * 60 * 1000;
let lastActive = Date.now();
let fails = 0; let lockedUntil = 0;

export const getSession = () => session;
export const repo = () => (session && !session.demo ? supabaseRepo(() => session.token) : localRepo);
export const can = (roles) => !!session && roles.includes(session.role);

function persist() { try { session ? sessionStorage.setItem(SK, JSON.stringify(session)) : sessionStorage.removeItem(SK); } catch { /* ignore */ } }
export function restore() {
  try { const s = JSON.parse(sessionStorage.getItem(SK)); if (s && ROLES.includes(s.role) && (s.demo === !cloud())) session = s; } catch { /* ignore */ }
  return session;
}
export function touch() { lastActive = Date.now(); }
export function idleExpired() { return !!session && Date.now() - lastActive > IDLE_MS; }
export function signOut() { session = null; persist(); }

export function demoSignIn(role) {
  if (cloud() || !ROLES.includes(role)) return false;
  session = { role, email: `${role}@demo.local`, demo: true }; persist(); touch(); return true;
}

async function gotrue(path, body) {
  const res = await fetch(`${CONFIG.supabaseUrl}/auth/v1${path}`, { method: 'POST', headers: { apikey: CONFIG.supabaseAnonKey, 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
  const json = await res.json().catch(() => ({}));
  return { ok: res.ok, json };
}

function errKey(json) {
  const code = String(json.error_code || json.code || json.error || '').toLowerCase();
  const msg = String(json.msg || json.error_description || json.message || '').toLowerCase();
  if (code.includes('signup_disabled') || msg.includes('signups not allowed')) return 'auth.closed';
  if (code.includes('email_not_confirmed') || msg.includes('not confirmed')) return 'auth.confirm';
  if (code.includes('over_') || msg.includes('rate limit') || json.status === 429) return 'auth.rate';
  return 'auth.bad';
}

export async function cloudSignIn(email, password, signup = false) {
  if (Date.now() < lockedUntil) return { error: 'msg.locked' };
  if (!cloud()) return { error: 'msg.err' };
  const { ok, json } = signup ? await gotrue('/signup', { email, password }) : await gotrue('/token?grant_type=password', { email, password });
  if (ok && !json.access_token) return { error: 'auth.confirm' };
  if (!ok || !json.access_token) {
    const k = errKey(json);
    if (k === 'auth.bad') { fails += 1; if (fails >= 5) { lockedUntil = Date.now() + 60000; fails = 0; } }
    return { error: k };
  }
  fails = 0;
  let role = 'viewer';
  try {
    const r = await supabaseRepo(() => json.access_token).roles(json.user.id);
    const found = ROLES.filter((x) => r.some((y) => y.role === x));
    role = found[0] || 'viewer';
  } catch { /* no role rows: stay viewer, RLS blocks everything anyway */ }
  session = { role, email: json.user.email, token: json.access_token, userId: json.user.id, demo: false }; persist(); touch();
  return { ok: true };
}


async function startSession(accessToken, user) {
  let role = 'viewer';
  try {
    const r = await supabaseRepo(() => accessToken).roles(user.id);
    const found = ROLES.filter((x) => r.some((y) => y.role === x));
    role = found[0] || 'viewer';
  } catch { /* no role rows: stay viewer, RLS blocks everything anyway */ }
  session = { role, email: user.email, token: accessToken, userId: user.id, demo: false }; persist(); touch();
}

export function googleStart() {
  if (!cloud()) return;
  const back = encodeURIComponent(location.origin + location.pathname);
  location.assign(`${CONFIG.supabaseUrl}/auth/v1/authorize?provider=google&redirect_to=${back}`);
}

// Finish an OAuth redirect (tokens arrive in the URL fragment). Returns an error key, 'ok', or null when not an OAuth return.
export async function finishOAuth() {
  const raw = location.hash.replace(/^#/, '');
  if (!cloud() || !/(^|&)(access_token|error)=/.test(raw)) return null;
  const p = new URLSearchParams(raw);
  history.replaceState(null, '', location.pathname + location.search);
  if (p.get('error')) return errKey({ error_code: p.get('error_code'), error_description: p.get('error_description') });
  const token = p.get('access_token');
  try {
    const res = await fetch(`${CONFIG.supabaseUrl}/auth/v1/user`, { headers: { apikey: CONFIG.supabaseAnonKey, Authorization: `Bearer ${token}` } });
    const user = await res.json();
    if (!res.ok || !user.id) return 'auth.bad';
    await startSession(token, user); return 'ok';
  } catch { return 'msg.err'; }
}

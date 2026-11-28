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

export async function cloudSignIn(email, password, signup = false) {
  if (Date.now() < lockedUntil) return { error: 'msg.locked' };
  if (!cloud()) return { error: 'msg.err' };
  const { ok, json } = signup ? await gotrue('/signup', { email, password }) : await gotrue('/token?grant_type=password', { email, password });
  if (!ok || !json.access_token) {
    fails += 1; if (fails >= 5) { lockedUntil = Date.now() + 60000; fails = 0; }
    return { error: signup && ok ? 'auth.first' : 'auth.bad' };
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

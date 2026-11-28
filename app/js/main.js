import { TABLES, MODULES, MODULE_READ, DELETE_ROLES, ROLES } from './schema.js';
import { t, bi, num, money, getLang, setLang, initLang } from './i18n.js';
import { h, raw, mount, icon, toast, downloadCsv, barChart } from './ui.js';
import { cloud, validate, resetLocal } from './data.js';
import { CONFIG } from './config.js';
import { getSession, repo, can, restore, touch, idleExpired, signOut, demoSignIn, cloudSignIn, googleStart, finishOAuth } from './auth.js';

const $app = document.getElementById('app');
const $modal = document.getElementById('modal-root');
const state = { route: 'dashboard', tab: null, q: '', cache: {}, signup: false, navOpen: false, installEvt: null };

// ---------- theme ----------
function setTheme(v) { const r = document.documentElement; if (r.dataset.theme && r.dataset.theme !== v) { r.classList.add('theming'); setTimeout(() => r.classList.remove('theming'), 450); } r.dataset.theme = v; try { localStorage.setItem('rk.theme', v); } catch { /* ignore */ } }
(function initTheme() { let v = 'light'; try { v = localStorage.getItem('rk.theme') || (matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'); } catch { /* ignore */ } setTheme(v === 'dark' ? 'dark' : 'light'); })();

// ---------- helpers ----------
const colLabel = (c) => t(`col.${c.k}`);
function fmt(c, v) {
  if (v === null || v === undefined || v === '') return '—';
  if (c.type === 'enum') return t(`v.${v}`);
  if (c.bi) return bi(v);
  if (c.money) return money(v);
  if (c.type === 'int' || c.type === 'num') return num(v) + (c.suffix || '');
  return String(v);
}
function cell(c, row) {
  const v = row[c.k]; const text = fmt(c, v);
  if (c.badge) return h`<span class="badge ${c.badge[v] || 'neutral'}">${text}</span>`;
  if (c.mono) return h`<span class="mono">${text}</span>`;
  return text;
}
async function load(tbl, force = false) {
  if (force || !state.cache[tbl]) state.cache[tbl] = await repo().list(tbl);
  return state.cache[tbl];
}
function route() { const r = (location.hash.replace(/^#\/?/, '').split('?')[0]) || 'dashboard'; return MODULES.some((m) => m.key === r) ? r : 'dashboard'; }
const readable = (key) => !MODULE_READ[key] || can(MODULE_READ[key]);
const writable = (tbl) => can(TABLES[tbl].write);

// ---------- auth screen ----------
const googleIcon = () => raw('<svg width="18" height="18" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.2 9.1 3.6l6.8-6.8C35.9 2.4 30.4 0 24 0 14.6 0 6.5 5.4 2.6 13.2l7.9 6.1C12.4 13.6 17.7 9.5 24 9.5z"/><path fill="#4285F4" d="M46.5 24.5c0-1.6-.1-3.1-.4-4.5H24v9h12.7c-.6 3-2.2 5.5-4.7 7.2l7.6 5.9c4.4-4.1 6.9-10.1 6.9-17.6z"/><path fill="#FBBC05" d="M10.5 28.7a14.5 14.5 0 0 1 0-9.4l-7.9-6.1a24 24 0 0 0 0 21.6z"/><path fill="#34A853" d="M24 48c6.5 0 11.9-2.1 15.9-5.8l-7.6-5.9c-2.1 1.4-4.9 2.3-8.3 2.3-6.3 0-11.6-4.1-13.5-9.8l-7.9 6.1C6.5 42.6 14.6 48 24 48z"/></svg>');
function authView(msg = '') {
  const demo = !cloud();
  mount($app, h`
  <div class="auth-shell">
    <aside class="auth-art">
      <div class="logo"><div class="logo-mark">R</div><div><div class="logo-text">${t('app.name')}</div><div class="logo-sub">${t('app.tag')}</div></div></div>
      <div>
        <h1>${t('auth.hero')}</h1><p>${t('auth.heroSub')}</p>
        <ul class="auth-points">${['auth.p1', 'auth.p2', 'auth.p3'].map((k) => h`<li>${icon('check', 18)}<span>${t(k)}</span></li>`)}</ul>
      </div>
      <div class="small muted">© Rakiza</div>
    </aside>
    <main class="auth-form-wrap"><div class="auth-card">
      <div class="row-between"><h2>${t('auth.title')}</h2>
        <button class="btn sm ghost" data-action="lang">${icon('globe', 16)} ${getLang() === 'ar' ? t('en') : t('ar')}</button></div>
      <p class="sub">${t('auth.sub')}</p>
      ${msg ? h`<div class="alert danger mt-2" role="alert">${t(msg)}</div>` : ''}
      ${demo ? h`
        <div class="demo-note mt-2"><b>${t('auth.demoTitle')}</b><br>${t('auth.demoText')}</div>
        <div class="col mt-2"><div class="small muted">${t('auth.pickRole')}</div>
          ${ROLES.map((r) => h`<button class="btn block" data-action="demo" data-role="${r}">${t('role.' + r)}</button>`)}</div>`
      : h`
        <form id="login" class="col mt-2" autocomplete="on" novalidate>
          <div class="field"><label for="em">${t('auth.email')}</label><input class="input" id="em" type="email" autocomplete="username" required maxlength="120"></div>
          <div class="field"><label for="pw">${t('auth.password')}</label><input class="input" id="pw" type="password" autocomplete="${state.signup ? 'new-password' : 'current-password'}" required minlength="8" maxlength="72"></div>
          <button class="btn primary lg block" type="submit">${t('act.signin')}</button>
          ${CONFIG.googleAuth ? h`<div class="or"><span>${t('auth.or')}</span></div>
          <button class="btn block google" type="button" data-action="google">${googleIcon()}<span>${t('auth.google')}</span></button>` : ''}
          <p class="auth-foot">${t('auth.closedNote')}</p>
        </form>`}
    </div></main>
  </div>`);
}

// ---------- shell ----------
function shell(content, title) {
  const s = getSession();
  const nav = (m) => {
    if (!readable(m.key)) return '';
    const active = state.route === m.key ? ' active' : '';
    return h`<button class="nav-item${active}" data-action="nav" data-to="${m.key}" ${raw(state.route === m.key ? 'aria-current="page"' : '')}>${icon(m.icon)}<span>${t('mod.' + m.key)}</span></button>`;
  };
  const ops = MODULES.filter((m) => !['reports', 'settings'].includes(m.key));
  const sys = MODULES.filter((m) => ['reports', 'settings'].includes(m.key));
  mount($app, h`
  <div class="shell">
    <aside class="sidebar${state.navOpen ? ' open' : ''}" id="sidebar">
      <div class="logo"><div class="logo-mark">R</div><div><div class="logo-text">${t('app.name')}</div><div class="logo-sub">${t('app.tag')}</div></div></div>
      <div class="nav-group"><div class="nav-label">${t('nav.main')}</div>${ops.map(nav)}</div>
      <div class="nav-group"><div class="nav-label">${t('nav.system')}</div>${sys.map(nav)}</div>
      <div class="sidebar-foot"><div class="user-card"><div class="avatar">${(s.email[0] || '?').toUpperCase()}</div>
        <div class="grow"><div class="name truncate">${s.email}</div><div class="role">${t('role.' + s.role)}</div></div>
        <button class="icon-btn" data-action="signout" title="${t('act.signout')}" aria-label="${t('act.signout')}">${icon('logout', 16)}</button></div></div>
    </aside>
    ${state.navOpen ? h`<div class="scrim" data-action="navclose"></div>` : ''}
    <div class="main">
      <header class="topbar">
        <button class="icon-btn menu-btn" data-action="navtoggle" aria-label="menu">${icon('menu')}</button>
        <div class="topbar-title grow">${title}</div>
        ${state.installEvt ? h`<button class="btn sm" data-action="install">${icon('download', 16)} ${t('pwa.install')}</button>` : ''}
        <button class="btn sm ghost" data-action="lang">${icon('globe', 16)} ${getLang() === 'ar' ? t('en') : t('ar')}</button>
        <button class="icon-btn" data-action="theme" aria-label="theme">${icon(document.documentElement.dataset.theme === 'dark' ? 'sun' : 'moon')}</button>
      </header>
      <main class="content" id="view" tabindex="-1">${content}</main>
    </div>
  </div>`);
}

// ---------- dashboard ----------
async function dashboard() {
  const [wo, mat, inv, ins, mc, tk] = await Promise.all(['work_orders', 'materials', 'invoices', 'inspections', 'machines', 'maintenance_tickets'].map((x) => load(x)));
  const open = wo.filter((r) => r.status !== 'done').length;
  const output = wo.reduce((a, r) => a + (r.done || 0), 0);
  const low = mat.filter((r) => r.qty < r.reorder);
  const rev = inv.filter((r) => r.status === 'paid').reduce((a, r) => a + Number(r.amount), 0);
  const overdue = inv.filter((r) => r.status === 'overdue');
  const running = mc.filter((r) => r.status === 'running');
  const oee = running.length ? Math.round(running.reduce((a, r) => a + r.oee, 0) / running.length) : 0;
  const sampled = ins.reduce((a, r) => a + r.sampled, 0); const defects = ins.reduce((a, r) => a + r.defects, 0);
  const scrap = sampled ? ((defects / sampled) * 100).toFixed(1) : '0.0';
  const openTk = tk.filter((r) => r.status !== 'closed').length;
  const byDay = {}; wo.forEach((r) => { byDay[r.due] = (byDay[r.due] || 0) + (r.done || 0); });
  const days = Object.keys(byDay).sort().slice(-8).map((d) => ({ l: d.slice(5), v: byDay[d] }));
  const statuses = ['planned', 'in_progress', 'qc', 'done'];
  const kpi = (ic, label, value, sub = '') => h`<div class="card kpi"><div class="label"><span class="kicon">${icon(ic, 16)}</span>${label}</div><div class="value">${value}</div><div class="delta flat">${sub}</div></div>`;
  const alerts = [
    ...low.map((r) => ({ c: 'warn', m: `${t('alert.low')}: ${bi(r.name)} (${num(r.qty)}/${num(r.reorder)})` })),
    ...mc.filter((r) => r.status === 'down').map((r) => ({ c: 'danger', m: `${t('alert.down')}: ${bi(r.name)}` })),
    ...overdue.map((r) => ({ c: 'danger', m: `${t('alert.overdue')}: ${r.code}` })),
  ];
  return { title: t('mod.dashboard'), html: h`
    <div class="page-head"><div><h1>${t('dash.title')}</h1><div class="sub">${t('dash.sub')}</div></div></div>
    <div class="kpis">
      ${kpi('factory', t('kpi.openWo'), num(open))}${kpi('box', t('kpi.output'), num(output))}
      ${kpi('alert', t('kpi.lowStock'), num(low.length))}${kpi('tag', t('kpi.revenue'), money(rev))}
      ${kpi('chart', t('kpi.oee'), oee + '%')}${kpi('check', t('kpi.scrap'), scrap + '%')}
      ${kpi('tag', t('kpi.overdue'), num(overdue.length))}${kpi('wrench', t('kpi.tickets'), num(openTk))}
    </div>
    <div class="dash-grid mt-2">
      <div class="card"><div class="card-head"><h3>${t('chart.prod')}</h3></div><div class="card-body">${barChart(days)}</div></div>
      <div class="card"><div class="card-head"><h3>${t('chart.status')}</h3></div><div class="card-body stat-list">
        ${statuses.map((s) => { const n = wo.filter((r) => r.status === s).length; return h`<div><div class="row-between"><span>${t('v.' + s)}</span><b class="nums">${n}</b></div><div class="bar"><i data-w="${wo.length ? (n / wo.length) * 100 : 0}"></i></div></div>`; })}
      </div></div>
    </div>
    <div class="dash-grid equal mt-2">
      <div class="card"><div class="card-head"><h3>${t('chart.machines')}</h3></div><div class="card-body col">
        ${mc.map((r) => h`<div class="machine"><div class="row"><span class="dot-live ${r.status === 'running' ? 'run' : r.status === 'down' ? 'down' : r.status === 'maintenance' ? 'maint' : 'idle'}"></span><span class="name">${bi(r.name)}</span></div><span class="badge ${TABLES.machines.cols[3].badge[r.status]}">${t('v.' + r.status)}</span></div>`)}
      </div></div>
      <div class="card"><div class="card-head"><h3>${t('chart.alerts')}</h3></div><div class="card-body col">
        ${alerts.length ? alerts.map((a) => h`<div class="alert ${a.c}">${icon('alert', 16)}<span>${a.m}</span></div>`) : h`<div class="empty">${t('alert.none')}</div>`}
      </div></div>
    </div>` };
}

// ---------- generic table module ----------
async function moduleView(m) {
  const tab = state.tab && m.tables.includes(state.tab) ? state.tab : m.tables[0];
  const def = TABLES[tab]; const rows = await load(tab);
  const q = state.q.trim().toLowerCase();
  const shown = q ? rows.filter((r) => def.cols.some((c) => fmt(c, r[c.k]).toLowerCase().includes(q))) : rows;
  const canW = writable(tab); const canD = can(DELETE_ROLES);
  const canEdit = can(def.write.filter((r) => r !== 'operator'));
  return { title: t('mod.' + m.key), html: h`
    <div class="page-head"><div><h1>${t('mod.' + m.key)}</h1><div class="sub">${t('tbl.' + tab)} · ${num(rows.length)}</div></div>
      <div class="row">${canW ? h`<button class="btn primary" data-action="add" data-t="${tab}">${icon('plus', 16)} ${t('act.add')}</button>` : h`<span class="badge neutral">${t('msg.readonly')}</span>`}</div></div>
    ${m.tables.length > 1 ? h`<div class="tabs" role="tablist">${m.tables.map((x) => h`<button role="tab" class="${x === tab ? 'active' : ''}" data-action="tab" data-t="${x}">${t('tbl.' + x)}</button>`)}</div>` : ''}
    <div class="toolbar"><label class="searchbox">${icon('search', 16)}<input id="q" type="search" value="${state.q}" placeholder="${t('search.ph')}" maxlength="60" aria-label="${t('act.search')}"></label></div>
    <div class="card"><div class="table-wrap"><table class="tbl"><thead><tr>
      ${def.cols.map((c) => h`<th class="${c.type === 'int' || c.type === 'num' ? 'num' : ''}">${colLabel(c)}</th>`)}<th></th></tr></thead>
      <tbody>${shown.length ? shown.map((r) => h`<tr>${def.cols.map((c) => h`<td class="${c.type === 'int' || c.type === 'num' ? 'num' : ''}">${cell(c, r)}</td>`)}
        <td class="actions">${canEdit ? h`<button class="icon-btn" data-action="edit" data-t="${tab}" data-id="${r.id}" aria-label="${t('act.edit')}">${icon('edit', 16)}</button>` : ''}
        ${canD ? h`<button class="icon-btn" data-action="del" data-t="${tab}" data-id="${r.id}" aria-label="${t('act.delete')}">${icon('trash', 16)}</button>` : ''}</td></tr>`)
        : h`<tr><td colspan="${def.cols.length + 1}"><div class="empty">${t('msg.noData')}</div></td></tr>`}</tbody></table></div></div>` };
}

function openForm(tbl, row) {
  const def = TABLES[tbl];
  const field = (c) => {
    const v = row ? row[c.k] : (c.type === 'date' ? new Date().toISOString().slice(0, 10) : '');
    const common = `id="f-${c.k}" name="${c.k}"`;
    let input;
    if (c.type === 'enum') input = h`<select class="select" ${raw(common)}>${c.opts.map((o) => h`<option value="${o}" ${o === (v || c.opts[0]) ? 'selected' : ''}>${t('v.' + o)}</option>`)}</select>`;
    else if (c.type === 'date') input = h`<input class="input" type="date" ${raw(common)} value="${v}">`;
    else if (c.type === 'int' || c.type === 'num') input = h`<input class="input" type="number" inputmode="decimal" step="${c.type === 'int' ? 1 : 0.01}" min="${c.min ?? 0}" max="${c.max}" ${raw(common)} value="${v}">`;
    else input = h`<input class="input" type="text" maxlength="${c.max}" ${raw(common)} value="${v}" ${raw(c.bi ? 'placeholder="English | العربية"' : '')}>`;
    return h`<div class="field ${c.k === 'note' ? 'full' : ''}"><label for="f-${c.k}">${colLabel(c)}${c.req ? ' *' : ''}</label>${input}<div class="err" id="e-${c.k}"></div></div>`;
  };
  mount($modal, h`<div class="modal-backdrop" data-action="mclose"><form class="modal" id="rec" data-t="${tbl}" data-id="${row ? row.id : ''}" role="dialog" aria-modal="true" novalidate>
    <div class="modal-head"><h3>${row ? t('act.edit') : t('act.add')} · ${t('tbl.' + tbl)}</h3><button type="button" class="icon-btn" data-action="mclose" aria-label="${t('act.close')}">${icon('x')}</button></div>
    <div class="modal-body"><div class="form-grid">${def.cols.map(field)}</div></div>
    <div class="modal-foot"><button type="button" class="btn" data-action="mclose">${t('act.cancel')}</button><button class="btn primary" type="submit">${t('act.save')}</button></div></form></div>`);
  const first = $modal.querySelector('input,select'); if (first) first.focus();
}
const closeModal = () => { $modal.innerHTML = ''; };

// ---------- reports & settings ----------
async function reportsView() {
  const entries = Object.keys(TABLES);
  const counts = {}; for (const k of entries) counts[k] = (await load(k)).length;
  return { title: t('mod.reports'), html: h`<div class="page-head"><div><h1>${t('rep.title')}</h1><div class="sub">${t('rep.sub')}</div></div></div>
    <div class="grid kpis">${entries.map((k) => h`<div class="card pad col"><div class="t-main">${t('tbl.' + k)}</div><div class="t-sub">${num(counts[k])} ${t('rep.rows')}</div>
      <button class="btn sm" data-action="csv" data-t="${k}">${icon('download', 16)} ${t('act.export')}</button></div>`)}</div>` };
}
function settingsView() {
  const s = getSession();
  return { title: t('mod.settings'), html: h`<div class="page-head"><div><h1>${t('set.title')}</h1></div></div>
    <div class="dash-grid equal">
      <div class="card pad col"><h3>${t('set.lang')}</h3><div class="seg"><button class="${getLang() === 'ar' ? 'active' : ''}" data-action="setlang" data-v="ar">العربية</button><button class="${getLang() === 'en' ? 'active' : ''}" data-action="setlang" data-v="en">English</button></div>
        <h3 class="mt-2">${t('set.theme')}</h3><div class="seg"><button class="${document.documentElement.dataset.theme !== 'dark' ? 'active' : ''}" data-action="settheme" data-v="light">${t('set.light')}</button><button class="${document.documentElement.dataset.theme === 'dark' ? 'active' : ''}" data-action="settheme" data-v="dark">${t('set.dark')}</button></div></div>
      <div class="card pad col"><h3>${t('set.account')}</h3><div class="row-between"><span class="muted">${t('auth.email')}</span><b class="truncate">${s.email}</b></div>
        <div class="row-between"><span class="muted">${t('set.role')}</span><span class="badge brand">${t('role.' + s.role)}</span></div>
        <div class="row-between"><span class="muted">${t('set.mode')}</span><span class="small">${s.demo ? t('set.modeLocal') : t('set.modeCloud')}</span></div>
        <div class="alert info">${icon('shield', 16)}<span>${t('set.secText')}</span></div>
        ${s.demo ? h`<button class="btn danger sm" data-action="reset">${t('set.reset')}</button>` : ''}</div>
    </div>` };
}

// ---------- motion helpers ----------
function countUp(root) {
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  root.querySelectorAll('.kpi .value').forEach((el) => {
    const m = /^(\D*)([\d,]+)(.*)$/.exec(el.textContent.trim()); if (!m) return;
    const end = Number(m[2].replace(/,/g, '')); if (!Number.isFinite(end) || end < 2) return;
    const t0 = performance.now(), dur = 900;
    const step = (now) => { const p = Math.min(1, (now - t0) / dur), e = 1 - Math.pow(1 - p, 3); el.textContent = `${m[1]}${Math.round(end * e).toLocaleString('en-US')}${m[3]}`; if (p < 1) requestAnimationFrame(step); else el.textContent = `${m[1]}${m[2]}${m[3]}`; };
    requestAnimationFrame(step);
  });
}

// ---------- render loop ----------
let busy = false;
async function render(msg) {
  if (busy) return; busy = true;
  try {
    if (!getSession()) { authView(msg); return; }
    state.route = route();
    const m = MODULES.find((x) => x.key === state.route);
    let view;
    if (!readable(m.key)) view = { title: t('mod.' + m.key), html: h`<div class="card"><div class="empty">${icon('shield', 32)}<div>${t('msg.forbidden')}</div></div></div>` };
    else if (m.key === 'dashboard') view = await dashboard();
    else if (m.key === 'reports') view = await reportsView();
    else if (m.key === 'settings') view = settingsView();
    else view = await moduleView(m);
    shell(view.html, view.title);
    const vk = `${state.route}|${getLang()}|${state.tab || ''}`;
    if (vk !== state.vk) { state.vk = vk; const c = document.getElementById('view'); if (c) { c.classList.add('enter'); countUp(c); } }
    if (state.focusSearch) { const q = document.getElementById('q'); if (q) { q.focus(); q.setSelectionRange(q.value.length, q.value.length); } state.focusSearch = false; }
  } catch (e) {
    if (e && (e.status === 401 || e.status === 403)) { toast(t('msg.denied'), 'err'); if (e.status === 401) { signOut(); } }
    else toast(t('msg.err'), 'err');
    if (!getSession()) authView('');
  } finally { busy = false; }
}

// ---------- events ----------
document.addEventListener('click', async (ev) => {
  touch();
  const el = ev.target.closest('[data-action]'); if (!el) return;
  const a = el.dataset.action;
  if (a === 'mclose') { if (ev.target === el || el.tagName === 'BUTTON') closeModal(); return; }
  if (a === 'nav') { location.hash = `#/${el.dataset.to}`; state.tab = null; state.q = ''; state.navOpen = false; return render(); }
  if (a === 'navtoggle') { state.navOpen = !state.navOpen; return render(); }
  if (a === 'navclose') { state.navOpen = false; return render(); }
  if (a === 'lang' || a === 'setlang') { setLang(a === 'setlang' ? el.dataset.v : getLang() === 'ar' ? 'en' : 'ar'); return render(); }
  if (a === 'theme' || a === 'settheme') { setTheme(a === 'settheme' ? el.dataset.v : document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'); return render(); }
  if (a === 'demo') { if (demoSignIn(el.dataset.role)) { location.hash = '#/dashboard'; render(); } return; }
  if (a === 'google') return googleStart();
  if (a === 'toggle-signup') { state.signup = !state.signup; return render(); }
  if (a === 'signout') { signOut(); state.cache = {}; return render(); }
  if (a === 'tab') { state.tab = el.dataset.t; state.q = ''; return render(); }
  if (a === 'add') return openForm(el.dataset.t, null);
  if (a === 'edit') { const row = (state.cache[el.dataset.t] || []).find((r) => r.id === el.dataset.id); return row && openForm(el.dataset.t, row); }
  if (a === 'del') {
    if (!confirm(t('msg.confirmDelete'))) return;
    try { await repo().remove(el.dataset.t, el.dataset.id); await load(el.dataset.t, true); toast(t('msg.deleted')); } catch (e) { toast(e.status === 403 ? t('msg.denied') : t('msg.err'), 'err'); }
    return render();
  }
  if (a === 'csv') { const tbl = el.dataset.t; const def = TABLES[tbl]; const rows = await load(tbl); downloadCsv(`${tbl}.csv`, def.cols.map(colLabel), rows.map((r) => def.cols.map((c) => fmt(c, r[c.k])))); return; }
  if (a === 'reset') { resetLocal(); state.cache = {}; toast(t('msg.saved')); return render(); }
  if (a === 'install' && state.installEvt) { state.installEvt.prompt(); state.installEvt = null; return render(); }
});

document.addEventListener('submit', async (ev) => {
  ev.preventDefault(); touch();
  const f = ev.target;
  if (f.id === 'login') {
    const r = await cloudSignIn(f.querySelector('#em').value.trim(), f.querySelector('#pw').value, state.signup);
    if (r.ok) { location.hash = '#/dashboard'; return render(); }
    return render(r.error);
  }
  if (f.id === 'rec') {
    const tbl = f.dataset.t; const rid = f.dataset.id;
    const raw0 = {}; TABLES[tbl].cols.forEach((c) => { raw0[c.k] = f.elements[c.k].value; });
    const { errs, clean, ok } = validate(tbl, raw0);
    f.querySelectorAll('.err').forEach((n) => { n.textContent = ''; });
    if (!ok) { Object.entries(errs).forEach(([k, m]) => { const n = f.querySelector(`#e-${k}`); if (n) n.textContent = t(m); }); return; }
    try { rid ? await repo().update(tbl, rid, clean) : await repo().create(tbl, clean); await load(tbl, true); closeModal(); toast(t('msg.saved')); render(); }
    catch (e) { toast(e.status === 403 ? t('msg.denied') : t('msg.err'), 'err'); }
  }
});
document.addEventListener('input', (ev) => { touch(); if (ev.target.id === 'q') { state.q = ev.target.value.slice(0, 60); state.focusSearch = true; clearTimeout(state.qt); state.qt = setTimeout(render, 150); } });
document.addEventListener('keydown', (ev) => { touch(); if (ev.key === 'Escape') closeModal(); });
window.addEventListener('hashchange', () => render());
window.addEventListener('beforeinstallprompt', (e) => { e.preventDefault(); state.installEvt = e; if (getSession()) render(); });
setInterval(() => { if (idleExpired()) { signOut(); state.cache = {}; render(); toast(t('msg.session'), 'info'); } }, 30000);

// ---------- boot ----------
initLang(); restore();
finishOAuth().then((r) => render(r && r !== 'ok' ? r : undefined));
if ('serviceWorker' in navigator) navigator.serviceWorker.register('sw.js').catch(() => {});

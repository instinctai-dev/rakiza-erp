// Safe rendering: every interpolated value is HTML-escaped unless wrapped with raw().
class Raw { constructor(s) { this.s = s; } }
export const raw = (s) => new Raw(s);
const MAP = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;', '`': '&#96;' };
export const esc = (s) => String(s).replace(/[&<>"'`]/g, (c) => MAP[c]);
function render(v) {
  if (v instanceof Raw) return v.s;
  if (Array.isArray(v)) return v.map(render).join('');
  if (v === null || v === undefined || v === false) return '';
  return esc(v);
}
export function h(strs, ...vals) {
  let o = strs[0];
  vals.forEach((v, i) => { o += render(v) + strs[i + 1]; });
  return new Raw(o);
}
export function mount(el, tpl) {
  el.innerHTML = tpl instanceof Raw ? tpl.s : esc(tpl);
  // widths come from data-w so the CSP can stay free of inline styles
  el.querySelectorAll('[data-c]').forEach((n) => { n.style.background = n.dataset.c; });
  el.querySelectorAll('[data-w]').forEach((n) => { n.style.width = `${Math.max(0, Math.min(100, Number(n.dataset.w) || 0))}%`; });
}

const P = {
  home: 'M3 11l9-8 9 8v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z',
  factory: 'M3 21V9l6 4V9l6 4V5h3v16zM7 17h2m4 0h2',
  box: 'M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8',
  cart: 'M3 4h2l2.4 11h10.2L20 7H6M9 20a1 1 0 1 0 0-.01M17 20a1 1 0 1 0 0-.01',
  tag: 'M3 12V4h8l10 10-8 8zM7.5 8.5h.01',
  check: 'M4 12l5 5L20 6',
  wrench: 'M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.4 2.4-2.6-.7-.7-2.6z',
  users: 'M16 20v-1a4 4 0 0 0-4-4H7a4 4 0 0 0-4 4v1M9.5 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7M21 20v-1a4 4 0 0 0-3-3.9M16 4.2a3.5 3.5 0 0 1 0 6.6',
  chart: 'M4 20V10M10 20V4M16 20v-7M22 20H2',
  cog: 'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z',
  plus: 'M12 5v14M5 12h14', edit: 'M4 20h4L19 9l-4-4L4 16zM13 7l4 4', trash: 'M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3',
  search: 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM21 21l-4.3-4.3', menu: 'M4 6h16M4 12h16M4 18h16', x: 'M6 6l12 12M18 6L6 18',
  moon: 'M21 13A9 9 0 1 1 11 3a7 7 0 0 0 10 10z', sun: 'M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4',
  globe: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18',
  download: 'M12 3v12m0 0l-4-4m4 4l4-4M4 21h16', logout: 'M15 17l5-5-5-5M20 12H9M12 21H5a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h7',
  alert: 'M12 9v4M12 17h.01M10.3 3.9L2.4 18a2 2 0 0 0 1.7 3h15.8a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z',
  shield: 'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z',
  calendar: 'M4 6h16v14H4zM4 10h16M8 3v4M16 3v4', bell: 'M6 16V11a6 6 0 1 1 12 0v5l2 2H4zM10 21h4',
  up: 'M7 17L17 7M9 7h8v8', down: 'M17 7L7 17M15 17H7V9',
};
export const icon = (n, s = 18) => raw(`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${P[n] || ''}"/></svg>`);

export function toast(msg, kind = 'ok') {
  const root = document.getElementById('toast-root');
  const el = document.createElement('div');
  el.className = `toast ${kind}`;
  el.textContent = msg;
  root.appendChild(el);
  setTimeout(() => el.remove(), 3200);
}

export function downloadCsv(name, header, rows) {
  const cell = (v) => {
    let s = String(v ?? '');
    if (/^[=+\-@\t\r]/.test(s)) s = `'${s}`; // neutralise spreadsheet formula injection
    return `"${s.replace(/"/g, '""')}"`;
  };
  const body = [header, ...rows].map((r) => r.map(cell).join(',')).join('\r\n');
  const blob = new Blob(['\ufeff' + body], { type: 'text/csv;charset=utf-8' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = name;
  document.body.appendChild(a);
  a.click();
  setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 500);
}

// ---- tiny SVG charts (attributes only, no inline styles) ----
export function barChart(data, { w = 560, hgt = 200 } = {}) {
  const max = Math.max(1, ...data.map((d) => d.v));
  const pad = 26, bw = (w - pad) / data.length;
  const bars = data.map((d, i) => {
    const bh = Math.round(((hgt - 36) * d.v) / max);
    const x = pad + i * bw + bw * 0.18, y = hgt - 22 - bh;
    return `<rect class="bar" x="${x.toFixed(1)}" y="${y}" width="${(bw * 0.64).toFixed(1)}" height="${bh}" rx="6" fill="var(--brand)"><title>${esc(d.l)}: ${d.v}</title></rect><text x="${(x + bw * 0.32).toFixed(1)}" y="${hgt - 6}" text-anchor="middle">${esc(d.l)}</text>`;
  }).join('');
  const lines = [0, 0.5, 1].map((f) => `<line class="grid-line" x1="${pad}" x2="${w}" y1="${(hgt - 22 - (hgt - 36) * f).toFixed(1)}" y2="${(hgt - 22 - (hgt - 36) * f).toFixed(1)}"/>`).join('');
  return raw(`<div class="chart"><svg viewBox="0 0 ${w} ${hgt}" role="img"><g class="axis">${lines}${bars}</g></svg></div>`);
}

// ---- v2 charts ----
export function areaChart(data, { w = 640, hgt = 240 } = {}) {
  const padL = 36, padR = 10, padT = 14, padB = 26;
  const max = Math.max(1, ...data.map((d) => Math.max(d.v, d.v2 || 0)));
  const nice = Math.ceil(max / 4) * 4 || 4;
  const x = (i) => padL + (data.length < 2 ? 0 : (i * (w - padL - padR)) / (data.length - 1));
  const y = (v) => padT + (hgt - padT - padB) * (1 - v / nice);
  const path = (k) => data.map((d, i) => { const px = x(i), py = y(d[k] || 0); if (!i) return `M${px.toFixed(1)} ${py.toFixed(1)}`; const cx = (x(i - 1) + px) / 2; return `C${cx.toFixed(1)} ${y(data[i - 1][k] || 0).toFixed(1)} ${cx.toFixed(1)} ${py.toFixed(1)} ${px.toFixed(1)} ${py.toFixed(1)}`; }).join('');
  const area = (k) => `${path(k)}L${x(data.length - 1).toFixed(1)} ${hgt - padB}L${x(0).toFixed(1)} ${hgt - padB}Z`;
  const grid = [0, 1, 2, 3, 4].map((i) => { const v = (nice * i) / 4, py = y(v); return `<line class="grid-line" x1="${padL}" x2="${w - padR}" y1="${py.toFixed(1)}" y2="${py.toFixed(1)}"/><text class="axis-t" x="${padL - 6}" y="${(py + 3).toFixed(1)}" text-anchor="end">${v >= 1000 ? (v / 1000).toFixed(v % 1000 ? 1 : 0) + 'K' : Math.round(v)}</text>`; }).join('');
  const labels = data.map((d, i) => `<text class="axis-t" x="${x(i).toFixed(1)}" y="${hgt - 8}" text-anchor="middle">${esc(d.l)}</text>`).join('');
  const dots = (k, c) => data.map((d, i) => `<circle cx="${x(i).toFixed(1)}" cy="${y(d[k] || 0).toFixed(1)}" r="3.5" fill="var(--surface)" stroke="${c}" stroke-width="2"><title>${esc(d.l)}: ${d[k] || 0}</title></circle>`).join('');
  return raw(`<div class="chart"><svg viewBox="0 0 ${w} ${hgt}" role="img"><defs><linearGradient id="gA" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2f7bff" stop-opacity=".35"/><stop offset="1" stop-color="#2f7bff" stop-opacity="0"/></linearGradient><linearGradient id="gB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8b5cf6" stop-opacity=".28"/><stop offset="1" stop-color="#8b5cf6" stop-opacity="0"/></linearGradient></defs>${grid}${labels}<path d="${area('v')}" fill="url(#gA)"/><path d="${area('v2')}" fill="url(#gB)"/><path d="${path('v')}" fill="none" stroke="#2f7bff" stroke-width="2.5" stroke-linecap="round"/><path d="${path('v2')}" fill="none" stroke="#8b5cf6" stroke-width="2.5" stroke-linecap="round"/>${dots('v', '#2f7bff')}${dots('v2', '#8b5cf6')}</svg></div>`);
}
export function donut(segs, centerTop, centerSub) {
  const total = segs.reduce((a, s) => a + s.v, 0) || 1; const R = 62, C = 2 * Math.PI * R; let off = 0;
  const arcs = segs.map((s) => { const len = (s.v / total) * C; const a = `<circle cx="90" cy="90" r="${R}" fill="none" stroke="${s.c}" stroke-width="22" stroke-dasharray="${Math.max(0, len - 2).toFixed(2)} ${(C - Math.max(0, len - 2)).toFixed(2)}" stroke-dashoffset="${(-off).toFixed(2)}" transform="rotate(-90 90 90)"><title>${esc(s.l)}: ${s.v}</title></circle>`; off += len; return a; }).join('');
  return raw(`<svg class="donut" viewBox="0 0 180 180" role="img"><circle cx="90" cy="90" r="${R}" fill="none" stroke="var(--surface-3)" stroke-width="22"/>${arcs}<text class="d-top" x="90" y="92" text-anchor="middle">${esc(centerTop)}</text><text class="d-sub" x="90" y="110" text-anchor="middle">${esc(centerSub)}</text></svg>`);
}

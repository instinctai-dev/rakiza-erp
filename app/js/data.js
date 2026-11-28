import { TABLES } from './schema.js';
import { CONFIG } from './config.js';

export const cloud = () => /^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(CONFIG.supabaseUrl) && CONFIG.supabaseAnonKey.length > 20;

// ---------- validation (mirrors the SQL CHECK constraints) ----------
export function validate(table, rec) {
  const errs = {}; const clean = {};
  for (const c of TABLES[table].cols) {
    let v = rec[c.k];
    if (typeof v === 'string') v = v.trim();
    const empty = v === undefined || v === null || v === '';
    if (empty) { if (c.req) errs[c.k] = 'msg.required'; else clean[c.k] = c.type === 'enum' ? c.opts[0] : null; continue; }
    if (c.type === 'text') { if (v.length > c.max) errs[c.k] = 'msg.tooLong'; else clean[c.k] = v; }
    else if (c.type === 'int' || c.type === 'num') {
      const n = Number(v);
      if (!Number.isFinite(n) || (c.type === 'int' && !Number.isInteger(n)) || n < (c.min ?? 0) || n > c.max) errs[c.k] = 'msg.range'; else clean[c.k] = n;
    } else if (c.type === 'date') {
      if (!/^\d{4}-\d{2}-\d{2}$/.test(v) || Number.isNaN(Date.parse(v))) errs[c.k] = 'msg.badDate'; else clean[c.k] = v;
    } else if (c.type === 'enum') { if (!c.opts.includes(v)) errs[c.k] = 'msg.range'; else clean[c.k] = v; }
  }
  return { errs, clean, ok: Object.keys(errs).length === 0 };
}

// ---------- seed ----------
function rng(seed) { let s = seed; return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296); }
const day = (off) => { const d = new Date(); d.setDate(d.getDate() + off); return d.toISOString().slice(0, 10); };
const id = () => (crypto.randomUUID ? crypto.randomUUID() : `${Date.now()}-${Math.random().toString(16).slice(2)}`);

export function seed() {
  const r = rng(42); const pick = (a) => a[Math.floor(r() * a.length)]; const int = (a, b) => a + Math.floor(r() * (b - a + 1));
  const products = ['Steel sheet 2mm | صفائح صلب 2مم', 'Aluminium profile | بروفيل ألومنيوم', 'Plastic housing | غلاف بلاستيك', 'Copper wire 1.5mm | سلك نحاس 1.5مم', 'Packaging box | علبة تغليف', 'Electric motor 750W | موتور كهربائي 750 وات'];
  const suppliers = ['Delta Steel | دلتا للصلب', 'Nile Plastics | النيل للبلاستيك', 'Gulf Metals | الخليج للمعادن', 'Anatolia Parts | أناضول للقطع', 'Shenzhen Electro | شنجن للإلكترونيات', 'Rhein Tools | راين للأدوات'];
  const customers = ['Orascom Build | أوراسكوم للإنشاء', 'Al Ahram Trading | الأهرام للتجارة', 'Misr Appliances | مصر للأجهزة', 'Gulf Distribution | الخليج للتوزيع', 'Sahara Industries | الصحراء للصناعات'];
  const db = {};
  db.work_orders = Array.from({ length: 14 }, (_, i) => { const qty = int(200, 5000); const st = pick(['planned', 'in_progress', 'in_progress', 'qc', 'done', 'done']); return { code: `WO-${1040 + i}`, product: pick(products), qty, done: st === 'done' ? qty : st === 'planned' ? 0 : Math.floor(qty * (0.2 + r() * 0.7)), line: pick(['L1', 'L2', 'L3', 'L4']), status: st, due: day(int(-3, 14)) }; });
  const mats = [['STL-002', 'Steel coil 2mm | لفة صلب 2مم', 'kg', 18], ['ALU-110', 'Aluminium ingot | سبائك ألومنيوم', 'kg', 42], ['PLS-ABS', 'ABS granules | حبيبات ABS', 'kg', 9], ['CU-150', 'Copper wire spool | بكرة سلك نحاس', 'm', 6], ['BOX-M', 'Carton box M | كرتونة متوسطة', 'pcs', 2], ['MOT-750', 'Motor core 750W | قلب موتور', 'pcs', 310], ['BLT-M8', 'Bolt M8 | مسمار M8', 'pcs', 0.4], ['PNT-RED', 'Powder paint red | دهان بودرة أحمر', 'kg', 55]];
  db.materials = mats.map(([sku, name, unit, cost], i) => { const reorder = int(100, 600); return { sku, name, warehouse: pick(['WH-A', 'WH-B', 'WH-C']), qty: i % 3 === 0 ? int(20, reorder - 10) : int(reorder + 50, reorder * 6), reorder, unit, cost }; });
  db.stock_movements = Array.from({ length: 12 }, (_, i) => ({ date: day(-i), sku: pick(mats)[0], type: pick(['in', 'out', 'out', 'adjust']), qty: int(10, 400), note: pick(['Receiving', 'Issued to line', 'Cycle count', 'Return', '']) }));
  db.suppliers = suppliers.map((name, i) => ({ name, contact: `+20 10${int(10000000, 99999999)}`, country: ['EG', 'EG', 'SA', 'TR', 'CN', 'DE'][i], rating: int(3, 5) }));
  db.purchase_orders = Array.from({ length: 8 }, (_, i) => ({ code: `PO-${2200 + i}`, supplier: pick(suppliers), total: int(8, 240) * 1000, status: pick(['draft', 'ordered', 'ordered', 'received']), date: day(-int(0, 20)) }));
  db.customers = customers.map((name) => ({ name, contact: `sales@${name.split(' ')[0].toLowerCase()}.example`, city: pick(['Cairo', 'Alexandria', '10th of Ramadan', 'Giza', 'Port Said', 'Riyadh']) }));
  db.sales_orders = Array.from({ length: 9 }, (_, i) => ({ code: `SO-${5100 + i}`, customer: pick(customers), total: int(20, 600) * 1000, status: pick(['quote', 'confirmed', 'confirmed', 'shipped']), date: day(-int(0, 25)) }));
  db.invoices = Array.from({ length: 9 }, (_, i) => { const st = pick(['paid', 'paid', 'unpaid', 'overdue']); return { code: `INV-${9000 + i}`, customer: pick(customers), amount: int(20, 500) * 1000, status: st, due: day(st === 'overdue' ? -int(2, 20) : int(2, 30)) }; });
  db.inspections = Array.from({ length: 10 }, (_, i) => { const s = int(30, 200); const d = int(0, Math.floor(s * 0.08)); return { date: day(-i), product: pick(products), sampled: s, defects: d, result: d / s > 0.05 ? 'fail' : 'pass' }; });
  const mach = ['CNC Mill | ماكينة CNC', 'Injection Press | مكبس حقن', 'Laser Cutter | قاطع ليزر', 'Packing Robot | روبوت تغليف', 'Welding Cell | خلية لحام', 'Paint Booth | كابينة دهان'];
  db.machines = mach.map((name, i) => ({ code: `MC-${10 + i}`, name, line: ['L1', 'L1', 'L2', 'L3', 'L4', 'L4'][i], status: ['running', 'running', 'running', 'maintenance', 'down', 'idle'][i], oee: [86, 81, 90, 0, 0, 64][i] }));
  db.maintenance_tickets = Array.from({ length: 6 }, (_, i) => ({ machine: pick(mach), kind: pick(['preventive', 'breakdown', 'inspection']), priority: pick(['low', 'medium', 'high']), status: pick(['open', 'in_progress', 'closed']), opened: day(-i * 2) }));
  const names = ['Ahmed Samir | أحمد سمير', 'Mona Adel | منى عادل', 'Khaled Nabil | خالد نبيل', 'Sara Fathy | سارة فتحي', 'Omar Hassan | عمر حسن', 'Heba Ali | هبة علي', 'Youssef Tarek | يوسف طارق'];
  const jobs = ['Line operator | مشغل خط', 'Supervisor | مشرف', 'QC inspector | مفتش جودة', 'Technician | فني صيانة', 'Storekeeper | أمين مخزن'];
  db.employees = names.map((name) => ({ name, job: pick(jobs), dept: pick(['production', 'quality', 'maintenance', 'warehouse', 'admin']), shift: pick(['morning', 'evening', 'night']) }));
  for (const k of Object.keys(db)) db[k] = db[k].map((x) => ({ id: id(), created_at: new Date().toISOString(), ...x }));
  return db;
}

// ---------- repository interface: list / create / update / remove ----------
const KEY = 'rk.demo.v1';
function loadLocal() { try { const d = JSON.parse(localStorage.getItem(KEY)); if (d && d.work_orders) return d; } catch { /* corrupted or blocked */ } const d = seed(); saveLocal(d); return d; }
function saveLocal(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch { /* storage full or blocked */ } }
export function resetLocal() { try { localStorage.removeItem(KEY); } catch { /* ignore */ } }

export const localRepo = {
  async list(t) { return [...(loadLocal()[t] || [])].sort((a, b) => String(b.created_at).localeCompare(String(a.created_at))); },
  async create(t, rec) { const d = loadLocal(); const row = { id: id(), created_at: new Date().toISOString(), ...rec }; d[t].unshift(row); saveLocal(d); return row; },
  async update(t, rid, rec) { const d = loadLocal(); const i = d[t].findIndex((x) => x.id === rid); if (i < 0) throw new Error('not found'); d[t][i] = { ...d[t][i], ...rec }; saveLocal(d); return d[t][i]; },
  async remove(t, rid) { const d = loadLocal(); d[t] = d[t].filter((x) => x.id !== rid); saveLocal(d); },
};

export function supabaseRepo(getToken) {
  const base = `${CONFIG.supabaseUrl}/rest/v1`;
  const req = async (path, init = {}) => {
    const res = await fetch(base + path, { ...init, headers: { apikey: CONFIG.supabaseAnonKey, Authorization: `Bearer ${getToken()}`, 'Content-Type': 'application/json', Prefer: 'return=representation', ...(init.headers || {}) } });
    if (!res.ok) { const e = new Error(String(res.status)); e.status = res.status; throw e; }
    return res.status === 204 ? null : res.json();
  };
  const tbl = (t) => { if (!TABLES[t]) throw new Error('unknown table'); return t; };
  const uid = (v) => { if (!/^[0-9a-f-]{36}$/i.test(v)) throw new Error('bad id'); return v; };
  return {
    list: (t) => req(`/${tbl(t)}?select=*&order=created_at.desc&limit=500`),
    create: async (t, rec) => (await req(`/${tbl(t)}`, { method: 'POST', body: JSON.stringify(rec) }))[0],
    update: async (t, rid, rec) => (await req(`/${tbl(t)}?id=eq.${uid(rid)}`, { method: 'PATCH', body: JSON.stringify(rec) }))[0],
    remove: (t, rid) => req(`/${tbl(t)}?id=eq.${uid(rid)}`, { method: 'DELETE', headers: { Prefer: 'return=minimal' } }),
    roles: (userId) => req(`/user_roles?select=role&user_id=eq.${uid(userId)}`),
  };
}

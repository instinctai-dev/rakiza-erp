// Single source of truth for tables. The SQL migration is generated from this file (tools/gen-sql.mjs).
// text values flagged bi:true are stored as "English | العربية" and shown in the active language.

export const ROLES = ['admin', 'manager', 'supervisor', 'operator', 'viewer'];

const S = (opts) => opts; // readability helper

export const TABLES = {
  work_orders: {
    module: 'production', write: ['admin', 'manager', 'supervisor'],
    cols: [
      { k: 'code', type: 'text', req: true, max: 24, mono: true },
      { k: 'product', type: 'text', req: true, max: 80, bi: true },
      { k: 'qty', type: 'int', req: true, min: 1, max: 1000000 },
      { k: 'done', type: 'int', req: true, min: 0, max: 1000000 },
      { k: 'line', type: 'enum', opts: ['L1', 'L2', 'L3', 'L4'] },
      { k: 'status', type: 'enum', opts: ['planned', 'in_progress', 'qc', 'done'], badge: { planned: 'neutral', in_progress: 'info', qc: 'warn', done: 'ok' } },
      { k: 'due', type: 'date', req: true },
    ],
  },
  materials: {
    module: 'inventory', write: ['admin', 'manager', 'supervisor'],
    cols: [
      { k: 'sku', type: 'text', req: true, max: 24, mono: true },
      { k: 'name', type: 'text', req: true, max: 80, bi: true },
      { k: 'warehouse', type: 'enum', opts: ['WH-A', 'WH-B', 'WH-C'] },
      { k: 'qty', type: 'int', req: true, min: 0, max: 100000000 },
      { k: 'reorder', type: 'int', req: true, min: 0, max: 100000000 },
      { k: 'unit', type: 'enum', opts: ['kg', 'pcs', 'm', 'l'] },
      { k: 'cost', type: 'num', req: true, min: 0, max: 100000000 },
    ],
  },
  stock_movements: {
    module: 'inventory', write: ['admin', 'manager', 'supervisor', 'operator'],
    cols: [
      { k: 'date', type: 'date', req: true },
      { k: 'sku', type: 'text', req: true, max: 24, mono: true },
      { k: 'type', type: 'enum', opts: ['in', 'out', 'adjust'], badge: { in: 'ok', out: 'warn', adjust: 'info' } },
      { k: 'qty', type: 'int', req: true, min: 1, max: 100000000 },
      { k: 'note', type: 'text', max: 200 },
    ],
  },
  suppliers: {
    module: 'purchasing', write: ['admin', 'manager'],
    cols: [
      { k: 'name', type: 'text', req: true, max: 80, bi: true },
      { k: 'contact', type: 'text', max: 80 },
      { k: 'country', type: 'enum', opts: ['EG', 'SA', 'AE', 'TR', 'CN', 'DE'] },
      { k: 'rating', type: 'int', req: true, min: 1, max: 5 },
    ],
  },
  purchase_orders: {
    module: 'purchasing', write: ['admin', 'manager'],
    cols: [
      { k: 'code', type: 'text', req: true, max: 24, mono: true },
      { k: 'supplier', type: 'text', req: true, max: 80, bi: true },
      { k: 'total', type: 'num', req: true, min: 0, max: 1000000000, money: true },
      { k: 'status', type: 'enum', opts: ['draft', 'ordered', 'received', 'cancelled'], badge: { draft: 'neutral', ordered: 'info', received: 'ok', cancelled: 'danger' } },
      { k: 'date', type: 'date', req: true },
    ],
  },
  customers: {
    module: 'sales', write: ['admin', 'manager'],
    cols: [
      { k: 'name', type: 'text', req: true, max: 80, bi: true },
      { k: 'contact', type: 'text', max: 80 },
      { k: 'city', type: 'enum', opts: ['Cairo', 'Alexandria', '10th of Ramadan', 'Giza', 'Port Said', 'Riyadh'] },
    ],
  },
  sales_orders: {
    module: 'sales', write: ['admin', 'manager'],
    cols: [
      { k: 'code', type: 'text', req: true, max: 24, mono: true },
      { k: 'customer', type: 'text', req: true, max: 80, bi: true },
      { k: 'total', type: 'num', req: true, min: 0, max: 1000000000, money: true },
      { k: 'status', type: 'enum', opts: ['quote', 'confirmed', 'shipped', 'cancelled'], badge: { quote: 'neutral', confirmed: 'info', shipped: 'ok', cancelled: 'danger' } },
      { k: 'date', type: 'date', req: true },
    ],
  },
  invoices: {
    module: 'sales', write: ['admin', 'manager'],
    cols: [
      { k: 'code', type: 'text', req: true, max: 24, mono: true },
      { k: 'customer', type: 'text', req: true, max: 80, bi: true },
      { k: 'amount', type: 'num', req: true, min: 0, max: 1000000000, money: true },
      { k: 'status', type: 'enum', opts: ['unpaid', 'paid', 'overdue'], badge: { unpaid: 'warn', paid: 'ok', overdue: 'danger' } },
      { k: 'due', type: 'date', req: true },
    ],
  },
  inspections: {
    module: 'quality', write: ['admin', 'manager', 'supervisor', 'operator'],
    cols: [
      { k: 'date', type: 'date', req: true },
      { k: 'product', type: 'text', req: true, max: 80, bi: true },
      { k: 'sampled', type: 'int', req: true, min: 1, max: 100000 },
      { k: 'defects', type: 'int', req: true, min: 0, max: 100000 },
      { k: 'result', type: 'enum', opts: ['pass', 'fail'], badge: { pass: 'ok', fail: 'danger' } },
    ],
  },
  machines: {
    module: 'maintenance', write: ['admin', 'manager', 'supervisor'],
    cols: [
      { k: 'code', type: 'text', req: true, max: 24, mono: true },
      { k: 'name', type: 'text', req: true, max: 80, bi: true },
      { k: 'line', type: 'enum', opts: ['L1', 'L2', 'L3', 'L4'] },
      { k: 'status', type: 'enum', opts: ['running', 'idle', 'maintenance', 'down'], badge: { running: 'ok', idle: 'neutral', maintenance: 'warn', down: 'danger' } },
      { k: 'oee', type: 'int', req: true, min: 0, max: 100, suffix: '%' },
    ],
  },
  maintenance_tickets: {
    module: 'maintenance', write: ['admin', 'manager', 'supervisor', 'operator'],
    cols: [
      { k: 'machine', type: 'text', req: true, max: 80, bi: true },
      { k: 'kind', type: 'enum', opts: ['preventive', 'breakdown', 'inspection'] },
      { k: 'priority', type: 'enum', opts: ['low', 'medium', 'high'], badge: { low: 'neutral', medium: 'warn', high: 'danger' } },
      { k: 'status', type: 'enum', opts: ['open', 'in_progress', 'closed'], badge: { open: 'warn', in_progress: 'info', closed: 'ok' } },
      { k: 'opened', type: 'date', req: true },
    ],
  },
  employees: {
    module: 'hr', write: ['admin', 'manager', 'supervisor'],
    cols: [
      { k: 'name', type: 'text', req: true, max: 80, bi: true },
      { k: 'job', type: 'text', req: true, max: 60, bi: true },
      { k: 'dept', type: 'enum', opts: ['production', 'quality', 'maintenance', 'warehouse', 'admin'] },
      { k: 'shift', type: 'enum', opts: ['morning', 'evening', 'night'] },
    ],
  },
};

export const MODULES = [
  { key: 'dashboard', icon: 'home', tables: [] },
  { key: 'production', icon: 'factory', tables: ['work_orders'] },
  { key: 'inventory', icon: 'box', tables: ['materials', 'stock_movements'] },
  { key: 'purchasing', icon: 'cart', tables: ['suppliers', 'purchase_orders'] },
  { key: 'sales', icon: 'tag', tables: ['customers', 'sales_orders', 'invoices'] },
  { key: 'quality', icon: 'check', tables: ['inspections'] },
  { key: 'maintenance', icon: 'wrench', tables: ['machines', 'maintenance_tickets'] },
  { key: 'hr', icon: 'users', tables: ['employees'] },
  { key: 'reports', icon: 'chart', tables: [] },
  { key: 'settings', icon: 'cog', tables: [] },
];

// Who may open which module (UI guard; the database enforces the real rule with RLS).
export const MODULE_READ = { settings: ['admin', 'manager'], reports: ['admin', 'manager', 'supervisor'] };
export const DELETE_ROLES = ['admin', 'manager'];
export { S };

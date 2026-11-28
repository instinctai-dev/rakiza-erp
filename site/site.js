const D = {
  en: { brand: 'Rakiza ERP', 'nav.features': 'Features', 'nav.security': 'Security', 'cta.open': 'Open the app', 'hero.pill': 'Arabic / English · PWA · works offline',
    'hero.h1': 'Every factory operation in one system', 'hero.p': 'Production, inventory, purchasing, sales, quality, maintenance and HR, with a live dashboard and exportable reports.',
    'cta.demo': 'Try the demo', 'cta.more': 'Learn more', 'f.h': 'Connected modules', 'f1.t': 'Production', 'f1.p': 'Work orders, lines, completed quantities and due dates.',
    'f2.t': 'Inventory and purchasing', 'f2.p': 'Stock levels, minimums, movements, suppliers and purchase orders.', 'f3.t': 'Sales and invoices', 'f3.p': 'Customers, orders, paid and overdue invoices.',
    'f4.t': 'Quality and maintenance', 'f4.p': 'Inspections, defect rate, OEE and maintenance orders.', 'f5.t': 'HR', 'f5.p': 'Employees and shifts with role-based access.',
    'f6.t': 'Reports', 'f6.p': 'CSV export, filters and quick search.', 's.h': 'Secure by design', 's1': 'Row Level Security policies on every table',
    's2': 'Role-based access (admin, manager, supervisor, operator, viewer)', 's3': 'Strict Content Security Policy and no third-party scripts',
    's4': 'Audit log, lockout after failed sign-ins, and idle session timeout',
    st1: 'Connected modules', st2: 'Roles and permissions', st3: 'Languages, RTL ready', 'c.h': 'Ready to see your factory on one dashboard?', 'cta.demo2': 'Open the demo' },
};
const root = document.documentElement;
const ar = {}; document.querySelectorAll('[data-i18n]').forEach((e) => { ar[e.dataset.i18n] = e.textContent; });
D.ar = ar;
const btn = document.getElementById('lang');
function set(l) {
  root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr'; btn.textContent = l === 'ar' ? 'English' : 'العربية';
  document.querySelectorAll('[data-i18n]').forEach((e) => { e.textContent = D[l][e.dataset.i18n]; });
  try { localStorage.setItem('rk.site.lang', l); } catch { /* ignore */ }
}
btn.addEventListener('click', () => set(root.lang === 'ar' ? 'en' : 'ar'));
let saved = null; try { saved = localStorage.getItem('rk.site.lang'); } catch { /* ignore */ }
if (saved === 'en') set('en');

const tb = document.getElementById('theme');
function theme(v) { root.dataset.theme = v; try { localStorage.setItem('rk.site.theme', v); } catch { /* ignore */ } }
tb.addEventListener('click', () => theme(root.dataset.theme === 'dark' ? 'light' : 'dark'));
let th = null; try { th = localStorage.getItem('rk.site.theme'); } catch { /* ignore */ }
theme(th || (matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'));

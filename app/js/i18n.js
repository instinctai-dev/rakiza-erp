const dict = {
  en: {
    'app.name': 'Rakiza ERP', 'app.tag': 'Factory resource planning',
    'a11y.skip': 'Skip to content',
    'nav.main': 'Operations', 'nav.system': 'System',
    'mod.dashboard': 'Dashboard', 'mod.production': 'Production', 'mod.inventory': 'Inventory', 'mod.purchasing': 'Purchasing',
    'mod.sales': 'Sales', 'mod.quality': 'Quality', 'mod.maintenance': 'Maintenance', 'mod.hr': 'HR & shifts',
    'mod.reports': 'Reports', 'mod.settings': 'Settings',
    'tbl.work_orders': 'Work orders', 'tbl.materials': 'Materials', 'tbl.stock_movements': 'Stock movements', 'tbl.suppliers': 'Suppliers',
    'tbl.purchase_orders': 'Purchase orders', 'tbl.customers': 'Customers', 'tbl.sales_orders': 'Sales orders', 'tbl.invoices': 'Invoices',
    'tbl.inspections': 'Inspections', 'tbl.machines': 'Machines', 'tbl.maintenance_tickets': 'Maintenance tickets', 'tbl.employees': 'Employees',
    'col.code': 'Code', 'col.product': 'Product', 'col.qty': 'Quantity', 'col.done': 'Completed', 'col.line': 'Line', 'col.status': 'Status', 'col.due': 'Due date',
    'col.sku': 'SKU', 'col.name': 'Name', 'col.warehouse': 'Warehouse', 'col.reorder': 'Reorder level', 'col.unit': 'Unit', 'col.cost': 'Unit cost',
    'col.date': 'Date', 'col.type': 'Type', 'col.note': 'Note', 'col.contact': 'Contact', 'col.country': 'Country', 'col.rating': 'Rating',
    'col.supplier': 'Supplier', 'col.total': 'Total', 'col.city': 'City', 'col.customer': 'Customer', 'col.amount': 'Amount',
    'col.sampled': 'Sampled', 'col.defects': 'Defects', 'col.result': 'Result', 'col.oee': 'OEE', 'col.machine': 'Machine', 'col.kind': 'Kind',
    'col.priority': 'Priority', 'col.opened': 'Opened', 'col.job': 'Job title', 'col.dept': 'Department', 'col.shift': 'Shift',
    'v.planned': 'Planned', 'v.in_progress': 'In progress', 'v.qc': 'In QC', 'v.done': 'Done', 'v.draft': 'Draft', 'v.ordered': 'Ordered',
    'v.received': 'Received', 'v.cancelled': 'Cancelled', 'v.quote': 'Quotation', 'v.confirmed': 'Confirmed', 'v.shipped': 'Shipped',
    'v.unpaid': 'Unpaid', 'v.paid': 'Paid', 'v.overdue': 'Overdue', 'v.pass': 'Pass', 'v.fail': 'Fail', 'v.running': 'Running', 'v.idle': 'Idle',
    'v.maintenance': 'Maintenance', 'v.down': 'Down', 'v.low': 'Low', 'v.medium': 'Medium', 'v.high': 'High', 'v.open': 'Open', 'v.closed': 'Closed',
    'v.L1': 'L1', 'v.L2': 'L2', 'v.L3': 'L3', 'v.L4': 'L4', 'v.in': 'In', 'v.out': 'Out', 'v.adjust': 'Adjustment', 'v.preventive': 'Preventive', 'v.breakdown': 'Breakdown', 'v.inspection': 'Inspection',
    'v.production': 'Production', 'v.quality': 'Quality', 'v.warehouse': 'Warehouse', 'v.admin': 'Administration',
    'v.morning': 'Morning', 'v.evening': 'Evening', 'v.night': 'Night',
    'v.EG': 'Egypt', 'v.SA': 'Saudi Arabia', 'v.AE': 'UAE', 'v.TR': 'Turkey', 'v.CN': 'China', 'v.DE': 'Germany',
    'v.Cairo': 'Cairo', 'v.Alexandria': 'Alexandria', 'v.10th of Ramadan': '10th of Ramadan', 'v.Giza': 'Giza', 'v.Port Said': 'Port Said', 'v.Riyadh': 'Riyadh',
    'v.kg': 'kg', 'v.pcs': 'pcs', 'v.m': 'm', 'v.l': 'L',
    'role.admin': 'Admin', 'role.manager': 'Manager', 'role.supervisor': 'Supervisor', 'role.operator': 'Operator', 'role.viewer': 'Viewer',
    'act.add': 'Add', 'act.edit': 'Edit', 'act.delete': 'Delete', 'act.save': 'Save', 'act.cancel': 'Cancel', 'act.search': 'Search', 'act.export': 'Export CSV',
    'act.signout': 'Sign out', 'act.signin': 'Sign in', 'act.signup': 'Create account', 'act.close': 'Close',
    'msg.saved': 'Saved', 'msg.deleted': 'Deleted', 'msg.confirmDelete': 'Delete this record? This cannot be undone.', 'msg.noData': 'No records yet',
    'msg.readonly': 'Your role is read-only here', 'msg.forbidden': 'Your role cannot open this page', 'msg.required': 'Required', 'msg.range': 'Value out of range',
    'msg.tooLong': 'Too long', 'msg.badDate': 'Invalid date', 'msg.err': 'Something went wrong', 'msg.denied': 'Not allowed for your role',
    'msg.locked': 'Too many attempts. Try again in a minute.', 'msg.session': 'Signed out after 30 minutes of inactivity',
    'auth.title': 'Sign in', 'auth.sub': 'Use your Rakiza account', 'auth.email': 'Email', 'auth.password': 'Password',
    'auth.demoTitle': 'Demo mode', 'auth.demoText': 'No backend is connected, so data lives in this browser only. Pick a role to explore. Connect Supabase for real accounts (see README).',
    'auth.pickRole': 'Continue as', 'auth.hero': 'Run the whole factory from one place', 'auth.heroSub': 'Production, inventory, purchasing, sales, quality and maintenance in Arabic and English.',
    'auth.p1': 'Row Level Security and role-based access', 'auth.p2': 'Works offline as an installable app', 'auth.p3': 'Full audit log of every change',
    'auth.bad': 'Wrong email or password', 'auth.closed': 'Sign-ups are closed. Ask the admin to add you.', 'auth.confirm': 'Check your email and confirm your address first.', 'auth.rate': 'Too many attempts. Try again in a few minutes.', 'auth.or': 'or', 'auth.google': 'Continue with Google', 'auth.closedNote': 'Accounts are created by the system admin.', 'auth.first': 'The first account created becomes Admin.',
    'dash.title': 'Factory overview', 'dash.sub': 'Live snapshot of operations',
    'kpi.openWo': 'Open work orders', 'kpi.output': 'Units completed', 'kpi.lowStock': 'Low stock items', 'kpi.revenue': 'Paid invoices',
    'kpi.oee': 'Average OEE', 'kpi.scrap': 'Defect rate', 'kpi.overdue': 'Overdue invoices', 'kpi.tickets': 'Open maintenance',
    'chart.prod': 'Production by day', 'chart.status': 'Work orders by status', 'chart.machines': 'Machines', 'chart.alerts': 'Alerts',
    'alert.low': 'Below reorder level', 'alert.down': 'Machine down', 'alert.overdue': 'Invoice overdue', 'alert.none': 'No alerts',
    'rep.title': 'Reports', 'rep.sub': 'Export any table to CSV', 'rep.rows': 'rows',
    'set.title': 'Settings', 'set.lang': 'Language', 'set.theme': 'Theme', 'set.light': 'Light', 'set.dark': 'Dark', 'set.account': 'Account',
    'set.mode': 'Data mode', 'set.modeLocal': 'Local demo data (this browser)', 'set.modeCloud': 'Supabase (shared, secured by RLS)', 'set.reset': 'Reset demo data',
    'set.role': 'Role', 'set.sec': 'Security', 'set.secText': 'Roles are enforced by the database (RLS). The UI only hides what you cannot use.',
    'pwa.install': 'Install app', 'ar': 'العربية', 'en': 'English', 'unit.currency': 'EGP', 'search.ph': 'Search…',
  },
  ar: {
    'app.name': 'نظام ركيزة', 'app.tag': 'تخطيط موارد المصانع',
    'a11y.skip': 'تخطي إلى المحتوى',
    'nav.main': 'العمليات', 'nav.system': 'النظام',
    'mod.dashboard': 'لوحة التحكم', 'mod.production': 'الإنتاج', 'mod.inventory': 'المخزون', 'mod.purchasing': 'المشتريات',
    'mod.sales': 'المبيعات', 'mod.quality': 'الجودة', 'mod.maintenance': 'الصيانة', 'mod.hr': 'الموظفون والورديات',
    'mod.reports': 'التقارير', 'mod.settings': 'الإعدادات',
    'tbl.work_orders': 'أوامر التشغيل', 'tbl.materials': 'الخامات', 'tbl.stock_movements': 'حركة المخزون', 'tbl.suppliers': 'الموردون',
    'tbl.purchase_orders': 'أوامر الشراء', 'tbl.customers': 'العملاء', 'tbl.sales_orders': 'أوامر البيع', 'tbl.invoices': 'الفواتير',
    'tbl.inspections': 'الفحوصات', 'tbl.machines': 'الماكينات', 'tbl.maintenance_tickets': 'تذاكر الصيانة', 'tbl.employees': 'الموظفون',
    'col.code': 'الكود', 'col.product': 'المنتج', 'col.qty': 'الكمية', 'col.done': 'المنجز', 'col.line': 'الخط', 'col.status': 'الحالة', 'col.due': 'تاريخ الاستحقاق',
    'col.sku': 'رمز الصنف', 'col.name': 'الاسم', 'col.warehouse': 'المخزن', 'col.reorder': 'حد إعادة الطلب', 'col.unit': 'الوحدة', 'col.cost': 'تكلفة الوحدة',
    'col.date': 'التاريخ', 'col.type': 'النوع', 'col.note': 'ملاحظة', 'col.contact': 'التواصل', 'col.country': 'الدولة', 'col.rating': 'التقييم',
    'col.supplier': 'المورد', 'col.total': 'الإجمالي', 'col.city': 'المدينة', 'col.customer': 'العميل', 'col.amount': 'المبلغ',
    'col.sampled': 'العينة', 'col.defects': 'العيوب', 'col.result': 'النتيجة', 'col.oee': 'الكفاءة الكلية', 'col.machine': 'الماكينة', 'col.kind': 'النوع',
    'col.priority': 'الأولوية', 'col.opened': 'تاريخ الفتح', 'col.job': 'المسمى الوظيفي', 'col.dept': 'القسم', 'col.shift': 'الوردية',
    'v.planned': 'مخطط', 'v.in_progress': 'قيد التنفيذ', 'v.qc': 'في الجودة', 'v.done': 'مكتمل', 'v.draft': 'مسودة', 'v.ordered': 'تم الطلب',
    'v.received': 'تم الاستلام', 'v.cancelled': 'ملغي', 'v.quote': 'عرض سعر', 'v.confirmed': 'مؤكد', 'v.shipped': 'تم الشحن',
    'v.unpaid': 'غير مدفوعة', 'v.paid': 'مدفوعة', 'v.overdue': 'متأخرة', 'v.pass': 'ناجح', 'v.fail': 'راسب', 'v.running': 'يعمل', 'v.idle': 'متوقف مؤقتا',
    'v.maintenance': 'في الصيانة', 'v.down': 'معطل', 'v.low': 'منخفضة', 'v.medium': 'متوسطة', 'v.high': 'عالية', 'v.open': 'مفتوحة', 'v.closed': 'مغلقة',
    'v.L1': 'خط 1', 'v.L2': 'خط 2', 'v.L3': 'خط 3', 'v.L4': 'خط 4', 'v.in': 'وارد', 'v.out': 'صادر', 'v.adjust': 'تسوية', 'v.preventive': 'وقائية', 'v.breakdown': 'عطل', 'v.inspection': 'فحص',
    'v.production': 'الإنتاج', 'v.quality': 'الجودة', 'v.warehouse': 'المخازن', 'v.admin': 'الإدارة',
    'v.morning': 'صباحية', 'v.evening': 'مسائية', 'v.night': 'ليلية',
    'v.EG': 'مصر', 'v.SA': 'السعودية', 'v.AE': 'الإمارات', 'v.TR': 'تركيا', 'v.CN': 'الصين', 'v.DE': 'ألمانيا',
    'v.Cairo': 'القاهرة', 'v.Alexandria': 'الإسكندرية', 'v.10th of Ramadan': 'العاشر من رمضان', 'v.Giza': 'الجيزة', 'v.Port Said': 'بورسعيد', 'v.Riyadh': 'الرياض',
    'v.kg': 'كجم', 'v.pcs': 'قطعة', 'v.m': 'متر', 'v.l': 'لتر',
    'role.admin': 'مدير النظام', 'role.manager': 'مدير', 'role.supervisor': 'مشرف', 'role.operator': 'مشغل', 'role.viewer': 'مشاهد',
    'act.add': 'إضافة', 'act.edit': 'تعديل', 'act.delete': 'حذف', 'act.save': 'حفظ', 'act.cancel': 'إلغاء', 'act.search': 'بحث', 'act.export': 'تصدير CSV',
    'act.signout': 'تسجيل الخروج', 'act.signin': 'تسجيل الدخول', 'act.signup': 'إنشاء حساب', 'act.close': 'إغلاق',
    'msg.saved': 'تم الحفظ', 'msg.deleted': 'تم الحذف', 'msg.confirmDelete': 'حذف هذا السجل؟ لا يمكن التراجع.', 'msg.noData': 'لا توجد سجلات بعد',
    'msg.readonly': 'صلاحيتك للقراءة فقط هنا', 'msg.forbidden': 'صلاحيتك لا تسمح بفتح هذه الصفحة', 'msg.required': 'مطلوب', 'msg.range': 'القيمة خارج النطاق',
    'msg.tooLong': 'النص طويل جدا', 'msg.badDate': 'تاريخ غير صالح', 'msg.err': 'حدث خطأ ما', 'msg.denied': 'غير مسموح لصلاحيتك',
    'msg.locked': 'محاولات كثيرة. حاول بعد دقيقة.', 'msg.session': 'تم تسجيل الخروج بعد 30 دقيقة من عدم النشاط',
    'auth.title': 'تسجيل الدخول', 'auth.sub': 'استخدم حسابك في ركيزة', 'auth.email': 'البريد الإلكتروني', 'auth.password': 'كلمة المرور',
    'auth.demoTitle': 'وضع تجريبي', 'auth.demoText': 'لا يوجد خادم متصل، فالبيانات تُحفظ في هذا المتصفح فقط. اختر صلاحية للتجربة. اربط Supabase للحسابات الحقيقية (انظر README).',
    'auth.pickRole': 'المتابعة بصلاحية', 'auth.hero': 'أدر المصنع كله من مكان واحد', 'auth.heroSub': 'الإنتاج والمخزون والمشتريات والمبيعات والجودة والصيانة بالعربية والإنجليزية.',
    'auth.p1': 'أمان على مستوى الصفوف وصلاحيات بالأدوار', 'auth.p2': 'يعمل بدون إنترنت كتطبيق قابل للتثبيت', 'auth.p3': 'سجل تدقيق كامل لكل تعديل',
    'auth.bad': 'البريد أو كلمة المرور غير صحيحة', 'auth.closed': 'التسجيل مقفول. اطلب من مدير النظام يضيفك.', 'auth.confirm': 'افتح بريدك وأكّد الإيميل الأول.', 'auth.rate': 'محاولات كتير. جرّب بعد دقائق.', 'auth.or': 'أو', 'auth.google': 'المتابعة بحساب Google', 'auth.closedNote': 'الحسابات بينشئها مدير النظام.', 'auth.first': 'أول حساب يتم إنشاؤه يصبح مدير النظام.',
    'dash.title': 'نظرة عامة على المصنع', 'dash.sub': 'لقطة حية للعمليات',
    'kpi.openWo': 'أوامر تشغيل مفتوحة', 'kpi.output': 'وحدات مكتملة', 'kpi.lowStock': 'أصناف مخزونها منخفض', 'kpi.revenue': 'فواتير مدفوعة',
    'kpi.oee': 'متوسط الكفاءة الكلية', 'kpi.scrap': 'نسبة العيوب', 'kpi.overdue': 'فواتير متأخرة', 'kpi.tickets': 'صيانة مفتوحة',
    'chart.prod': 'الإنتاج حسب اليوم', 'chart.status': 'أوامر التشغيل حسب الحالة', 'chart.machines': 'الماكينات', 'chart.alerts': 'التنبيهات',
    'alert.low': 'أقل من حد إعادة الطلب', 'alert.down': 'ماكينة معطلة', 'alert.overdue': 'فاتورة متأخرة', 'alert.none': 'لا توجد تنبيهات',
    'rep.title': 'التقارير', 'rep.sub': 'صدّر أي جدول إلى CSV', 'rep.rows': 'سجل',
    'set.title': 'الإعدادات', 'set.lang': 'اللغة', 'set.theme': 'المظهر', 'set.light': 'فاتح', 'set.dark': 'داكن', 'set.account': 'الحساب',
    'set.mode': 'وضع البيانات', 'set.modeLocal': 'بيانات تجريبية محلية (هذا المتصفح)', 'set.modeCloud': 'Supabase (مشترك ومحمي بـ RLS)', 'set.reset': 'إعادة ضبط البيانات التجريبية',
    'set.role': 'الصلاحية', 'set.sec': 'الأمان', 'set.secText': 'الصلاحيات تفرضها قاعدة البيانات (RLS). الواجهة تخفي فقط ما لا يمكنك استخدامه.',
    'pwa.install': 'تثبيت التطبيق', 'ar': 'العربية', 'en': 'English', 'unit.currency': 'ج.م', 'search.ph': 'بحث…',
  },
};

let lang = 'ar';
export const getLang = () => lang;
export function setLang(l) {
  lang = l === 'en' ? 'en' : 'ar';
  try { localStorage.setItem('rk.lang', lang); } catch { /* storage may be blocked */ }
  document.documentElement.lang = lang;
  document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
}
export function initLang() {
  let l = null;
  try { l = localStorage.getItem('rk.lang'); } catch { /* storage may be blocked */ }
  setLang(l === 'en' || l === 'ar' ? l : 'ar');
}
export const t = (k) => dict[lang][k] ?? dict.en[k] ?? k;
// "English | العربية" values
export function bi(v) {
  const s = String(v ?? '');
  const i = s.indexOf(' | ');
  if (i < 0) return s;
  return lang === 'ar' ? s.slice(i + 3) : s.slice(0, i);
}
export const num = (n) => new Intl.NumberFormat('en-US').format(n ?? 0);
export const money = (n) => `${num(Math.round((n ?? 0) * 100) / 100)} ${t('unit.currency')}`;

Object.assign(dict.en, {
  'search.global': 'Search orders, materials, customers…', 'hero.t1': 'Your factory,', 'hero.t2': 'under full control', 'hero.sub': 'Production · Inventory · Sales · Quality, live in one place',
  'hero.c1': 'Real-time tracking', 'hero.c2': 'Role-based access', 'hero.c3': 'Works offline',
  'of': 'of', 'ofplan': 'of plan', 'needs': 'Needs attention', 'allgood': 'All good', 'invs': 'invoices', 'running': 'running',
  'lg.done': 'Completed', 'lg.plan': 'Planned', 'lg.orders': 'orders', 'viewall': 'View all', 'quick': 'Quick actions', 'recent': 'Recent activity',
  'qa.wo': 'Work orders', 'qa.stock': 'Inventory', 'qa.invoice': 'Invoices', 'qa.ticket': 'Maintenance', 'qa.po': 'Purchasing', 'qa.reports': 'Reports',
});
Object.assign(dict.ar, {
  'search.global': 'ابحث عن أمر تشغيل، خامة، عميل…', 'hero.t1': 'مصنعك،', 'hero.t2': 'تحت السيطرة الكاملة', 'hero.sub': 'الإنتاج · المخزون · المبيعات · الجودة، كلها لحظيًا في مكان واحد',
  'hero.c1': 'تتبع لحظي', 'hero.c2': 'صلاحيات حسب الدور', 'hero.c3': 'يعمل بدون إنترنت',
  'of': 'من', 'ofplan': 'من الخطة', 'needs': 'يحتاج متابعة', 'allgood': 'كله تمام', 'invs': 'فاتورة', 'running': 'تعمل',
  'lg.done': 'مكتمل', 'lg.plan': 'مخطط', 'lg.orders': 'أمر', 'viewall': 'عرض الكل', 'quick': 'إجراءات سريعة', 'recent': 'آخر النشاطات',
  'qa.wo': 'أوامر التشغيل', 'qa.stock': 'المخزون', 'qa.invoice': 'الفواتير', 'qa.ticket': 'الصيانة', 'qa.po': 'المشتريات', 'qa.reports': 'التقارير',
});

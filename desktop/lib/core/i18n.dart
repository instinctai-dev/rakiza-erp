import 'dart:convert';
import 'package:flutter/services.dart';

const _en = <String, String>{
  'hero.welcome': 'WELCOME TO RAKIZA',
  'hero.title': 'Efficient Factory Management for Your Business',
  'hero.sub': 'Production, inventory, purchasing, sales and quality in one offline desktop app.',
  'hero.f1': 'Works offline', 'hero.f2': 'Auto backups', 'hero.f3': 'Arabic & English', 'hero.f4': 'Export anywhere',
  'kpi.ofTotal': 'of {n} total', 'kpi.running': '{n} machines running', 'kpi.units': '{n} units completed', 'kpi.invoices': '{n} invoices paid',
  'chart.completed': 'Completed', 'chart.planned': 'Planned', 'chart.byCategory': 'Work orders by status', 'chart.orders': 'orders',
  'dash.recentWo': 'Recent work orders', 'dash.quick': 'Quick actions', 'dash.activity': 'Recent activity', 'dash.viewAll': 'View all',
  'dash.noActivity': 'No activity yet',
  'qa.wo': 'New work order', 'qa.mat': 'Add material', 'qa.po': 'New purchase order', 'qa.so': 'New sales order', 'qa.insp': 'New inspection', 'qa.tk': 'New ticket',
  'side.promoTitle': 'Run the factory from one place', 'side.promoSub': 'Your data stays on this PC.',
  'promo2.title': 'Your data, safe on this PC', 'promo2.sub': 'Automatic backups protect every change you make.', 'promo2.btn': 'Backup settings',
  'act.import': 'Import JSON', 'act.exportJson': 'Export all (JSON)', 'act.backupNow': 'Back up now', 'act.restore': 'Restore', 'act.check': 'Check database',
  'act.startFresh': 'Clear data and start using', 'act.loadDemo': 'Load demo data', 'act.confirm': 'Confirm', 'act.openFolder': 'Open folder',
  'act.exportAllCsv': 'Export all tables (CSV)', 'act.startUsing': 'Start using',
  'welcome.title': 'Welcome to Rakiza ERP', 'welcome.sub': 'Offline factory management. Your data is stored on this computer.',
  'welcome.company': 'Company name', 'welcome.empty': 'Start with empty data', 'welcome.demo': 'Explore with demo data',
  'welcome.note': 'You can clear the demo data at any time from Settings.',
  'demo.banner': 'You are viewing demo data. When you are ready, clear it and start using the program with your own data.',
  'set.company': 'Company name', 'set.data': 'Data and safety', 'set.dataPath': 'Database file', 'set.backupPath': 'Backup folder',
  'set.lastBackup': 'Last backup', 'set.never': 'Never', 'set.backups': 'Saved backups', 'set.noBackups': 'No backups yet',
  'set.integrity': 'Database check', 'set.integrityOk': 'Database is healthy', 'set.integrityBad': 'Problem found in the database',
  'set.plan': 'Data protection plan',
  'set.planText':
      '1. Every change is saved to the local SQLite database inside a transaction (WAL mode, full sync), so a crash or power cut cannot leave half-written data.\n'
      '2. An automatic backup is made when the program starts and 2 minutes after changes. The last 20 automatic backups are kept.\n'
      '3. A backup is also made before every restore, import, clear and demo load. These are never deleted automatically (last 30 kept).\n'
      '4. Backups live in your Documents folder, outside the program folder, so uninstalling does not remove them.\n'
      '5. If the database is damaged at start, the program restores the newest healthy backup by itself and tells you.\n'
      '6. Export all data to JSON or CSV any time and keep a copy on a USB drive or cloud storage.',
  'set.start': 'Start using the program',
  'set.startText': 'Removes all records (demo or old) and starts with an empty system. A backup is made first.',
  'set.demoText': 'Replaces the current data with sample data for training. A backup is made first.',
  'set.mode': 'Data mode', 'set.mode.demo': 'Demo data', 'set.mode.live': 'Live data', 'set.mode.unset': 'Not started',
  'set.about': 'About', 'set.appearance': 'Appearance',
  'msg.backedUp': 'Backup created', 'msg.restored': 'Backup restored', 'msg.imported': 'Imported {n} records', 'msg.exported': 'Exported to {p}',
  'msg.recovered': 'A database problem was found. Restored automatically from backup {n}.', 'msg.lost': 'The database could not be recovered and no healthy backup exists. Started empty.',
  'msg.confirmStart': 'This deletes all current records and starts empty. A backup is made first. Continue?',
  'msg.confirmDemo': 'This replaces all current records with demo data. A backup is made first. Continue?',
  'msg.confirmRestore': 'Replace the current data with this backup? The current data is backed up first.',
  'msg.confirmImport': 'Importing replaces the current data. The current data is backed up first. Continue?',
  'msg.badFile': 'This file is not a valid Rakiza export', 'msg.started': 'Ready. You can start entering your data.', 'msg.demoLoaded': 'Demo data loaded',
  'search.results': 'Search results', 'search.none': 'No matches', 'search.global': 'Search records, codes, customers...',
  'col.en': 'English', 'col.ar': 'Arabic', 'op.insert': 'Added', 'op.update': 'Updated', 'op.delete': 'Deleted',
  'time.now': 'just now', 'time.m': '{n} min ago', 'time.h': '{n} h ago', 'time.d': '{n} d ago',
  'user.local': 'Administrator', 'alerts.title': 'Alerts', 'nav.search': 'Search', 'act.sort': 'Sort',
  'rep.exportAll': 'Export everything', 'unit.units': 'units',
};

const _ar = <String, String>{
  'hero.welcome': 'مرحباً بك في ركيزة',
  'hero.title': 'إدارة مصنعك بكفاءة واحترافية',
  'hero.sub': 'الإنتاج والمخزون والمشتريات والمبيعات والجودة في برنامج واحد يعمل بدون إنترنت.',
  'hero.f1': 'يعمل بدون إنترنت', 'hero.f2': 'نسخ احتياطي تلقائي', 'hero.f3': 'عربي وإنجليزي', 'hero.f4': 'تصدير البيانات',
  'kpi.ofTotal': 'من {n} إجمالي', 'kpi.running': '{n} ماكينات تعمل', 'kpi.units': '{n} وحدة مكتملة', 'kpi.invoices': '{n} فواتير مدفوعة',
  'chart.completed': 'مكتمل', 'chart.planned': 'المخطط', 'chart.byCategory': 'أوامر التشغيل حسب الحالة', 'chart.orders': 'أمر',
  'dash.recentWo': 'أحدث أوامر التشغيل', 'dash.quick': 'إجراءات سريعة', 'dash.activity': 'آخر النشاطات', 'dash.viewAll': 'عرض الكل',
  'dash.noActivity': 'لا يوجد نشاط بعد',
  'qa.wo': 'أمر تشغيل جديد', 'qa.mat': 'إضافة خامة', 'qa.po': 'أمر شراء جديد', 'qa.so': 'أمر بيع جديد', 'qa.insp': 'فحص جديد', 'qa.tk': 'تذكرة صيانة',
  'side.promoTitle': 'أدر المصنع من مكان واحد', 'side.promoSub': 'بياناتك تبقى على هذا الجهاز.',
  'promo2.title': 'بياناتك آمنة على جهازك', 'promo2.sub': 'النسخ الاحتياطي التلقائي يحمي كل تعديل تقوم به.', 'promo2.btn': 'إعدادات النسخ الاحتياطي',
  'act.import': 'استيراد JSON', 'act.exportJson': 'تصدير الكل (JSON)', 'act.backupNow': 'نسخ احتياطي الآن', 'act.restore': 'استعادة', 'act.check': 'فحص قاعدة البيانات',
  'act.startFresh': 'مسح البيانات وبدء الاستخدام', 'act.loadDemo': 'تحميل بيانات تجريبية', 'act.confirm': 'تأكيد', 'act.openFolder': 'فتح المجلد',
  'act.exportAllCsv': 'تصدير كل الجداول (CSV)', 'act.startUsing': 'ابدأ الاستخدام',
  'welcome.title': 'مرحباً بك في نظام ركيزة', 'welcome.sub': 'إدارة المصنع بدون إنترنت. بياناتك محفوظة على هذا الكمبيوتر.',
  'welcome.company': 'اسم الشركة', 'welcome.empty': 'ابدأ ببيانات فارغة', 'welcome.demo': 'جرّب ببيانات تجريبية',
  'welcome.note': 'يمكنك مسح البيانات التجريبية في أي وقت من الإعدادات.',
  'demo.banner': 'أنت تشاهد بيانات تجريبية. عندما تكون جاهزاً، امسحها وابدأ استخدام البرنامج ببياناتك.',
  'set.company': 'اسم الشركة', 'set.data': 'البيانات والحماية', 'set.dataPath': 'ملف قاعدة البيانات', 'set.backupPath': 'مجلد النسخ الاحتياطي',
  'set.lastBackup': 'آخر نسخة احتياطية', 'set.never': 'لا يوجد', 'set.backups': 'النسخ المحفوظة', 'set.noBackups': 'لا توجد نسخ بعد',
  'set.integrity': 'فحص قاعدة البيانات', 'set.integrityOk': 'قاعدة البيانات سليمة', 'set.integrityBad': 'تم العثور على مشكلة في قاعدة البيانات',
  'set.plan': 'خطة حماية البيانات',
  'set.planText':
      '1. كل تعديل يُحفظ في قاعدة بيانات SQLite المحلية داخل معاملة (وضع WAL ومزامنة كاملة)، فلا يمكن لانقطاع الكهرباء أو التعليق أن يترك بيانات ناقصة.\n'
      '2. تُنشأ نسخة احتياطية تلقائية عند تشغيل البرنامج وبعد دقيقتين من أي تعديل. يتم الاحتفاظ بآخر 20 نسخة تلقائية.\n'
      '3. تُنشأ نسخة أيضاً قبل كل استعادة واستيراد ومسح وتحميل بيانات تجريبية. هذه لا تُحذف تلقائياً (يتم الاحتفاظ بآخر 30).\n'
      '4. النسخ تُحفظ في مجلد المستندات خارج مجلد البرنامج، فلا تُحذف عند إزالة البرنامج.\n'
      '5. إذا وُجد تلف في قاعدة البيانات عند التشغيل، يستعيد البرنامج أحدث نسخة سليمة تلقائياً ويخبرك.\n'
      '6. صدّر كل بياناتك إلى JSON أو CSV في أي وقت واحتفظ بنسخة على فلاشة أو تخزين سحابي.',
  'set.start': 'ابدأ استخدام البرنامج',
  'set.startText': 'يحذف كل السجلات (التجريبية أو القديمة) ويبدأ بنظام فارغ. تُنشأ نسخة احتياطية أولاً.',
  'set.demoText': 'يستبدل البيانات الحالية ببيانات تجريبية للتدريب. تُنشأ نسخة احتياطية أولاً.',
  'set.mode': 'نوع البيانات', 'set.mode.demo': 'بيانات تجريبية', 'set.mode.live': 'بيانات فعلية', 'set.mode.unset': 'لم يبدأ',
  'set.about': 'عن البرنامج', 'set.appearance': 'المظهر',
  'msg.backedUp': 'تم إنشاء نسخة احتياطية', 'msg.restored': 'تمت استعادة النسخة', 'msg.imported': 'تم استيراد {n} سجل', 'msg.exported': 'تم التصدير إلى {p}',
  'msg.recovered': 'تم اكتشاف مشكلة في قاعدة البيانات. تمت الاستعادة تلقائياً من النسخة {n}.', 'msg.lost': 'تعذر إصلاح قاعدة البيانات ولا توجد نسخة سليمة. تم البدء من الصفر.',
  'msg.confirmStart': 'سيتم حذف كل السجلات الحالية والبدء من الصفر. تُنشأ نسخة احتياطية أولاً. هل تتابع؟',
  'msg.confirmDemo': 'سيتم استبدال كل السجلات الحالية ببيانات تجريبية. تُنشأ نسخة احتياطية أولاً. هل تتابع؟',
  'msg.confirmRestore': 'هل تريد استبدال البيانات الحالية بهذه النسخة؟ سيتم حفظ البيانات الحالية أولاً.',
  'msg.confirmImport': 'الاستيراد يستبدل البيانات الحالية. سيتم حفظ البيانات الحالية أولاً. هل تتابع؟',
  'msg.badFile': 'هذا الملف ليس تصديراً صالحاً من ركيزة', 'msg.started': 'جاهز. يمكنك البدء بإدخال بياناتك.', 'msg.demoLoaded': 'تم تحميل البيانات التجريبية',
  'search.results': 'نتائج البحث', 'search.none': 'لا توجد نتائج', 'search.global': 'ابحث في السجلات والأكواد والعملاء...',
  'col.en': 'الإنجليزية', 'col.ar': 'العربية', 'op.insert': 'تمت إضافة', 'op.update': 'تم تعديل', 'op.delete': 'تم حذف',
  'time.now': 'الآن', 'time.m': 'منذ {n} دقيقة', 'time.h': 'منذ {n} ساعة', 'time.d': 'منذ {n} يوم',
  'user.local': 'مدير النظام', 'alerts.title': 'التنبيهات', 'nav.search': 'بحث', 'act.sort': 'ترتيب',
  'rep.exportAll': 'تصدير كل شيء', 'unit.units': 'وحدة',
};

class I18n {
  static Map<String, Map<String, String>> d = {'en': {}, 'ar': {}};
  static String lang = 'ar';
  static bool get rtl => lang == 'ar';

  static Future<void> load() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/data/i18n.json')) as Map<String, dynamic>;
    d = raw.map((l, m) => MapEntry(l, (m as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String))));
    d['en']!.addAll(_en);
    d['ar']!.addAll(_ar);
    d['en']!['app.tag'] = 'Offline factory management';
    d['ar']!['app.tag'] = 'إدارة المصنع بدون إنترنت';
  }
}

String tr(String k, [Map<String, String>? args]) {
  var s = I18n.d[I18n.lang]?[k] ?? I18n.d['en']?[k] ?? k;
  args?.forEach((a, b) => s = s.replaceAll('{$a}', b));
  return s;
}

String bi(dynamic v) {
  final s = (v ?? '').toString();
  final i = s.indexOf(' | ');
  if (i < 0) return s;
  return I18n.lang == 'ar' ? s.substring(i + 3) : s.substring(0, i);
}

String fmtNum(num? n) {
  final v = n ?? 0;
  final neg = v < 0;
  final a = v.abs();
  var s = a == a.truncate() ? a.toInt().toString() : a.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  final parts = s.split('.');
  final buf = StringBuffer();
  final ip = parts[0];
  for (var i = 0; i < ip.length; i++) {
    if (i > 0 && (ip.length - i) % 3 == 0) buf.write(',');
    buf.write(ip[i]);
  }
  s = buf.toString() + (parts.length > 1 ? '.${parts[1]}' : '');
  return neg ? '-$s' : s;
}

String fmtMoney(num? n) => '${fmtNum(n)} ${tr('unit.currency')}';

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'db.dart';
import 'i18n.dart';
import 'schema.dart';

class LaunchArgs {
  LaunchArgs(List<String> args) {
    for (final a in args) {
      if (!a.startsWith('--')) continue;
      final i = a.indexOf('=');
      final k = i < 0 ? a.substring(2) : a.substring(2, i);
      final v = i < 0 ? 'true' : a.substring(i + 1);
      map[k] = v;
    }
  }
  final Map<String, String> map = {};
  String? operator [](String k) => map[k];
  bool has(String k) => map.containsKey(k);
}

class AppState extends ChangeNotifier {
  AppState(this.args);
  final LaunchArgs args;
  late Schema schema;
  late Db db;
  Map<String, dynamic>? _seed;
  bool ready = false;
  String lang = 'ar';
  bool dark = false;
  String route = 'dashboard';
  String tab = '';
  String q = '';
  String mode = 'unset';
  String company = '';
  String? notice;
  bool noticeIsError = false;
  int rev = 0;
  Timer? _bk, _tick;

  Future<void> init() async {
    schema = await Schema.load();
    await I18n.load();
    db = await Db.open(schema, overrideDir: args['data-dir']);
    _seed = jsonDecode(await rootBundle.loadString('assets/data/seed.json')) as Map<String, dynamic>;
    lang = db.meta('lang') ?? 'ar';
    dark = (db.meta('theme') ?? 'light') == 'dark';
    company = db.meta('company') ?? '';
    mode = db.meta('mode') ?? 'unset';
    if (args['lang'] != null) lang = args['lang']!;
    if (args['theme'] != null) dark = args['theme'] == 'dark';
    I18n.lang = lang;
    if (args.has('demo') && mode == 'unset') {
      db.loadDemo(_seed!);
      mode = 'demo';
    }
    if (args['route'] != null) go(args['route']!, notify: false);
    if (db.recoveredFrom != null) {
      notice = tr('msg.recovered', {'n': db.recoveredFrom!});
      noticeIsError = true;
    } else if (db.lostData) {
      notice = tr('msg.lost');
      noticeIsError = true;
    }
    // Backup at start (only when there is something to protect), then after changes.
    if (mode != 'unset' && !args.has('shot')) {
      try {
        db.backup('auto');
      } catch (_) {}
    }
    _tick = Timer.periodic(const Duration(minutes: 30), (_) => _autoBackup());
    ready = true;
    notifyListeners();
  }

  void _autoBackup() {
    if (db.dirty) {
      try {
        db.backup('auto');
        notifyListeners();
      } catch (_) {}
    }
  }

  void changed() {
    rev++;
    _bk?.cancel();
    _bk = Timer(const Duration(minutes: 2), _autoBackup);
    notifyListeners();
  }

  void setLang(String l) {
    lang = l;
    I18n.lang = l;
    db.setMeta('lang', l);
    notifyListeners();
  }

  void toggleLang() => setLang(lang == 'ar' ? 'en' : 'ar');

  void setDark(bool v) {
    dark = v;
    db.setMeta('theme', v ? 'dark' : 'light');
    notifyListeners();
  }

  void go(String r, {String? table, bool notify = true}) {
    route = r;
    final m = schema.moduleOf(r);
    if (m != null && m.tables.isNotEmpty) tab = table ?? m.tables.first;
    if (r != 'search') q = '';
    if (notify) notifyListeners();
  }

  void search(String v) {
    q = v;
    if (v.trim().isNotEmpty) {
      route = 'search';
    } else if (route == 'search') {
      route = 'dashboard';
    }
    notifyListeners();
  }

  void toast(String m, {bool error = false}) {
    notice = m;
    noticeIsError = error;
    notifyListeners();
  }

  void clearNotice() {
    notice = null;
  }

  void setCompany(String v) {
    company = v.trim();
    db.setMeta('company', company);
    notifyListeners();
  }

  void startFresh({String? comp}) {
    db.startFresh(company: comp);
    mode = 'live';
    if (comp != null) company = comp;
    changed();
  }

  void loadDemo() {
    db.loadDemo(_seed!);
    mode = 'demo';
    changed();
  }

  void restoreBackup(String path) {
    db.restore(path);
    mode = db.meta('mode') ?? mode;
    changed();
  }

  void importJson(String content) {
    final n = db.importJson(content);
    mode = db.meta('mode') ?? 'live';
    changed();
    toast(tr('msg.imported', {'n': '$n'}));
  }

  Map<String, dynamic> get seedData => _seed!;

  @override
  void dispose() {
    _bk?.cancel();
    _tick?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

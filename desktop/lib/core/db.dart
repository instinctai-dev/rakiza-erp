import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'schema.dart';

class BackupInfo {
  BackupInfo(this.path, this.name, this.size, this.modified, this.kind);
  final String path, name, kind;
  final int size;
  final DateTime modified;
}

String _stamp([DateTime? t]) {
  final d = t ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}${two(d.month)}${two(d.day)}-${two(d.hour)}${two(d.minute)}${two(d.second)}';
}

String newId() {
  final r = Random.secure();
  String h(int n) => List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join();
  return '${h(8)}-${h(4)}-4${h(3)}-${h(4)}-${h(12)}';
}

/// Writes through a temp file and renames, so a crash never leaves a half-written file.
void atomicWrite(String path, List<int> bytes) {
  final tmp = File('$path.tmp');
  tmp.writeAsBytesSync(bytes, flush: true);
  final dst = File(path);
  if (dst.existsSync()) dst.deleteSync();
  tmp.renameSync(path);
}

String csvCell(dynamic v) {
  if (v == null) return '';
  var s = v.toString();
  if (v is String && s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(',') || s.contains('"') || s.contains('\n') || s.contains('\r')) {
    s = '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

class Db {
  Db._(this.schema, this.dataDir, this.backupDir);
  final Schema schema;
  final Directory dataDir, backupDir;
  Database? _d;
  Database get _db => _d!;
  String? recoveredFrom;
  bool lostData = false;
  bool dirty = false;

  String get dbPath => p.join(dataDir.path, 'rakiza.db');

  static Future<Db> open(Schema s, {String? overrideDir}) async {
    Directory data, back;
    if (overrideDir != null) {
      data = Directory(p.join(overrideDir, 'data'));
      back = Directory(p.join(overrideDir, 'backups'));
    } else {
      final sup = await getApplicationSupportDirectory();
      final docs = await getApplicationDocumentsDirectory();
      data = Directory(p.join(sup.path, 'data'));
      back = Directory(p.join(docs.path, 'RakizaERP', 'backups'));
    }
    data.createSync(recursive: true);
    back.createSync(recursive: true);
    final db = Db._(s, data, back);
    db._openOrRecover();
    return db;
  }

  // ---------- open / recover ----------
  void _openFile() {
    _d = sqlite3.open(dbPath);
    _db.execute('PRAGMA journal_mode=WAL');
    _db.execute('PRAGMA synchronous=FULL');
    _migrate();
  }

  bool _integrityOk() {
    try {
      final r = _db.select('PRAGMA integrity_check');
      return r.length == 1 && r.first.values.first == 'ok';
    } catch (_) {
      return false;
    }
  }

  static bool fileOk(String path) {
    Database? t;
    try {
      t = sqlite3.open(path, mode: OpenMode.readOnly);
      final r = t.select('PRAGMA quick_check');
      if (!(r.length == 1 && r.first.values.first == 'ok')) return false;
      final m = t.select("SELECT name FROM sqlite_master WHERE type='table' AND name='meta'");
      return m.isNotEmpty;
    } catch (_) {
      return false;
    } finally {
      try {
        t?.dispose();
      } catch (_) {}
    }
  }

  void _closeQuiet() {
    try {
      _d?.dispose();
    } catch (_) {}
    _d = null;
  }

  void _removeSidecars() {
    for (final ext in ['-wal', '-shm']) {
      final f = File('$dbPath$ext');
      if (f.existsSync()) {
        try {
          f.deleteSync();
        } catch (_) {}
      }
    }
  }

  void _openOrRecover() {
    var fresh = !File(dbPath).existsSync();
    try {
      _openFile();
      if (!_integrityOk()) throw StateError('integrity check failed');
      return;
    } catch (_) {
      _closeQuiet();
    }
    // Damaged: keep the broken file for inspection, then restore the newest healthy backup.
    final ts = _stamp();
    for (final ext in ['', '-wal', '-shm']) {
      final f = File('$dbPath$ext');
      if (f.existsSync()) {
        try {
          f.renameSync(p.join(backupDir.path, 'corrupt-$ts.db$ext'));
        } catch (_) {
          try {
            f.deleteSync();
          } catch (_) {}
        }
      }
    }
    for (final b in listBackups()) {
      if (!fileOk(b.path)) continue;
      try {
        File(b.path).copySync(dbPath);
        _openFile();
        if (_integrityOk()) {
          recoveredFrom = b.name;
          return;
        }
      } catch (_) {}
      _closeQuiet();
      _removeSidecars();
      try {
        File(dbPath).deleteSync();
      } catch (_) {}
    }
    _openFile();
    lostData = !fresh;
  }

  void _migrate() {
    for (final t in schema.tables.values) {
      final cols = t.cols.map((c) {
        final ty = c.type == 'int' ? 'INTEGER' : c.type == 'num' ? 'REAL' : 'TEXT';
        return '"${c.k}" $ty';
      }).join(', ');
      _db.execute('CREATE TABLE IF NOT EXISTS "${t.name}" (id TEXT PRIMARY KEY, created_at TEXT NOT NULL, updated_at TEXT, $cols)');
    }
    _db.execute('CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value TEXT)');
    _db.execute('CREATE TABLE IF NOT EXISTS audit_log (id INTEGER PRIMARY KEY AUTOINCREMENT, ts TEXT NOT NULL, tbl TEXT, op TEXT, row_id TEXT, data TEXT)');
    _db.execute('PRAGMA user_version=1');
  }

  void close() {
    _closeQuiet();
  }

  // ---------- meta ----------
  String? meta(String k) {
    final r = _db.select('SELECT value FROM meta WHERE key=?', [k]);
    return r.isEmpty ? null : r.first['value'] as String?;
  }

  void setMeta(String k, String v) {
    _db.execute('INSERT INTO meta(key,value) VALUES(?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value', [k, v]);
  }

  // ---------- transactions ----------
  T _tx<T>(T Function() f) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final r = f();
      _db.execute('COMMIT');
      dirty = true;
      return r;
    } catch (_) {
      try {
        _db.execute('ROLLBACK');
      } catch (_) {}
      rethrow;
    }
  }

  void _audit(String t, String op, String rid, Map<String, dynamic> data) {
    final s = jsonEncode(data);
    _db.execute('INSERT INTO audit_log(ts,tbl,op,row_id,data) VALUES(?,?,?,?,?)',
        [DateTime.now().toIso8601String(), t, op, rid, s.length > 2000 ? s.substring(0, 2000) : s]);
  }

  // ---------- records ----------
  List<Map<String, dynamic>> list(String t) {
    final r = _db.select('SELECT * FROM "$t" ORDER BY created_at DESC, rowid DESC');
    return r.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  int count(String t) => _db.select('SELECT COUNT(*) AS n FROM "$t"').first['n'] as int;

  int totalCount() => schema.tables.keys.fold(0, (a, t) => a + count(t));

  Map<String, dynamic> insert(String t, Map<String, dynamic> clean) {
    final def = schema.tables[t]!;
    return _tx(() {
      final id = newId();
      final now = DateTime.now().toUtc().toIso8601String();
      final names = def.cols.map((c) => '"${c.k}"').join(',');
      final qs = List.filled(def.cols.length, '?').join(',');
      _db.execute('INSERT INTO "$t"(id,created_at,updated_at,$names) VALUES(?,?,?,$qs)', [id, now, now, ...def.cols.map((c) => clean[c.k])]);
      _audit(t, 'insert', id, clean);
      return {'id': id, ...clean};
    });
  }

  void update(String t, String id, Map<String, dynamic> clean) {
    final def = schema.tables[t]!;
    _tx(() {
      final sets = def.cols.map((c) => '"${c.k}"=?').join(',');
      _db.execute('UPDATE "$t" SET $sets, updated_at=? WHERE id=?',
          [...def.cols.map((c) => clean[c.k]), DateTime.now().toUtc().toIso8601String(), id]);
      _audit(t, 'update', id, clean);
    });
  }

  void delete(String t, String id) {
    _tx(() {
      final old = _db.select('SELECT * FROM "$t" WHERE id=?', [id]);
      _db.execute('DELETE FROM "$t" WHERE id=?', [id]);
      _audit(t, 'delete', id, old.isEmpty ? {} : Map<String, dynamic>.from(old.first));
    });
  }

  List<Map<String, dynamic>> recentAudit(int n) =>
      _db.select('SELECT ts,tbl,op,row_id,data FROM audit_log ORDER BY id DESC LIMIT ?', [n]).map((e) => Map<String, dynamic>.from(e)).toList();

  // ---------- backups ----------
  List<BackupInfo> listBackups() {
    final out = <BackupInfo>[];
    if (!backupDir.existsSync()) return out;
    for (final f in backupDir.listSync()) {
      if (f is! File) continue;
      final n = p.basename(f.path);
      final m = RegExp(r'^rakiza-\d{8}-\d{6}-(.+)\.db$').firstMatch(n);
      if (m == null) continue;
      final st = f.statSync();
      out.add(BackupInfo(f.path, n, st.size, st.modified, m.group(1)!));
    }
    out.sort((a, b) => b.modified.compareTo(a.modified));
    return out;
  }

  /// Consistent snapshot (VACUUM INTO works with WAL). Verified before it counts.
  String backup(String kind) {
    final f = File(p.join(backupDir.path, 'rakiza-${_stamp()}-$kind.db'));
    if (f.existsSync()) f.deleteSync();
    _db.execute("VACUUM INTO '${f.path.replaceAll("'", "''")}'");
    if (!fileOk(f.path)) {
      try {
        f.deleteSync();
      } catch (_) {}
      throw StateError('backup verification failed');
    }
    setMeta('last_backup', DateTime.now().toIso8601String());
    dirty = false;
    _prune();
    return f.path;
  }

  void _prune() {
    final all = listBackups();
    final auto = all.where((b) => b.kind == 'auto').toList();
    final other = all.where((b) => b.kind != 'auto').toList();
    for (final b in auto.skip(20)) {
      try {
        File(b.path).deleteSync();
      } catch (_) {}
    }
    for (final b in other.skip(30)) {
      try {
        File(b.path).deleteSync();
      } catch (_) {}
    }
  }

  void restore(String path) {
    if (!fileOk(path)) throw StateError('backup file is damaged');
    final safety = backup('pre-restore');
    _replaceDbWith(path, safety);
  }

  void _replaceDbWith(String src, String fallback) {
    _closeQuiet();
    try {
      final tmp = '$dbPath.restoring';
      File(src).copySync(tmp);
      _removeSidecars();
      if (File(dbPath).existsSync()) File(dbPath).deleteSync();
      File(tmp).renameSync(dbPath);
      _openFile();
      if (!_integrityOk()) throw StateError('restored file failed check');
    } catch (e) {
      _closeQuiet();
      _removeSidecars();
      try {
        if (File(dbPath).existsSync()) File(dbPath).deleteSync();
        File(fallback).copySync(dbPath);
      } catch (_) {}
      _openFile();
      rethrow;
    }
    dirty = false;
  }

  String integrityReport() {
    final r = _db.select('PRAGMA integrity_check');
    return r.map((e) => e.values.first.toString()).join('; ');
  }

  bool integrityOk() => _integrityOk();

  // ---------- export / import ----------
  Map<String, dynamic> _snapshot() {
    final data = <String, dynamic>{};
    for (final t in schema.tables.keys) {
      data[t] = list(t);
    }
    return data;
  }

  String exportJson(String path) {
    final doc = {
      'app': 'rakiza-erp',
      'format': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'mode': meta('mode'),
      'company': meta('company'),
      'data': _snapshot(),
    };
    atomicWrite(path, utf8.encode(const JsonEncoder.withIndent(' ').convert(doc)));
    return path;
  }

  /// Replaces all data with the file's records. Returns the number of records.
  int importJson(String content) {
    final dynamic doc;
    try {
      doc = jsonDecode(content);
    } catch (_) {
      throw const FormatException('bad json');
    }
    if (doc is! Map || doc['app'] != 'rakiza-erp' || doc['data'] is! Map) throw const FormatException('not a rakiza export');
    final data = doc['data'] as Map;
    backup('pre-import');
    var n = 0;
    _tx(() {
      for (final t in schema.tables.keys) {
        _db.execute('DELETE FROM "$t"');
        final rows = data[t];
        if (rows is! List) continue;
        final def = schema.tables[t]!;
        for (final r in rows) {
          if (r is! Map) continue;
          final id = (r['id'] is String && (r['id'] as String).isNotEmpty) ? r['id'] as String : newId();
          final created = (r['created_at'] as String?) ?? DateTime.now().toUtc().toIso8601String();
          final names = def.cols.map((c) => '"${c.k}"').join(',');
          final qs = List.filled(def.cols.length, '?').join(',');
          _db.execute('INSERT OR REPLACE INTO "$t"(id,created_at,updated_at,$names) VALUES(?,?,?,$qs)',
              [id, created, r['updated_at'], ...def.cols.map((c) => r[c.k])]);
          n++;
        }
      }
      if (doc['mode'] is String) setMeta('mode', doc['mode'] as String);
      _audit('*', 'import', '-', {'records': n});
    });
    return n;
  }

  String csvFor(String t) {
    final def = schema.tables[t]!;
    final b = StringBuffer('\uFEFF');
    b.writeln(['id', ...def.cols.map((c) => c.k), 'created_at'].map(csvCell).join(','));
    for (final r in list(t)) {
      b.writeln(['id', ...def.cols.map((c) => c.k), 'created_at'].map((k) => csvCell(r[k])).join(','));
    }
    return b.toString();
  }

  void writeCsv(String t, String path) => atomicWrite(path, utf8.encode(csvFor(t)));

  int exportAllCsv(String dir) {
    final stamp = _stamp();
    for (final t in schema.tables.keys) {
      writeCsv(t, p.join(dir, 'rakiza-$stamp-$t.csv'));
    }
    return schema.tables.length;
  }

  // ---------- start fresh / demo ----------
  void startFresh({String? company}) {
    if (totalCount() > 0) backup('pre-clear');
    _tx(() {
      for (final t in schema.tables.keys) {
        _db.execute('DELETE FROM "$t"');
      }
      setMeta('mode', 'live');
      if (company != null) setMeta('company', company);
      _audit('*', 'clear', '-', {});
    });
  }

  void loadDemo(Map<String, dynamic> seed) {
    if (totalCount() > 0) backup('pre-demo');
    final gen = DateTime.tryParse(seed['generated'] as String? ?? '') ?? DateTime.now();
    final today = DateTime.now();
    final shift = DateTime(today.year, today.month, today.day).difference(DateTime(gen.year, gen.month, gen.day)).inDays;
    String sh(String d) {
      final t = DateTime.parse(d).add(Duration(days: shift));
      String two(int n) => n.toString().padLeft(2, '0');
      return '${t.year}-${two(t.month)}-${two(t.day)}';
    }

    final data = seed['data'] as Map<String, dynamic>;
    _tx(() {
      for (final t in schema.tables.keys) {
        _db.execute('DELETE FROM "$t"');
        final def = schema.tables[t]!;
        final rows = (data[t] as List?) ?? const [];
        var i = 0;
        for (final raw in rows) {
          final r = raw as Map<String, dynamic>;
          final names = def.cols.map((c) => '"${c.k}"').join(',');
          final qs = List.filled(def.cols.length, '?').join(',');
          final created = DateTime.now().toUtc().subtract(Duration(seconds: i++)).toIso8601String();
          _db.execute('INSERT INTO "$t"(id,created_at,updated_at,$names) VALUES(?,?,?,$qs)', [
            newId(),
            created,
            created,
            ...def.cols.map((c) {
              final v = r[c.k];
              if (c.type == 'date' && v is String) return sh(v);
              return v;
            })
          ]);
        }
      }
      setMeta('mode', 'demo');
      _audit('*', 'demo', '-', {});
    });
  }
}

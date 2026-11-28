import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'core/app_state.dart';
import 'core/db.dart';

class TestResult {
  TestResult(this.ok, this.log);
  final bool ok;
  final String log;
}

/// Exercises the data-protection features against a throwaway data folder.
Future<TestResult> runSelfTest(AppState app) async {
  final log = StringBuffer();
  var ok = true;
  void check(String name, bool cond) {
    log.writeln('${cond ? 'PASS' : 'FAIL'}  $name');
    if (!cond) ok = false;
  }

  try {
    final db = app.db;
    app.loadDemo();
    final n0 = db.count('work_orders');
    check('demo data loaded (work orders > 0)', n0 > 0);
    check('integrity check ok', db.integrityOk());

    final v = app.schema.validate('materials', {'sku': 'T-1', 'name': 'Test | تجربة', 'warehouse': 'WH-A', 'qty': '5', 'reorder': '2', 'unit': 'kg', 'cost': '1.5'});
    check('validation accepts good record', v.ok);
    check('validation rejects bad record', !app.schema.validate('materials', {'sku': '', 'qty': '-1'}).ok);
    final rec = db.insert('materials', v.clean);
    check('insert works', db.count('materials') > 0);

    final bk = db.backup('manual');
    check('backup file created and healthy', File(bk).existsSync() && Db.fileOk(bk));
    db.delete('materials', rec['id'] as String);
    final nAfterDelete = db.count('materials');
    app.restoreBackup(bk);
    check('restore brings back deleted record', db.count('materials') == nAfterDelete + 1);

    final jsonPath = p.join(db.dataDir.path, 'export.json');
    db.exportJson(jsonPath);
    check('JSON export written', File(jsonPath).existsSync() && File(jsonPath).lengthSync() > 1000);
    final csv = db.csvFor('materials');
    check('CSV export has BOM and header', csv.startsWith('\uFEFF') && csv.contains('sku'));

    final total = db.totalCount();
    app.startFresh();
    check('start fresh empties all tables', db.totalCount() == 0 && app.mode == 'live');
    check('safety backup made before clearing', db.listBackups().any((b) => b.kind == 'pre-clear'));
    app.importJson(File(jsonPath).readAsStringSync());
    check('import restores all records ($total)', db.totalCount() == total);
    var rejected = false;
    try {
      app.importJson('{"hello":1}');
    } on FormatException {
      rejected = true;
    }
    check('import rejects foreign file', rejected && db.totalCount() == total);

    // Corruption recovery: close, damage the file, reopen.
    db.backup('manual');
    db.close();
    final f = File(db.dbPath);
    final bytes = f.readAsBytesSync();
    final broken = List<int>.from(bytes);
    for (var i = 0; i < broken.length && i < 4096; i++) {
      broken[i] = 0x41;
    }
    f.writeAsBytesSync(broken);
    for (final ext in ['-wal', '-shm']) {
      final s = File('${db.dbPath}$ext');
      if (s.existsSync()) s.deleteSync();
    }
    final db2 = await Db.open(app.schema, overrideDir: app.args['data-dir']);
    check('corrupted database auto-recovers from backup', db2.recoveredFrom != null && db2.totalCount() > 0);
    db2.close();
  } catch (e, st) {
    check('no exception ($e)', false);
    log.writeln(st);
  }
  log.writeln(ok ? 'ALL PASSED' : 'FAILED');
  return TestResult(ok, log.toString());
}

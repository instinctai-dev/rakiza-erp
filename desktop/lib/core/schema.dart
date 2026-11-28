import 'dart:convert';
import 'package:flutter/services.dart';

class Col {
  Col(Map<String, dynamic> j)
      : k = j['k'] as String,
        type = j['type'] as String,
        req = j['req'] == true,
        bi = j['bi'] == true,
        mono = j['mono'] == true,
        money = j['money'] == true,
        min = j['min'] as num?,
        max = j['max'] as num?,
        suffix = j['suffix'] as String?,
        opts = ((j['opts'] as List?) ?? const []).cast<String>(),
        badge = ((j['badge'] as Map?) ?? const {}).map((a, b) => MapEntry(a as String, b as String));
  final String k, type;
  final bool req, bi, mono, money;
  final num? min, max;
  final String? suffix;
  final List<String> opts;
  final Map<String, String> badge;
}

class TableDef {
  TableDef(this.name, Map<String, dynamic> j)
      : module = j['module'] as String,
        cols = (j['cols'] as List).map((c) => Col(c as Map<String, dynamic>)).toList();
  final String name, module;
  final List<Col> cols;
  Col col(String k) => cols.firstWhere((c) => c.k == k);
}

class ModuleDef {
  ModuleDef(Map<String, dynamic> j)
      : key = j['key'] as String,
        icon = j['icon'] as String,
        tables = ((j['tables'] as List?) ?? const []).cast<String>();
  final String key, icon;
  final List<String> tables;
}

class Validation {
  Validation(this.errs, this.clean);
  final Map<String, String> errs;
  final Map<String, dynamic> clean;
  bool get ok => errs.isEmpty;
}

class Schema {
  Schema(this.tables, this.modules);
  final Map<String, TableDef> tables;
  final List<ModuleDef> modules;

  static Future<Schema> load() async {
    final j = jsonDecode(await rootBundle.loadString('assets/data/schema.json')) as Map<String, dynamic>;
    final t = <String, TableDef>{};
    (j['tables'] as Map<String, dynamic>).forEach((k, v) => t[k] = TableDef(k, v as Map<String, dynamic>));
    final m = (j['modules'] as List).map((e) => ModuleDef(e as Map<String, dynamic>)).toList();
    return Schema(t, m);
  }

  ModuleDef? moduleOf(String key) {
    for (final m in modules) {
      if (m.key == key) return m;
    }
    return null;
  }

  Validation validate(String table, Map<String, dynamic> rec) {
    final errs = <String, String>{};
    final clean = <String, dynamic>{};
    for (final c in tables[table]!.cols) {
      dynamic v = rec[c.k];
      if (v is String) v = v.trim();
      final empty = v == null || v == '';
      if (empty) {
        if (c.req) {
          errs[c.k] = 'msg.required';
        } else {
          clean[c.k] = c.type == 'enum' ? c.opts.first : null;
        }
        continue;
      }
      switch (c.type) {
        case 'text':
          if ((v as String).length > (c.max ?? 200)) {
            errs[c.k] = 'msg.tooLong';
          } else {
            clean[c.k] = v;
          }
          break;
        case 'int':
        case 'num':
          final n = v is num ? v : num.tryParse(v.toString().replaceAll(',', ''));
          if (n == null || (c.type == 'int' && n != n.truncate()) || n < (c.min ?? 0) || n > (c.max ?? 1e12)) {
            errs[c.k] = 'msg.range';
          } else {
            clean[c.k] = c.type == 'int' ? n.toInt() : n.toDouble();
          }
          break;
        case 'date':
          final s = v.toString();
          if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s) || DateTime.tryParse(s) == null) {
            errs[c.k] = 'msg.badDate';
          } else {
            clean[c.k] = s;
          }
          break;
        case 'enum':
          if (!c.opts.contains(v)) {
            errs[c.k] = 'msg.range';
          } else {
            clean[c.k] = v;
          }
          break;
      }
    }
    return Validation(errs, clean);
  }
}

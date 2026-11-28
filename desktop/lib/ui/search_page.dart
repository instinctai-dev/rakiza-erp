import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import 'table_page.dart';
import 'theme.dart';
import 'widgets.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    final q = app.q.trim().toLowerCase();
    final groups = <Widget>[];
    var total = 0;
    for (final def in app.schema.tables.values) {
      final hits = app.db.list(def.name).where((r) => def.cols.any((c) => cellText(c, r[c.k]).toLowerCase().contains(q) || '${r[c.k]}'.toLowerCase().contains(q))).toList();
      if (hits.isEmpty) continue;
      total += hits.length;
      final mod = app.schema.moduleOf(def.module)!;
      groups.add(Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CardHeader(title: '${tr('tbl.${def.name}')} (${hits.length})', icon: iconFor(mod.icon), action: tr('dash.viewAll'), onAction: () => app.go(mod.key, table: def.name)),
            for (final r in hits.take(6))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(def.cols.take(4).map((c) => cellText(c, r[c.k])).join('   |   '), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: p.text)),
              ),
          ]),
        ),
      ));
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 20), children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text('${tr('search.results')}: $total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.text)),
      ),
      if (groups.isEmpty) Padding(padding: const EdgeInsets.all(40), child: Center(child: Text(tr('search.none'), style: TextStyle(color: p.muted, fontSize: 15)))),
      ...groups,
    ]);
  }
}

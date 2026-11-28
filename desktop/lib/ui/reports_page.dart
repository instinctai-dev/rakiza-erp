import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import 'files.dart';
import 'theme.dart';
import 'widgets.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    return LayoutBuilder(builder: (context, box) {
      final cols = box.maxWidth >= 1100 ? 4 : box.maxWidth >= 760 ? 3 : 2;
      final w = (box.maxWidth - 32 - 12 * (cols - 1)) / cols;
      return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 20), children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('rep.title'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.text)),
              Text(tr('rep.sub'), style: TextStyle(fontSize: 12.5, color: p.muted)),
            ]),
          ),
          PrimaryButton(
            label: tr('act.exportAllCsv'),
            icon: Icons.folder_zip_rounded,
            onTap: () async {
              final dir = await pickDir();
              if (dir == null) return;
              try {
                final n = app.db.exportAllCsv(dir);
                app.toast(tr('msg.exported', {'p': '$dir ($n)'}));
              } catch (e) {
                app.toast('${tr('msg.err')}: $e', error: true);
              }
            },
          ),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final def in app.schema.tables.values)
            SizedBox(
              width: w,
              child: AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(width: 38, height: 38, decoration: BoxDecoration(color: p.primary.withValues(alpha: .13), borderRadius: BorderRadius.circular(11)), child: Icon(iconFor(app.schema.moduleOf(def.module)!.icon), color: p.primary, size: 20)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(tr('tbl.${def.name}'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: p.text))),
                  ]),
                  const SizedBox(height: 10),
                  Text(fmtNum(app.db.count(def.name)), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: p.text)),
                  Text(tr('rep.rows'), style: TextStyle(fontSize: 12, color: p.muted)),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: tr('act.export'),
                    icon: Icons.download_rounded,
                    outlined: true,
                    onTap: () async {
                      final path = await pickSavePath('rakiza-${def.name}-${stampNow()}.csv', 'csv');
                      if (path == null) return;
                      try {
                        app.db.writeCsv(def.name, path);
                        app.toast(tr('msg.exported', {'p': path}));
                      } catch (e) {
                        app.toast('${tr('msg.err')}: $e', error: true);
                      }
                    },
                  ),
                ]),
              ),
            ),
        ]),
      ]);
    });
  }
}

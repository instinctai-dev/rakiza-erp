import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/schema.dart';
import 'edit_dialog.dart';
import 'files.dart';
import 'theme.dart';
import 'widgets.dart';

String cellText(Col c, dynamic v) {
  if (v == null || v == '') return '-';
  if (c.type == 'enum') return tr('v.$v');
  if (c.bi) return bi(v);
  if (c.money) return fmtMoney(v as num);
  if (c.type == 'int' || c.type == 'num') return '${fmtNum(v as num)}${c.suffix ?? ''}';
  return '$v';
}

class TablePage extends StatefulWidget {
  const TablePage({super.key});
  @override
  State<TablePage> createState() => _TablePageState();
}

class _TablePageState extends State<TablePage> {
  String? sortKey;
  bool asc = true;
  String local = '';

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    final mod = app.schema.moduleOf(app.route)!;
    final t = app.tab;
    final def = app.schema.tables[t]!;
    var rows = app.db.list(t);
    final q = local.trim().toLowerCase();
    if (q.isNotEmpty) {
      rows = rows.where((r) => def.cols.any((c) => cellText(c, r[c.k]).toLowerCase().contains(q) || '${r[c.k]}'.toLowerCase().contains(q))).toList();
    }
    if (sortKey != null) {
      rows.sort((a, b) {
        final x = a[sortKey], y = b[sortKey];
        int r;
        if (x is num && y is num) {
          r = x.compareTo(y);
        } else {
          r = (x ?? '').toString().toLowerCase().compareTo((y ?? '').toString().toLowerCase());
        }
        return asc ? r : -r;
      });
    }
    final cols = def.cols;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('mod.${mod.key}'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.text)),
              Text('${fmtNum(rows.length)} ${tr('rep.rows')}', style: TextStyle(fontSize: 12.5, color: p.muted)),
            ]),
          ),
          SizedBox(
            width: 220,
            child: TextField(
              onChanged: (v) => setState(() => local = v),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.filter_list_rounded, size: 19), hintText: tr('search.ph'), fillColor: p.surface),
            ),
          ),
          const SizedBox(width: 10),
          PrimaryButton(
            label: tr('act.export'),
            icon: Icons.download_rounded,
            outlined: true,
            onTap: () async {
              final path = await pickSavePath('rakiza-$t-${stampNow()}.csv', 'csv');
              if (path == null) return;
              try {
                app.db.writeCsv(t, path);
                app.toast(tr('msg.exported', {'p': path}));
              } catch (e) {
                app.toast('${tr('msg.err')}: $e', error: true);
              }
            },
          ),
          const SizedBox(width: 10),
          PrimaryButton(label: tr('act.add'), icon: Icons.add_rounded, onTap: () => editRecord(context, app, t, null)),
        ]),
        const SizedBox(height: 12),
        if (mod.tables.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              for (final tb in mod.tables)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => app.go(mod.key, table: tb),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(color: tb == t ? p.primary : p.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: tb == t ? p.primary : p.border)),
                      child: Text(tr('tbl.$tb'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: tb == t ? Colors.white : p.text)),
                    ),
                  ),
                ),
            ]),
          ),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: LayoutBuilder(builder: (context, box) {
              final minW = cols.length * 150.0 + 110;
              final w = box.maxWidth < minW ? minW : box.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: w,
                  child: Column(children: [
                    Container(
                      height: 46,
                      color: p.surface2,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(children: [
                        for (final c in cols)
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() {
                                if (sortKey == c.k) {
                                  asc = !asc;
                                } else {
                                  sortKey = c.k;
                                  asc = true;
                                }
                              }),
                              child: Row(children: [
                                Flexible(child: Text(tr('col.${c.k}'), overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.muted))),
                                if (sortKey == c.k) Icon(asc ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 14, color: p.primary),
                              ]),
                            ),
                          ),
                        const SizedBox(width: 90),
                      ]),
                    ),
                    Divider(height: 1, color: p.border),
                    Expanded(
                      child: rows.isEmpty
                          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.inbox_rounded, size: 46, color: p.muted.withValues(alpha: .6)),
                              const SizedBox(height: 8),
                              Text(tr('msg.noData'), style: TextStyle(color: p.muted, fontSize: 14)),
                            ]))
                          : ListView.builder(
                              itemCount: rows.length,
                              itemExtent: 54,
                              itemBuilder: (context, i) => _RowView(def: def, row: rows[i], app: app, zebra: i.isOdd),
                            ),
                    ),
                  ]),
                ),
              );
            }),
          ),
        ),
      ]),
    );
  }
}

class _RowView extends StatefulWidget {
  const _RowView({required this.def, required this.row, required this.app, required this.zebra});
  final TableDef def;
  final Map<String, dynamic> row;
  final AppState app;
  final bool zebra;
  @override
  State<_RowView> createState() => _RowViewState();
}

class _RowViewState extends State<_RowView> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final r = widget.row;
    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: hover ? p.primary.withValues(alpha: .06) : (widget.zebra ? p.surface2.withValues(alpha: .5) : Colors.transparent),
          border: Border(bottom: BorderSide(color: p.border.withValues(alpha: .6))),
        ),
        child: Row(children: [
          for (final c in widget.def.cols)
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Align(alignment: AlignmentDirectional.centerStart, child: _cell(c, r[c.k], p)),
              ),
            ),
          SizedBox(
            width: 90,
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              IconButton(
                tooltip: tr('act.edit'),
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.edit_rounded, size: 19, color: p.primary),
                onPressed: () => editRecord(context, widget.app, widget.def.name, r),
              ),
              IconButton(
                tooltip: tr('act.delete'),
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.delete_outline_rounded, size: 20, color: p.danger),
                onPressed: () async {
                  if (await confirmDialog(context, widget.app, tr('msg.confirmDelete'), action: tr('act.delete'))) {
                    widget.app.db.delete(widget.def.name, r['id'] as String);
                    widget.app.changed();
                    widget.app.toast(tr('msg.deleted'));
                  }
                },
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _cell(Col c, dynamic v, Pal p) {
    final txt = cellText(c, v);
    if (c.type == 'enum' && c.badge.isNotEmpty && v != null) return Badge2(txt, c.badge[v] ?? 'neutral');
    return Text(txt, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: p.text, fontWeight: c.mono ? FontWeight.w700 : FontWeight.w500));
  }
}

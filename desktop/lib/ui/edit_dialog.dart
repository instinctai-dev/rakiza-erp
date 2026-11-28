import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/schema.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> editRecord(BuildContext context, AppState app, String table, Map<String, dynamic>? existing) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Directionality(
      textDirection: I18n.rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Theme(data: buildTheme(app.dark), child: _EditDialog(app: app, table: table, existing: existing)),
    ),
  );
}

class _EditDialog extends StatefulWidget {
  const _EditDialog({required this.app, required this.table, required this.existing});
  final AppState app;
  final String table;
  final Map<String, dynamic>? existing;
  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  final Map<String, TextEditingController> _c = {}; // text/num/date + bi parts as k.en / k.ar
  final Map<String, String> _enum = {};
  Map<String, String> errs = {};

  TableDef get def => widget.app.schema.tables[widget.table]!;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    for (final c in def.cols) {
      final v = ex == null ? null : ex[c.k];
      if (c.type == 'enum') {
        _enum[c.k] = (v as String?) ?? c.opts.first;
      } else if (c.bi) {
        final s = (v ?? '').toString();
        final i = s.indexOf(' | ');
        _c['${c.k}.en'] = TextEditingController(text: i < 0 ? s : s.substring(0, i));
        _c['${c.k}.ar'] = TextEditingController(text: i < 0 ? '' : s.substring(i + 3));
      } else {
        var t = v == null ? '' : v.toString();
        if (ex == null && c.type == 'date') {
          final n = DateTime.now();
          t = '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
        }
        if (ex == null && c.type == 'int' && (c.min ?? 0) == 0 && c.k != 'qty' && c.k != 'rating') t = '0';
        if (v is double && v == v.truncate() && c.type == 'num') t = v.toInt().toString();
        _c[c.k] = TextEditingController(text: t);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final rec = <String, dynamic>{};
    for (final c in def.cols) {
      if (c.type == 'enum') {
        rec[c.k] = _enum[c.k];
      } else if (c.bi) {
        final en = _c['${c.k}.en']!.text.trim(), ar = _c['${c.k}.ar']!.text.trim();
        rec[c.k] = en.isEmpty && ar.isEmpty ? '' : (ar.isEmpty ? en : (en.isEmpty ? ar : '$en | $ar'));
      } else {
        rec[c.k] = _c[c.k]!.text;
      }
    }
    final v = widget.app.schema.validate(widget.table, rec);
    if (!v.ok) {
      setState(() => errs = v.errs);
      return;
    }
    try {
      if (widget.existing == null) {
        widget.app.db.insert(widget.table, v.clean);
      } else {
        widget.app.db.update(widget.table, widget.existing!['id'] as String, v.clean);
      }
      widget.app.changed();
      Navigator.pop(context);
      widget.app.toast(tr('msg.saved'));
    } catch (e) {
      widget.app.toast('${tr('msg.err')}: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final title = '${widget.existing == null ? tr('act.add') : tr('act.edit')} - ${tr('tbl.${widget.table}')}';
    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.text)),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final c in def.cols) _field(c, p),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              PrimaryButton(label: tr('act.cancel'), outlined: true, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 10),
              PrimaryButton(label: tr('act.save'), icon: Icons.check_rounded, onTap: _save),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _label(String s, Col c, Pal p) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text('$s${c.req ? ' *' : ''}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.muted)),
      );

  Widget _field(Col c, Pal p) {
    final err = errs[c.k];
    final lab = tr('col.${c.k}');
    Widget input;
    if (c.type == 'enum') {
      input = InputDecorator(
        decoration: const InputDecoration(),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _enum[c.k],
            isExpanded: true,
            isDense: true,
            dropdownColor: p.surface,
            items: [for (final o in c.opts) DropdownMenuItem(value: o, child: Text(tr('v.$o'), style: TextStyle(color: p.text, fontSize: 14)))],
            onChanged: (v) => setState(() => _enum[c.k] = v ?? c.opts.first),
          ),
        ),
      );
    } else if (c.bi) {
      input = Row(children: [
        Expanded(child: TextField(controller: _c['${c.k}.en'], textDirection: TextDirection.ltr, decoration: InputDecoration(hintText: tr('col.en')))),
        const SizedBox(width: 10),
        Expanded(child: TextField(controller: _c['${c.k}.ar'], textDirection: TextDirection.rtl, decoration: InputDecoration(hintText: tr('col.ar')))),
      ]);
    } else if (c.type == 'date') {
      input = TextField(
        controller: _c[c.k],
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          hintText: 'YYYY-MM-DD',
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_month_rounded, size: 20),
            onPressed: () async {
              final init = DateTime.tryParse(_c[c.k]!.text) ?? DateTime.now();
              final d = await showDatePicker(context: context, initialDate: init, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) {
                _c[c.k]!.text = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
              }
            },
          ),
        ),
      );
    } else {
      input = TextField(
        controller: _c[c.k],
        keyboardType: c.type == 'text' ? TextInputType.text : const TextInputType.numberWithOptions(decimal: true),
        textDirection: c.type == 'text' && !c.mono ? null : TextDirection.ltr,
        decoration: InputDecoration(suffixText: c.suffix),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(lab, c, p),
        input,
        if (err != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(tr(err), style: TextStyle(fontSize: 11.5, color: p.danger, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, AppState app, String message, {String? action, bool danger = true}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return Directionality(
        textDirection: I18n.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Theme(
          data: buildTheme(app.dark),
          child: Builder(builder: (ctx) {
            final p = Pal.of(ctx);
            return AlertDialog(
              backgroundColor: p.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              content: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Text(message, style: TextStyle(color: p.text, fontSize: 14.5, height: 1.5))),
              actions: [
                PrimaryButton(label: tr('act.cancel'), outlined: true, onTap: () => Navigator.pop(ctx, false)),
                PrimaryButton(label: action ?? tr('act.confirm'), color: danger ? p.danger : p.primary, onTap: () => Navigator.pop(ctx, true)),
              ],
            );
          }),
        ),
      );
    },
  );
  return r == true;
}

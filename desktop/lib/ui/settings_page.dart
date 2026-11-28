import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/db.dart';
import '../core/i18n.dart';
import 'edit_dialog.dart';
import 'files.dart';
import 'theme.dart';
import 'widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  TextEditingController? _company;
  String? integrity;

  @override
  void dispose() {
    _company?.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  String _size(int b) => b > 1048576 ? '${(b / 1048576).toStringAsFixed(1)} MB' : '${(b / 1024).ceil()} KB';

  Future<void> _guard(AppState app, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      app.toast('${tr('msg.err')}: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    _company ??= TextEditingController(text: app.company);
    final backups = app.db.listBackups();
    final last = app.db.meta('last_backup');
    final lastD = last == null ? null : DateTime.tryParse(last);

    Widget section(String title, IconData ic, List<Widget> kids) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [CardHeader(title: title, icon: ic), ...kids])),
        );

    Widget kv(String k, String v, {Widget? trailing}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(width: 150, child: Text(k, style: TextStyle(fontSize: 12.5, color: p.muted, fontWeight: FontWeight.w600))),
            Expanded(child: SelectableText(v, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12.5, color: p.text))),
            if (trailing != null) trailing,
          ]),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(tr('set.title'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.text))),
      section(tr('set.appearance'), Icons.palette_rounded, [
        Wrap(spacing: 24, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${tr('set.lang')}:  ', style: TextStyle(color: p.muted, fontWeight: FontWeight.w600)),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English'))],
              selected: {app.lang},
              onSelectionChanged: (s) => app.setLang(s.first),
            ),
          ]),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${tr('set.theme')}:  ', style: TextStyle(color: p.muted, fontWeight: FontWeight.w600)),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [ButtonSegment(value: false, label: Text(tr('set.light'))), ButtonSegment(value: true, label: Text(tr('set.dark')))],
              selected: {app.dark},
              onSelectionChanged: (s) => app.setDark(s.first),
            ),
          ]),
          SizedBox(
            width: 300,
            child: TextField(
              controller: _company,
              decoration: InputDecoration(labelText: tr('set.company'), suffixIcon: IconButton(icon: const Icon(Icons.check_rounded), onPressed: () {
                app.setCompany(_company!.text);
                app.toast(tr('msg.saved'));
              })),
              onSubmitted: (v) {
                app.setCompany(v);
                app.toast(tr('msg.saved'));
              },
            ),
          ),
        ]),
      ]),
      section(tr('set.start'), Icons.rocket_launch_rounded, [
        kv(tr('set.mode'), tr('set.mode.${app.mode}')),
        const SizedBox(height: 6),
        Text(tr('set.startText'), style: TextStyle(fontSize: 13, color: p.text, height: 1.5)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          PrimaryButton(
            label: tr('act.startFresh'),
            icon: Icons.cleaning_services_rounded,
            color: p.danger,
            onTap: () => _guard(app, () async {
              if (await confirmDialog(context, app, tr('msg.confirmStart'), action: tr('act.startFresh'))) {
                app.startFresh();
                app.go('dashboard');
                app.toast(tr('msg.started'));
              }
            }),
          ),
          PrimaryButton(
            label: tr('act.loadDemo'),
            icon: Icons.science_rounded,
            outlined: true,
            onTap: () => _guard(app, () async {
              if (await confirmDialog(context, app, tr('msg.confirmDemo'), action: tr('act.loadDemo'))) {
                app.loadDemo();
                app.toast(tr('msg.demoLoaded'));
              }
            }),
          ),
        ]),
        const SizedBox(height: 6),
        Text(tr('set.demoText'), style: TextStyle(fontSize: 12, color: p.muted)),
      ]),
      section(tr('set.data'), Icons.shield_rounded, [
        kv(tr('set.dataPath'), app.db.dbPath),
        kv(tr('set.backupPath'), app.db.backupDir.path, trailing: TextButton(onPressed: () => openFolder(app.db.backupDir.path), child: Text(tr('act.openFolder')))),
        kv(tr('set.lastBackup'), lastD == null ? tr('set.never') : _fmtDate(lastD)),
        kv(tr('set.integrity'), integrity ?? '-'),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          PrimaryButton(
            label: tr('act.backupNow'),
            icon: Icons.backup_rounded,
            onTap: () => _guard(app, () async {
              app.db.backup('manual');
              app.toast(tr('msg.backedUp'));
              setState(() {});
            }),
          ),
          PrimaryButton(
            label: tr('act.check'),
            icon: Icons.health_and_safety_rounded,
            outlined: true,
            onTap: () => setState(() => integrity = app.db.integrityOk() ? tr('set.integrityOk') : tr('set.integrityBad')),
          ),
          PrimaryButton(
            label: tr('act.exportJson'),
            icon: Icons.upload_file_rounded,
            outlined: true,
            onTap: () => _guard(app, () async {
              final path = await pickSavePath('rakiza-backup-${stampNow()}.json', 'json');
              if (path == null) return;
              app.db.exportJson(path);
              app.toast(tr('msg.exported', {'p': path}));
            }),
          ),
          PrimaryButton(
            label: tr('act.exportAllCsv'),
            icon: Icons.folder_zip_rounded,
            outlined: true,
            onTap: () => _guard(app, () async {
              final dir = await pickDir();
              if (dir == null) return;
              app.db.exportAllCsv(dir);
              app.toast(tr('msg.exported', {'p': dir}));
            }),
          ),
          PrimaryButton(
            label: tr('act.import'),
            icon: Icons.file_open_rounded,
            outlined: true,
            onTap: () => _guard(app, () async {
              final path = await pickFile('json');
              if (path == null) return;
              if (!context.mounted) return;
              if (!await confirmDialog(context, app, tr('msg.confirmImport'), action: tr('act.import'))) return;
              try {
                app.importJson(File(path).readAsStringSync());
              } on FormatException {
                app.toast(tr('msg.badFile'), error: true);
              }
            }),
          ),
        ]),
        const SizedBox(height: 16),
        Text(tr('set.backups'), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.text)),
        const SizedBox(height: 6),
        if (backups.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(tr('set.noBackups'), style: TextStyle(color: p.muted, fontSize: 12.5))),
        for (final b in backups.take(12)) _BackupRow(b: b, size: _size(b.size), when: _fmtDate(b.modified), onRestore: () => _guard(app, () async {
          if (await confirmDialog(context, app, tr('msg.confirmRestore'), action: tr('act.restore'))) {
            app.restoreBackup(b.path);
            app.toast(tr('msg.restored'));
          }
        })),
      ]),
      section(tr('set.plan'), Icons.verified_user_rounded, [
        Text(tr('set.planText'), style: TextStyle(fontSize: 13, color: p.text, height: 1.8)),
      ]),
      section(tr('set.about'), Icons.info_outline_rounded, [
        Text('Rakiza ERP 1.0.0\nSQLite - Flutter - Windows', style: TextStyle(fontSize: 12.5, color: p.muted, height: 1.6)),
      ]),
    ]);
  }
}

class _BackupRow extends StatelessWidget {
  const _BackupRow({required this.b, required this.size, required this.when, required this.onRestore});
  final BackupInfo b;
  final String size, when;
  final VoidCallback onRestore;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final tone = b.kind == 'auto' ? 'info' : b.kind == 'manual' ? 'ok' : 'warn';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.border.withValues(alpha: .6)))),
      child: Row(children: [
        Icon(Icons.save_rounded, size: 18, color: p.muted),
        const SizedBox(width: 10),
        Expanded(child: Text(when, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12.5, color: p.text, fontWeight: FontWeight.w600))),
        Badge2(b.kind, tone),
        const SizedBox(width: 14),
        SizedBox(width: 70, child: Text(size, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, color: p.muted))),
        TextButton(onPressed: onRestore, child: Text(tr('act.restore'))),
      ]),
    );
  }
}

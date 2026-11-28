import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import 'edit_dialog.dart';
import 'shell.dart';
import 'theme.dart';
import 'widgets.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    final db = app.db;
    final wo = db.list('work_orders');
    final mat = db.list('materials');
    final inv = db.list('invoices');
    final ins = db.list('inspections');
    final mc = db.list('machines');
    final tk = db.list('maintenance_tickets');

    final open = wo.where((r) => r['status'] != 'done').length;
    final output = wo.fold<int>(0, (a, r) => a + ((r['done'] as int?) ?? 0));
    final low = mat.where((r) => ((r['qty'] as int?) ?? 0) < ((r['reorder'] as int?) ?? 0)).length;
    final paid = inv.where((r) => r['status'] == 'paid').toList();
    final rev = paid.fold<double>(0, (a, r) => a + ((r['amount'] as num?) ?? 0));
    final overdue = inv.where((r) => r['status'] == 'overdue').length;
    final running = mc.where((r) => r['status'] == 'running').toList();
    final oee = running.isEmpty ? 0 : (running.fold<int>(0, (a, r) => a + ((r['oee'] as int?) ?? 0)) / running.length).round();
    final sampled = ins.fold<int>(0, (a, r) => a + ((r['sampled'] as int?) ?? 0));
    final defects = ins.fold<int>(0, (a, r) => a + ((r['defects'] as int?) ?? 0));
    final scrap = sampled == 0 ? '0.0' : (defects / sampled * 100).toStringAsFixed(1);
    final openTk = tk.where((r) => r['status'] != 'closed').length;

    final byDayDone = <String, double>{}, byDayPlan = <String, double>{};
    for (final r in wo) {
      final d = r['due'] as String? ?? '';
      if (d.isEmpty) continue;
      byDayDone[d] = (byDayDone[d] ?? 0) + ((r['done'] as int?) ?? 0);
      byDayPlan[d] = (byDayPlan[d] ?? 0) + ((r['qty'] as int?) ?? 0);
    }
    final keys = byDayPlan.keys.toList()..sort();
    final days = keys.length > 8 ? keys.sublist(keys.length - 8) : keys;
    final statuses = ['planned', 'in_progress', 'qc', 'done'];
    final stColors = [p.muted, p.info, p.warn, p.ok];
    final stCounts = [for (final s in statuses) wo.where((r) => r['status'] == s).length.toDouble()];

    final kpis = [
      KpiCard(icon: Icons.precision_manufacturing_rounded, color: p.info, label: tr('kpi.openWo'), value: fmtNum(open), sub: tr('kpi.ofTotal', {'n': '${wo.length}'})),
      KpiCard(icon: Icons.inventory_2_rounded, color: p.ok, label: tr('kpi.output'), value: fmtNum(output), sub: tr('kpi.units', {'n': fmtNum(output)})),
      KpiCard(icon: Icons.warning_amber_rounded, color: p.danger, label: tr('kpi.lowStock'), value: fmtNum(low), sub: tr('kpi.ofTotal', {'n': '${mat.length}'}), trend: low == 0 ? null : false),
      KpiCard(icon: Icons.payments_rounded, color: p.warn, label: tr('kpi.revenue'), value: fmtNum(rev), sub: tr('kpi.invoices', {'n': '${paid.length}'}), trend: paid.isEmpty ? null : true),
    ];

    final recent = wo.take(6).toList();

    final main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const HeroBanner(),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (c, box) {
        final cols = box.maxWidth >= 760 ? 4 : 2;
        final w = (box.maxWidth - 12 * (cols - 1)) / cols;
        return Wrap(spacing: 12, runSpacing: 12, children: [for (final k in kpis) SizedBox(width: w, child: k)]);
      }),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (c, box) {
        final line = AppCard(
          child: SizedBox(
            height: 262,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(tr('chart.prod'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text))),
                _Legend(p.ok, tr('chart.completed')),
                const SizedBox(width: 12),
                _Legend(p.info, tr('chart.planned')),
              ]),
              const SizedBox(height: 8),
              Expanded(
                child: days.isEmpty
                    ? Center(child: Text(tr('msg.noData'), style: TextStyle(color: p.muted)))
                    : LineChart(
                        labels: [for (final d in days) d.substring(5)],
                        a: [for (final d in days) byDayDone[d] ?? 0],
                        b: [for (final d in days) byDayPlan[d] ?? 0],
                        aName: tr('chart.completed'),
                        bName: tr('chart.planned'),
                      ),
              ),
            ]),
          ),
        );
        final donut = AppCard(
          child: SizedBox(
            height: 262,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('chart.byCategory'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text)),
              const SizedBox(height: 10),
              Expanded(
                child: Row(children: [
                  Expanded(child: DonutChart(values: stCounts, colors: stColors, centerTop: '${wo.length}', centerBottom: tr('chart.orders'))),
                  const SizedBox(width: 10),
                  Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (var i = 0; i < statuses.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(children: [
                          Container(width: 10, height: 10, decoration: BoxDecoration(color: stColors[i], shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(tr('v.${statuses[i]}'), style: TextStyle(fontSize: 12.5, color: p.text)),
                          const SizedBox(width: 14),
                          Text(wo.isEmpty ? '0%' : '${(stCounts[i] / wo.length * 100).round()}%', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.text)),
                        ]),
                      ),
                  ]),
                ]),
              ),
            ]),
          ),
        );
        if (box.maxWidth < 780) return Column(children: [line, const SizedBox(height: 14), donut]);
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: line), const SizedBox(width: 14), Expanded(flex: 2, child: donut)]);
      }),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (c, box) {
        final woCard = AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CardHeader(title: tr('dash.recentWo'), action: tr('dash.viewAll'), onAction: () => app.go('production')),
            _MiniHead([tr('col.code'), tr('col.product'), tr('col.qty'), tr('col.status')], const [2, 4, 2, 3]),
            if (recent.isEmpty) Padding(padding: const EdgeInsets.all(18), child: Center(child: Text(tr('msg.noData'), style: TextStyle(color: p.muted)))),
            for (final r in recent)
              _MiniRow(const [2, 4, 2, 3], [
                Text('${r['code']}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.text)),
                Text(bi(r['product']), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.text)),
                Text(fmtNum(r['qty'] as num?), style: TextStyle(fontSize: 12.5, color: p.text)),
                Align(alignment: AlignmentDirectional.centerStart, child: Badge2(tr('v.${r['status']}'), _tone('work_orders', 'status', '${r['status']}', app))),
              ]),
          ]),
        );
        final mcCard = AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CardHeader(title: tr('chart.machines'), action: tr('dash.viewAll'), onAction: () => app.go('maintenance')),
            _MiniHead([tr('col.name'), tr('col.status'), tr('col.oee')], const [4, 3, 3]),
            if (mc.isEmpty) Padding(padding: const EdgeInsets.all(18), child: Center(child: Text(tr('msg.noData'), style: TextStyle(color: p.muted)))),
            for (final r in mc.take(6))
              _MiniRow(const [4, 3, 3], [
                Text(bi(r['name']), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.text, fontWeight: FontWeight.w600)),
                Align(alignment: AlignmentDirectional.centerStart, child: Badge2(tr('v.${r['status']}'), _tone('machines', 'status', '${r['status']}', app))),
                Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: ((r['oee'] as int?) ?? 0) / 100, minHeight: 6, backgroundColor: p.border, color: ((r['oee'] as int?) ?? 0) >= 75 ? p.ok : p.warn),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('${r['oee']}%', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.text)),
                ]),
              ]),
          ]),
        );
        if (box.maxWidth < 780) return Column(children: [woCard, const SizedBox(height: 14), mcCard]);
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: woCard), const SizedBox(width: 14), Expanded(flex: 4, child: mcCard)]);
      }),
      const SizedBox(height: 14),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 10, spacing: 24, children: [
          _FootStat(Icons.speed_rounded, p.info, tr('kpi.oee'), '$oee%'),
          _FootStat(Icons.fact_check_rounded, p.warn, tr('kpi.scrap'), '$scrap%'),
          _FootStat(Icons.receipt_long_rounded, p.danger, tr('kpi.overdue'), fmtNum(overdue)),
          _FootStat(Icons.build_circle_rounded, p.ok, tr('kpi.tickets'), fmtNum(openTk)),
        ]),
      ),
    ]);

    final audit = db.recentAudit(6);
    final rail = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CardHeader(title: tr('dash.quick'), icon: Icons.bolt_rounded),
          LayoutBuilder(builder: (c, box) {
            final w = (box.maxWidth - 10 * 2) / 3;
            final items = [
              ('work_orders', Icons.precision_manufacturing_rounded, 'qa.wo', p.info),
              ('materials', Icons.inventory_2_rounded, 'qa.mat', p.ok),
              ('purchase_orders', Icons.shopping_cart_rounded, 'qa.po', p.warn),
              ('sales_orders', Icons.sell_rounded, 'qa.so', p.info),
              ('inspections', Icons.verified_rounded, 'qa.insp', p.ok),
              ('maintenance_tickets', Icons.build_rounded, 'qa.tk', p.danger),
            ];
            return Wrap(spacing: 10, runSpacing: 10, children: [
              for (final it in items)
                SizedBox(
                  width: w,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => editRecord(context, app, it.$1, null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                      decoration: BoxDecoration(color: p.surface2, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.border)),
                      child: Column(children: [
                        Container(width: 34, height: 34, decoration: BoxDecoration(color: it.$4.withValues(alpha: .15), borderRadius: BorderRadius.circular(10)), child: Icon(it.$2, size: 19, color: it.$4)),
                        const SizedBox(height: 7),
                        Text(tr(it.$3), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.text, height: 1.2)),
                      ]),
                    ),
                  ),
                ),
            ]);
          }),
        ]),
      ),
      const SizedBox(height: 14),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CardHeader(title: tr('dash.activity'), icon: Icons.history_rounded),
          if (audit.isEmpty) Padding(padding: const EdgeInsets.all(14), child: Center(child: Text(tr('dash.noActivity'), style: TextStyle(color: p.muted, fontSize: 12.5)))),
          for (final a in audit) _ActivityRow(a),
        ]),
      ),
      const SizedBox(height: 14),
      _SafetyPromo(onTap: () => app.go('settings')),
    ]);

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 1180;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: main), const SizedBox(width: 14), SizedBox(width: 318, child: rail)])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [main, const SizedBox(height: 14), rail]),
      );
    });
  }
}

String _tone(String table, String col, String v, AppState app) => app.schema.tables[table]!.col(col).badge[v] ?? 'neutral';

class _Legend extends StatelessWidget {
  const _Legend(this.c, this.t);
  final Color c;
  final String t;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Row(children: [
      Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(t, style: TextStyle(fontSize: 12, color: p.muted)),
    ]);
  }
}

class _MiniHead extends StatelessWidget {
  const _MiniHead(this.labels, this.flex);
  final List<String> labels;
  final List<int> flex;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.border))),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++) Expanded(flex: flex[i], child: Text(labels[i], style: TextStyle(fontSize: 11.5, color: p.muted, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _MiniRow extends StatelessWidget {
  const _MiniRow(this.flex, this.cells);
  final List<int> flex;
  final List<Widget> cells;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.border.withValues(alpha: .6)))),
      child: Row(children: [
        for (var i = 0; i < cells.length; i++) Expanded(flex: flex[i], child: Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: cells[i])),
      ]),
    );
  }
}

class _FootStat extends StatelessWidget {
  const _FootStat(this.icon, this.c, this.label, this.value);
  final IconData icon;
  final Color c;
  final String label, value;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: c.withValues(alpha: .15), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: c, size: 22)),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: p.muted)),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.text)),
      ]),
    ]);
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow(this.a);
  final Map<String, dynamic> a;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final op = a['op'] as String? ?? '';
    final tbl = a['tbl'] as String? ?? '';
    final tone = op == 'insert' ? 'ok' : op == 'delete' ? 'danger' : 'info';
    final ic = op == 'insert' ? Icons.add_circle_rounded : op == 'delete' ? Icons.delete_rounded : Icons.edit_rounded;
    final ts = DateTime.tryParse('${a['ts']}');
    var when = '';
    if (ts != null) {
      final m = DateTime.now().difference(ts).inMinutes;
      when = m < 1 ? tr('time.now') : m < 60 ? tr('time.m', {'n': '$m'}) : m < 1440 ? tr('time.h', {'n': '${m ~/ 60}'}) : tr('time.d', {'n': '${m ~/ 1440}'});
    }
    final what = I18n.d['en']!.containsKey('tbl.$tbl') ? tr('tbl.$tbl') : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: p.tone(tone).withValues(alpha: .15), borderRadius: BorderRadius.circular(10)), child: Icon(ic, size: 18, color: p.tone(tone))),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(op == 'insert' || op == 'update' || op == 'delete' ? tr('op.$op') : (op == 'clear' ? tr('act.startFresh') : op == 'demo' ? tr('act.loadDemo') : op == 'import' ? tr('act.import') : op), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.text)),
            Text(what, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: p.muted)),
          ]),
        ),
        Text(when, style: TextStyle(fontSize: 11, color: p.muted)),
      ]),
    );
  }
}

class _SafetyPromo extends StatelessWidget {
  const _SafetyPromo({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(colors: [Color(0xFF0D2B63), Color(0xFF1B57B8)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.shield_rounded, color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(child: Text(tr('promo2.title'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, height: 1.25))),
        ]),
        const SizedBox(height: 8),
        Text(tr('promo2.sub'), style: const TextStyle(color: Color(0xFFC3D5F3), fontSize: 12.5)),
        const SizedBox(height: 12),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(tr('promo2.btn'), style: const TextStyle(color: Color(0xFF0D2B63), fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(width: 6),
              Icon(I18n.rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, size: 16, color: const Color(0xFF0D2B63)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final feats = [
      (Icons.cloud_off_rounded, tr('hero.f1'), const Color(0xFF22C58A)),
      (Icons.shield_rounded, tr('hero.f2'), const Color(0xFF4C93FF)),
      (Icons.translate_rounded, tr('hero.f3'), const Color(0xFFF5A623)),
      (Icons.ios_share_rounded, tr('hero.f4'), const Color(0xFF9B6BFF)),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 196,
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: HeroPainter(I18n.rtl))),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('hero.welcome'), style: const TextStyle(color: Color(0xFF8FB6F5), fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 470),
                  child: Text(tr('hero.title'), style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800, height: 1.2)),
                ),
                const SizedBox(height: 5),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Text(tr('hero.sub'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFC3D5F3), fontSize: 12.5, height: 1.4)),
                ),
              ]),
              Wrap(spacing: 14, runSpacing: 6, children: [
                for (final f in feats)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 28, height: 28, decoration: BoxDecoration(color: f.$3.withValues(alpha: .22), shape: BoxShape.circle), child: Icon(f.$1, size: 15, color: f.$3)),
                    const SizedBox(width: 6),
                    Text(f.$2, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

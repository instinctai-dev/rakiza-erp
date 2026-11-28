import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import 'dashboard.dart';
import 'search_page.dart';
import 'settings_page.dart';
import 'reports_page.dart';
import 'table_page.dart';
import 'theme.dart';
import 'widgets.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final _scaffold = GlobalKey<ScaffoldState>();
  final _searchCtl = TextEditingController();

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    // show pending notice once
    if (app.notice != null) {
      final msg = app.notice!;
      final err = app.noticeIsError;
      app.clearNotice();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            width: 460,
            backgroundColor: err ? p.danger : const Color(0xFF0D2B63),
            content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            duration: Duration(seconds: err ? 9 : 3),
          ));
      });
    }
    return LayoutBuilder(builder: (context, box) {
      final narrow = box.maxWidth < 920;
      final sidebar = Sidebar(onNavigate: () {
        if (narrow) _scaffold.currentState?.closeDrawer();
      });
      return Scaffold(
        key: _scaffold,
        drawer: narrow ? Drawer(width: 260, backgroundColor: sidebarTop, child: sidebar) : null,
        body: Row(children: [
          if (!narrow) SizedBox(width: 248, child: sidebar),
          Expanded(
            child: Column(children: [
              TopBar(narrow: narrow, onMenu: () => _scaffold.currentState?.openDrawer(), searchCtl: _searchCtl),
              if (app.mode == 'demo') const DemoBanner(),
              Expanded(child: _page(app)),
            ]),
          ),
        ]),
      );
    });
  }

  Widget _page(AppState app) {
    switch (app.route) {
      case 'dashboard':
        return const DashboardPage();
      case 'reports':
        return const ReportsPage();
      case 'settings':
        return const SettingsPage();
      case 'search':
        return const SearchPage();
      default:
        return TablePage(key: ValueKey('${app.route}/${app.tab}'));
    }
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: p.warn.withValues(alpha: .14), borderRadius: BorderRadius.circular(10), border: Border.all(color: p.warn.withValues(alpha: .4))),
      child: Row(children: [
        Icon(Icons.science_rounded, size: 18, color: p.warn),
        const SizedBox(width: 10),
        Expanded(child: Text(tr('demo.banner'), style: TextStyle(fontSize: 12.5, color: p.text, fontWeight: FontWeight.w600))),
        const SizedBox(width: 10),
        PrimaryButton(label: tr('act.startUsing'), icon: Icons.rocket_launch_rounded, color: p.warn, onTap: () => app.go('settings')),
      ]),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key, required this.onNavigate});
  final VoidCallback onNavigate;
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [sidebarTop, sidebarBottom])),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Row(children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [Color(0xFF4DA3FF), Color(0xFF1E6BF5)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                child: const Icon(Icons.precision_manufacturing_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('app.name'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, height: 1.1)),
                  Text(tr('app.tag'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF9DB4DA), fontSize: 11)),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              for (final m in app.schema.modules)
                _NavItem(
                  icon: iconFor(m.icon),
                  label: tr('mod.${m.key}'),
                  active: app.route == m.key || (app.route == 'search' && false),
                  onTap: () {
                    app.go(m.key);
                    onNavigate();
                  },
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 150,
                decoration: BoxDecoration(color: const Color(0xFF0F3A82), border: Border.all(color: const Color(0xFF2A5CB0).withValues(alpha: .6)), borderRadius: BorderRadius.circular(14)),
                child: Stack(children: [
                  Positioned.fill(child: CustomPaint(painter: WavePainter())),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 34, height: 34,
                        decoration: BoxDecoration(color: const Color(0xFF1E6BF5), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.shield_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(tr('side.promoTitle'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800, height: 1.25)),
                      const SizedBox(height: 3),
                      Text(tr('side.promoSub'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFB4C8EA), fontSize: 11)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('Rakiza ERP v1.0.0', style: TextStyle(color: const Color(0xFF8CA3CC).withValues(alpha: .8), fontSize: 11)),
          ),
        ]),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: MouseRegion(
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: widget.active ? brandBlue : (hover ? Colors.white.withValues(alpha: .07) : Colors.transparent),
              borderRadius: BorderRadius.circular(11),
              boxShadow: widget.active ? [BoxShadow(color: brandBlue.withValues(alpha: .45), blurRadius: 14, offset: const Offset(0, 5))] : null,
            ),
            child: Row(children: [
              Icon(widget.icon, size: 22, color: widget.active ? Colors.white : const Color(0xFFC3D2EE)),
              const SizedBox(width: 14),
              Expanded(child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: widget.active ? FontWeight.w700 : FontWeight.w500, color: widget.active ? Colors.white : const Color(0xFFD5E0F4)))),
            ]),
          ),
        ),
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.narrow, required this.onMenu, required this.searchCtl});
  final bool narrow;
  final VoidCallback onMenu;
  final TextEditingController searchCtl;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = Pal.of(context);
    final alerts = Alerts.compute(app);
    final now = DateTime.now();
    final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        if (narrow) IconButton(onPressed: onMenu, icon: Icon(Icons.menu_rounded, color: p.text)),
        if (!narrow)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.border)),
            child: Row(children: [
              Icon(Icons.calendar_month_rounded, color: p.primary, size: 20),
              const SizedBox(width: 8),
              Text(date, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.text)),
            ]),
          ),
        const SizedBox(width: 14),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                height: 44,
                decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(30), border: Border.all(color: p.border), boxShadow: [BoxShadow(color: p.shadow, blurRadius: 12, offset: const Offset(0, 4))]),
                child: Row(children: [
                  const SizedBox(width: 14),
                  Icon(Icons.search_rounded, color: p.muted, size: 21),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: searchCtl,
                      onChanged: app.search,
                      style: TextStyle(fontSize: 13.5, color: p.text),
                      decoration: InputDecoration(
                        border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: true, fillColor: Colors.transparent, hoverColor: Colors.transparent,
                        hintText: tr('search.global'), hintStyle: TextStyle(color: p.muted, fontSize: 13.5),
                      ),
                    ),
                  ),
                  if (app.q.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 18, color: p.muted),
                      onPressed: () {
                        searchCtl.clear();
                        app.search('');
                      },
                    ),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _RoundBtn(icon: Icons.translate_rounded, tooltip: tr(I18n.lang == 'ar' ? 'en' : 'ar'), onTap: app.toggleLang, label: I18n.lang == 'ar' ? 'EN' : 'ع'),
        const SizedBox(width: 8),
        _RoundBtn(icon: p.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, tooltip: p.dark ? tr('set.light') : tr('set.dark'), onTap: () => app.setDark(!app.dark)),
        const SizedBox(width: 8),
        Stack(clipBehavior: Clip.none, children: [
          _RoundBtn(icon: Icons.notifications_none_rounded, tooltip: tr('alerts.title'), onTap: () => showAlerts(context, alerts)),
          if (alerts.isNotEmpty)
            PositionedDirectional(
              top: -3, end: -3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: p.danger, borderRadius: BorderRadius.circular(10)),
                child: Text('${alerts.length}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ),
        ]),
        const SizedBox(width: 14),
        Container(width: 1, height: 34, color: p.border),
        const SizedBox(width: 14),
        CircleAvatar(radius: 20, backgroundColor: p.primary, child: const Icon(Icons.person_rounded, color: Colors.white)),
        if (!narrow) ...[
          const SizedBox(width: 10),
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(app.company.isEmpty ? tr('app.name') : app.company, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.text)),
            ),
            Text(tr('user.local'), style: TextStyle(fontSize: 11.5, color: p.muted)),
          ]),
        ],
      ]),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.tooltip, required this.onTap, this.label});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 42,
          constraints: const BoxConstraints(minWidth: 42),
          padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 10),
          decoration: BoxDecoration(color: p.surface, shape: label == null ? BoxShape.circle : BoxShape.rectangle, borderRadius: label == null ? null : BorderRadius.circular(22), border: Border.all(color: p.border)),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 20, color: p.text),
            if (label != null) ...[const SizedBox(width: 5), Text(label!, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: p.text))],
          ]),
        ),
      ),
    );
  }
}

class AlertItem {
  AlertItem(this.tone, this.msg, this.route);
  final String tone, msg, route;
}

class Alerts {
  static List<AlertItem> compute(AppState app) {
    final out = <AlertItem>[];
    for (final r in app.db.list('materials')) {
      if ((r['qty'] as int? ?? 0) < (r['reorder'] as int? ?? 0)) {
        out.add(AlertItem('warn', '${tr('alert.low')}: ${bi(r['name'])} (${fmtNum(r['qty'] as num?)}/${fmtNum(r['reorder'] as num?)})', 'inventory'));
      }
    }
    for (final r in app.db.list('machines')) {
      if (r['status'] == 'down') out.add(AlertItem('danger', '${tr('alert.down')}: ${bi(r['name'])}', 'maintenance'));
    }
    for (final r in app.db.list('invoices')) {
      if (r['status'] == 'overdue') out.add(AlertItem('danger', '${tr('alert.overdue')}: ${r['code']}', 'sales'));
    }
    return out;
  }
}

void showAlerts(BuildContext context, List<AlertItem> alerts) {
  final app = AppScope.of(context);
  showDialog<void>(
    context: context,
    builder: (ctx) {
      final p = Pal.of(ctx);
      return Directionality(
        textDirection: I18n.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: p.surface,
          title: Text(tr('alerts.title'), style: TextStyle(color: p.text, fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 420,
            child: alerts.isEmpty
                ? Text(tr('alert.none'), style: TextStyle(color: p.muted))
                : ListView(shrinkWrap: true, children: [
                    for (final a in alerts)
                      ListTile(
                        dense: true,
                        leading: Icon(Icons.warning_amber_rounded, color: p.tone(a.tone)),
                        title: Text(a.msg, style: TextStyle(color: p.text, fontSize: 13)),
                        onTap: () {
                          Navigator.pop(ctx);
                          app.go(a.route);
                        },
                      ),
                  ]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('act.close')))],
        ),
      );
    },
  );
}

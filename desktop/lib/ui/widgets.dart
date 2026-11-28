import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/i18n.dart';
import 'theme.dart';

IconData iconFor(String n) {
  switch (n) {
    case 'home':
      return Icons.dashboard_rounded;
    case 'factory':
      return Icons.precision_manufacturing_rounded;
    case 'box':
      return Icons.inventory_2_rounded;
    case 'cart':
      return Icons.shopping_cart_rounded;
    case 'tag':
      return Icons.sell_rounded;
    case 'check':
      return Icons.verified_rounded;
    case 'wrench':
      return Icons.build_rounded;
    case 'users':
      return Icons.groups_rounded;
    case 'chart':
      return Icons.bar_chart_rounded;
    case 'cog':
      return Icons.settings_rounded;
    default:
      return Icons.circle;
  }
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.gradient, this.clip = false});
  final Widget child;
  final EdgeInsets padding;
  final Gradient? gradient;
  final bool clip;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: gradient == null ? p.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: child,
    );
  }
}

class CardHeader extends StatelessWidget {
  const CardHeader({super.key, required this.title, this.icon, this.action, this.onAction, this.iconColor});
  final String title;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;
  final Color? iconColor;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        if (icon != null) ...[Icon(icon, size: 20, color: iconColor ?? p.primary), const SizedBox(width: 8)],
        Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text))),
        if (action != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(action!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.primary)),
                const SizedBox(width: 2),
                Icon(I18n.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 16, color: p.primary),
              ]),
            ),
          ),
      ]),
    );
  }
}

class Badge2 extends StatelessWidget {
  const Badge2(this.label, this.tone, {super.key});
  final String label, tone;
  @override
  Widget build(BuildContext context) {
    final c = Pal.of(context).tone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
    );
  }
}

class KpiCard extends StatelessWidget {
  const KpiCard({super.key, required this.icon, required this.color, required this.label, required this.value, required this.sub, this.trend});
  final IconData icon;
  final Color color;
  final String label, value, sub;
  final bool? trend;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(color: color.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.muted, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.text, height: 1.15)),
            ),
            const SizedBox(height: 2),
            Row(children: [
              if (trend != null) Icon(trend! ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 13, color: trend! ? p.ok : p.danger),
              if (trend != null) const SizedBox(width: 2),
              Expanded(child: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: trend == null ? p.muted : (trend! ? p.ok : p.danger), fontWeight: FontWeight.w600))),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap, this.icon, this.color, this.outlined = false});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final bool outlined;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final c = color ?? p.primary;
    return Material(
      color: outlined ? Colors.transparent : c,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: outlined ? BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: p.border)) : null,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 18, color: outlined ? p.text : Colors.white), const SizedBox(width: 8)],
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: outlined ? p.text : Colors.white))),
          ]),
        ),
      ),
    );
  }
}

// ---------------- charts ----------------

class LineChart extends StatefulWidget {
  const LineChart({super.key, required this.labels, required this.a, required this.b, required this.aName, required this.bName});
  final List<String> labels;
  final List<double> a, b;
  final String aName, bName;
  @override
  State<LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<LineChart> {
  int? hover;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(builder: (c, box) {
        return MouseRegion(
          onHover: (e) {
            final n = widget.labels.length;
            if (n < 2) return;
            const left = 44.0, right = 10.0;
            final w = box.maxWidth - left - right;
            final i = ((e.localPosition.dx - left) / w * (n - 1)).round().clamp(0, n - 1);
            if (i != hover) setState(() => hover = i);
          },
          onExit: (_) => setState(() => hover = null),
          child: CustomPaint(
            size: Size(box.maxWidth, box.maxHeight),
            painter: _LinePainter(widget.labels, widget.a, widget.b, p, hover, widget.aName, widget.bName),
          ),
        );
      }),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.labels, this.a, this.b, this.p, this.hover, this.an, this.bn);
  final List<String> labels;
  final List<double> a, b;
  final Pal p;
  final int? hover;
  final String an, bn;

  void _text(Canvas c, String s, Offset o, {double size = 11, Color? color, TextAlign align = TextAlign.left, FontWeight w = FontWeight.w500}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size, color: color ?? p.muted, fontWeight: w, fontFamily: I18n.rtl ? 'Cairo' : 'Inter')),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = align == TextAlign.center ? -tp.width / 2 : align == TextAlign.right ? -tp.width : 0.0;
    tp.paint(c, o + Offset(dx, 0));
  }

  Path _smooth(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i], p1 = pts[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 44.0, right = 10.0, top = 14.0, bottom = 28.0;
    final w = size.width - left - right, h = size.height - top - bottom;
    final n = labels.length;
    var maxV = 1.0;
    for (final v in [...a, ...b]) {
      maxV = math.max(maxV, v);
    }
    final step = _niceStep(maxV / 4);
    final top0 = step * (maxV / step).ceil();
    final grid = Paint()..color = p.border..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = top + h - h * (i * step / top0);
      if (i * step > top0 + 0.001) break;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
      _text(canvas, _short(i * step), Offset(left - 8, y - 7), align: TextAlign.right);
    }
    if (n == 0) return;
    Offset pt(int i, double v) => Offset(left + (n == 1 ? w / 2 : w * i / (n - 1)), top + h - h * (v / top0));
    for (var i = 0; i < n; i++) {
      _text(canvas, labels[i], Offset(pt(i, 0).dx, size.height - 20), align: TextAlign.center, size: 10.5);
    }
    void series(List<double> s, Color col) {
      if (s.isEmpty) return;
      final pts = [for (var i = 0; i < n; i++) pt(i, s[i])];
      if (n == 1) {
        canvas.drawCircle(pts.first, 4, Paint()..color = col);
        return;
      }
      final line = _smooth(pts);
      final fill = Path.from(line)..lineTo(pts.last.dx, top + h)..lineTo(pts.first.dx, top + h)..close();
      canvas.drawPath(fill, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [col.withValues(alpha: .22), col.withValues(alpha: 0)]).createShader(Rect.fromLTWH(left, top, w, h)));
      canvas.drawPath(line, Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round);
      for (final o in pts) {
        canvas.drawCircle(o, 4, Paint()..color = p.surface);
        canvas.drawCircle(o, 4, Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = 2);
      }
    }

    series(b, p.info);
    series(a, p.ok);
    if (hover != null && hover! < n) {
      final x = pt(hover!, 0).dx;
      canvas.drawLine(Offset(x, top), Offset(x, top + h), Paint()..color = p.muted.withValues(alpha: .4)..strokeWidth = 1);
      final lines = ['${labels[hover!]}', '$an: ${_short(a[hover!])}', '$bn: ${_short(b[hover!])}'];
      const bw = 130.0, bh = 58.0;
      var bx = x + 10;
      if (bx + bw > size.width) bx = x - bw - 10;
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(bx, top + 4, bw, bh), const Radius.circular(8));
      canvas.drawRRect(r, Paint()..color = const Color(0xFF0D2B63));
      for (var i = 0; i < lines.length; i++) {
        _text(canvas, lines[i], Offset(bx + 10, top + 10 + i * 16), color: Colors.white, size: 11, w: i == 0 ? FontWeight.w700 : FontWeight.w500);
      }
    }
  }

  double _niceStep(double raw) {
    if (raw <= 0) return 1;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final f = raw / mag;
    final nf = f <= 1 ? 1 : f <= 2 ? 2 : f <= 5 ? 5 : 10;
    return nf * mag;
  }

  String _short(double v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1).replaceFirst(RegExp(r'\.0$'), '')}K' : v.round().toString();

  @override
  bool shouldRepaint(covariant _LinePainter o) => true;
}

class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.values, required this.colors, required this.centerTop, required this.centerBottom});
  final List<double> values;
  final List<Color> colors;
  final String centerTop, centerBottom;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return CustomPaint(
      painter: _DonutPainter(values, colors, p),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(centerTop, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.text)),
          Text(centerBottom, style: TextStyle(fontSize: 11.5, color: p.muted)),
        ]),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.v, this.c, this.p);
  final List<double> v;
  final List<Color> c;
  final Pal p;
  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height);
    final rect = Rect.fromCenter(center: size.center(Offset.zero), width: d - 14, height: d - 14);
    final total = v.fold(0.0, (a, b) => a + b);
    const sw = 24.0;
    final r = rect.deflate(sw / 2);
    if (total == 0) {
      canvas.drawArc(r, 0, math.pi * 2, false, Paint()..color = p.border..style = PaintingStyle.stroke..strokeWidth = sw);
      return;
    }
    var start = -math.pi / 2;
    const gap = 0.03;
    for (var i = 0; i < v.length; i++) {
      if (v[i] <= 0) continue;
      final sweep = v[i] / total * math.pi * 2;
      canvas.drawArc(r, start + gap / 2, math.max(0.001, sweep - gap), false, Paint()..color = c[i]..style = PaintingStyle.stroke..strokeWidth = sw..strokeCap = StrokeCap.butt);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter o) => true;
}

// ---------------- illustrations ----------------

class HeroPainter extends CustomPainter {
  HeroPainter(this.rtl);
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..shader = const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xFF081A3F), Color(0xFF0B2A5E), Color(0xFF123F86)]).createShader(Offset.zero & size));
    canvas.save();
    if (rtl) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    // glow
    canvas.drawCircle(Offset(w * .78, h * .35), h * .9, Paint()..shader = RadialGradient(colors: [const Color(0xFF3B8BFF).withValues(alpha: .45), Colors.transparent]).createShader(Rect.fromCircle(center: Offset(w * .78, h * .35), radius: h * .9)));
    // shelving
    final shelf = Paint()..color = const Color(0xFF1B4C9A).withValues(alpha: .55)..strokeWidth = 3;
    for (var i = 0; i < 6; i++) {
      final x = w * .52 + i * w * .09;
      canvas.drawLine(Offset(x, h * .1), Offset(x, h), shelf);
    }
    for (var r = 0; r < 4; r++) {
      final y = h * (.25 + r * .18);
      canvas.drawLine(Offset(w * .5, y), Offset(w, y), shelf);
      for (var i = 0; i < 5; i++) {
        final bx = w * .535 + i * w * .09, bw = w * .06;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(bx, y - h * .12, bw, h * .12), const Radius.circular(3)),
            Paint()..color = [const Color(0xFFC98B3E), const Color(0xFFB8782C), const Color(0xFFD9A15B)][(i + r) % 3].withValues(alpha: .85));
      }
    }
    // forklift
    final fx = w * .66, fy = h * .94;
    final body = Paint()..color = const Color(0xFFF5A623);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(fx, fy - h * .30, w * .12, h * .22), const Radius.circular(8)), body);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(fx + w * .015, fy - h * .46, w * .075, h * .20), const Radius.circular(6)), Paint()..color = const Color(0xFF14213D).withValues(alpha: .9));
    canvas.drawRect(Rect.fromLTWH(fx + w * .125, fy - h * .62, 6, h * .56), Paint()..color = const Color(0xFF2E3B55));
    canvas.drawRect(Rect.fromLTWH(fx + w * .125, fy - h * .12, w * .06, 6), Paint()..color = const Color(0xFF2E3B55));
    canvas.drawCircle(Offset(fx + w * .02, fy - h * .06), h * .075, Paint()..color = const Color(0xFF0B1220));
    canvas.drawCircle(Offset(fx + w * .095, fy - h * .06), h * .075, Paint()..color = const Color(0xFF0B1220));
    canvas.restore();
    // left fade so text stays readable
    final fadeRect = rtl ? Rect.fromLTWH(w * .35, 0, w * .65, h) : Rect.fromLTWH(0, 0, w * .65, h);
    canvas.drawRect(fadeRect, Paint()..shader = LinearGradient(begin: rtl ? Alignment.centerRight : Alignment.centerLeft, end: rtl ? Alignment.centerLeft : Alignment.centerRight, colors: [const Color(0xFF071634).withValues(alpha: .96), const Color(0xFF071634).withValues(alpha: .0)]).createShader(fadeRect));
  }

  @override
  bool shouldRepaint(covariant HeroPainter o) => o.rtl != rtl;
}

class WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    for (var k = 0; k < 3; k++) {
      final path = Path()..moveTo(0, s.height * (.62 + k * .1));
      for (double x = 0; x <= s.width; x += 4) {
        path.lineTo(x, s.height * (.62 + k * .1) + math.sin(x / s.width * math.pi * 2 + k) * 8);
      }
      path..lineTo(s.width, s.height)..lineTo(0, s.height)..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFF2B7BFF).withValues(alpha: .20 + k * .12));
    }
  }

  @override
  bool shouldRepaint(covariant WavePainter o) => false;
}

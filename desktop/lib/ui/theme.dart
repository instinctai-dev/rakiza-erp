import 'package:flutter/material.dart';
import '../core/i18n.dart';

class Pal {
  const Pal({
    required this.bg, required this.surface, required this.surface2, required this.border, required this.text, required this.muted,
    required this.primary, required this.ok, required this.warn, required this.danger, required this.info, required this.shadow, required this.dark,
  });
  final Color bg, surface, surface2, border, text, muted, primary, ok, warn, danger, info, shadow;
  final bool dark;

  static const light = Pal(
    bg: Color(0xFFF1F5FB), surface: Colors.white, surface2: Color(0xFFF6F8FC), border: Color(0xFFE5EAF3),
    text: Color(0xFF0F1B33), muted: Color(0xFF6B7A94), primary: Color(0xFF1E6BF5),
    ok: Color(0xFF16A06A), warn: Color(0xFFF59E0B), danger: Color(0xFFEF4444), info: Color(0xFF2B7BFF), shadow: Color(0x140F1B33), dark: false,
  );
  static const darkP = Pal(
    bg: Color(0xFF0A1122), surface: Color(0xFF111B34), surface2: Color(0xFF0D1730), border: Color(0xFF1E2C4D),
    text: Color(0xFFEAF0FB), muted: Color(0xFF8D9CBA), primary: Color(0xFF2B7BFF),
    ok: Color(0xFF22C58A), warn: Color(0xFFF5B03A), danger: Color(0xFFF2605F), info: Color(0xFF4C93FF), shadow: Color(0x66000000), dark: true,
  );

  static Pal of(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? darkP : light;

  Color tone(String t) {
    switch (t) {
      case 'ok':
        return ok;
      case 'warn':
        return warn;
      case 'danger':
        return danger;
      case 'info':
        return info;
      default:
        return muted;
    }
  }
}

const sidebarTop = Color(0xFF0D2B63);
const sidebarBottom = Color(0xFF081A3F);
const brandBlue = Color(0xFF1E6BF5);

ThemeData buildTheme(bool dark) {
  final p = dark ? Pal.darkP : Pal.light;
  final family = I18n.lang == 'ar' ? 'Cairo' : 'Inter';
  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: family,
    fontFamilyFallback: const ['Cairo', 'Inter', 'Segoe UI'],
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: brandBlue, brightness: dark ? Brightness.dark : Brightness.light).copyWith(
      primary: p.primary, surface: p.surface, onSurface: p.text, error: p.danger,
    ),
    dividerColor: p.border,
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.primary),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: p.surface2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.primary, width: 1.5)),
    ),
  );
}

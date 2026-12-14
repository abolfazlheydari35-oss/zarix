import 'package:flutter/material.dart';

class ZarixColors extends ThemeExtension<ZarixColors> {
  const ZarixColors({
    required this.background,
    required this.card,
    required this.border,
    required this.gold,
    required this.text,
    required this.muted,
    required this.up,
    required this.down,
  });

  final Color background, card, border, gold, text, muted, up, down;

  static const dark = ZarixColors(
    background: Color(0xFF0B0B0D),
    card: Color(0xFF17171A),
    border: Color(0xFF29272A),
    gold: Color(0xFFD8BC8A),
    text: Color(0xFFF4EFE6),
    muted: Color(0xFF9C968D),
    up: Color(0xFF72BE91),
    down: Color(0xFFDB7D74),
  );

  static const light = ZarixColors(
    background: Color(0xFFF6F3EC),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE6DFD1),
    gold: Color(0xFF80622B),
    text: Color(0xFF1C1B1A),
    muted: Color(0xFF6E695F),
    up: Color(0xFF237A4B),
    down: Color(0xFFB0423A),
  );

  static ZarixColors of(BuildContext context) =>
      Theme.of(context).extension<ZarixColors>()!;

  @override
  ZarixColors copyWith() => this;

  @override
  ZarixColors lerp(ZarixColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

ThemeData zarixTheme(ZarixColors c, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: c.gold, brightness: brightness)
      .copyWith(
        primary: c.gold,
        onPrimary: c.background,
        secondaryContainer: c.gold.withValues(alpha: 0.18),
        onSecondaryContainer: c.gold,
        surface: c.background,
        onSurface: c.text,
        onSurfaceVariant: c.muted,
        outline: c.border,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: c.background,
  );
  return base.copyWith(
    extensions: [c],
    dividerColor: c.border,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      indicatorColor: c.gold.withValues(alpha: 0.18),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 10.5,
          color: s.contains(WidgetState.selected) ? c.gold : c.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 22,
          color: s.contains(WidgetState.selected) ? c.gold : c.muted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.gold),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

/// Six palettes over one design system: only colours differ between them.
class ZarixColors extends ThemeExtension<ZarixColors> {
  const ZarixColors({
    required this.id,
    required this.nameFa,
    required this.brightness,
    required this.background,
    required this.card,
    required this.border,
    required this.gold,
    required this.text,
    required this.muted,
    required this.up,
    required this.down,
    required this.glow,
    required this.glow2,
  });

  final String id, nameFa;
  final Brightness brightness;

  /// [gold] is the accent; on Platinum it is silver.
  final Color background, card, border, gold, text, muted, up, down;

  /// Coloured light behind the glass and in its reflections.
  final Color glow, glow2;

  static const darkGold = ZarixColors(
    id: 'darkGold',
    nameFa: 'طلایی تیره',
    brightness: Brightness.dark,
    background: Color(0xFF0B0B0D),
    card: Color(0xFF18171A),
    border: Color(0xFF302D2D),
    gold: Color(0xFFD8BC8A),
    text: Color(0xFFF4EFE6),
    muted: Color(0xFF9C968D),
    up: Color(0xFF72BE91),
    down: Color(0xFFDB7D74),
    glow: Color(0xFFC08A3E),
    glow2: Color(0xFF6E5A8C),
  );

  static const lightGold = ZarixColors(
    id: 'lightGold',
    nameFa: 'طلایی روشن',
    brightness: Brightness.light,
    background: Color(0xFFF6F2E9),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE4DAC6),
    gold: Color(0xFF80622B),
    text: Color(0xFF1C1B1A),
    muted: Color(0xFF6B665C),
    up: Color(0xFF1F7446),
    down: Color(0xFFAB3D36),
    glow: Color(0xFFE7C679),
    glow2: Color(0xFFD9A7A0),
  );

  static const midnight = ZarixColors(
    id: 'midnight',
    nameFa: 'نیمه‌شب',
    brightness: Brightness.dark,
    background: Color(0xFF080F1F),
    card: Color(0xFF111B31),
    border: Color(0xFF233150),
    gold: Color(0xFFD9C08F),
    text: Color(0xFFEEF1F8),
    muted: Color(0xFF93A0B8),
    up: Color(0xFF6FC79C),
    down: Color(0xFFE5857E),
    glow: Color(0xFF2F5FA8),
    glow2: Color(0xFFB0894F),
  );

  static const emerald = ZarixColors(
    id: 'emerald',
    nameFa: 'زمرد',
    brightness: Brightness.dark,
    background: Color(0xFF05201A),
    card: Color(0xFF0C2F27),
    border: Color(0xFF1D473C),
    gold: Color(0xFFE0BE7A),
    text: Color(0xFFF1F3EA),
    muted: Color(0xFF94ADA2),
    up: Color(0xFF7FD6A4),
    down: Color(0xFFEC8F84),
    glow: Color(0xFF1E9C74),
    glow2: Color(0xFFB8934A),
  );

  static const platinum = ZarixColors(
    id: 'platinum',
    nameFa: 'پلاتین',
    brightness: Brightness.dark,
    background: Color(0xFF121418),
    card: Color(0xFF1D2025),
    border: Color(0xFF353A42),
    gold: Color(0xFFCDD3DC),
    text: Color(0xFFF2F4F7),
    muted: Color(0xFF99A0AA),
    up: Color(0xFF75C39A),
    down: Color(0xFFE0837C),
    glow: Color(0xFF8592A8),
    glow2: Color(0xFFA89888),
  );

  static const purple = ZarixColors(
    id: 'purple',
    nameFa: 'بنفش',
    brightness: Brightness.dark,
    background: Color(0xFF130C1F),
    card: Color(0xFF22172F),
    border: Color(0xFF3B2C4E),
    gold: Color(0xFFDCC4A0),
    text: Color(0xFFF5F0EA),
    muted: Color(0xFFAB9DBB),
    up: Color(0xFF79CBA0),
    down: Color(0xFFE88A8F),
    glow: Color(0xFF7B4BC0),
    glow2: Color(0xFFB58AD8),
  );

  static const all = [
    darkGold,
    lightGold,
    midnight,
    emerald,
    platinum,
    purple,
  ];

  static ZarixColors byId(String? id) =>
      all.firstWhere((p) => p.id == id, orElse: () => darkGold);

  static ZarixColors of(BuildContext context) =>
      Theme.of(context).extension<ZarixColors>()!;

  @override
  ZarixColors copyWith() => this;

  @override
  ZarixColors lerp(ZarixColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

ThemeData zarixTheme(ZarixColors c) {
  final brightness = c.brightness;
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
    // The shell paints the background so that frosted panels have a glow to blur.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.background,
  );
  return base.copyWith(
    extensions: [c],
    dividerColor: c.border,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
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

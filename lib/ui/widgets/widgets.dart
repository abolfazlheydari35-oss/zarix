import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';

/// Fluent-style card: a layered, nearly opaque surface in the palette's card
/// colour with a hairline border. It sits on the Mica base, never on a texture.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.highlight = false,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
  });
  final Widget child;
  final bool highlight;
  final VoidCallback? onTap;
  final EdgeInsets padding, margin;

  @override
  Widget build(BuildContext context) {
    final p = ZarixColors.of(context).surface;
    final dark = p.brightness == Brightness.dark;
    final radius = BorderRadius.circular(16);
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: p.card.withValues(alpha: 0.95),
        // A faint light from above, like a layer lifted off the base.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: dark ? (highlight ? 0.08 : 0.05) : 0.0),
            Colors.white.withValues(alpha: 0),
          ],
        ),
        border: Border.all(
          color: highlight
              ? p.gold.withValues(alpha: 0.5)
              : p.text.withValues(alpha: dark ? 0.09 : 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.30 : 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return Padding(
      padding: margin,
      child: Theme(
        data: onCardTheme(Theme.of(context), p),
        child: surface,
      ),
    );
  }
}

/// Mica-style base under every screen: a calm, tinted layer made of plain
/// gradients, identical in every theme. Switching themes only recolours cards.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF28262E), Color(0xFF1B1A1F), Color(0xFF151419)],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        // Painted once; scrolling content never repaints it.
        const RepaintBoundary(
          child: IgnorePointer(child: CustomPaint(painter: _MicaPainter())),
        ),
        child,
      ],
    ),
  );
}

class _MicaPainter extends CustomPainter {
  const _MicaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    void bloom(Alignment at, Color color, double radius) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: at,
            radius: radius,
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }

    // Soft colour like a wallpaper showing through frosted glass.
    bloom(const Alignment(1.0, -0.85), const Color(0x445B6EE1), 0.95);
    bloom(const Alignment(-1.1, -0.1), const Color(0x30B455A0), 0.9);
    bloom(const Alignment(0.7, 1.0), const Color(0x2A2FA39A), 0.9);
  }

  @override
  bool shouldRepaint(_MicaPainter old) => false;
}

/// Small heading above a group of cards.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  );
}

/// One row of a settings-style list: icon tile, title, caption and a control.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: c.gold.withValues(alpha: 0.14),
              ),
              child: Icon(icon, size: 21, color: c.gold),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Muted(subtitle!, size: 12),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}

class Muted extends StatelessWidget {
  const Muted(this.text, {super.key, this.size = 12});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(color: ZarixColors.of(context).muted, fontSize: size),
  );
}

class ChangeBadge extends StatelessWidget {
  const ChangeBadge(this.change, {super.key});
  final Dec? change;

  @override
  Widget build(BuildContext context) {
    final v = change;
    if (v == null) return const SizedBox.shrink();
    final c = ZarixColors.of(context);
    final color = v.round(2).isZero ? c.muted : (v.isNegative ? c.down : c.up);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(faPercent(v), style: TextStyle(color: color, fontSize: 12)),
    );
  }
}

/// Freshness, market time and source of one displayed value.
class QuoteMeta extends StatelessWidget {
  const QuoteMeta(this.quote, {super.key});
  final Quote? quote;

  @override
  Widget build(BuildContext context) {
    final q = quote;
    final c = ZarixColors.of(context);
    final f = Freshness.of(q, DateTime.now().toUtc());
    final color = switch (f) {
      Freshness.current => c.up,
      Freshness.delayed || Freshness.cached => c.gold,
      _ => c.down,
    };
    final text = q == null
        ? f.fa
        : '${f.fa} · ${jalaliDateTime(q.marketTime)}'
              '${q.needsReview ? ' · نیازمند بررسی' : ''}';
    return Row(
      children: [
        Icon(Icons.circle, size: 7, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: c.muted, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (!app.offline) return const SizedBox.shrink();
    return Panel(
      highlight: true,
      child: Text(
        app.market.quotes.isEmpty
            ? 'داده‌ای دریافت نشد. اتصال اینترنت را بررسی کنید و دوباره تلاش کنید.'
            : 'ارتباط برقرار نیست؛ آخرین قیمت‌های ذخیره‌شده نمایش داده می‌شوند و زنده نیستند.',
      ),
    );
  }
}

Future<void> openLink(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    // No browser available: nothing useful to show the user.
  }
}

/// Source names and links. Shown once, in Settings, and nowhere else.
class Attribution extends StatelessWidget {
  const Attribution({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final used = AppScope.of(context).market.quotes.values
        .map((q) => q.sourceId)
        .toSet();
    Widget link(String label, String url) => InkWell(
      onTap: () => openLink(url),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: c.muted,
            fontSize: 11,
            decoration: TextDecoration.underline,
            decorationColor: c.muted.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('منبع داده:', style: TextStyle(color: c.muted, fontSize: 11)),
        if (used.contains('nerkhara')) link('NerkhAra', 'https://nerkhara.com'),
        link(
          'Iran Market (TGJU)',
          'https://github.com/iran-market/iran-market.github.io',
        ),
      ],
    );
  }
}

/// Scrollable page body with pull to refresh.
class Page extends StatelessWidget {
  const Page({super.key, required this.children, this.onRefresh});

  /// Extra work for pull to refresh, besides reloading quotes.
  final VoidCallback? onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async {
      onRefresh?.call();
      await AppScope.of(context).refresh();
    },
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: children,
        ),
      ),
    ),
  );
}

/// Single-choice selector drawn as a row of pills.
class Choices<T> extends StatelessWidget {
  const Choices({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (final v in values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Semantics(
                button: true,
                selected: v == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: v == selected
                          ? c.gold.withValues(alpha: 0.18)
                          : c.text.withValues(alpha: 0.05),
                      border: Border.all(
                        color: v == selected
                            ? c.gold.withValues(alpha: 0.75)
                            : c.text.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      label(v),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: v == selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: v == selected ? c.gold : c.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.suffix,
  });
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final value = Dec.tryParse(controller.text);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textDirection: TextDirection.ltr,
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          // Echo large numbers with separators so zeros are easy to check.
          helperText: value != null && value >= Dec.fromInt(1000)
              ? faNumber(value, decimals: 0)
              : null,
          errorText: controller.text.trim().isNotEmpty && value == null
              ? 'عدد نامعتبر است'
              : null,
        ),
      ),
    );
  }
}

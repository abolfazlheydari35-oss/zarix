import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';

/// Glass surface: translucent gradient, a light-catching edge and soft depth.
/// Real blur is opt-in ([frosted]) because it is costly on long pages.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.highlight = false,
    this.frosted = false,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
  });
  final Widget child;
  final bool highlight, frosted;
  final VoidCallback? onTap;
  final EdgeInsets padding, margin;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final dark = c.brightness == Brightness.dark;
    final radius = BorderRadius.circular(24);
    Color tint(double a) => Colors.white.withValues(alpha: a);
    Widget surface = CustomPaint(
      foregroundPainter: _GlassEdge(c, highlight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? [
                    tint(highlight ? 0.14 : 0.08),
                    tint(0.035),
                    c.glow.withValues(alpha: highlight ? 0.16 : 0.07),
                  ]
                : [
                    tint(0.88),
                    tint(0.62),
                    c.glow.withValues(alpha: highlight ? 0.22 : 0.10),
                  ],
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    if (frosted) {
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: surface,
        ),
      );
    }
    return Padding(padding: margin, child: surface);
  }
}

/// Thin edge that is bright where light hits and faintly coloured opposite.
class _GlassEdge extends CustomPainter {
  _GlassEdge(this.c, this.strong);
  final ZarixColors c;
  final bool strong;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final light = c.brightness == Brightness.dark ? Colors.white : c.gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.6), const Radius.circular(23.4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            light.withValues(alpha: strong ? 0.55 : 0.28),
            light.withValues(alpha: 0.06),
            c.glow2.withValues(alpha: strong ? 0.35 : 0.14),
            c.gold.withValues(alpha: strong ? 0.55 : 0.20),
          ],
          stops: const [0, 0.4, 0.75, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassEdge old) => old.c != c || old.strong != strong;
}

/// Static palette-tinted light behind the whole app.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final k = c.brightness == Brightness.dark ? 1.0 : 1.3;
    Widget glow(Alignment center, Color color, double alpha, Widget inner) =>
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: 0.85,
              colors: [
                color.withValues(alpha: (alpha * k).clamp(0, 1)),
                color.withValues(alpha: 0),
              ],
            ),
          ),
          child: inner,
        );
    return ColoredBox(
      color: c.background,
      child: glow(
        const Alignment(1, -0.75),
        c.glow,
        0.42,
        glow(
          const Alignment(-1.1, 0.05),
          c.glow2,
          0.26,
          glow(const Alignment(0.8, 0.95), c.glow, 0.24, child),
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

class Attribution extends StatelessWidget {
  const Attribution({super.key, this.history = false});

  /// Chart history always comes from Iran Market.
  final bool history;

  @override
  Widget build(BuildContext context) {
    final used = history
        ? {'iranmarket'}
        : AppScope.of(context).market.quotes.values
              .map((q) => q.sourceId)
              .toSet();
    Widget link(String label, String url) => TextButton(
      onPressed: () => openLink(url),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        if (used.contains('nerkhara'))
          link('منبع داده: NerkhAra', 'https://nerkhara.com'),
        if (used.contains('iranmarket'))
          link(
            'منبع داده: Iran Market (TGJU)',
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
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        for (final v in values)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(label(v)),
              selected: v == selected,
              showCheckmark: false,
              shape: const StadiumBorder(),
              onSelected: (_) => onSelected(v),
            ),
          ),
      ],
    ),
  );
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

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';

/// Matte-plastic card: an opaque, softly lit surface in the palette's card
/// colour. No blur and no transparency, so it never reads as glass.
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
    final radius = BorderRadius.circular(22);
    Color mix(Color to, double t) => Color.lerp(p.card, to, t)!;
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            mix(Colors.white, dark ? (highlight ? 0.10 : 0.06) : 0.0),
            p.card,
            mix(Colors.black, dark ? 0.16 : 0.04),
          ],
          stops: const [0, 0.35, 1],
        ),
        border: Border.all(
          color: highlight
              ? p.gold.withValues(alpha: 0.38)
              : p.border.withValues(alpha: dark ? 0.7 : 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.38 : 0.10),
            blurRadius: 14,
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

/// Fine grain generated once and tiled over the base layer.
class _Noise {
  static ui.Image? image;
  static Future<void>? _loading;
  static const _size = 96;

  static Future<void> load() => _loading ??= () async {
    final rnd = math.Random(7);
    final bytes = Uint8List(_size * _size * 4);
    for (var i = 0; i < _size * _size; i++) {
      final v = rnd.nextInt(256);
      final light = v >= 128;
      final a = ((light ? v - 128 : 127 - v) * 0.11).round();
      bytes[i * 4] = light ? 255 : 0;
      bytes[i * 4 + 1] = light ? 255 : 0;
      bytes[i * 4 + 2] = light ? 255 : 0;
      bytes[i * 4 + 3] = a;
    }
    final c = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      _size,
      _size,
      ui.PixelFormat.rgba8888,
      c.complete,
    );
    image = await c.future;
  }();
}

/// Noisy-glass base layer behind every section. Its colour is fixed: switching
/// themes only recolours the cards on top of it.
class Backdrop extends StatefulWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  State<Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<Backdrop> {
  @override
  void initState() {
    super.initState();
    _Noise.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ColoredBox(
      color: ZarixColors.baseColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Painted once; scrolling content never repaints it.
          RepaintBoundary(
            child: IgnorePointer(
              child: CustomPaint(painter: _GlassPainter(_Noise.image, dpr)),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter(this.noise, this.dpr);
  final ui.Image? noise;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Neutral sheen, the same in every theme.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0x14FFFFFF), Color(0x00FFFFFF), Color(0x0AFFFFFF)],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );
    for (final (center, alpha) in [
      (const Alignment(1, -0.8), 0x2A),
      (const Alignment(-1.1, 0.6), 0x1C),
    ]) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: center,
            radius: 0.9,
            colors: [Color(0x00B9AFA0 | (alpha << 24)), const Color(0x00B9AFA0)],
          ).createShader(rect),
      );
    }
    final n = noise;
    if (n != null) {
      canvas.drawRect(
        rect,
        Paint()
          ..filterQuality = FilterQuality.none
          ..shader = ImageShader(
            n,
            TileMode.repeated,
            TileMode.repeated,
            Float64List.fromList([
              1 / dpr, 0, 0, 0, //
              0, 1 / dpr, 0, 0,
              0, 0, 1, 0,
              0, 0, 0, 1,
            ]),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.noise != noise || old.dpr != dpr;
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

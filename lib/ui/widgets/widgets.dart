import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';

/// Card surface. Highlighted panels are frosted glass; the rest stay solid so
/// that scrolling stays smooth.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.highlight = false,
    this.onTap,
  });
  final Widget child;
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final radius = BorderRadius.circular(18);
    Widget surface = Material(
      color: highlight ? c.card.withValues(alpha: 0.58) : c.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: highlight ? c.gold.withValues(alpha: 0.42) : c.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
    if (highlight) {
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: surface,
        ),
      );
    }
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: surface);
  }
}

/// Static palette-tinted light behind the whole app.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    Widget glow(Alignment center, double strength, Widget inner) =>
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: 0.9,
              colors: [
                c.gold.withValues(alpha: strength),
                c.gold.withValues(alpha: 0),
              ],
            ),
          ),
          child: inner,
        );
    return ColoredBox(
      color: c.background,
      child: glow(
        const Alignment(0.9, -0.7),
        0.20,
        glow(const Alignment(-1, 0.55), 0.10, child),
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
        Expanded(child: Muted(text, size: 11)),
      ],
    );
  }
}

/// Price card for one instrument.
class PriceTile extends StatelessWidget {
  const PriceTile(
    this.instrument, {
    super.key,
    this.highlight = false,
    this.extra,
  });
  final Instrument instrument;
  final bool highlight;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context);
    final q = app.market[instrument];
    final price = q == null
        ? '—'
        : instrument.pricedInUsd
        ? faNumber(q.price, decimals: 2)
        : app.money(q.price);
    final unit = instrument.pricedInUsd ? 'دلار' : app.moneyUnit;
    return Panel(
      highlight: highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  instrument.nameFa,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              ChangeBadge(q?.changePct),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 6,
            children: [
              Text(
                price,
                style: TextStyle(
                  fontSize: highlight ? 32 : 22,
                  fontWeight: FontWeight.w700,
                  color: highlight ? c.gold : c.text,
                ),
              ),
              Muted(
                q == null
                    ? 'داده در دسترس نیست'
                    : '$unit · ${instrument.unitFa}',
              ),
            ],
          ),
          if (extra != null) extra!,
          const SizedBox(height: 6),
          QuoteMeta(q),
        ],
      ),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: v == selected,
            showCheckmark: false,
            onSelected: (_) => onSelected(v),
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

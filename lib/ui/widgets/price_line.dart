import 'package:flutter/material.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../screens/instrument.dart';
import 'instrument_icon.dart';
import 'widgets.dart';

/// One category of prices as an endless, centred carousel. Swiping the finger
/// to the left brings the next price; after the last card it wraps to the
/// first, and swiping back from the first reaches the last.
class PriceLine extends StatefulWidget {
  const PriceLine({
    super.key,
    required this.title,
    required this.instruments,
    this.hero = false,
  });
  final String title;
  final List<Instrument> instruments;

  /// The main line: taller, with a gold highlight and a larger price.
  final bool hero;

  @override
  State<PriceLine> createState() => _PriceLineState();
}

class _PriceLineState extends State<PriceLine> {
  /// Start in the middle of a very long list so both directions can wrap.
  static const _loops = 500;
  late final PageController controller = PageController(
    viewportFraction: 0.9,
    initialPage: widget.instruments.length * _loops,
  );
  int page = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Distance from the centre in pages, 0 (centred) to 1 (a full page away).
  double _distance(int index) {
    if (controller.hasClients && controller.position.haveDimensions) {
      return (controller.page! - index).abs().clamp(0.0, 1.0);
    }
    return index == controller.initialPage ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final n = widget.instruments.length;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final height = (widget.hero ? 214.0 : 184.0) * scale.clamp(1.0, 1.6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    for (var i = 0; i < n; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: i == page ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == page
                              ? c.gold
                              : c.muted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: height,
            // Left-to-right paging: the next card waits on the right.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: PageView.builder(
                controller: controller,
                // No itemCount: the list never ends in either direction.
                onPageChanged: (i) => setState(() => page = i % n),
                itemBuilder: (context, index) {
                  final card = Directionality(
                    textDirection: TextDirection.rtl,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: RepaintBoundary(
                        child: _PriceCard(
                          widget.instruments[index % n],
                          widget.hero,
                        ),
                      ),
                    ),
                  );
                  // The card entering the centre brightens and grows; the one
                  // leaving dims. It never goes fully transparent, so a card can
                  // not vanish if the scroll position is not known yet.
                  return AnimatedBuilder(
                    animation: controller,
                    child: card,
                    builder: (context, child) {
                      final t = Curves.easeOut.transform(
                        1 - _distance(index),
                      );
                      return Opacity(
                        opacity: 0.5 + 0.5 * t,
                        child: Transform.scale(
                          scale: 0.93 + 0.07 * t,
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard(this.instrument, this.hero);
  final Instrument instrument;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context).surface;
    final q = app.market[instrument];
    final price = q == null
        ? '—'
        : instrument.pricedInUsd
        ? faNumber(q.price, decimals: 2)
        : app.money(q.price);
    final unit = instrument.pricedInUsd ? 'دلار' : app.moneyUnit;
    return Panel(
      highlight: hero,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      onTap: () => openInstrument(context, instrument),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: hero ? 44 : 40,
                height: hero ? 44 : 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: c.text.withValues(alpha: 0.07),
                ),
                child: InstrumentIcon(instrument, size: hero ? 30 : 27),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  instrument.nameFa,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: hero ? 16 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ChangeBadge(q?.changePct),
            ],
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  price,
                  style: TextStyle(
                    fontSize: hero ? 40 : 32,
                    fontWeight: FontWeight.w700,
                    color: hero ? c.gold : c.text,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Muted(
                  q == null
                      ? 'داده در دسترس نیست'
                      : '$unit · ${instrument.unitFa}',
                  size: 13,
                ),
              ),
              Text('نمودار', style: TextStyle(color: c.gold, fontSize: 12.5)),
              Icon(Icons.chevron_left, size: 18, color: c.gold),
            ],
          ),
          const SizedBox(height: 4),
          QuoteMeta(q),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import 'instrument_icon.dart';
import 'widgets.dart';

/// One category of prices as a single line of cards. Swiping the finger to the
/// left brings the next price.
class PriceLine extends StatefulWidget {
  const PriceLine({
    super.key,
    required this.title,
    required this.instruments,
    this.hero = false,
  });
  final String title;
  final List<Instrument> instruments;

  /// The main line: taller, frosted and with light behind the glass.
  final bool hero;

  @override
  State<PriceLine> createState() => _PriceLineState();
}

class _PriceLineState extends State<PriceLine> {
  final controller = PageController(viewportFraction: 0.88);
  int page = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final height = (widget.hero ? 164.0 : 144.0) * scale.clamp(1.0, 1.6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                for (var i = 0; i < widget.instruments.length; i++)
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
                padEnds: false,
                clipBehavior: Clip.none,
                itemCount: widget.instruments.length,
                onPageChanged: (i) => setState(() => page = i),
                itemBuilder: (context, i) => Directionality(
                  textDirection: TextDirection.rtl,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _PriceCard(widget.instruments[i], widget.hero),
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

class _PriceCard extends StatelessWidget {
  const _PriceCard(this.instrument, this.hero);
  final Instrument instrument;
  final bool hero;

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
    final card = Panel(
      highlight: hero,
      frosted: hero,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InstrumentIcon(instrument, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  instrument.nameFa,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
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
                    fontSize: hero ? 34 : 27,
                    fontWeight: FontWeight.w700,
                    color: hero ? c.gold : c.text,
                  ),
                ),
              ),
            ),
          ),
          Muted(
            q == null ? 'داده در دسترس نیست' : '$unit · ${instrument.unitFa}',
          ),
          const SizedBox(height: 2),
          QuoteMeta(q),
        ],
      ),
    );
    if (!hero) return card;
    // A soft disc behind the glass, so the frost has something to diffuse.
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 18,
          top: 26,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  c.gold.withValues(alpha: 0.55),
                  c.glow2.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
        ),
        card,
      ],
    );
  }
}

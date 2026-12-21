import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/price_line.dart';
import '../widgets/widgets.dart';
import 'instrument.dart';

/// The three price lines, shared with the gold and coin screen.
const goldLine = [
  Instrument.gold18,
  Instrument.gold24,
  Instrument.mesghal,
  Instrument.xau,
];
const coinLine = [
  Instrument.coinEmami,
  Instrument.coinBahar,
  Instrument.coinHalf,
  Instrument.coinQuarter,
  Instrument.coinGram,
];
const currencyLine = [Instrument.usd, Instrument.eur, Instrument.tryLira];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final times = app.market.quotes.values.map((q) => q.fetchedAt).toList()
      ..sort();

    Widget tile(IconData icon, String label, String hint, VoidCallback onTap) =>
        Expanded(
          child: Panel(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(14),
            onTap: onTap,
            child: Builder(
              builder: (context) {
                final c = ZarixColors.of(context);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: c.gold.withValues(alpha: 0.15),
                      ),
                      child: Icon(icon, size: 21, color: c.gold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Muted(hint, size: 11.5),
                  ],
                );
              },
            ),
          ),
        );

    return Page(
      children: [
        const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Muted(
            times.isEmpty
                ? (app.loading
                      ? 'در حال دریافت قیمت‌ها…'
                      : 'هنوز قیمتی دریافت نشده است')
                : 'آخرین دریافت: ${jalaliDateTime(times.last)}',
          ),
        ),
        const PriceLine(title: 'طلا', instruments: goldLine, hero: true),
        const PriceLine(title: 'سکه', instruments: coinLine),
        const PriceLine(title: 'ارز', instruments: currencyLine),
        const SectionTitle('دسترسی سریع'),
        IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            tile(
              Icons.currency_exchange,
              'تبدیل ارز',
              'ارز به ارز',
              () => app.goTo(3, mode: 0),
            ),
            const SizedBox(width: 12),
            tile(
              Icons.scale_outlined,
              'ارزش طلا',
              'وزن و عیار',
              () => app.goTo(3, mode: 2),
            ),
          ],
        ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            tile(
              Icons.diamond_outlined,
              'زیورآلات',
              'برآورد قیمت',
              () => app.goTo(3, mode: 5),
            ),
            const SizedBox(width: 12),
            tile(
              Icons.show_chart,
              'نمودار طلا',
              'طلای ۱۸ عیار',
              () => openInstrument(context, Instrument.gold18),
            ),
          ],
        ),
        ),
      ],
    );
  }
}

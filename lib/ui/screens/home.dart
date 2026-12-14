import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/price_line.dart';
import '../widgets/widgets.dart';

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
    final c = ZarixColors.of(context);
    final times = app.market.quotes.values.map((q) => q.fetchedAt).toList()
      ..sort();

    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Icon(icon, color: c.gold, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );

    return Page(
      children: [
        const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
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
        Panel(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              action(
                Icons.currency_exchange,
                'تبدیل ارز',
                () => app.goTo(3, mode: 0),
              ),
              action(
                Icons.scale_outlined,
                'ارزش طلا',
                () => app.goTo(3, mode: 2),
              ),
              action(
                Icons.diamond_outlined,
                'زیورآلات',
                () => app.goTo(3, mode: 5),
              ),
              action(Icons.show_chart, 'نمودار', () => app.goTo(4)),
            ],
          ),
        ),
        const Attribution(),
      ],
    );
  }
}

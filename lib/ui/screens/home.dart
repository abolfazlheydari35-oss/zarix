import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context);
    final times = app.market.quotes.values.map((q) => q.fetchedAt).toList()
      ..sort();
    final changes = [
      for (final q in app.market.quotes.values)
        if (q.changePct != null) q.changePct!,
    ];
    final up = changes.where((v) => v > Dec.zero).length;
    final down = changes.where((v) => v < Dec.zero).length;

    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: c.gold.withValues(alpha: 0.14),
                child: Icon(icon, color: c.gold, size: 20),
              ),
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
          padding: const EdgeInsets.only(bottom: 10),
          child: Muted(
            times.isEmpty
                ? (app.loading
                      ? 'در حال دریافت قیمت‌ها…'
                      : 'هنوز قیمتی دریافت نشده است')
                : 'آخرین دریافت: ${jalaliDateTime(times.last)}'
                      ' · افزایشی ${faDigits('$up')} · کاهشی ${faDigits('$down')}',
          ),
        ),
        const PriceTile(Instrument.gold18, highlight: true),
        const PriceTile(Instrument.coinEmami),
        Row(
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
            action(Icons.toll_outlined, 'قیمت طلا', () => app.goTo(1)),
            action(Icons.attach_money, 'نرخ ارز', () => app.goTo(2)),
          ],
        ),
        const SizedBox(height: 10),
        const PriceTile(Instrument.usd),
        const PriceTile(Instrument.eur),
        const PriceTile(Instrument.tryLira),
        const PriceTile(Instrument.gold24),
        const Attribution(),
      ],
    );
  }
}

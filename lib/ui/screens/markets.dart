import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/instrument_icon.dart';
import '../widgets/price_line.dart';
import '../widgets/widgets.dart';
import 'home.dart';
import 'instrument.dart';

class GoldScreen extends StatelessWidget {
  const GoldScreen({super.key});

  @override
  Widget build(BuildContext context) => const Page(
    children: [
      OfflineBanner(),
      PriceLine(title: 'طلا', instruments: goldLine, hero: true),
      PriceLine(title: 'سکه', instruments: coinLine),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Muted(
          'برای دیدن قیمت بعدی، انگشت را به چپ بکشید. '
          'قیمت‌ها نرخ مرجع بازار هستند، نه قیمت خرید یا فروش مغازه.',
        ),
      ),
    ],
  );
}

class CurrenciesScreen extends StatelessWidget {
  const CurrenciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Page(
      children: [
        const OfflineBanner(),
        for (final i in currencyLine) _CurrencyRow(i),
        FilledButton.icon(
          onPressed: () => app.goTo(3, mode: 0),
          icon: const Icon(Icons.swap_horiz),
          label: const Text('تبدیل ارزها'),
        ),
      ],
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow(this.instrument);
  final Instrument instrument;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context).surface;
    final q = app.market[instrument];
    return Panel(
      onTap: () => openInstrument(context, instrument),
      child: Column(
        children: [
          Row(
            children: [
              InstrumentIcon(instrument),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instrument.nameFa,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Muted(instrument.code),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    q == null ? '—' : app.money(q.price),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: c.gold,
                    ),
                  ),
                  Muted(q == null ? 'در دسترس نیست' : app.moneyUnit),
                ],
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_left, color: c.muted),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: QuoteMeta(q)),
              ChangeBadge(q?.changePct),
            ],
          ),
        ],
      ),
    );
  }
}

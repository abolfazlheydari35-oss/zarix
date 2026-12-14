import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../widgets/widgets.dart';

class GoldScreen extends StatelessWidget {
  const GoldScreen({super.key});

  @override
  Widget build(BuildContext context) => Page(
    children: [
      const OfflineBanner(),
      const Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: Muted(
          'قیمت‌ها نرخ مرجع بازار هستند، نه قیمت خرید یا فروش مغازه.',
        ),
      ),
      for (final i in Instrument.values)
        if (i.kind != InstrumentKind.currency) PriceTile(i),
      const Attribution(),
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
        for (final i in Instrument.values)
          if (i.kind == InstrumentKind.currency)
            PriceTile(
              i,
              extra: app.market[i] == null
                  ? null
                  : Muted(
                      app.showRial
                          ? 'معادل ${faNumber(app.market[i]!.price)} تومان'
                          : 'معادل ${faNumber(app.market[i]!.price * Dec.fromInt(10))} ریال',
                    ),
            ),
        FilledButton.icon(
          onPressed: () => app.goTo(3, mode: 0),
          icon: const Icon(Icons.swap_horiz),
          label: const Text('تبدیل ارزها'),
        ),
        const Attribution(),
      ],
    );
  }
}

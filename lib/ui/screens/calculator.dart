import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/widgets.dart';

const _modes = [
  'تبدیل ارز',
  'چقدر طلا بخرم؟',
  'ارزش طلا',
  'طلا به دلار',
  'قدرت خرید',
  'قیمت زیورآلات',
];

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    const panels = [
      ConverterPanel(),
      BuyGoldPanel(),
      GoldValuePanel(),
      UnitPricePanel(),
      PowerPanel(),
      JewelryPanel(),
    ];
    return Page(
      children: [
        const OfflineBanner(),
        Choices<int>(
          values: const [0, 1, 2, 3, 4, 5],
          selected: app.calcMode,
          label: (i) => _modes[i],
          onSelected: app.setCalcMode,
        ),
        // Offstage keeps every mode's inputs while switching.
        for (var i = 0; i < panels.length; i++)
          Offstage(offstage: i != app.calcMode, child: panels[i]),
        const Attribution(),
      ],
    );
  }
}

/// Runs a calculation and shows its result with the prices it used, or a
/// Persian explanation of why it cannot be done.
class ResultView<T> extends StatelessWidget {
  const ResultView({super.key, required this.compute, required this.builder});
  final Calc<T> Function(CalculationEngine engine) compute;
  final List<Widget> Function(T value) builder;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context);
    final Calc<T> calc;
    try {
      calc = compute(CalculationEngine(app.market));
    } on MissingPrice catch (e) {
      return Panel(child: Text(e.messageFa));
    } on InvalidInput catch (e) {
      return Panel(child: Text(e.messageFa));
    }
    final now = DateTime.now().toUtc();
    final old = calc.used.any((q) {
      final f = Freshness.of(q, now);
      return f == Freshness.stale || f == Freshness.cached;
    });
    return Panel(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...builder(calc.value),
          if (old)
            Text(
              'هشدار: بخشی از قیمت‌ها قدیمی یا ذخیره‌شده است.',
              style: TextStyle(color: c.down, fontSize: 12),
            ),
          if (calc.used.isNotEmpty) const Divider(height: 20),
          for (final q in calc.used) ...[
            Muted(
              '${q.instrument.nameFa}: '
              '${q.instrument.pricedInUsd ? '${faNumber(q.price, decimals: 2)} دلار' : '${faNumber(q.price)} تومان'}',
            ),
            QuoteMeta(q),
          ],
        ],
      ),
    );
  }
}

class Line extends StatelessWidget {
  const Line(this.label, this.value, {super.key, this.big = false});
  final String label, value;
  final bool big;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Muted(label, size: 13),
        Text(
          value,
          style: TextStyle(
            fontSize: big ? 26 : 15,
            fontWeight: big ? FontWeight.w700 : FontWeight.w500,
            color: big ? ZarixColors.of(context).gold : null,
          ),
        ),
      ],
    ),
  );
}

String _amount(Dec v, Money m) =>
    '${faNumber(v, decimals: m.decimals)} ${m.fa}';
const _empty = Panel(child: Muted('مقدار را وارد کنید.', size: 14));

class ConverterPanel extends StatefulWidget {
  const ConverterPanel({super.key});
  @override
  State<ConverterPanel> createState() => _ConverterPanelState();
}

class _ConverterPanelState extends State<ConverterPanel> {
  final amount = TextEditingController();
  Money from = Money.usd, to = Money.toman;

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = Dec.tryParse(amount.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          controller: amount,
          label: 'مقدار',
          onChanged: () => setState(() {}),
        ),
        const Muted('از'),
        Choices(
          values: Money.values,
          selected: from,
          label: (m) => m.fa,
          onSelected: (m) => setState(() => from = m),
        ),
        Center(
          child: IconButton.filledTonal(
            tooltip: 'جابه‌جایی',
            onPressed: () => setState(() {
              final previous = from;
              from = to;
              to = previous;
            }),
            icon: const Icon(Icons.swap_vert),
          ),
        ),
        const Muted('به'),
        Choices(
          values: Money.values,
          selected: to,
          label: (m) => m.fa,
          onSelected: (m) => setState(() => to = m),
        ),
        if (value == null)
          _empty
        else
          ResultView<Dec>(
            compute: (e) => e.convert(value, from, to),
            builder: (r) => [
              Line(_amount(value, from), _amount(r, to), big: true),
            ],
          ),
      ],
    );
  }
}

class BuyGoldPanel extends StatefulWidget {
  const BuyGoldPanel({super.key});
  @override
  State<BuyGoldPanel> createState() => _BuyGoldPanelState();
}

class _BuyGoldPanelState extends State<BuyGoldPanel> {
  final budget = TextEditingController();
  Money currency = Money.toman;
  int karat = 18;

  @override
  void dispose() {
    budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = Dec.tryParse(budget.text);
    final market = AppScope.of(context).market;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          controller: budget,
          label: 'بودجه شما',
          onChanged: () => setState(() {}),
        ),
        Choices(
          values: Money.values,
          selected: currency,
          label: (m) => m.fa,
          onSelected: (m) => setState(() => currency = m),
        ),
        Choices<int>(
          values: const [18, 24],
          selected: karat,
          label: (k) => 'طلای ${faDigits('$k')} عیار',
          onSelected: (k) => setState(() => karat = k),
        ),
        if (value == null)
          _empty
        else
          ResultView<Dec>(
            compute: (e) => e.gramsFor(value, currency, karat),
            builder: (grams) {
              final engine = CalculationEngine(market);
              final toman = engine.convert(value, currency, Money.toman).value;
              final price = engine
                  .goldValue(Dec.fromInt(1), WeightUnit.gram, karat)
                  .value;
              return [
                Line(
                  'وزن تقریبی',
                  '${faNumber(grams, decimals: 3, floor: true)} گرم',
                  big: true,
                ),
                Line('بودجه به تومان', faNumber(toman)),
                Line('قیمت هر گرم', faNumber(price)),
                Muted(
                  '${faNumber(toman)} ÷ ${faNumber(price)} (بدون اجرت، سود و مالیات)',
                ),
              ];
            },
          ),
      ],
    );
  }
}

class GoldValuePanel extends StatefulWidget {
  const GoldValuePanel({super.key});
  @override
  State<GoldValuePanel> createState() => _GoldValuePanelState();
}

class _GoldValuePanelState extends State<GoldValuePanel> {
  final weight = TextEditingController();
  WeightUnit unit = WeightUnit.gram;
  int karat = 18;

  @override
  void dispose() {
    weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = Dec.tryParse(weight.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          controller: weight,
          label: 'وزن طلا',
          onChanged: () => setState(() {}),
        ),
        Choices(
          values: WeightUnit.values,
          selected: unit,
          label: (u) => u.fa,
          onSelected: (u) => setState(() => unit = u),
        ),
        Choices<int>(
          values: const [18, 24],
          selected: karat,
          label: (k) => '${faDigits('$k')} عیار',
          onSelected: (k) => setState(() => karat = k),
        ),
        if (unit == WeightUnit.mesghal)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Muted(
              'هر مثقال ۴٫۶۰۸۳ گرم با عیار انتخاب‌شده حساب می‌شود. '
              'این با «مثقال آبشده» بازار (عیار حدود ۱۷) متفاوت است.',
            ),
          ),
        if (value == null)
          _empty
        else
          ResultView<Dec>(
            compute: (e) => e.goldValue(value, unit, karat),
            builder: (toman) => [
              Line('ارزش', _amount(toman, Money.toman), big: true),
              for (final m in [Money.rial, Money.usd, Money.eur])
                _Converted(toman, m),
            ],
          ),
      ],
    );
  }
}

/// One line converting a toman amount; shows a dash when the rate is missing.
class _Converted extends StatelessWidget {
  const _Converted(this.toman, this.to);
  final Dec toman;
  final Money to;

  @override
  Widget build(BuildContext context) {
    String text;
    try {
      text = _amount(
        CalculationEngine(AppScope.of(context).market)
            .convert(toman, Money.toman, to)
            .value,
        to,
      );
    } on MissingPrice {
      text = 'نرخ در دسترس نیست';
    } on InvalidInput catch (e) {
      text = e.messageFa;
    }
    return Line('به ${to.fa}', text);
  }
}

class UnitPricePanel extends StatelessWidget {
  const UnitPricePanel({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final i in Instrument.values)
        if (i.kind != InstrumentKind.currency)
          ResultView<({Dec toman, Dec usd})>(
            compute: (e) => e.unitPrice(i),
            builder: (v) => [
              Text(
                '${i.nameFa} · ${i.unitFa}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Line('دلار', faNumber(v.usd, decimals: 2), big: true),
              Line('تومان', faNumber(v.toman)),
            ],
          ),
    ],
  );
}

class PowerPanel extends StatefulWidget {
  const PowerPanel({super.key});
  @override
  State<PowerPanel> createState() => _PowerPanelState();
}

class _PowerPanelState extends State<PowerPanel> {
  final budget = TextEditingController();
  Money currency = Money.toman;

  @override
  void dispose() {
    budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = Dec.tryParse(budget.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          controller: budget,
          label: 'بودجه',
          onChanged: () => setState(() {}),
        ),
        Choices(
          values: Money.values,
          selected: currency,
          label: (m) => m.fa,
          onSelected: (m) => setState(() => currency = m),
        ),
        if (value == null)
          _empty
        else ...[
          for (final m in [Money.usd, Money.eur, Money.tryLira])
            ResultView<Dec>(
              compute: (e) => e.convert(value, currency, m),
              builder: (r) => [
                Line(m.fa, faNumber(r, decimals: 2, floor: true), big: true),
              ],
            ),
          for (final k in [18, 24])
            ResultView<Dec>(
              compute: (e) => e.gramsFor(value, currency, k),
              builder: (g) => [
                Line(
                  'طلای ${faDigits('$k')} عیار',
                  '${faNumber(g, decimals: 3, floor: true)} گرم',
                  big: true,
                ),
              ],
            ),
        ],
      ],
    );
  }
}

class JewelryPanel extends StatefulWidget {
  const JewelryPanel({super.key});
  @override
  State<JewelryPanel> createState() => _JewelryPanelState();
}

class _JewelryPanelState extends State<JewelryPanel> {
  final weight = TextEditingController();
  final making = TextEditingController();
  final profit = TextEditingController();
  final tax = TextEditingController();
  int karat = 18;
  bool taxOnAll = false;

  @override
  void dispose() {
    for (final c in [weight, making, profit, tax]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void update() => setState(() {});
    Dec? percent(TextEditingController c) =>
        c.text.trim().isEmpty ? Dec.zero : Dec.tryParse(c.text);
    final w = Dec.tryParse(weight.text);
    final m = percent(making), p = percent(profit), t = percent(tax);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          controller: weight,
          label: 'وزن',
          suffix: 'گرم',
          onChanged: update,
        ),
        Choices<int>(
          values: const [18, 21, 24],
          selected: karat,
          label: (k) => '${faDigits('$k')} عیار',
          onSelected: (k) => setState(() => karat = k),
        ),
        if (karat == 21)
          const Muted(
            'قیمت ۲۱ عیار از قیمت ۱۸ عیار به نسبت عیار محاسبه می‌شود.',
          ),
        const SizedBox(height: 8),
        NumberField(
          controller: making,
          label: 'اجرت ساخت',
          suffix: '٪',
          onChanged: update,
        ),
        NumberField(
          controller: profit,
          label: 'سود فروشنده',
          suffix: '٪',
          onChanged: update,
        ),
        NumberField(
          controller: tax,
          label: 'مالیات (در صورت وجود)',
          suffix: '٪',
          onChanged: update,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('مالیات روی کل مبلغ (با طلای خام)'),
          subtitle: const Muted(
            'خاموش: فقط روی اجرت و سود. مقررات روز را خودتان بررسی کنید.',
          ),
          value: taxOnAll,
          onChanged: (v) => setState(() => taxOnAll = v),
        ),
        if (w == null || m == null || p == null || t == null)
          _empty
        else
          ResultView<JewelryBreakdown>(
            compute: (e) => e.jewelry(
              grams: w,
              karat: karat,
              makingPct: m,
              profitPct: p,
              taxPct: t,
              taxOnWholeAmount: taxOnAll,
            ),
            builder: (r) => [
              Line('ارزش طلای خام', faNumber(r.raw)),
              Line('اجرت', faNumber(r.making)),
              Line('سود فروشنده', faNumber(r.profit)),
              Line('مالیات', faNumber(r.tax)),
              Line('قیمت تقریبی (تومان)', faNumber(r.total), big: true),
              const Muted('این برآورد است و پیش‌فاکتور رسمی فروشگاه نیست.'),
            ],
          ),
      ],
    );
  }
}

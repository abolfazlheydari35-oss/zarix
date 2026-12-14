import 'decimal.dart';
import 'models.dart';

enum Money {
  usd('USD', 'دلار', 2),
  eur('EUR', 'یورو', 2),
  tryLira('TRY', 'لیر', 2),
  toman('تومان', 'تومان', 0),
  rial('ریال', 'ریال', 0);

  const Money(this.symbol, this.fa, this.decimals);
  final String symbol;
  final String fa;
  final int decimals;

  Instrument? get instrument => switch (this) {
        Money.usd => Instrument.usd,
        Money.eur => Instrument.eur,
        Money.tryLira => Instrument.tryLira,
        _ => null,
      };
}

enum WeightUnit {
  gram('گرم'),
  mesghal('مثقال');

  const WeightUnit(this.fa);
  final String fa;
}

/// Grams in one Iranian mesghal.
final Dec gramsPerMesghal = Dec.parse('4.6083');

class MissingPrice implements Exception {
  MissingPrice(this.instrument);
  final Instrument instrument;
  String get messageFa =>
      'قیمت «${instrument.nameFa}» در دسترس نیست؛ این محاسبه فعلاً ممکن نیست.';
}

class InvalidInput implements Exception {
  InvalidInput(this.messageFa);
  final String messageFa;
}

/// A result together with the prices it was computed from.
class Calc<T> {
  const Calc(this.value, this.used);
  final T value;
  final List<Quote> used;
}

class JewelryBreakdown {
  const JewelryBreakdown(
      this.raw, this.making, this.profit, this.tax, this.total);
  final Dec raw, making, profit, tax, total;
}

/// All money maths in ZARIX. Results keep full precision; rounding happens
/// only when formatting.
class CalculationEngine {
  CalculationEngine(this.market);
  final MarketSnapshot market;

  Quote _need(Instrument i, Set<Quote> used) {
    final q = market[i];
    if (q == null) throw MissingPrice(i);
    used.add(q);
    return q;
  }

  static void _check(Dec v) {
    if (v.isNegative) throw InvalidInput('عدد منفی پذیرفته نیست');
    if (v > Dec.parse('1000000000000000000'))
      throw InvalidInput('عدد خیلی بزرگ است');
  }

  Dec _tomanPer(Money m, Set<Quote> used) => switch (m) {
        Money.toman => Dec.fromInt(1),
        Money.rial => Dec.parse('0.1'),
        _ => _need(m.instrument!, used).price,
      };

  Dec _convert(Dec amount, Money from, Money to, Set<Quote> used) {
    if (from == to) return amount;
    return amount.mulDiv(_tomanPer(from, used), _tomanPer(to, used));
  }

  Calc<Dec> convert(Dec amount, Money from, Money to) {
    _check(amount);
    final used = <Quote>{};
    return Calc(_convert(amount, from, to, used), used.toList());
  }

  /// Source price per gram. Karats other than 18/24 are derived from 18K.
  Dec _gramPrice(int karat, Set<Quote> used) {
    if (karat == 24) return _need(Instrument.gold24, used).price;
    final g18 = _need(Instrument.gold18, used).price;
    if (karat == 18) return g18;
    if (karat < 1 || karat > 24)
      throw InvalidInput('عیار باید بین ۱ تا ۲۴ باشد');
    return g18.mulDiv(Dec.fromInt(karat), Dec.fromInt(18));
  }

  Calc<Dec> gramsFor(Dec budget, Money currency, int karat) {
    _check(budget);
    final used = <Quote>{};
    final toman = _convert(budget, currency, Money.toman, used);
    return Calc(toman / _gramPrice(karat, used), used.toList());
  }

  /// Value of [weight] of gold in toman.
  Calc<Dec> goldValue(Dec weight, WeightUnit unit, int karat) {
    _check(weight);
    final used = <Quote>{};
    final grams = unit == WeightUnit.gram ? weight : weight * gramsPerMesghal;
    return Calc(grams * _gramPrice(karat, used), used.toList());
  }

  /// Price of one unit of a gold/coin instrument in toman and in USD.
  Calc<({Dec toman, Dec usd})> unitPrice(Instrument i) {
    final used = <Quote>{};
    final q = _need(i, used);
    final usd = _need(Instrument.usd, used).price;
    final value = i.pricedInUsd
        ? (toman: q.price * usd, usd: q.price)
        : (toman: q.price, usd: q.price / usd);
    return Calc(value, used.toList());
  }

  /// [taxOnWholeAmount] false applies tax to making fee plus profit only.
  Calc<JewelryBreakdown> jewelry({
    required Dec grams,
    required int karat,
    required Dec makingPct,
    required Dec profitPct,
    required Dec taxPct,
    bool taxOnWholeAmount = false,
  }) {
    for (final v in [grams, makingPct, profitPct, taxPct]) {
      _check(v);
    }
    if ([makingPct, profitPct, taxPct].any((p) => p > Dec.fromInt(500))) {
      throw InvalidInput('درصد واردشده غیرمنطقی است');
    }
    final used = <Quote>{};
    final hundred = Dec.fromInt(100);
    final raw = grams * _gramPrice(karat, used);
    final making = raw.mulDiv(makingPct, hundred);
    final profit = (raw + making).mulDiv(profitPct, hundred);
    final base = taxOnWholeAmount ? raw + making + profit : making + profit;
    final tax = base.mulDiv(taxPct, hundred);
    return Calc(
        JewelryBreakdown(raw, making, profit, tax, raw + making + profit + tax),
        used.toList());
  }
}

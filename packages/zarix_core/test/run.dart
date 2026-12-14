// Dependency-free test runner: `dart run test/run.dart` from packages/zarix_core.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:zarix_core/zarix_core.dart';

int _passed = 0, _failed = 0;

Future<void> test(String name, FutureOr<void> Function() body) async {
  try {
    await body();
    _passed++;
  } catch (e, s) {
    _failed++;
    stdout.writeln('FAIL  $name\n      $e\n$s');
  }
}

void eq(Object? actual, Object? expected) {
  if (actual != expected) throw 'expected <$expected> but got <$actual>';
}

void throwsA<T>(Object? Function() f) {
  try {
    f();
  } catch (e) {
    if (e is T) return;
    throw 'expected $T but got $e';
  }
  throw 'expected $T but nothing was thrown';
}

Dec d(String s) => Dec.parse(s);
final now = DateTime.utc(2026, 12, 13, 17);

class Fake implements MarketDataProvider {
  Fake(this.id, this.quotes, {this.fail = false});
  @override
  final String id;
  List<Quote> quotes;
  bool fail;
  @override
  String get name => id;
  @override
  String get siteUrl => 'https://example.invalid';
  @override
  Future<List<Quote>> fetch(DateTime n) async =>
      fail ? throw const SocketException('offline') : quotes;
}

Quote q(
  Instrument i,
  String price, {
  String source = 'a',
  Duration age = Duration.zero,
  bool stale = false,
}) => Quote(
  instrument: i,
  price: d(price),
  marketTime: now.subtract(age),
  fetchedAt: now,
  sourceId: source,
  providerStale: stale,
);

// Round numbers chosen for hand-checkable expectations (test data only).
final market = MarketSnapshot({
  Instrument.usd: q(Instrument.usd, '100000'),
  Instrument.eur: q(Instrument.eur, '110000'),
  Instrument.tryLira: q(Instrument.tryLira, '2000'),
  Instrument.gold18: q(Instrument.gold18, '9000000'),
  Instrument.gold24: q(Instrument.gold24, '12000000'),
  Instrument.xau: q(Instrument.xau, '4000'),
});

MarketDataRepository repo(Fake a, Fake b, [MemoryStore? s]) =>
    MarketDataRepository(
      primary: a,
      secondary: b,
      cache: PriceCache(s ?? MemoryStore()),
      clock: () => now,
    );

Future<void> main() async {
  final engine = CalculationEngine(market);

  await test('decimal is exact, including small fractional values', () {
    eq(d('0.1') + d('0.2'), d('0.3'));
    eq(d('2.5').round(0), d('3'));
    eq(d('-2.5').round(0), d('-3'));
    eq(d('1.9999').truncate(3), d('1.999'));
    eq(d('1') / d('3') * d('3'), d('0.999999999999'));

    // Multi-digit fractions must not be truncated or shifted.
    eq(d('3.7676'), d('3.7676'));
    eq(d('367.456'), d('367.456'));
    eq(d('3.7676') + d('367.456'), d('371.2236'));
    eq(d('3.7676') * d('0.1'), d('0.37676'));
    eq(d('367.456') / d('10'), d('36.7456'));

    // The fixed-point representation preserves up to 12 decimal places.
    eq(d('0.0001'), d('0.0001'));
    eq(d('0.000000001'), d('0.000000001'));
    eq(d('0.000000000001'), d('0.000000000001'));
    eq(d('0.000000000001') * d('10'), d('0.00000000001'));
    eq(d('-0.000000001'), d('-0.000000001'));
  });
  await test('parses Persian input, decimal comma and slash safely', () {
    eq(Dec.tryParse('۵۰٬۰۰۰٬۰۰۰'), d('50000000'));
    eq(Dec.tryParse('۳٫۵'), d('3.5'));
    eq(Dec.tryParse('3.7676'), d('3.7676'));
    eq(Dec.tryParse('367.456'), d('367.456'));
    eq(Dec.tryParse('۳٫۷۶۷۶'), d('3.7676'));
    eq(Dec.tryParse('۰٫۰۰۰۰۰۰۰۰۱'), d('0.000000001'));
    eq(Dec.tryParse('0.000000000001'), d('0.000000000001'));
    eq(Dec.tryParse('3,7676'), d('3.7676'));
    eq(Dec.tryParse('367,456'), d('367456')); // valid thousands grouping
    eq(Dec.tryParse('3,5'), d('3.5'));
    eq(Dec.tryParse('۳,۵'), d('3.5'));
    eq(Dec.tryParse('3/5'), d('3.5'));
    eq(Dec.tryParse('۳/۵'), d('3.5'));
    eq(Dec.tryParse('1,000'), d('1000'));
    eq(Dec.tryParse('1,234,567'), d('1234567'));
    eq(Dec.tryParse('1,234.56'), d('1234.56'));
    eq(Dec.tryParse('1 234'), d('1234'));
    for (final bad in [
      '',
      '.',
      'abc',
      '1.2.3',
      '12a',
      '1,23,456',
      '1,234,56',
      '1,2.3',
      '3/5/2',
      '3/5.2',
    ]) {
      eq(Dec.tryParse(bad), null);
    }
  });
  await test('currency conversion through toman', () {
    eq(engine.convert(d('5000'), Money.tryLira, Money.usd).value, d('100'));
    eq(engine.convert(d('1000'), Money.eur, Money.toman).value, d('110000000'));
    eq(engine.convert(d('100'), Money.usd, Money.rial).value, d('100000000'));
    eq(engine.convert(d('50000000'), Money.toman, Money.usd).value, d('500'));
    eq(engine.convert(d('10'), Money.usd, Money.eur).value.round(2), d('9.09'));
  });
  await test('toman and rial', () {
    eq(engine.convert(d('1'), Money.toman, Money.rial).value, d('10'));
    eq(engine.convert(d('25'), Money.rial, Money.toman).value, d('2.5'));
    eq(engine.convert(d('25'), Money.rial, Money.toman).used.length, 0);
  });
  await test('gold weight for budget', () {
    eq(engine.gramsFor(d('90000000'), Money.toman, 18).value, d('10'));
    eq(engine.gramsFor(d('1000'), Money.usd, 24).value.truncate(3), d('8.333'));
  });
  await test('gold value, karat and mesghal', () {
    eq(engine.goldValue(d('5'), WeightUnit.gram, 18).value, d('45000000'));
    eq(engine.goldValue(d('2'), WeightUnit.gram, 24).value, d('24000000'));
    eq(engine.goldValue(d('1'), WeightUnit.gram, 21).value, d('10500000'));
    eq(engine.goldValue(d('1'), WeightUnit.mesghal, 18).value, d('41474700'));
  });
  await test('gold in dollars, ounce is not a gram', () {
    eq(engine.unitPrice(Instrument.gold18).value.usd, d('90'));
    eq(engine.unitPrice(Instrument.xau).value.usd, d('4000'));
    eq(engine.unitPrice(Instrument.xau).value.toman, d('400000000'));
  });
  await test('jewelry breakdown', () {
    final r = engine
        .jewelry(
          grams: d('10'),
          karat: 18,
          makingPct: d('10'),
          profitPct: d('7'),
          taxPct: d('10'),
        )
        .value;
    eq(r.raw, d('90000000'));
    eq(r.making, d('9000000'));
    eq(r.profit, d('6930000'));
    eq(r.tax, d('1593000'));
    eq(r.total, d('107523000'));
  });
  await test('missing and invalid input', () {
    throwsA<MissingPrice>(() => engine.unitPrice(Instrument.coinEmami));
    throwsA<MissingPrice>(
      () =>
          CalculationEngine(MarketSnapshot.empty)
              .convert(d('1'), Money.usd, Money.toman),
    );
    throwsA<InvalidInput>(
      () => engine.convert(d('-1'), Money.usd, Money.toman),
    );
    eq(engine.gramsFor(Dec.zero, Money.toman, 18).value, Dec.zero);
  });
  await test('freshness', () {
    eq(Freshness.of(null, now), Freshness.unavailable);
    eq(Freshness.of(q(Instrument.usd, '1'), now), Freshness.current);
    eq(
      Freshness.of(q(Instrument.usd, '1', age: const Duration(hours: 5)), now),
      Freshness.delayed,
    );
    eq(
      Freshness.of(q(Instrument.usd, '1', age: const Duration(days: 4)), now),
      Freshness.stale,
    );
    eq(Freshness.of(q(Instrument.usd, '1', stale: true), now), Freshness.stale);
    eq(
      Freshness.of(q(Instrument.usd, '1').copyWith(fromCache: true), now),
      Freshness.cached,
    );
  });

  final fixture = File('test/fixtures/iranmarket_latest.json')
      .readAsStringSync();
  final fetchedAt = DateTime.utc(2026, 12, 14);
  await test('parses real Iran Market sample', () {
    final list = MarketDataMapper.fromIranMarket(
      fixture,
      fetchedAt,
      'iranmarket',
    );
    eq(list.length, Instrument.values.length);
    final m = {for (final x in list) x.instrument: x};
    eq(m[Instrument.usd]!.price, d('288500'));
    eq(m[Instrument.tryLira]!.price, d('5710'));
    eq(m[Instrument.gold18]!.price, d('25572500'));
    eq(m[Instrument.xau]!.price, d('3730.67'));
  });
  await test('respects the unit field', () {
    String body(String currency) =>
        '{"data":{"categories":{"c":[{"symbol":"USD_IRR_FREE","price":1000,'
        '"currency":"$currency","unit":"unit","timestamp":"2026-12-13T16:00:00Z"}]}}}';
    eq(
      MarketDataMapper.fromIranMarket(body('IRR'), now, 'x').single.price,
      d('100'),
    );
    eq(
      MarketDataMapper.fromIranMarket(body('IRT'), now, 'x').single.price,
      d('1000'),
    );
    eq(MarketDataMapper.fromIranMarket(body('GBP'), now, 'x').length, 0);
    throwsA<FormatException>(
      () => MarketDataMapper.fromIranMarket('{"a":1}', now, 'x'),
    );
    throwsA<FormatException>(
      () => MarketDataMapper.fromIranMarket('<html>', now, 'x'),
    );
  });

  await test(
    'primary wins, secondary fills gaps and flags big differences',
    () async {
      final s = await repo(
        Fake('a', [q(Instrument.usd, '100000')]),
        Fake('b', [
          q(Instrument.usd, '110000', source: 'b'),
          q(Instrument.eur, '1', source: 'b'),
        ]),
      ).refresh();
      eq(s[Instrument.usd]!.sourceId, 'a');
      eq(s[Instrument.usd]!.price, d('100000'));
      eq(s[Instrument.usd]!.needsReview, true);
      eq(s[Instrument.eur]!.sourceId, 'b');
      eq(s[Instrument.gold18], null);
    },
  );
  await test('falls back when primary fails or is stale', () async {
    final b = Fake('b', [q(Instrument.usd, '5', source: 'b')]);
    eq(
      (await repo(
        Fake('a', [], fail: true),
        b,
      ).refresh())[Instrument.usd]!.sourceId,
      'b',
    );
    final stale = Fake('a', [q(Instrument.usd, '6', stale: true)]);
    eq((await repo(stale, b).refresh())[Instrument.usd]!.sourceId, 'b');
    final s = await MarketDataRepository(
      primary: NerkhAraProvider(
        fetcher: (_) async => throw const SocketException('429'),
      ),
      secondary: b,
      cache: PriceCache(MemoryStore()),
    ).refresh();
    eq(s.statuses.first.state, SourceState.failed);
    eq(s[Instrument.usd]!.sourceId, 'b');
  });

  String nerkh(List<Map<String, Object?>> items, {bool stale = false}) =>
      jsonEncode({'api': 'nerkhara/v1', 'stale': stale, 'items': items});
  Map<String, Object?> item(
    String id, {
    Object? price = 100,
    String unit = 'IRT',
    String at = '2026-12-13T16:00:00',
    bool stale = false,
  }) => {
    'id': id,
    'price': price,
    'unit': unit,
    'updated_utc': at,
    'stale': stale,
    'change_pct': null,
  };

  await test('NerkhAra maps all twelve ids and keeps time and source', () {
    final list = NerkhAraProvider.parse(
      nerkh([
        for (final e in NerkhAraProvider.ids.entries)
          item(e.value, unit: e.key.pricedInUsd ? 'USD' : 'IRT'),
      ]),
      now,
    );
    eq(list.length, Instrument.values.length);
    eq(list.first.sourceId, 'nerkhara');
    eq(list.first.marketTime, DateTime.utc(2026, 12, 13, 16));
    eq(list.first.fetchedAt, now);
    eq(list.first.changePct, null);
  });
  await test('NerkhAra rejects bad units, prices and times', () {
    int count(Map<String, Object?> i) =>
        NerkhAraProvider.parse(nerkh([i]), now).length;
    eq(count(item('usd', unit: 'USDT')), 0);
    eq(count(item('xau', unit: 'IRT')), 0);
    eq(count(item('usd', price: null)), 0);
    eq(count(item('usd', price: '100')), 0);
    eq(count(item('usd', price: 0)), 0);
    eq(count(item('usd', at: 'yesterday')), 0);
    eq(count(item('usd', at: '2026-12-14T16:00:00')), 0);
    eq(count(item('unknown')), 0);
    throwsA<FormatException>(() => NerkhAraProvider.parse('<html>', now));
    throwsA<FormatException>(() => NerkhAraProvider.parse('{"items":1}', now));
  });
  await test('NerkhAra stale flags, root and item', () {
    eq(
      NerkhAraProvider.parse(
        nerkh([item('usd')], stale: true),
        now,
      ).single.providerStale,
      true,
    );
    eq(
      NerkhAraProvider.parse(
        nerkh([item('usd', stale: true)]),
        now,
      ).single.providerStale,
      true,
    );
    eq(
      NerkhAraProvider.parse(nerkh([item('usd')]), now).single.providerStale,
      false,
    );
  });

  // Real response from GitHub Actions run 49213774483, filtered to the
  // twelve ids ZARIX uses (https://nerkhara.com/api/v1/latest.json).
  await test('parses the real NerkhAra sample', () {
    final list = NerkhAraProvider.parse(
      File('test/fixtures/nerkhara_latest.json').readAsStringSync(),
      DateTime.utc(2026, 12, 14, 5),
    );
    final m = {for (final x in list) x.instrument: x};
    eq(m.length, Instrument.values.length);
    eq(m[Instrument.usd]!.price, d('290250'));
    eq(m[Instrument.gold18]!.price, d('25465736.5'));
    eq(m[Instrument.xau]!.price, d('3703.92'));
    eq(m[Instrument.usd]!.marketTime, DateTime.utc(2026, 12, 14, 4, 31, 48));
  });

  await test('history validates the unit', () {
    String body(String currency, {String symbol = 'USD_IRR_FREE'}) =>
        jsonEncode({
          'meta': {'symbol': symbol, 'currency': currency},
          'data': [
            {'t': '2026-12-01T20:30:00Z', 'close': 1000},
          ],
        });
    eq(
      HistoryRepository.parse(body('IRT'), Instrument.usd).single.close,
      d('1000'),
    );
    eq(
      HistoryRepository.parse(body('IRR'), Instrument.usd).single.close,
      d('100'),
    );
    throwsA<FormatException>(
      () => HistoryRepository.parse(body('USD'), Instrument.usd),
    );
    throwsA<FormatException>(
      () => HistoryRepository.parse(body(''), Instrument.usd),
    );
    throwsA<FormatException>(
      () => HistoryRepository.parse(
        body('IRT', symbol: 'EUR_IRR_FREE'),
        Instrument.usd,
      ),
    );
  });
  await test(
    'history reloads after expiry or on demand, keeps old data on failure',
    () async {
      var clock = now, calls = 0, fail = false;
      final repo = HistoryRepository(
        clock: () => clock,
        fetcher: (_) async {
          if (fail) throw const SocketException('offline');
          calls++;
          return jsonEncode({
            'meta': {'symbol': 'USD_IRR_FREE', 'currency': 'IRT'},
            'data': [
              {'t': '2026-12-01T20:30:00Z', 'close': calls},
            ],
          });
        },
      );
      await repo.load(Instrument.usd);
      await repo.load(Instrument.usd);
      eq(calls, 1);
      await repo.load(Instrument.usd, force: true);
      eq(calls, 2);
      clock = clock.add(const Duration(hours: 7));
      eq((await repo.load(Instrument.usd)).single.close, d('3'));
      fail = true;
      eq((await repo.load(Instrument.usd, force: true)).single.close, d('3'));
      eq(repo.isOutdated(Instrument.usd), true);
    },
  );
  await test('offline serves cache marked as cached', () async {
    final store = MemoryStore();
    final a = Fake('a', [q(Instrument.usd, '7')]);
    final b = Fake('b', [], fail: true);
    await repo(a, b, store).refresh();
    a.fail = true;
    final s = await repo(a, b, store).refresh();
    eq(s[Instrument.usd]!.price, d('7'));
    eq(Freshness.of(s[Instrument.usd], now), Freshness.cached);
  });
  await test('no source and no cache means unavailable', () async {
    final s = await repo(
      Fake('a', [], fail: true),
      Fake('b', [], fail: true),
    ).refresh();
    eq(s.quotes.isEmpty, true);
  });
  await test('refresh is rate limited', () async {
    final service = MarketRefreshService(repo(Fake('a', []), Fake('b', [])));
    eq(await service.refresh() == null, false);
    eq(await service.refresh(), null);
  });

  await test('formatting', () {
    eq(faNumber(d('25572500')), '۲۵٬۵۷۲٬۵۰۰');
    eq(faNumber(d('1234.567'), decimals: 2), '۱٬۲۳۴٫۵۷');
    eq(faNumber(d('1.2349'), decimals: 3, floor: true), '۱٫۲۳۴');
  });
  await test('Jalali calendar', () {
    String j(int y, int m, int day) {
      final r = toJalali(y, m, day);
      return '${r.year}/${r.month}/${r.day}';
    }

    eq(j(2026, 3, 21), '1405/1/1');
    eq(j(2025, 3, 20), '1403/12/30');
    eq(j(2026, 12, 14), '1405/9/23');
    eq(j(2024, 9, 22), '1403/7/1');
  });
  await test('history resampling keeps real closes only', () {
    final points = [
      for (var i = 0; i < 100; i++)
        HistoryPoint(
          DateTime.utc(2026, 1, 1, 12).add(Duration(days: i)),
          Dec.fromInt(i + 1),
        ),
    ];
    eq(HistoryRepository.resample(points, ChartRange.daily).length, 30);
    final weekly = HistoryRepository.resample(points, ChartRange.weekly);
    eq(weekly.last.close, d('100'));
    eq(weekly.every((p) => points.any((o) => o.close == p.close)), true);
    eq(HistoryRepository.resample(points, ChartRange.monthly).length, 4);
  });

  stdout.writeln('passed: $_passed, failed: $_failed');
  exit(_failed == 0 ? 0 : 1);
}

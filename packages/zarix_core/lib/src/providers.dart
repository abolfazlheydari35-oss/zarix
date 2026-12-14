import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'decimal.dart';
import 'models.dart';

/// Fetches a URL body as text. Injected so tests never touch the network.
typedef Fetcher = Future<String> Function(Uri url);

/// HTTPS-only fetcher with timeout and size limit.
Future<String> httpsFetch(Uri url) async {
  if (url.scheme != 'https') throw const FormatException('HTTPS only');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    Future<String> run() async {
      final res = await (await client.getUrl(url)).close();
      if (res.statusCode != 200)
        throw HttpException('HTTP ${res.statusCode}', uri: url);
      final bytes = <int>[];
      await for (final chunk in res) {
        bytes.addAll(chunk);
        if (bytes.length > 8 * 1024 * 1024)
          throw const FormatException('Response too large');
      }
      return utf8.decode(bytes);
    }

    return await run().timeout(const Duration(seconds: 30));
  } finally {
    client.close(force: true);
  }
}

abstract class MarketDataProvider {
  String get id;
  String get name;
  String get siteUrl;
  Future<List<Quote>> fetch(DateTime now);
}

/// Price sanity checks shared by all providers.
class PriceValidator {
  static const maxClockSkew = Duration(minutes: 10);
  static const reviewThresholdPercent = 3;

  static bool isValid(Dec price, DateTime marketTime, DateTime now) =>
      price > Dec.zero && !marketTime.isAfter(now.add(maxClockSkew));

  static bool differsTooMuch(Dec a, Dec b) =>
      (a - b).abs() * Dec.fromInt(100) >
      b * Dec.fromInt(reviewThresholdPercent);
}

/// Maps Iran Market `latest-toman.json` into [Quote]s.
class MarketDataMapper {
  static List<Quote> fromIranMarket(
    String body,
    DateTime now,
    String sourceId,
  ) {
    final root = jsonDecode(body);
    final data = root is Map ? root['data'] : null;
    final categories = data is Map ? data['categories'] : null;
    if (categories is! Map)
      throw const FormatException('Unexpected JSON structure');

    final bySymbol = <String, Map>{};
    for (final list in categories.values) {
      if (list is! List) continue;
      for (final item in list) {
        if (item is Map && item['symbol'] is String)
          bySymbol[item['symbol'] as String] = item;
      }
    }

    final out = <Quote>[];
    for (final ins in Instrument.values) {
      final m = bySymbol[ins.iranMarketSymbol];
      if (m == null) continue;
      var price = Dec.tryParse(m['price'] is num ? '${m['price']}' : null);
      final time = DateTime.tryParse('${m['timestamp']}');
      if (price == null || time == null) continue;
      // Never assume the unit: convert rial to toman, reject anything unknown.
      final currency = m['currency'];
      if (ins.pricedInUsd) {
        if (currency != 'USD' || m['unit'] != 'troy_ounce') continue;
      } else if (currency == 'IRR') {
        price = price / Dec.fromInt(10);
      } else if (currency != 'IRT') {
        continue;
      }
      final size = Dec.tryParse('${m['unit_size'] ?? 1}');
      if (size == null || size <= Dec.zero) continue;
      price = price / size;
      if (!PriceValidator.isValid(price, time, now)) continue;
      final quality = m['quality'] is List ? m['quality'] as List : const [];
      out.add(
        Quote(
          instrument: ins,
          price: price,
          changePct: Dec.tryParse(
            m['change_pct'] is num ? '${m['change_pct']}' : null,
          ),
          marketTime: time.toUtc(),
          fetchedAt: now,
          sourceId: sourceId,
          providerStale: m['stale'] == true,
          needsReview: quality.contains('spike'),
        ),
      );
    }
    return out;
  }
}

class IranMarketProvider implements MarketDataProvider {
  IranMarketProvider({this.fetcher = httpsFetch});
  final Fetcher fetcher;

  static const base =
      'https://raw.githubusercontent.com/iran-market/iran-market.github.io/main/data';

  @override
  String get id => 'iranmarket';
  @override
  String get name => 'Iran Market (TGJU)';
  @override
  String get siteUrl => 'https://github.com/iran-market/iran-market.github.io';

  @override
  Future<List<Quote>> fetch(DateTime now) async =>
      MarketDataMapper.fromIranMarket(
        await fetcher(Uri.parse('$base/latest-toman.json')),
        now,
        id,
      );
}

/// Primary source: one bulk request to NerkhAra per refresh.
/// Contract checked against a real response; see PROJECT_CONTEXT.md.
class NerkhAraProvider implements MarketDataProvider {
  NerkhAraProvider({this.fetcher = httpsFetch});
  final Fetcher fetcher;

  static const latest = 'https://nerkhara.com/api/v1/latest.json';

  static const ids = {
    Instrument.usd: 'usd',
    Instrument.eur: 'eur',
    Instrument.tryLira: 'try',
    Instrument.gold18: 'gold-18k',
    Instrument.gold24: 'gold-24k',
    Instrument.mesghal: 'gold-mesghal',
    Instrument.xau: 'xau',
    Instrument.coinEmami: 'coin-emami',
    Instrument.coinBahar: 'coin-bahar-azadi',
    Instrument.coinHalf: 'coin-half',
    Instrument.coinQuarter: 'coin-quarter',
    Instrument.coinGram: 'coin-gram',
  };

  @override
  String get id => 'nerkhara';
  @override
  String get name => 'NerkhAra';
  @override
  String get siteUrl => 'https://nerkhara.com';

  @override
  Future<List<Quote>> fetch(DateTime now) async =>
      parse(await fetcher(Uri.parse(latest)), now);

  /// NerkhAra sends UTC times without a zone suffix.
  static DateTime? parseUtc(Object? value) {
    if (value is! String) return null;
    final zoned = RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(value);
    return DateTime.tryParse(zoned ? value : '${value}Z')?.toUtc();
  }

  static List<Quote> parse(String body, DateTime now) {
    final root = jsonDecode(body);
    final items = root is Map ? root['items'] : null;
    if (items is! List)
      throw const FormatException('Unexpected JSON structure');
    final byId = <String, Map>{
      for (final item in items)
        if (item is Map && item['id'] is String) item['id'] as String: item,
    };
    final out = <Quote>[];
    for (final entry in ids.entries) {
      final m = byId[entry.value];
      if (m == null) continue;
      final price = Dec.tryParse(m['price'] is num ? '${m['price']}' : null);
      final time = parseUtc(m['updated_utc']);
      // USDT is not USD, and no unit is ever inferred from the id.
      final expectedUnit = entry.key.pricedInUsd ? 'USD' : 'IRT';
      if (price == null || time == null || m['unit'] != expectedUnit) continue;
      if (!PriceValidator.isValid(price, time, now)) continue;
      out.add(
        Quote(
          instrument: entry.key,
          price: price,
          changePct: Dec.tryParse(
            m['change_pct'] is num ? '${m['change_pct']}' : null,
          ),
          marketTime: time,
          fetchedAt: now,
          sourceId: 'nerkhara',
          providerStale: root['stale'] == true || m['stale'] == true,
        ),
      );
    }
    return out;
  }
}

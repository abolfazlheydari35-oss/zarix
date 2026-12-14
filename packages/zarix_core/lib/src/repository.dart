import 'dart:async';
import 'dart:convert';

import 'models.dart';
import 'providers.dart';

/// Key/value persistence, implemented by the app.
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class MemoryStore implements KeyValueStore {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class PriceCache {
  PriceCache(this.store);
  final KeyValueStore store;
  static const _key = 'zarix.quotes.v1';

  Future<Map<Instrument, Quote>> load() async {
    try {
      final list = jsonDecode(await store.read(_key) ?? '[]') as List;
      return {
        for (final q in list.map(Quote.fromJson).whereType<Quote>())
          q.instrument: q,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Iterable<Quote> quotes) =>
      store.write(_key, jsonEncode([for (final q in quotes) q.toJson()]));
}

class MarketDataRepository {
  MarketDataRepository({
    required this.primary,
    required this.secondary,
    required this.cache,
    DateTime Function()? clock,
  }) : clock = clock ?? (() => DateTime.now().toUtc());

  final MarketDataProvider primary;
  final MarketDataProvider secondary;
  final PriceCache cache;
  final DateTime Function() clock;

  Future<MarketSnapshot> cached() async => MarketSnapshot(await cache.load());

  Future<MarketSnapshot> refresh() async {
    final now = clock();
    final results =
        await Future.wait([_run(primary, now), _run(secondary, now)]);
    final first = results[0], second = results[1];
    final old = await cache.load();
    final out = <Instrument, Quote>{};

    for (final ins in Instrument.values) {
      final a = first.quotes[ins], b = second.quotes[ins];
      final chosen = _select(a, b, now);
      if (chosen != null) {
        final suspicious = a != null &&
            b != null &&
            PriceValidator.differsTooMuch(a.price, b.price);
        out[ins] = suspicious ? chosen.copyWith(needsReview: true) : chosen;
      } else if (old[ins] != null) {
        out[ins] = old[ins]!.copyWith(fromCache: true);
      }
    }
    if (first.quotes.isNotEmpty || second.quotes.isNotEmpty)
      await cache.save(out.values);
    return MarketSnapshot(out, statuses: [first.status, second.status]);
  }

  /// Primary wins while it is usable. A whole quote is taken from one source;
  /// values are never averaged or merged.
  static Quote? _select(Quote? a, Quote? b, DateTime now) {
    if (a == null) return b;
    if (b == null) return a;
    if (Freshness.of(a, now) != Freshness.stale) return a;
    if (Freshness.of(b, now) != Freshness.stale) return b;
    return b.marketTime.isAfter(a.marketTime) ? b : a;
  }

  Future<({Map<Instrument, Quote> quotes, DataSourceStatus status})> _run(
      MarketDataProvider p, DateTime now) async {
    ({Map<Instrument, Quote> quotes, DataSourceStatus status}) fail(
            SourceState s, String m) =>
        (quotes: {}, status: DataSourceStatus(p.id, p.name, s, messageFa: m));
    try {
      final list = await p.fetch(now);
      if (list.isEmpty)
        return fail(SourceState.failed, 'داده‌ی قابل استفاده‌ای دریافت نشد');
      return (
        quotes: {for (final q in list) q.instrument: q},
        status:
            DataSourceStatus(p.id, p.name, SourceState.ok, count: list.length),
      );
    } on ProviderNotConfigured {
      return fail(SourceState.notConfigured, 'هنوز فعال نشده است');
    } on FormatException {
      return fail(SourceState.failed, 'پاسخ سرویس نامعتبر بود');
    } catch (_) {
      return fail(SourceState.failed, 'ارتباط با سرویس برقرار نشد');
    }
  }
}

/// Rate limits refreshes so upstream services are not hammered.
class MarketRefreshService {
  MarketRefreshService(this.repository);
  final MarketDataRepository repository;

  static const manualMinInterval = Duration(seconds: 60);
  static const autoInterval = Duration(minutes: 10);

  DateTime? _last;
  Future<MarketSnapshot>? _running;

  Duration get waitRemaining {
    if (_last == null) return Duration.zero;
    final left = manualMinInterval - repository.clock().difference(_last!);
    return left.isNegative ? Duration.zero : left;
  }

  /// Returns null when called again too soon.
  Future<MarketSnapshot?> refresh() async {
    if (_running != null) return _running;
    if (waitRemaining > Duration.zero) return null;
    _last = repository.clock();
    try {
      return await (_running = repository.refresh());
    } finally {
      _running = null;
    }
  }
}

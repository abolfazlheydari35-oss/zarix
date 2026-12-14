import 'dart:convert';

import 'decimal.dart';
import 'models.dart';
import 'providers.dart';

class HistoryPoint {
  const HistoryPoint(this.time, this.close);
  final DateTime time;
  final Dec close;
}

enum ChartRange {
  daily('روزانه', 30),
  weekly('هفتگی', 26),
  monthly('ماهانه', 24);

  const ChartRange(this.fa, this.maxPoints);
  final String fa;
  final int maxPoints;
}

/// Daily closes published by Iran Market. There is no intraday history.
class HistoryRepository {
  HistoryRepository({this.fetcher = httpsFetch, DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final Fetcher fetcher;
  final DateTime Function() clock;

  /// The source publishes once a day; six hours keeps it reasonably fresh.
  static const ttl = Duration(hours: 6);

  final Map<Instrument, ({List<HistoryPoint> points, DateTime at})> _memory =
      {};
  final Set<Instrument> _outdated = {};

  /// True when the last load could not reload and returned older data.
  bool isOutdated(Instrument i) => _outdated.contains(i);

  Future<List<HistoryPoint>> load(Instrument i, {bool force = false}) async {
    final held = _memory[i];
    if (!force && held != null && clock().difference(held.at) < ttl)
      return held.points;
    try {
      final points = parse(
        await fetcher(
          Uri.parse(
            '${IranMarketProvider.base}/history/${i.iranMarketSymbol}.json',
          ),
        ),
        i,
      );
      _memory[i] = (points: points, at: clock());
      _outdated.remove(i);
      return points;
    } catch (_) {
      if (held == null) rethrow;
      _outdated.add(i);
      return held.points;
    }
  }

  /// The unit comes from the file's own metadata and is never guessed.
  static List<HistoryPoint> parse(String body, Instrument instrument) {
    final root = jsonDecode(body);
    final data = root is Map ? root['data'] : null;
    final meta = root is Map ? root['meta'] : null;
    if (data is! List || meta is! Map) {
      throw const FormatException('Unexpected history structure');
    }
    if (meta['symbol'] != instrument.iranMarketSymbol) {
      throw const FormatException('History belongs to another symbol');
    }
    final currency = meta['currency'];
    final Dec divisor;
    if (instrument.pricedInUsd && currency == 'USD') {
      divisor = Dec.fromInt(1);
    } else if (!instrument.pricedInUsd && currency == 'IRT') {
      divisor = Dec.fromInt(1);
    } else if (!instrument.pricedInUsd && currency == 'IRR') {
      divisor = Dec.fromInt(10);
    } else {
      throw const FormatException('Unknown history unit');
    }
    final out = <HistoryPoint>[];
    for (final e in data) {
      if (e is! Map || e['close'] is! num) continue;
      final t = DateTime.tryParse('${e['t']}');
      final c = Dec.tryParse('${e['close']}');
      if (t != null && c != null && c > Dec.zero) {
        out.add(HistoryPoint(t.toUtc(), c / divisor));
      }
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  /// Keeps the last real close of each period. Nothing is interpolated.
  static List<HistoryPoint> resample(
    List<HistoryPoint> points,
    ChartRange range,
  ) {
    final buckets = <String, HistoryPoint>{};
    for (final p in points) {
      final local = p.time.add(const Duration(hours: 3, minutes: 30));
      final key = switch (range) {
        ChartRange.daily => '${local.year}-${local.month}-${local.day}',
        // Iranian weeks start on Saturday; 1970-01-03 was a Saturday.
        ChartRange.weekly =>
          '${(local.millisecondsSinceEpoch ~/ 86400000 - 2) ~/ 7}',
        ChartRange.monthly => _jalaliMonthKey(local),
      };
      buckets[key] = p;
    }
    final list = buckets.values.toList();
    return list.length > range.maxPoints
        ? list.sublist(list.length - range.maxPoints)
        : list;
  }

  static String _jalaliMonthKey(DateTime d) {
    final j = jalaliKey(d);
    return '${j.$1}-${j.$2}';
  }
}

(int, int) jalaliKey(DateTime local) {
  final j = toJalali(local.year, local.month, local.day);
  return (j.year, j.month);
}

({int year, int month, int day}) toJalali(int gy, int gm, int gd) {
  const cumulative = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  final gy2 = gm > 2 ? gy + 1 : gy;
  var days =
      355666 +
      365 * gy +
      (gy2 + 3) ~/ 4 -
      (gy2 + 99) ~/ 100 +
      (gy2 + 399) ~/ 400 +
      gd +
      cumulative[gm - 1];
  var jy = -1595 + 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  final jm = days < 186 ? 1 + days ~/ 31 : 7 + (days - 186) ~/ 30;
  final jd = 1 + (days < 186 ? days % 31 : (days - 186) % 30);
  return (year: jy, month: jm, day: jd);
}

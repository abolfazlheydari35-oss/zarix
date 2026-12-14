// Real HTTP check of the providers: `dart run tool/live_check.dart`.
import 'dart:io';

import 'package:zarix_core/zarix_core.dart';

Future<void> main() async {
  final snap = await MarketDataRepository(
          primary: NerkhAraProvider(),
          secondary: IranMarketProvider(),
          cache: PriceCache(MemoryStore()))
      .refresh();
  for (final s in snap.statuses) {
    stdout.writeln('${s.name}: ${s.state.name} (${s.count})');
  }
  for (final i in Instrument.values) {
    final q = snap[i];
    stdout.writeln(
        '${i.name.padRight(12)} ${q?.price.toString().padLeft(12) ?? '-'} '
        '${q?.marketTime.toIso8601String() ?? ''} ${Freshness.of(q, DateTime.now().toUtc()).name}');
  }
  final history = await HistoryRepository().load(Instrument.usd);
  stdout.writeln(
      'usd history: ${history.length} days, last ${history.lastOrNull?.close}');
  exit(snap.quotes.length == Instrument.values.length ? 0 : 1);
}

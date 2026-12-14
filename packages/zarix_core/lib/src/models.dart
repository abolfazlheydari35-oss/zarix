import 'decimal.dart';

enum InstrumentKind { currency, gold, coin, ounce }

/// Everything ZARIX tracks. [iranMarketSymbol] values were verified against
/// the live Iran Market registry.
enum Instrument {
  usd(InstrumentKind.currency, 'USD', 'دلار آمریکا', 'USD_IRR_FREE'),
  eur(InstrumentKind.currency, 'EUR', 'یورو', 'EUR_IRR_FREE'),
  tryLira(InstrumentKind.currency, 'TRY', 'لیر ترکیه', 'TRY_IRR_FREE'),
  gold18(InstrumentKind.gold, '18K', 'طلای ۱۸ عیار', 'GOLD_18K_IRR'),
  gold24(InstrumentKind.gold, '24K', 'طلای ۲۴ عیار', 'GOLD_24K_IRR'),
  mesghal(
      InstrumentKind.gold, 'MESGHAL', 'مثقال طلا (آبشده)', 'GOLD_MESGHAL_IRR'),
  xau(InstrumentKind.ounce, 'XAU', 'انس جهانی طلا', 'XAU_USD'),
  coinEmami(InstrumentKind.coin, 'EMAMI', 'سکه امامی', 'COIN_EMAMI_IRR'),
  coinBahar(InstrumentKind.coin, 'BAHAR', 'سکه بهار آزادی', 'COIN_BAHAR_IRR'),
  coinHalf(InstrumentKind.coin, '1/2', 'نیم سکه', 'COIN_HALF_IRR'),
  coinQuarter(InstrumentKind.coin, '1/4', 'ربع سکه', 'COIN_QUARTER_IRR'),
  coinGram(InstrumentKind.coin, '1G', 'سکه گرمی', 'COIN_GRAMI_IRR');

  const Instrument(this.kind, this.code, this.nameFa, this.iranMarketSymbol);
  final InstrumentKind kind;
  final String code;
  final String nameFa;
  final String iranMarketSymbol;

  /// XAU is priced in US dollars, everything else is normalised to toman.
  bool get pricedInUsd => kind == InstrumentKind.ounce;

  String get unitFa => switch (kind) {
        InstrumentKind.currency => 'هر واحد',
        InstrumentKind.coin => 'هر عدد',
        InstrumentKind.ounce => 'هر انس تروا',
        InstrumentKind.gold =>
          this == Instrument.mesghal ? 'هر مثقال' : 'هر گرم',
      };
}

class Quote {
  const Quote({
    required this.instrument,
    required this.price,
    required this.marketTime,
    required this.fetchedAt,
    required this.sourceId,
    this.changePct,
    this.providerStale = false,
    this.fromCache = false,
    this.needsReview = false,
  });

  final Instrument instrument;

  /// Toman, or USD when [Instrument.pricedInUsd].
  final Dec price;
  final Dec? changePct;
  final DateTime marketTime;
  final DateTime fetchedAt;
  final String sourceId;
  final bool providerStale;
  final bool fromCache;
  final bool needsReview;

  Quote copyWith({bool? fromCache, bool? needsReview}) => Quote(
        instrument: instrument,
        price: price,
        changePct: changePct,
        marketTime: marketTime,
        fetchedAt: fetchedAt,
        sourceId: sourceId,
        providerStale: providerStale,
        fromCache: fromCache ?? this.fromCache,
        needsReview: needsReview ?? this.needsReview,
      );

  Map<String, Object?> toJson() => {
        'instrument': instrument.name,
        'price': price.toString(),
        'changePct': changePct?.toString(),
        'marketTime': marketTime.toIso8601String(),
        'fetchedAt': fetchedAt.toIso8601String(),
        'sourceId': sourceId,
        'providerStale': providerStale,
        'needsReview': needsReview,
      };

  static Quote? fromJson(Object? j) {
    if (j is! Map) return null;
    final ins =
        Instrument.values.where((e) => e.name == j['instrument']).firstOrNull;
    final price = Dec.tryParse('${j['price']}');
    final market = DateTime.tryParse('${j['marketTime']}');
    final fetched = DateTime.tryParse('${j['fetchedAt']}');
    if (ins == null ||
        price == null ||
        price <= Dec.zero ||
        market == null ||
        fetched == null) {
      return null;
    }
    return Quote(
      instrument: ins,
      price: price,
      changePct: Dec.tryParse(j['changePct'] as String?),
      marketTime: market,
      fetchedAt: fetched,
      sourceId: '${j['sourceId']}',
      providerStale: j['providerStale'] == true,
      needsReview: j['needsReview'] == true,
      fromCache: true,
    );
  }
}

enum Freshness {
  current('به‌روز'),
  delayed('با تأخیر'),
  cached('ذخیره‌شده'),
  stale('قدیمی'),
  unavailable('ناموجود');

  const Freshness(this.fa);
  final String fa;

  static const delayedAfter = Duration(hours: 1);
  static const staleAfter = Duration(hours: 72);

  static Freshness of(Quote? q, DateTime now) {
    if (q == null) return unavailable;
    final age = now.difference(q.marketTime);
    if (q.providerStale || age > staleAfter) return stale;
    if (q.fromCache) return cached;
    return age > delayedAfter ? delayed : current;
  }
}

class MarketSnapshot {
  const MarketSnapshot(this.quotes, {this.statuses = const []});
  final Map<Instrument, Quote> quotes;
  final List<DataSourceStatus> statuses;
  static const empty = MarketSnapshot({});
  Quote? operator [](Instrument i) => quotes[i];
}

enum SourceState { ok, failed, notConfigured }

class DataSourceStatus {
  const DataSourceStatus(this.id, this.name, this.state,
      {this.count = 0, this.messageFa});
  final String id;
  final String name;
  final SourceState state;
  final int count;
  final String? messageFa;
}

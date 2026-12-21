import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zarix/app/app.dart';
import 'package:zarix/app/state.dart';
import 'package:zarix/app/theme.dart';
import 'package:zarix/ui/screens/instrument.dart';
import 'package:zarix_core/zarix_core.dart';

/// Test-only prices. Never shipped as live data.
class FakeProvider implements MarketDataProvider {
  @override
  String get id => 'iranmarket';
  @override
  String get name => 'Fake';
  @override
  String get siteUrl => 'https://example.invalid';
  @override
  Future<List<Quote>> fetch(DateTime now) async => [
    for (final i in Instrument.values)
      Quote(
        instrument: i,
        price: Dec.fromInt(i == Instrument.usd ? 100000 : 200000),
        marketTime: now,
        fetchedAt: now,
        sourceId: id,
      ),
  ];
}

Future<AppState> start(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final store = MemoryStore();
  final state = AppState(
    store: store,
    refresher: MarketRefreshService(
      MarketDataRepository(
        primary: NerkhAraProvider(
          fetcher: (_) async => throw Exception('offline'),
        ),
        secondary: FakeProvider(),
        cache: PriceCache(store),
      ),
    ),
    history: HistoryRepository(fetcher: (_) async => '{"data":[]}'),
  );
  await state.init();
  await state.refresh();
  await tester.pumpWidget(ZarixApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

/// Unmounts the app so its periodic timer is cancelled before the test ends.
Future<void> finish(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  testWidgets('starts in RTL with Persian digits', (tester) async {
    await start(tester);
    expect(
      Directionality.of(tester.element(find.text('طلای ۱۸ عیار'))),
      TextDirection.rtl,
    );
    expect(find.text('۲۰۰٬۰۰۰'), findsWidgets);
    await finish(tester);
  });

  testWidgets('navigates through every tab without errors', (tester) async {
    final state = await start(tester);
    for (var i = 0; i < 5; i++) {
      state.goTo(i);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await finish(tester);
  });

  testWidgets('all six palettes apply and persist', (tester) async {
    final state = await start(tester);
    state.goTo(4);
    await tester.pumpAndSettle();
    expect(ZarixColors.all, hasLength(6));
    for (final palette in ZarixColors.all) {
      await state.setPalette(palette);
      await tester.pumpAndSettle();
      expect(await state.store.read('palette'), palette.id);
      expect(tester.takeException(), isNull);
    }
    await finish(tester);
  });

  testWidgets('swiping left moves along the gold line', (tester) async {
    await start(tester);
    expect(find.text('مثقال طلا (آبشده)'), findsNothing);
    final before = tester.getTopLeft(find.text('طلای ۲۴ عیار')).dx;
    await tester.fling(
      find.text('طلای ۱۸ عیار'),
      const Offset(-250, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('طلای ۲۴ عیار')).dx, lessThan(before));
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('the gold line wraps around in both directions', (tester) async {
    await start(tester);
    // Backwards from the first card reaches the last one (ounce).
    await tester.fling(
      find.text('طلای ۱۸ عیار'),
      const Offset(300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('انس جهانی طلا'), findsOneWidget);
    // Forward past the last card comes back to the first.
    await tester.fling(
      find.text('انس جهانی طلا'),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('طلای ۱۸ عیار'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('themes change card colours, never the base colour', (
    tester,
  ) async {
    final state = await start(tester);
    for (final palette in ZarixColors.all) {
      await state.setPalette(palette);
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byType(Scaffold).first);
      expect(
        ZarixColors.of(ctx).background,
        ZarixColors.baseColor,
        reason: palette.id,
      );
      expect(ZarixColors.of(ctx).surface.card, palette.card);
    }
    await finish(tester);
  });

  testWidgets('tapping a price opens its page with the chart', (tester) async {
    await start(tester);
    await tester.tap(find.text('طلای ۱۸ عیار'));
    await tester.pumpAndSettle();
    expect(find.byType(InstrumentScreen), findsOneWidget);
    // The test history is empty, so the chart offers a retry instead of a plot.
    expect(find.text('تلاش دوباره'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(InstrumentScreen), findsNothing);
    await finish(tester);
  });

  testWidgets('cards stay visible after switching pages', (tester) async {
    final state = await start(tester);
    state.goTo(2);
    await tester.pumpAndSettle();
    state.goTo(0);
    await tester.pumpAndSettle();
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.text('طلای ۱۸ عیار'),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacity.opacity, greaterThanOrEqualTo(0.5));
    expect(find.text('طلای ۱۸ عیار'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('every calculator mode renders', (tester) async {
    final state = await start(tester);
    for (var mode = 0; mode < 6; mode++) {
      state.goTo(3, mode: mode);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await finish(tester);
  });

  testWidgets('converter updates while typing', (tester) async {
    final state = await start(tester);
    state.goTo(3, mode: 0);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '5');
    await tester.pumpAndSettle();
    expect(find.text('۵۰۰٬۰۰۰ تومان'), findsOneWidget);
    await finish(tester);
  });
}

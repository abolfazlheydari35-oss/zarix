import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zarix_core/zarix_core.dart';

import 'app/app.dart';
import 'app/state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PrefsStore(await SharedPreferences.getInstance());
  final state = AppState(
    store: store,
    refresher: MarketRefreshService(
      MarketDataRepository(
        primary: NerkhAraProvider(),
        secondary: IranMarketProvider(),
        cache: PriceCache(store),
      ),
    ),
    history: HistoryRepository(),
  );
  await state.init();
  runApp(ZarixApp(state: state));
  state.refresh();
}

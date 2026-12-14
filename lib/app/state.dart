import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zarix_core/zarix_core.dart';

import 'theme.dart';

class PrefsStore implements KeyValueStore {
  PrefsStore(this.prefs);
  final SharedPreferences prefs;
  @override
  Future<String?> read(String key) async => prefs.getString(key);
  @override
  Future<void> write(String key, String value) async =>
      prefs.setString(key, value);
}

class AppState extends ChangeNotifier {
  AppState({
    required this.store,
    required this.refresher,
    required this.history,
  });

  final KeyValueStore store;
  final MarketRefreshService refresher;
  final HistoryRepository history;

  MarketSnapshot market = MarketSnapshot.empty;
  bool loading = false;
  ZarixColors palette = ZarixColors.darkGold;
  bool showRial = false;
  bool autoRefresh = true;
  int tab = 0;
  int calcMode = 0;
  Timer? _timer;
  DateTime _lastAuto = DateTime.now();

  Future<void> init() async {
    final saved = await store.read('palette');
    // Versions before the five palettes only stored a dark/light flag.
    palette = saved == null && await store.read('dark') == 'false'
        ? ZarixColors.lightGold
        : ZarixColors.byId(saved);
    showRial = await store.read('rial') == 'true';
    autoRefresh = await store.read('auto') != 'false';
    market = await refresher.repository.cached();
  }

  /// Ticks once a minute so freshness labels stay honest, and refreshes on
  /// the automatic interval.
  void startTimer() {
    _timer ??= Timer.periodic(const Duration(minutes: 1), (_) => tick());
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void tick() {
    if (autoRefresh &&
        DateTime.now().difference(_lastAuto) >=
            MarketRefreshService.autoInterval) {
      refresh();
    } else {
      notifyListeners();
    }
  }

  /// Returns a Persian message when the request is refused.
  Future<String?> refresh() async {
    if (refresher.waitRemaining > Duration.zero && !loading) {
      return 'لطفاً ${faDigits('${refresher.waitRemaining.inSeconds + 1}')} ثانیه دیگر دوباره تلاش کنید';
    }
    _lastAuto = DateTime.now();
    loading = true;
    notifyListeners();
    try {
      final result = await refresher.refresh();
      if (result != null) market = result;
    } catch (_) {
      return 'به‌روزرسانی انجام نشد';
    } finally {
      loading = false;
      notifyListeners();
    }
    return null;
  }

  bool get offline =>
      market.statuses.isNotEmpty &&
      market.statuses.every((s) => s.state != SourceState.ok);

  void goTo(int index, {int? mode}) {
    tab = index;
    if (mode != null) calcMode = mode;
    notifyListeners();
  }

  void setCalcMode(int mode) {
    calcMode = mode;
    notifyListeners();
  }

  Future<void> setPalette(ZarixColors value) async {
    palette = value;
    notifyListeners();
    await store.write('palette', value.id);
  }

  Future<void> setRial(bool v) => _set('rial', showRial = v);
  Future<void> setAuto(bool v) => _set('auto', autoRefresh = v);

  Future<void> _set(String key, bool v) async {
    notifyListeners();
    await store.write(key, '$v');
  }

  /// Toman amount shown in the preferred unit.
  String money(Dec toman) =>
      faNumber(showRial ? toman * Dec.fromInt(10) : toman);
  String get moneyUnit => showRial ? 'ریال' : 'تومان';

  @override
  void dispose() {
    stopTimer();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

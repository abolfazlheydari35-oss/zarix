import 'package:flutter/material.dart';

import '../app/state.dart';
import '../app/theme.dart';
import 'screens/calculator.dart';
import 'widgets/widgets.dart';
import 'screens/charts.dart';
import 'screens/home.dart';
import 'screens/markets.dart';
import 'screens/settings.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  AppState? _state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppScope.of(context)..startTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _state?.startTimer();
      _state?.tick();
    } else if (state == AppLifecycleState.paused) {
      _state?.stopTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state?.stopTimer();
    super.dispose();
  }

  static const _titles = [
    'ZARIX',
    'طلا و سکه',
    'ارزها',
    'ماشین‌حساب هوشمند',
    'نمودار',
    'تنظیمات',
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context);
    return Backdrop(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _titles[app.tab],
            style: TextStyle(
              color: app.tab == 0 ? c.gold : c.text,
              fontWeight: FontWeight.w700,
              letterSpacing: app.tab == 0 ? 4 : 0,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'به‌روزرسانی',
              onPressed: app.loading
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final message = await app.refresh();
                      if (message != null) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(message)),
                        );
                      }
                    },
              icon: app.loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: IndexedStack(
          index: app.tab,
          children: const [
            HomeScreen(),
            GoldScreen(),
            CurrenciesScreen(),
            CalculatorScreen(),
            ChartsScreen(),
            SettingsScreen(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Panel(
            margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
            padding: EdgeInsets.zero,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              removeTop: true,
              child: NavigationBar(
                selectedIndex: app.tab,
                onDestinationSelected: app.goTo,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'خانه',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.toll_outlined),
                    label: 'طلا و سکه',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.currency_exchange),
                    label: 'ارزها',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calculate_outlined),
                    label: 'حسابگر',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.show_chart),
                    label: 'نمودار',
                  ),
                  NavigationDestination(icon: Icon(Icons.tune), label: 'تنظیمات'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

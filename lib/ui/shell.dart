import 'package:flutter/material.dart';
import 'package:zarix_core/zarix_core.dart';

import '../app/state.dart';
import '../app/theme.dart';
import 'screens/calculator.dart';
import 'screens/home.dart';
import 'screens/markets.dart';
import 'screens/settings.dart';
import 'widgets/widgets.dart';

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
    'تنظیمات',
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context);
    return Backdrop(
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 68,
          title: Text(
            _titles[app.tab],
            style: TextStyle(
              fontSize: app.tab == 0 ? 24 : 26,
              color: app.tab == 0 ? c.gold : c.text,
              fontWeight: FontWeight.w700,
              letterSpacing: app.tab == 0 ? 5 : 0,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: IconButton(
                tooltip: 'به‌روزرسانی',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.07),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
                ),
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
            SettingsScreen(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Panel(
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                // Visual order: Home sits in the middle, larger than the rest.
                for (final item in _navItems)
                  Expanded(
                    flex: item.index == 0 ? 3 : 2,
                    child: _NavItem(
                      item: item,
                      selected: app.tab == item.index,
                      onTap: () => app.goTo(item.index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSpec {
  const _NavSpec(this.index, this.icon, this.selectedIcon, this.label);
  final int index;
  final IconData icon, selectedIcon;
  final String label;
}

/// On-screen order puts Home in the middle; two items on each side.
const _navItems = [
  _NavSpec(1, Icons.toll_outlined, Icons.toll, 'طلا و سکه'),
  _NavSpec(2, Icons.currency_exchange, Icons.currency_exchange, 'ارزها'),
  _NavSpec(0, Icons.home_outlined, Icons.home_rounded, 'خانه'),
  _NavSpec(3, Icons.calculate_outlined, Icons.calculate, 'حسابگر'),
  _NavSpec(4, Icons.tune, Icons.tune, 'تنظیمات'),
];

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final _NavSpec item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    final home = item.index == 0;
    final Widget mark = home
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: selected
                    ? [c.gold, Color.lerp(c.gold, c.card, 0.4)!]
                    : [
                        c.gold.withValues(alpha: 0.28),
                        c.gold.withValues(alpha: 0.12),
                      ],
              ),
              border: Border.all(color: c.gold.withValues(alpha: 0.7)),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: c.gold.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              selected ? item.selectedIcon : item.icon,
              size: 28,
              color: selected ? c.card : c.gold,
            ),
          )
        : AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 46,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: selected ? c.gold.withValues(alpha: 0.18) : null,
            ),
            child: Icon(
              selected ? item.selectedIcon : item.icon,
              size: 22,
              color: selected ? c.gold : c.muted,
            ),
          );
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.label}\nبرگه ${faDigits('${_position(item) + 1}')} از ۵',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: home ? 11.5 : 10.5,
                  fontWeight: home ? FontWeight.w700 : FontWeight.w400,
                  color: selected || home ? c.gold : c.muted,
                ),
              ),
              const SizedBox(height: 3),
              // Active marker, like the one under a Windows taskbar icon.
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: selected ? 16 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: c.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 0-based tab number as reported to accessibility, following the tab index.
  static int _position(_NavSpec item) => item.index;
}

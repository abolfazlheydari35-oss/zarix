import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../ui/shell.dart';
import 'state.dart';
import 'theme.dart';

class ZarixApp extends StatelessWidget {
  const ZarixApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: Builder(
      builder: (context) => MaterialApp(
        title: 'ZARIX',
        debugShowCheckedModeBanner: false,
        theme: zarixTheme(ZarixColors.light, Brightness.light),
        darkTheme: zarixTheme(ZarixColors.dark, Brightness.dark),
        themeMode: AppScope.of(context).dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const Shell(),
      ),
    ),
  );
}

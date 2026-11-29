
import 'package:flutter/material.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../screens/main_screen.dart';

class BilimHubApp extends StatefulWidget {
  const BilimHubApp({super.key});

  @override
  State<BilimHubApp> createState() => _BilimHubAppState();
}

class _BilimHubAppState extends State<BilimHubApp> {
  @override
  void initState() {
    super.initState();
    AppTheme.loadSavedTheme();
    AppLocalizations.loadSavedLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, language, child) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: AppTheme.themeModeNotifier,
          builder: (context, currentTheme, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'BilimHub',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: currentTheme,
              home: const MainScreen(),
            );
          },
        );
      },
    );
  }
}

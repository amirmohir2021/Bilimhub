import 'package:flutter/material.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/auth_gate.dart';

class LumioApp extends StatefulWidget {
  const LumioApp({super.key});

  @override
  State<LumioApp> createState() => _LumioAppState();
}

class _LumioAppState extends State<LumioApp> {
  @override
  void initState() {
    super.initState();
    AppTheme.loadSavedTheme();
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
              title: 'Lumio',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: currentTheme,
              home: const AuthGate(),
            );
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../core/localization/app_localizations.dart';
import 'home_page.dart';
import 'discover_page.dart';
import 'simple_page.dart';
import 'profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  int _discoverRefreshToken = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, language, child) {
        final pages = [
          const HomePage(),
          DiscoverPage(refreshToken: _discoverRefreshToken),
          const SimplePage(
            titleKey: 'education',
            subtitleKey: 'education_subtitle',
            icon: Icons.school_rounded,
          ),
          const SimplePage(
            titleKey: 'community',
            subtitleKey: 'community_subtitle',
            icon: Icons.groups_rounded,
          ),
          const ProfilePage(),
        ];

        return Scaffold(
          body: IndexedStack(index: selectedIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                if (index == 1 && selectedIndex != 1) {
                  _discoverRefreshToken++;
                }

                selectedIndex = index;
              });
            },
            backgroundColor: colors.surface,
            indicatorColor: colors.secondaryContainer,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: AppLocalizations.text('home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.explore_outlined),
                selectedIcon: const Icon(Icons.explore_rounded),
                label: AppLocalizations.text('discover'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.school_outlined),
                selectedIcon: const Icon(Icons.school_rounded),
                label: AppLocalizations.text('education'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.groups_outlined),
                selectedIcon: const Icon(Icons.groups_rounded),
                label: AppLocalizations.text('community'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: AppLocalizations.text('profile'),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/state/app_state.dart';
import '../../bible/presentation/bible_navigation_screen.dart';
import '../../favorites/presentation/favorites_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../inspiration/presentation/daily_inspiration_screen.dart';
import '../../settings/presentation/settings_screen.dart';

/// Root navigation shell with 5-tab Material 3 NavigationBar,
/// state preservation via IndexedStack, and proper Android back-button handling.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    BibleNavigationScreen(),
    DailyInspirationScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isTamil = appState.isTamil;
    final currentIndex = appState.currentTabIndex;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          appState.setTabIndex(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: appState.setTabIndex,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: isTamil ? 'முகப்பு' : 'Home',
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: isTamil ? 'வேதாகமம்' : 'Bible',
            ),
            NavigationDestination(
              icon: const Icon(Icons.auto_awesome_outlined),
              selectedIcon: const Icon(Icons.auto_awesome_rounded),
              label: isTamil ? 'தியானம்' : 'Inspiration',
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border_rounded),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: isTamil ? 'பிடித்தவை' : 'Favorites',
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: isTamil ? 'அமைப்புகள்' : 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

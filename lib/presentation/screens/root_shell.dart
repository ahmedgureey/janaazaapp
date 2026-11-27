import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../components/app_navigation_bar.dart';
import 'duas_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Top-level shell with three sections: Guide, Duas, Settings.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // System Back on Duas/Settings returns to the Guide tab first instead of
    // closing the app.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: const [HomeScreen(), DuasScreen(), SettingsScreen()],
          ),
        ),
        bottomNavigationBar: AppNavigationBar(
          selectedIndex: _index,
          onSelected: (i) => setState(() => _index = i),
          items: [
            AppNavItem(
              icon: Icons.explore_outlined,
              selectedIcon: Icons.explore,
              label: l.navGuide,
            ),
            AppNavItem(
              icon: Icons.menu_book_outlined,
              selectedIcon: Icons.menu_book,
              label: l.navDuas,
            ),
            AppNavItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings,
              label: l.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}

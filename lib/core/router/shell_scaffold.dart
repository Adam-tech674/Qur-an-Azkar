import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/player/widgets/mini_player.dart';
import 'app_router.dart';

/// Persistent scaffold that wraps all shell-route tabs.
/// Shows a BottomNavigationBar and an always-visible MiniPlayer above it.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home', path: AppRoutes.home),
    (icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_rounded, label: 'Quran', path: AppRoutes.browse),
    (icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Juz', path: AppRoutes.juz),
    (icon: Icons.bookmarks_outlined, activeIcon: Icons.bookmarks_rounded, label: 'Library', path: AppRoutes.library),
    (icon: Icons.settings_outlined, activeIcon: Icons.settings_rounded, label: 'Settings', path: AppRoutes.settings),
  ];

  int _locationToIndex(String location) {
    if (location.startsWith('/juz')) return 2;
    if (location.startsWith('/browse')) return 1;
    if (location.startsWith('/library')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selectedIndex = _locationToIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (i) =>
                context.go(_tabs[i].path),
            destinations: _tabs
                .map(
                  (t) => NavigationDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.activeIcon),
                    label: t.label,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

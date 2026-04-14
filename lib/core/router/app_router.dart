import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/quran/screens/surah_list_screen.dart';
import '../../features/quran/screens/juz_list_screen.dart';
import '../../features/quran/screens/ayah_view_screen.dart';
import '../../features/player/screens/player_screen.dart';
import '../../features/library/screens/library_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/download_manager_screen.dart';
import '../../features/settings/screens/notification_settings_screen.dart';
import '../../features/azkar/screens/azkar_category_screen.dart';
import '../../features/azkar/screens/azkar_list_screen.dart';
import '../../features/quran_science/screens/quran_science_list_screen.dart';
import 'shell_scaffold.dart';

// ── Route paths ───────────────────────────────────────────────────────────────
abstract class AppRoutes {
  static const home = '/';
  static const browse = '/browse';
  static const juz = '/juz';
  static const ayahView = '/quran/:surahId';
  static const player = '/player';
  static const library = '/library';
  static const settings = '/settings';
  static const downloads = '/settings/downloads';
  static const notificationSettings = '/settings/notifications';
  static const azkar = '/azkar';
  static const quranScience = '/quran-science';

  static String ayahViewPath(int surahId, {int? startAyah}) {
    final base = '/quran/$surahId';
    return startAyah != null ? '$base?ayah=$startAyah' : base;
  }
}

// ── Provider ─────────────────────────────────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    debugLogDiagnostics: kDebugMode,
    initialLocation: AppRoutes.home,
    routes: [
      // Shell route for persistent bottom nav
      ShellRoute(
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.browse,
            builder: (context, state) => const SurahListScreen(),
          ),
          GoRoute(
            path: AppRoutes.juz,
            builder: (context, state) => const JuzListScreen(),
          ),
          GoRoute(
            path: AppRoutes.library,
            builder: (context, state) => const LibraryScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      // Full-screen routes (outside shell)
      GoRoute(
        path: AppRoutes.ayahView,
        builder: (context, state) {
          final surahId = int.parse(state.pathParameters['surahId']!);
          final startAyah =
              int.tryParse(state.uri.queryParameters['ayah'] ?? '');
          return AyahViewScreen(surahId: surahId, startAyah: startAyah);
        },
      ),
      GoRoute(
        path: AppRoutes.player,
        builder: (context, state) => const PlayerScreen(),
      ),
      GoRoute(
        path: AppRoutes.downloads,
        builder: (context, state) => const DownloadManagerScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.azkar,
        builder: (context, state) => const AzkarCategoryScreen(),
      ),
      GoRoute(
        path: '/azkar/list',
        builder: (context, state) {
          final category = state.uri.queryParameters['category'] ?? '';
          return AzkarListScreen(category: category);
        },
      ),
      GoRoute(
        path: AppRoutes.quranScience,
        builder: (context, state) => const QuranScienceListScreen(),
      ),
    ],
  );
});

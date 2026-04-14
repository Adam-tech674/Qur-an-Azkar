import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:workmanager/workmanager.dart';
import 'core/di/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/ayah_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/azkar_repository.dart';
import 'features/notifications/services/notification_service.dart';

// ── Workmanager Dispatcher ────────────────────────────────────────────────────
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // Initialise Hive and providers for the background process
    await initHive();
    final container = ProviderContainer();
    
    try {
      final notificationService = container.read(notificationServiceProvider);
      await notificationService.init();

      if (task == 'daily_verse_task') {
        await notificationService.showDailyVerse();
      } else if (task == 'azkar_task') {
        final title = inputData?['title'] ?? 'Azkar Reminder';
        final body = inputData?['body'] ?? 'It\'s time for Azkar';
        await notificationService.showAzkar(title, body);
      }
    } catch (e) {
      debugPrint('[Workmanager] Task failed: $e');
    } finally {
      container.dispose();
    }
    return true;
  });
}

// ── Settings stream → ThemeMode ───────────────────────────────────────────────
final appThemeModeProvider = StreamProvider<ThemeMode>((ref) {
  return ref
      .watch(settingsRepositoryProvider)
      .watchSettings()
      .map((s) => switch (s.themeMode) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          });
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Hive init ──────────────────────────────────────────────────────────────
  await initHive();

  // ── Workmanager init ───────────────────────────────────────────────────────
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: kDebugMode);

  // ── Notification Service init ──────────────────────────────────────────────
  final container = ProviderContainer();
  await container.read(notificationServiceProvider).init();

  runApp(UncontrolledProviderScope(
    container: container,
    child: const QuranFlowApp(),
  ));
}

// ── Root app ──────────────────────────────────────────────────────────────────
class QuranFlowApp extends ConsumerWidget {
  const QuranFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeModeAsync = ref.watch(appThemeModeProvider);
    final themeMode = themeModeAsync.valueOrNull ?? ThemeMode.system;

    return MaterialApp.router(
      title: 'QuranFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => _AppStartup(child: child!),
    );
  }
}

// ── Startup: seed Hive if empty ───────────────────────────────────────────────
class _AppStartup extends ConsumerStatefulWidget {
  const _AppStartup({required this.child});
  final Widget child;

  @override
  ConsumerState<_AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends ConsumerState<_AppStartup> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final ayahRepo = ref.read(ayahRepositoryProvider);

    if (!ayahRepo.isSeeded) {
      // Seed from bundled JSON asset
      try {
        final raw = await rootBundle.loadString('assets/data/ayahs_en.json');
        final list = (json.decode(raw) as List).cast<Map<String, dynamic>>();
        await ayahRepo.seedFromJson(list);
      } catch (e) {
        debugPrint('[QuranFlow] Ayah Seed failed: $e');
      }
    }

    final azkarRepo = ref.read(azkarRepositoryProvider);
    if (!azkarRepo.isSeeded) {
      try {
        final raw = await rootBundle.loadString('assets/data/azkar.json');
        final list = (json.decode(raw) as List).cast<Map<String, dynamic>>();
        await azkarRepo.seedFromJson(list);
      } catch (e) {
        debugPrint('[QuranFlow] Azkar Seed failed: $e');
      }
    }

    // Initialise default settings if needed
    final settings = ref.read(settingsRepositoryProvider).getSettings();

    // ── Reschedule notifications if enabled ──────────────────────────────────
    if (settings.notificationsEnabled) {
      final hour = settings.notificationTimeMinutes ~/ 60;
      final minute = settings.notificationTimeMinutes % 60;
      ref.read(notificationServiceProvider).scheduleDailyVerse(hour, minute);
    }

    if (settings.morningAzkarEnabled) {
      ref.read(notificationServiceProvider).scheduleAzkar(
            id: 'morning',
            title: 'Morning Azkar',
            body: 'It’s time for Al-Adhkar as-Sabah.',
            hour: settings.morningAzkarTime ~/ 60,
            minute: settings.morningAzkarTime % 60,
          );
    }
    if (settings.eveningAzkarEnabled) {
      ref.read(notificationServiceProvider).scheduleAzkar(
            id: 'evening',
            title: 'Evening Azkar',
            body: 'It’s time for Al-Adhkar al-Masa’.',
            hour: settings.eveningAzkarTime ~/ 60,
            minute: settings.eveningAzkarTime % 60,
          );
    }

    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const _SplashScreen(),
      );
    }
    return widget.child;
  }
}

// ── Splash screen ─────────────────────────────────────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.35),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'ق',
                style: TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: 48,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'QuranFlow',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Loading…',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

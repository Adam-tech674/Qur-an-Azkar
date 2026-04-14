import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/constants/surah_data.dart';
import '../../../data/repositories/ayah_repository.dart';
import '../../../data/repositories/settings_repository.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});

class NotificationService {
  NotificationService(this._ref);
  final Ref _ref;

  final _notifications = FlutterLocalNotificationsPlugin();

  static const String dailyVerseChannelId = 'daily_verse_channel';
  static const String dailyVerseChannelName = 'Daily Verse Reminders';
  static const String azkarChannelId = 'azkar_channel';
  static const String azkarChannelName = 'Azkar Reminders';

  Future<void> init() async {
    tz.initializeTimeZones();
    final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle tapping on notification if needed
      },
    );

    // Create channels for Android
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          dailyVerseChannelId,
          dailyVerseChannelName,
          importance: Importance.max,
        ));

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          azkarChannelId,
          azkarChannelName,
          importance: Importance.max,
          sound: RawResourceAndroidNotificationSound('azkar_notification'),
        ));
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosImplementation = _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      return await iosImplementation?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImplementation = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await androidImplementation?.requestNotificationsPermission() ?? false;
    }
    return false;
  }

  Future<void> showDailyVerse() async {
    final settings = _ref.read(settingsRepositoryProvider).getSettings();
    if (!settings.notificationsEnabled) return;

    final ayahRepo = _ref.read(ayahRepositoryProvider);
    final randomAyah = ayahRepo.getRandomAyah();
    if (randomAyah == null) return;

    const androidDetails = AndroidNotificationDetails(
      dailyVerseChannelId,
      dailyVerseChannelName,
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      0,
      'Daily Verse',
      '${randomAyah.englishText}\n— ${SurahData.bySurahNumber(randomAyah.surahNumber).nameEn} ${randomAyah.surahNumber}:${randomAyah.ayahNumber}',
      details,
    );
  }

  Future<void> showAzkar(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      azkarChannelId,
      azkarChannelName,
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('azkar_notification'),
    );
    const iosDetails = DarwinNotificationDetails(sound: 'azkar_notification.mp3');
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      1,
      title,
      body,
      details,
    );
  }

  // ── Scheduling ─────────────────────────────────────────────────────────────

  Future<void> scheduleDailyVerse(int hour, int minute) async {
    await Workmanager().cancelByUniqueName('daily_verse_worker');
    
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }
    
    final initialDelay = scheduledTime.difference(now);

    await Workmanager().registerPeriodicTask(
      'daily_verse_worker',
      'daily_verse_task',
      frequency: const Duration(days: 1),
      initialDelay: initialDelay,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  Future<void> scheduleAzkar({
    required String id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final uniqueName = 'azkar_worker_$id';
    await Workmanager().cancelByUniqueName(uniqueName);

    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    final initialDelay = scheduledTime.difference(now);

    await Workmanager().registerPeriodicTask(
      uniqueName,
      'azkar_task',
      frequency: const Duration(days: 1),
      initialDelay: initialDelay,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      inputData: {'title': title, 'body': body},
    );
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
    await Workmanager().cancelAll();
  }
}

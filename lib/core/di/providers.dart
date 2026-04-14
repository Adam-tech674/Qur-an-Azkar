import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Hive box names.
abstract class BoxNames {
  static const ayahs = 'ayahs';
  static const bookmarks = 'bookmarks';
  static const favorites = 'favorites';
  static const progress = 'progress';
  static const downloads = 'downloads';
  static const settings = 'settings';
  static const azkar = 'azkar';
}

/// Provides the Hive initialisation future.  Awaited in main().
Future<void> initHive() async {
  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox<Map>(BoxNames.ayahs),
    Hive.openBox<Map>(BoxNames.bookmarks),
    Hive.openBox<Map>(BoxNames.favorites),
    Hive.openBox<Map>(BoxNames.progress),
    Hive.openBox<Map>(BoxNames.downloads),
    Hive.openBox<Map>(BoxNames.settings),
    Hive.openBox<Map>(BoxNames.azkar),
  ]);
}

// ── Box providers ─────────────────────────────────────────────────────────────
final ayahBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.ayahs));
final bookmarkBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.bookmarks));
final favoriteBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.favorites));
final progressBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.progress));
final downloadBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.downloads));
final settingsBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.settings));
final azkarBoxProvider = Provider<Box<Map>>((ref) => Hive.box(BoxNames.azkar));

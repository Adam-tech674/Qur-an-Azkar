import 'package:flutter/foundation.dart' show kIsWeb;

/// App-wide constants for QuranFlow.
class AppConstants {
  AppConstants._();

  static const String appName = 'QuranFlow';
  static const String appVersion = '1.0.0';

  // ── Audio CDNs ────────────────────────────────────────────────────────────
  /// Everyayah.com – free CDN, suitable for mobile offline download.
  /// Pattern: {base}/{reciter_path}/{surah_3digit}{ayah_3digit}.mp3
  static const String everyayahBase = 'https://everyayah.com/data';

  /// cdn.islamic.network – CORS-enabled CDN, suitable for web streaming.
  /// Pattern: {base}/{cdnId}/{globalAyahNumber}.mp3
  static const String islamicNetworkBase =
      'https://cdn.islamic.network/quran/audio/128';

  /// Returns the best streaming URL for the current platform.
  /// On web, uses cdn.islamic.network (CORS-friendly).
  /// On mobile, uses everyayah.com.
  static String streamingUrl({
    required String everyayahPath,
    required String cdnId,
    required int surahNumber,
    required int ayahNumber,
  }) {
    if (kIsWeb) {
      final globalIdx = globalAyahIndex(surahNumber, ayahNumber);
      return '$islamicNetworkBase/$cdnId/$globalIdx.mp3';
    }
    return ayahUrl(
      reciterPath: everyayahPath,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
  }

  /// Everyayah.com URL (used for offline download on mobile).
  static String ayahUrl({
    required String reciterPath,
    required int surahNumber,
    required int ayahNumber,
  }) {
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return '$everyayahBase/$reciterPath/$s$a.mp3';
  }

  // ── Global ayah index ─────────────────────────────────────────────────────
  /// Cumulative ayah counts per surah (index 0 = before surah 1).
  /// Used to compute the 1-based global ayah index for cdn.islamic.network.
  static const List<int> _surahAyahCounts = [
    0, // placeholder so index 1 → surah 1
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, // 1-10
    123, 111, 43, 52, 99, 128, 111, 110, 98, 135,   // 11-20
    112, 78, 118, 64, 77, 227, 93, 88, 69, 60,      // 21-30
    34, 30, 73, 54, 45, 83, 182, 88, 75, 85,        // 31-40
    54, 53, 89, 59, 37, 35, 38, 29, 18, 45,         // 41-50
    60, 49, 62, 55, 78, 96, 29, 22, 24, 13,         // 51-60
    14, 11, 11, 18, 12, 12, 30, 52, 52, 44,         // 61-70
    28, 28, 20, 56, 40, 31, 50, 40, 46, 42,         // 71-80
    29, 19, 36, 25, 22, 17, 19, 26, 30, 20,         // 81-90
    15, 21, 11, 8, 8, 19, 5, 8, 8, 11,              // 91-100
    11, 8, 3, 9, 5, 4, 7, 3, 6, 3,                  // 101-110
    5, 4, 5, 6,                                      // 111-114
  ];

  /// Computes the 1-based global ayah index for cdn.islamic.network.
  /// e.g. surah=2, ayah=1 → 7 + 1 = 8
  static int globalAyahIndex(int surahNumber, int ayahNumber) {
    var offset = 0;
    for (var i = 1; i < surahNumber; i++) {
      offset += _surahAyahCounts[i];
    }
    return offset + ayahNumber;
  }

  // ── Playback ──────────────────────────────────────────────────────────────
  static const List<double> speedSteps = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
  static const double defaultSpeed = 1.0;
  static const List<int> sleepTimerMinutes = [5, 10, 15, 30, 45, 60];

  // ── Storage ───────────────────────────────────────────────────────────────
  static const String audioSubDir = 'audio';
  static const String noMediaFile = '.nomedia';

  // ── Pagination ────────────────────────────────────────────────────────────
  static const int surahPageSize = 30;
  static const int searchDebounceMs = 350;
}

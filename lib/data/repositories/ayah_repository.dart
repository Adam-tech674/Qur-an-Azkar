import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/di/providers.dart';
import '../models/ayah_model.dart';

final ayahRepositoryProvider = Provider<AyahRepository>((ref) {
  return AyahRepository(ref.watch(ayahBoxProvider));
});

class AyahRepository {
  AyahRepository(this._box);

  final Box<Map> _box;

  /// Returns all ayahs for a given surah, ordered by ayah number.
  List<AyahModel> getAyahsBySurah(int surahNumber) {
    final all = _box.values
        .where((m) => m['surah'] == surahNumber)
        .map((m) => AyahModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => a.ayahNumber.compareTo(b.ayahNumber));
    return all;
  }

  /// Returns a single ayah.
  AyahModel? getAyah(int surahNumber, int ayahNumber) {
    for (final m in _box.values) {
      if (m['surah'] == surahNumber && m['ayah'] == ayahNumber) {
        return AyahModel.fromJson(Map<String, dynamic>.from(m));
      }
    }
    return null;
  }

  /// Full-text search across Arabic and English fields.
  List<AyahModel> search(String query) {
    if (query.trim().isEmpty) return [];
    final q = query.trim().toLowerCase();
    return _box.values
        .where((m) =>
            (m['arabic'] as String).toLowerCase().contains(q) ||
            (m['english'] as String).toLowerCase().contains(q))
        .take(50)
        .map((m) => AyahModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  /// Returns a random ayah – for the daily verse card.
  AyahModel? getRandomAyah() {
    if (_box.isEmpty) return null;
    final keys = _box.keys.toList();
    final rng = Random(DateTime.now().day + DateTime.now().month * 31);
    final key = keys[rng.nextInt(keys.length)];
    final m = _box.get(key);
    if (m == null) return null;
    return AyahModel.fromJson(Map<String, dynamic>.from(m));
  }

  /// Seed all ayahs from a decoded JSON list.
  Future<void> seedFromJson(List<Map<String, dynamic>> data) async {
    for (final j in data) {
      final key = '${j['surah']}_${j['ayah']}';
      await _box.put(key, j);
    }
  }

  bool get isSeeded => _box.isNotEmpty;

  /// Watch surah ayahs (emits on box changes).
  Stream<List<AyahModel>> watchSurah(int surahNumber) {
    late final StreamController<List<AyahModel>> ctrl;
    late final StreamSubscription<BoxEvent> sub;
    ctrl = StreamController<List<AyahModel>>(
      onListen: () {
        ctrl.add(getAyahsBySurah(surahNumber));
        sub = _box.watch().listen(
              (_) => ctrl.add(getAyahsBySurah(surahNumber)),
            );
      },
      onCancel: () {
        sub.cancel();
        ctrl.close();
      },
    );
    return ctrl.stream;
  }
}

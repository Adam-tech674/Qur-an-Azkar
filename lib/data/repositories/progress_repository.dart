import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/di/providers.dart';
import '../models/user_progress_model.dart';

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(ref.watch(progressBoxProvider));
});

class ProgressRepository {
  ProgressRepository(this._box);

  final Box<Map> _box;

  UserProgressModel? get(int surah, String reciterId) {
    final key = '${surah}_$reciterId';
    final m = _box.get(key);
    if (m == null) return null;
    return UserProgressModel.fromJson(Map<String, dynamic>.from(m));
  }

  List<UserProgressModel> recents({int limit = 5}) {
    final all = _box.values
        .map((m) => UserProgressModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.lastPlayedAt.compareTo(a.lastPlayedAt));
    return all.take(limit).toList();
  }

  Future<void> save(UserProgressModel p) async {
    await _box.put(p.key, p.toJson());
  }

  Future<void> updateProgress({
    required int surahNumber,
    required String reciterId,
    required int lastAyahNumber,
    required int totalAyahs,
  }) async {
    final existing = get(surahNumber, reciterId);
    final p = existing ??
        UserProgressModel(
          surahNumber: surahNumber,
          reciterId: reciterId,
          lastAyahNumber: lastAyahNumber,
          lastPlayedAt: DateTime.now(),
        );

    p.lastAyahNumber = lastAyahNumber;
    p.lastPlayedAt = DateTime.now();
    p.completedAyahs = lastAyahNumber;
    p.completed = lastAyahNumber >= totalAyahs;

    await save(p);
  }
}

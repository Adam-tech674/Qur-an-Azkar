import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/di/providers.dart';
import '../models/download_model.dart';

final downloadRepositoryProvider = Provider<DownloadRepository>((ref) {
  return DownloadRepository(ref.watch(downloadBoxProvider));
});

class DownloadRepository {
  DownloadRepository(this._box);

  final Box<Map> _box;

  DownloadModel? find(int surah, int ayah, String reciterId) {
    final key = '${surah}_${ayah}_$reciterId';
    final m = _box.get(key);
    if (m == null) return null;
    return DownloadModel.fromJson(Map<String, dynamic>.from(m));
  }

  List<DownloadModel> getBySurah(int surah, String reciterId) {
    return _box.values
        .where((m) => m['surahNumber'] == surah && m['reciterId'] == reciterId)
        .map((m) => DownloadModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => a.ayahNumber.compareTo(b.ayahNumber));
  }

  List<DownloadModel> getAll() {
    return _box.values
        .map((m) => DownloadModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Stream<List<DownloadModel>> watchAll() {
    late final StreamController<List<DownloadModel>> ctrl;
    late final StreamSubscription<BoxEvent> sub;
    ctrl = StreamController<List<DownloadModel>>(
      onListen: () {
        ctrl.add(getAll());
        sub = _box.watch().listen((_) => ctrl.add(getAll()));
      },
      onCancel: () {
        sub.cancel();
        ctrl.close();
      },
    );
    return ctrl.stream;
  }

  Future<void> upsert(DownloadModel dl) async {
    await _box.put(dl.key, dl.toJson());
  }

  Future<void> delete(String key) async {
    await _box.delete(key);
  }

  bool isDownloaded(int surah, int ayah, String reciterId) {
    final dl = find(surah, ayah, reciterId);
    return dl != null && dl.progress >= 1.0;
  }

  int totalDownloadedBytes() {
    return getAll().fold(0, (sum, d) => sum + d.sizeBytes);
  }
}

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/reciter_data.dart';
import '../core/constants/surah_data.dart';
import '../data/models/download_model.dart';
import '../data/repositories/download_repository.dart';

final downloadServiceProvider = Provider<DownloadService>((ref) {
  return DownloadService(ref.watch(downloadRepositoryProvider));
});

class DownloadService {
  DownloadService(this._repo);

  final DownloadRepository _repo;
  final _dio = Dio();

  /// Map of "surah_ayah_reciter" → CancelToken for in-progress downloads.
  final Map<String, CancelToken> _active = {};

  Future<void> downloadAyah({
    required int surahNumber,
    required int ayahNumber,
    required String reciterId,
    required String reciterPath,
    void Function(double progress)? onProgress,
  }) async {
    final key = '${surahNumber}_${ayahNumber}_$reciterId';
    if (_active.containsKey(key)) return; // already in progress

    final url = AppConstants.ayahUrl(
      reciterPath: reciterPath,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );

    final dir = await _audioDir(reciterId);
    final filename =
        '${surahNumber.toString().padLeft(3, '0')}${ayahNumber.toString().padLeft(3, '0')}.mp3';
    final localPath = '${dir.path}/$filename';

    // Touch DB entry with progress 0
    final dl = DownloadModel(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      reciterId: reciterId,
      localPath: localPath,
      sizeBytes: 0,
      downloadedAt: DateTime.now(),
      progress: 0.0,
    );
    await _repo.upsert(dl);

    final token = CancelToken();
    _active[key] = token;

    try {
      await _dio.download(
        url,
        localPath,
        cancelToken: token,
        onReceiveProgress: (received, total) {
          final pct = total > 0 ? received / total : 0.0;
          onProgress?.call(pct);
          dl.progress = pct;
          dl.sizeBytes = received;
          _repo.upsert(dl);
        },
      );

      final file = File(localPath);
      dl.progress = 1.0;
      dl.sizeBytes = await file.length();
      dl.downloadedAt = DateTime.now();
      await _repo.upsert(dl);
    } catch (_) {
      // Clean up partial file on error/cancel.
      final f = File(localPath);
      if (await f.exists()) await f.delete();
      _repo.delete(key);
    } finally {
      _active.remove(key);
    }
  }

  Future<void> cancelDownload(int surah, int ayah, String reciterId) async {
    final key = '${surah}_${ayah}_$reciterId';
    _active[key]?.cancel();
  }

  Future<void> deleteDownload(int surah, int ayah, String reciterId) async {
    final dl = _repo.find(surah, ayah, reciterId);
    if (dl == null) return;
    final f = File(dl.localPath);
    if (await f.exists()) await f.delete();
    await _repo.delete(dl.key);
  }

  /// Downloads all ayahs of [surahNumber] using the reciter with [reciterId].
  /// Fires [onProgress] with (ayahIndex, total, pct) while running.
  Future<void> downloadSurah({
    required int surahNumber,
    required String reciterId,
    void Function(int ayah, int total, double pct)? onProgress,
  }) async {
    final reciter =
        ReciterData.findById(reciterId) ?? ReciterData.defaultReciter;
    final surah = SurahData.bySurahNumber(surahNumber);
    final total = surah.ayahCount;

    for (var i = 1; i <= total; i++) {
      await downloadAyah(
        surahNumber: surahNumber,
        ayahNumber: i,
        reciterId: reciterId,
        reciterPath: reciter.everyayahPath,
        onProgress: (pct) => onProgress?.call(i, total, pct),
      );
    }
  }

  /// Returns true when every ayah of a surah is fully downloaded.
  bool isSurahDownloaded(int surahNumber, String reciterId) {
    final surah = SurahData.bySurahNumber(surahNumber);
    for (var i = 1; i <= surah.ayahCount; i++) {
      if (!_repo.isDownloaded(surahNumber, i, reciterId)) return false;
    }
    return true;
  }

  Future<Directory> _audioDir(String reciterId) async {
    final base = await getApplicationDocumentsDirectory();
    final dir =
        Directory('${base.path}/${AppConstants.audioSubDir}/$reciterId');
    if (!await dir.exists()) await dir.create(recursive: true);
    // Place .nomedia to hide from gallery on Android.
    final nomedia = File('${dir.parent.path}/${AppConstants.noMediaFile}');
    if (!await nomedia.exists()) await nomedia.create();
    return dir;
  }
}

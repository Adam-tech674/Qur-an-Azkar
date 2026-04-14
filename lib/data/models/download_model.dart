/// Download tracking model.
class DownloadModel {
  DownloadModel({
    required this.surahNumber,
    required this.ayahNumber,
    required this.reciterId,
    required this.localPath,
    this.sizeBytes = 0,
    required this.downloadedAt,
    this.progress = 0.0,
  });

  final int surahNumber;
  final int ayahNumber;
  final String reciterId;
  final String localPath;
  int sizeBytes;
  DateTime downloadedAt;
  double progress;

  String get key => '${surahNumber}_${ayahNumber}_$reciterId';

  factory DownloadModel.fromJson(Map<String, dynamic> j) => DownloadModel(
        surahNumber: j['surahNumber'] as int,
        ayahNumber: j['ayahNumber'] as int,
        reciterId: j['reciterId'] as String,
        localPath: j['localPath'] as String,
        sizeBytes: (j['sizeBytes'] as int?) ?? 0,
        downloadedAt: DateTime.parse(j['downloadedAt'] as String),
        progress: (j['progress'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'reciterId': reciterId,
        'localPath': localPath,
        'sizeBytes': sizeBytes,
        'downloadedAt': downloadedAt.toIso8601String(),
        'progress': progress,
      };
}

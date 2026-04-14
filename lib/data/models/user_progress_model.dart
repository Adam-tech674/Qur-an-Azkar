/// User progress model.
class UserProgressModel {
  UserProgressModel({
    required this.surahNumber,
    required this.reciterId,
    required this.lastAyahNumber,
    required this.lastPlayedAt,
    this.completedAyahs = 0,
    this.completed = false,
  });

  final int surahNumber;
  final String reciterId;
  int lastAyahNumber;
  DateTime lastPlayedAt;
  int completedAyahs;
  bool completed;

  String get key => '${surahNumber}_$reciterId';

  factory UserProgressModel.fromJson(Map<String, dynamic> j) =>
      UserProgressModel(
        surahNumber: j['surahNumber'] as int,
        reciterId: j['reciterId'] as String,
        lastAyahNumber: j['lastAyahNumber'] as int,
        lastPlayedAt: DateTime.parse(j['lastPlayedAt'] as String),
        completedAyahs: (j['completedAyahs'] as int?) ?? 0,
        completed: (j['completed'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'reciterId': reciterId,
        'lastAyahNumber': lastAyahNumber,
        'lastPlayedAt': lastPlayedAt.toIso8601String(),
        'completedAyahs': completedAyahs,
        'completed': completed,
      };
}

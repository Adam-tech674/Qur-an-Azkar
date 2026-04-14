/// Favorite model.
class FavoriteModel {
  FavoriteModel({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.createdAt,
  });

  final String id;
  final int surahNumber;
  final int ayahNumber;
  final DateTime createdAt;

  factory FavoriteModel.fromJson(Map<String, dynamic> j) => FavoriteModel(
        id: j['id'] as String,
        surahNumber: j['surahNumber'] as int,
        ayahNumber: j['ayahNumber'] as int,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'createdAt': createdAt.toIso8601String(),
      };
}

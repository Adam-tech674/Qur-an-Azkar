/// Bookmark model.
class BookmarkModel {
  BookmarkModel({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    this.note = '',
    required this.createdAt,
  });

  final String id;
  final int surahNumber;
  final int ayahNumber;
  String note;
  final DateTime createdAt;

  factory BookmarkModel.fromJson(Map<String, dynamic> j) => BookmarkModel(
        id: j['id'] as String,
        surahNumber: j['surahNumber'] as int,
        ayahNumber: j['ayahNumber'] as int,
        note: (j['note'] as String?) ?? '',
        createdAt: DateTime.parse(j['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };
}

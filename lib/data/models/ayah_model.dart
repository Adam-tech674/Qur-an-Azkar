/// Hive-backed ayah model.
class AyahModel {
  AyahModel({
    required this.surahNumber,
    required this.ayahNumber,
    required this.globalIndex,
    required this.arabicText,
    required this.englishText,
    required this.juz,
    required this.hizb,
    required this.page,
    this.hasSajda = false,
  });

  final int surahNumber;
  final int ayahNumber;
  final int globalIndex;
  final String arabicText;
  final String englishText;
  final int juz;
  final int hizb;
  final int page;
  final bool hasSajda;

  factory AyahModel.fromJson(Map<String, dynamic> j) => AyahModel(
        surahNumber: j['surah'] as int,
        ayahNumber: j['ayah'] as int,
        globalIndex: j['global'] as int,
        arabicText: j['arabic'] as String,
        englishText: j['english'] as String,
        juz: j['juz'] as int,
        hizb: j['hizb'] as int,
        page: j['page'] as int,
        hasSajda: (j['sajda'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'surah': surahNumber,
        'ayah': ayahNumber,
        'global': globalIndex,
        'arabic': arabicText,
        'english': englishText,
        'juz': juz,
        'hizb': hizb,
        'page': page,
        'sajda': hasSajda,
      };
}

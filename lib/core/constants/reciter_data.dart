import '../utils/extensions.dart';

/// Represents a Qur'an reciter.
class ReciterInfo {
  const ReciterInfo({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.style,
    required this.everyayahPath,
    required this.cdnId, // cdn.islamic.network identifier
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String style; // e.g., Murattal, Mujawwad
  final String everyayahPath; // for mobile offline download
  final String cdnId;         // for streaming via cdn.islamic.network (web/CORS)
}

/// Curated list of 4 free reciters.
class ReciterData {
  ReciterData._();

  static const List<ReciterInfo> all = [
    ReciterInfo(
      id: 'mishary',
      nameEn: 'Mishary Rashid Alafasy',
      nameAr: 'مشاري راشد العفاسي',
      style: 'Murattal',
      everyayahPath: 'Alafasy_128kbps',
      cdnId: 'ar.alafasy',
    ),
    ReciterInfo(
      id: 'sudais',
      nameEn: 'Abdul Rahman Al-Sudais',
      nameAr: 'عبد الرحمن السديس',
      style: 'Murattal',
      everyayahPath: 'Abdurrahmaan_As-Sudais_192kbps',
      cdnId: 'ar.abdurrahmaansudais',
    ),
    ReciterInfo(
      id: 'husary',
      nameEn: 'Mahmoud Khalil Al-Husary',
      nameAr: 'محمود خليل الحصري',
      style: 'Murattal',
      everyayahPath: 'Husary_128kbps',
      cdnId: 'ar.husary',
    ),
    ReciterInfo(
      id: 'minshawi',
      nameEn: 'Mohamed Siddiq Al-Minshawi',
      nameAr: 'محمد صديق المنشاوي',
      style: 'Mujawwad',
      everyayahPath: 'Minshawy_Murattal_128kbps',
      cdnId: 'ar.minshawi',
    ),
  ];

  static ReciterInfo get defaultReciter => all.first;

  static ReciterInfo? findById(String id) =>
      all.firstWhereOrNull((r) => r.id == id);
}

import 'package:equatable/equatable.dart';

class AyahEntity extends Equatable {
  const AyahEntity({
    required this.surahNumber,
    required this.ayahNumber,
    required this.globalIndex,
    required this.arabicText,
    required this.englishText,
    required this.juz,
    required this.page,
    required this.hasSajda,
  });

  final int surahNumber;
  final int ayahNumber;
  final int globalIndex;
  final String arabicText;
  final String englishText;
  final int juz;
  final int page;
  final bool hasSajda;

  @override
  List<Object?> get props => [surahNumber, ayahNumber];
}

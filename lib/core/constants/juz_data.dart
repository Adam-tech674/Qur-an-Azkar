class JuzMeta {
  const JuzMeta({
    required this.number,
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    required this.surahNumbers,
  });

  final int number;
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;
  final List<int> surahNumbers;
}

class JuzData {
  JuzData._();

  static const List<JuzMeta> all = [
    JuzMeta(number: 1, startSurah: 1, startAyah: 1, endSurah: 2, endAyah: 141, surahNumbers: [1, 2]),
    JuzMeta(number: 2, startSurah: 2, startAyah: 142, endSurah: 2, endAyah: 252, surahNumbers: [2]),
    JuzMeta(number: 3, startSurah: 2, startAyah: 253, endSurah: 3, endAyah: 92, surahNumbers: [2, 3]),
    JuzMeta(number: 4, startSurah: 3, startAyah: 93, endSurah: 4, endAyah: 23, surahNumbers: [3, 4]),
    JuzMeta(number: 5, startSurah: 4, startAyah: 24, endSurah: 4, endAyah: 147, surahNumbers: [4]),
    JuzMeta(number: 6, startSurah: 4, startAyah: 148, endSurah: 5, endAyah: 81, surahNumbers: [4, 5]),
    JuzMeta(number: 7, startSurah: 5, startAyah: 82, endSurah: 6, endAyah: 110, surahNumbers: [5, 6]),
    JuzMeta(number: 8, startSurah: 6, startAyah: 111, endSurah: 7, endAyah: 87, surahNumbers: [6, 7]),
    JuzMeta(number: 9, startSurah: 7, startAyah: 88, endSurah: 8, endAyah: 40, surahNumbers: [7, 8]),
    JuzMeta(number: 10, startSurah: 8, startAyah: 41, endSurah: 9, endAyah: 92, surahNumbers: [8, 9]),
    JuzMeta(number: 11, startSurah: 9, startAyah: 93, endSurah: 11, endAyah: 5, surahNumbers: [9, 10, 11]),
    JuzMeta(number: 12, startSurah: 11, startAyah: 6, endSurah: 12, endAyah: 52, surahNumbers: [11, 12]),
    JuzMeta(number: 13, startSurah: 12, startAyah: 53, endSurah: 14, endAyah: 52, surahNumbers: [12, 13, 14]),
    JuzMeta(number: 14, startSurah: 15, startAyah: 1, endSurah: 16, endAyah: 128, surahNumbers: [15, 16]),
    JuzMeta(number: 15, startSurah: 17, startAyah: 1, endSurah: 18, endAyah: 74, surahNumbers: [17, 18]),
    JuzMeta(number: 16, startSurah: 18, startAyah: 75, endSurah: 20, endAyah: 135, surahNumbers: [18, 19, 20]),
    JuzMeta(number: 17, startSurah: 21, startAyah: 1, endSurah: 22, endAyah: 78, surahNumbers: [21, 22]),
    JuzMeta(number: 18, startSurah: 23, startAyah: 1, endSurah: 25, endAyah: 20, surahNumbers: [23, 24, 25]),
    JuzMeta(number: 19, startSurah: 25, startAyah: 21, endSurah: 27, endAyah: 55, surahNumbers: [25, 26, 27]),
    JuzMeta(number: 20, startSurah: 27, startAyah: 56, endSurah: 29, endAyah: 45, surahNumbers: [27, 28, 29]),
    JuzMeta(number: 21, startSurah: 29, startAyah: 46, endSurah: 33, endAyah: 30, surahNumbers: [29, 30, 31, 32, 33]),
    JuzMeta(number: 22, startSurah: 33, startAyah: 31, endSurah: 36, endAyah: 27, surahNumbers: [33, 34, 35, 36]),
    JuzMeta(number: 23, startSurah: 36, startAyah: 28, endSurah: 39, endAyah: 31, surahNumbers: [36, 37, 38, 39]),
    JuzMeta(number: 24, startSurah: 39, startAyah: 32, endSurah: 41, endAyah: 46, surahNumbers: [39, 40, 41]),
    JuzMeta(number: 25, startSurah: 41, startAyah: 47, endSurah: 45, endAyah: 37, surahNumbers: [41, 42, 43, 44, 45]),
    JuzMeta(number: 26, startSurah: 46, startAyah: 1, endSurah: 51, endAyah: 30, surahNumbers: [46, 47, 48, 49, 50, 51]),
    JuzMeta(number: 27, startSurah: 51, startAyah: 31, endSurah: 57, endAyah: 29, surahNumbers: [51, 52, 53, 54, 55, 56, 57]),
    JuzMeta(number: 28, startSurah: 58, startAyah: 1, endSurah: 66, endAyah: 12, surahNumbers: [58, 59, 60, 61, 62, 63, 64, 65, 66]),
    JuzMeta(number: 29, startSurah: 67, startAyah: 1, endSurah: 77, endAyah: 50, surahNumbers: [67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77]),
    JuzMeta(number: 30, startSurah: 78, startAyah: 1, endSurah: 114, endAyah: 6, surahNumbers: [78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114]),
  ];

  static JuzMeta byNumber(int n) => all[n - 1];
}

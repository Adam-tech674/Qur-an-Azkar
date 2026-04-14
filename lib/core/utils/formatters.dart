import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String byteSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static String relativeDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return DateFormat('d MMM yyyy').format(dt);
  }

  static String surahIndex(int n) => n.toString().padLeft(3, '0');

  /// e.g.  "Al-Fatiha • Ayah 3"
  static String ayahLabel(String surahName, int ayahNumber) =>
      '$surahName \u2022 Ayah $ayahNumber';
}

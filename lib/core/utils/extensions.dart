import 'package:flutter/material.dart';

// ── Iterable ─────────────────────────────────────────────────────────────────
extension IterableX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}

// ── Duration ─────────────────────────────────────────────────────────────────
extension DurationX on Duration {
  String toMMSS() {
    final m = inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String toHHMMSS() {
    final h = inHours.toString().padLeft(2, '0');
    final m = inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = inSeconds.remainder(60).toString().padLeft(2, '0');
    return inHours > 0 ? '$h:$m:$s' : '$m:$s';
  }
}

// ── int ───────────────────────────────────────────────────────────────────────
extension IntX on int {
  String toArabicNumeral() {
    const western = '0123456789';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    return toString()
        .split('')
        .map((c) => arabic[western.indexOf(c)])
        .join();
  }
}

// ── String ────────────────────────────────────────────────────────────────────
extension StringX on String {
  String get capitalised =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  bool get isArabic =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(this);
}

// ── BuildContext ──────────────────────────────────────────────────────────────
extension ContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  MediaQueryData get mq => MediaQuery.of(this);
  double get screenWidth => mq.size.width;
  double get screenHeight => mq.size.height;
  bool get isDark => theme.brightness == Brightness.dark;
}

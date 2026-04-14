import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';

class JuzCarousel extends StatelessWidget {
  const JuzCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 30,
        itemBuilder: (context, index) {
          final juz = index + 1;
          final surahs = SurahData.byJuz(juz);
          return _JuzChip(
            juz: juz,
            firstSurah: surahs.isNotEmpty ? surahs.first.nameEn : '',
          );
        },
      ),
    );
  }
}

class _JuzChip extends StatelessWidget {
  const _JuzChip({required this.juz, required this.firstSurah});
  final int juz;
  final String firstSurah;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: () => context.go(AppRoutes.juz, extra: juz),
      child: Container(
        width: 90,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.primaryContainer,
              colors.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Juz',
              style: TextStyle(
                fontSize: 11,
                color: colors.onPrimaryContainer.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$juz',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: colors.onPrimaryContainer,
              ),
            ),
            Text(
              firstSurah,
              style: TextStyle(
                fontSize: 10,
                color: colors.onPrimaryContainer.withValues(alpha: 0.65),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

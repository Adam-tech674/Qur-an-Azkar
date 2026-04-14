import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/repositories/ayah_repository.dart';
import '../../../data/models/ayah_model.dart';

class DailyVerseCard extends ConsumerWidget {
  const DailyVerseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayah = ref.watch(_dailyVerseProvider);

    if (ayah == null) return const SizedBox.shrink();
    final surah = SurahData.bySurahNumber(ayah.surahNumber);
    return _VerseCard(ayah: ayah, surahName: surah.nameEn);
  }
}

final _dailyVerseProvider = Provider<AyahModel?>((ref) {
  final repo = ref.watch(ayahRepositoryProvider);
  return repo.getRandomAyah();
});

class _VerseCard extends StatelessWidget {
  const _VerseCard({required this.ayah, required this.surahName});
  final AyahModel ayah;
  final String surahName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.ayahViewPath(ayah.surahNumber, startAyah: ayah.ayahNumber),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Arabic text
            Text(
              ayah.arabicText,
              style: TextStyle(
                fontFamily: 'ScheherazadeNew',
                fontSize: 26,
                height: 2.0,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            // Divider
            Divider(color: colors.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 8),
            // English text
            Text(
              ayah.englishText,
              style: context.text.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.6,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            // Reference
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$surahName : ${ayah.ayahNumber}',
                    style: context.text.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

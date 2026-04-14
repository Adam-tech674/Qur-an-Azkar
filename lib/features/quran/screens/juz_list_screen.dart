import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/constants/juz_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';

class JuzListScreen extends StatelessWidget {
  const JuzListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.medium(title: Text('Juz')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
              ),
              itemCount: 30,
              itemBuilder: (ctx, i) => _JuzCard(juz: i + 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _JuzCard extends ConsumerWidget {
  const _JuzCard({required this.juz});
  final int juz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final meta = JuzData.byNumber(juz);
    final firstSurah = SurahData.bySurahNumber(meta.startSurah);
    final surahCount = meta.surahNumbers.length;

    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.ayahViewPath(meta.startSurah, startAyah: meta.startAyah),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.primaryContainer,
              colors.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Juz',
                  style: TextStyle(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$juz',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  firstSurah.nameEn,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$surahCount Surah${surahCount != 1 ? 's' : ''}',
                  style: TextStyle(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.6),
                    fontSize: 11,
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

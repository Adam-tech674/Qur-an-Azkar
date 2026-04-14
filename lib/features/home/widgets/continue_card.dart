import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/models/user_progress_model.dart';
import '../../../services/audio_service.dart';

class ContinueCard extends ConsumerWidget {
  const ContinueCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioStateProvider);

    // If something is actively loaded in the player, show that.
    final active = audioState.valueOrNull;
    if (active != null && active.hasActiveSession) {
      final surah = SurahData.bySurahNumber(active.surahNumber);
      return _ContinueCardShell(
        surahName: surah.nameEn,
        surahNameAr: surah.nameAr,
        ayahNumber: active.ayahNumber,
        isPlaying: active.isPlaying,
        onTap: () => context.push(AppRoutes.player),
        onPlay: () =>
            ref.read(audioPlayerServiceProvider).playPause(),
      );
    }

    // Otherwise show most recent from DB
    final recents = ref.watch(_recentsProvider);
    if (recents.isEmpty) return const _EmptyContinueCard();

    final recent = recents.first;
    final surah = SurahData.bySurahNumber(recent.surahNumber);
    return _ContinueCardShell(
      surahName: surah.nameEn,
      surahNameAr: surah.nameAr,
      ayahNumber: recent.lastAyahNumber,
      isPlaying: false,
      onTap: () => context.push(
        AppRoutes.ayahViewPath(recent.surahNumber,
            startAyah: recent.lastAyahNumber),
      ),
      onPlay: () => ref.read(audioPlayerServiceProvider).playSurah(
            surahNumber: recent.surahNumber,
            reciterId: recent.reciterId,
            startAyah: recent.lastAyahNumber,
          ),
    );
  }
}

final _recentsProvider = Provider<List<UserProgressModel>>((ref) {
  return ref.watch(progressRepositoryProvider).recents();
});

class _ContinueCardShell extends StatelessWidget {
  const _ContinueCardShell({
    required this.surahName,
    required this.surahNameAr,
    required this.ayahNumber,
    required this.isPlaying,
    required this.onTap,
    required this.onPlay,
  });

  final String surahName;
  final String surahNameAr;
  final int ayahNumber;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.primary,
              colors.primary.withValues(alpha: 0.7),
              colors.secondary.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue Listening',
                    style: TextStyle(
                      color: colors.onPrimary.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    surahName,
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    surahNameAr,
                    style: TextStyle(
                      fontFamily: 'ScheherazadeNew',
                      color: colors.onPrimary.withValues(alpha: 0.9),
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ayah $ayahNumber',
                    style: TextStyle(
                      color: colors.onPrimary.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colors.onPrimary.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: colors.onPrimary,
                  size: 28,
                ),
                onPressed: onPlay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyContinueCard extends StatelessWidget {
  const _EmptyContinueCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.secondary.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Start Your Journey',
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 4),
                Text('Tap Quran to begin',
                    style: TextStyle(
                      color: colors.onPrimary.withValues(alpha: 0.75),
                      fontSize: 13,
                    )),
              ],
            ),
          ),
          Icon(Icons.menu_book_rounded, color: colors.onPrimary, size: 36),
        ],
      ),
    );
  }
}

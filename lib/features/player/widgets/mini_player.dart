import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../services/audio_service.dart';
import '../../../domain/entities/audio_state_entity.dart';

/// Persistent mini-player shown above the bottom navigation bar.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioAsync = ref.watch(audioStateProvider);
    final state = audioAsync.valueOrNull;

    // Hidden when nothing loaded
    if (state == null || !state.hasActiveSession) return const SizedBox.shrink();

    final surah = SurahData.bySurahNumber(state.surahNumber);
    final colors = context.colors;

    return GestureDetector(
      onTap: () => context.push(AppRoutes.player),
      child: Container(
        height: 68,
        margin: const EdgeInsets.fromLTRB(8, 0, 8, 4),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              // Surah art
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${state.surahNumber}',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Labels
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.nameEn,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Ayah ${state.ayahNumber} of ${surah.ayahCount}',
                      style: context.text.labelSmall,
                    ),
                    if (state.isOffline)
                      Row(
                        children: [
                          Icon(Icons.cloud_off_rounded,
                              size: 10, color: colors.primary),
                          const SizedBox(width: 4),
                          Text(
                            'Playing offline',
                            style: context.text.labelSmall?.copyWith(
                              color: colors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              // Controls
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded),
                onPressed: () =>
                    ref.read(audioPlayerServiceProvider).previous(),
              ),
              _PlayPauseButton(state: state),
              IconButton(
                icon: const Icon(Icons.skip_next_rounded),
                onPressed: () => ref.read(audioPlayerServiceProvider).next(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayPauseButton extends ConsumerWidget {
  const _PlayPauseButton({required this.state});
  final AudioStateEntity state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: state.isLoading
          ? Padding(
              padding: const EdgeInsets.all(10),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.primary,
              ),
            )
          : IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                state.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: colors.onPrimaryContainer,
                size: 22,
              ),
              onPressed: () =>
                  ref.read(audioPlayerServiceProvider).playPause(),
            ),
    );
  }
}

import 'dart:async' show unawaited;
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/reciter_data.dart';
import '../../../core/constants/surah_data.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/entities/audio_state_entity.dart';
import '../../../services/audio_service.dart';
import '../../../services/download_service.dart';

// ── Download progress state ────────────────────────────────────────────────────
final _playerDownloadProgressProvider = StateProvider<double?>((ref) => null);

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioAsync = ref.watch(audioStateProvider);
    final state = audioAsync.valueOrNull ?? AudioStateEntity.empty;

    if (!state.hasActiveSession) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing playing')),
      );
    }

    final surah = SurahData.bySurahNumber(state.surahNumber);
    final colors = context.colors;
    final reciter = ReciterData.findById(state.reciterId);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header bar ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 28),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Now Playing',
                          style: context.text.labelSmall,
                        ),
                        Text(
                          surah.nameEn,
                          style: context.text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: () => _showOptions(context, ref, state),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Arabic art ───────────────────────────────────────────────
            Expanded(
              flex: 3,
              child: Center(
                child: Hero(
                  tag: 'surah_art_${state.surahNumber}',
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.primary, colors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.35),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          surah.nameAr,
                          style: const TextStyle(
                            fontFamily: 'ScheherazadeNew',
                            fontSize: 36,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          surah.nameEn,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .shimmer(
                      duration: 3.seconds,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Ayah indicator + download ─────────────────────────────────
            Text(
              'Ayah ${state.ayahNumber} of ${surah.ayahCount}',
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  reciter?.nameEn ?? state.reciterId,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (state.isOffline) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cloud_off_rounded,
                            size: 10, color: colors.onPrimaryContainer),
                        const SizedBox(width: 4),
                        Text(
                          'OFFLINE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: colors.onPrimaryContainer,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Download button (hidden on web — no file system)
                if (!kIsWeb) ...[
                  const SizedBox(width: 8),
                  _PlayerDownloadButton(state: state),
                ],
              ],
            ),

            const SizedBox(height: 20),

            // ── Waveform animation ──────────────────────────────────────
            if (state.isPlaying) _WaveForm(color: colors.primary),
            if (!state.isPlaying) const SizedBox(height: 24),

            const SizedBox(height: 20),

            // ── Progress slider ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Slider(
                    value: state.duration.inMilliseconds > 0
                        ? (state.position.inMilliseconds /
                                state.duration.inMilliseconds)
                            .clamp(0.0, 1.0)
                        : 0.0,
                    onChanged: (v) {
                      final ms =
                          (v * state.duration.inMilliseconds).round();
                      ref
                          .read(audioPlayerServiceProvider)
                          .seekTo(Duration(milliseconds: ms));
                    },
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(state.position.toMMSS(),
                            style: context.text.labelSmall),
                        Text(state.duration.toMMSS(),
                            style: context.text.labelSmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Main controls ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Repeat
                  IconButton(
                    icon: Icon(_repeatIcon(state.repeatMode)),
                    color: state.repeatMode != QfRepeatMode.none
                        ? colors.primary
                        : colors.onSurfaceVariant,
                    onPressed: () =>
                        ref.read(audioPlayerServiceProvider).cycleRepeat(),
                  ),
                  // Previous
                  IconButton(
                    iconSize: 36,
                    icon: const Icon(Icons.skip_previous_rounded),
                    onPressed: () =>
                        ref.read(audioPlayerServiceProvider).previous(),
                  ),
                  // Play/Pause main
                  _BigPlayButton(state: state),
                  // Next
                  IconButton(
                    iconSize: 36,
                    icon: const Icon(Icons.skip_next_rounded),
                    onPressed: () =>
                        ref.read(audioPlayerServiceProvider).next(),
                  ),
                  // Speed
                  _SpeedButton(speed: state.speed),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Sleep timer indicator ───────────────────────────────────
            if (state.sleepTimerRemaining != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bedtime_outlined,
                        size: 14,
                        color: colors.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      state.sleepTimerRemaining!.toMMSS(),
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  IconData _repeatIcon(QfRepeatMode mode) {
    return switch (mode) {
      QfRepeatMode.none => Icons.repeat_rounded,
      QfRepeatMode.one => Icons.repeat_one_rounded,
      QfRepeatMode.all => Icons.repeat_rounded,
    };
  }

  void _showOptions(
      BuildContext context, WidgetRef ref, AudioStateEntity state) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PlayerOptionsSheet(state: state),
    );
  }
}

// ── Player download button ─────────────────────────────────────────────────────
class _PlayerDownloadButton extends ConsumerWidget {
  const _PlayerDownloadButton({required this.state});
  final AudioStateEntity state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final progress = ref.watch(_playerDownloadProgressProvider);
    final isDownloading = progress != null;

    final svc = ref.read(downloadServiceProvider);
    final alreadyDone =
        svc.isSurahDownloaded(state.surahNumber, state.reciterId);

    if (isDownloading) {
      return SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          value: progress,
          strokeWidth: 2,
          color: colors.primary,
        ),
      );
    }

    return GestureDetector(
      onTap: alreadyDone
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Already downloaded.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          : () => _startDownload(context, ref),
      child: Icon(
        alreadyDone
            ? Icons.download_done_rounded
            : Icons.download_for_offline_outlined,
        size: 18,
        color: alreadyDone ? colors.primary : colors.onSurfaceVariant,
      ),
    );
  }

  Future<void> _startDownload(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsRepositoryProvider).getSettings();
    final reciterId = settings.reciterId;
    final svc = ref.read(downloadServiceProvider);
    final surah = SurahData.bySurahNumber(state.surahNumber);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Downloading ${surah.nameEn} (${surah.ayahCount} ayahs)…'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );

    unawaited(
      svc
          .downloadSurah(
        surahNumber: state.surahNumber,
        reciterId: reciterId,
        onProgress: (ayah, total, pct) {
          final overall = ((ayah - 1) + pct) / total;
          ref.read(_playerDownloadProgressProvider.notifier).state =
              overall;
        },
      )
          .then((_) {
        ref.read(_playerDownloadProgressProvider.notifier).state = null;
      }),
    );
  }
}

// ── Big play button ────────────────────────────────────────────────────────────
class _BigPlayButton extends ConsumerWidget {
  const _BigPlayButton({required this.state});
  final AudioStateEntity state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return GestureDetector(
      onTap: () => ref.read(audioPlayerServiceProvider).playPause(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.primary, colors.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: state.isLoading
            ? SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.onPrimary,
                ),
              )
            : Icon(
                state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: colors.onPrimary,
                size: 36,
              ),
      ),
    );
  }
}

// ── Speed button ──────────────────────────────────────────────────────────────
class _SpeedButton extends ConsumerWidget {
  const _SpeedButton({required this.speed});
  final double speed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return GestureDetector(
      onTap: () {
        const steps = AppConstants.speedSteps;
        final idx = steps.indexOf(speed);
        final next = steps[(idx + 1) % steps.length];
        ref.read(audioPlayerServiceProvider).setSpeed(next);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: speed != 1.0
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${speed}x',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: speed != 1.0
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ── Waveform animation ────────────────────────────────────────────────────────
class _WaveForm extends StatefulWidget {
  const _WaveForm({required this.color});
  final Color color;

  @override
  State<_WaveForm> createState() => _WaveFormState();
}

class _WaveFormState extends State<_WaveForm>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(20, (i) {
              final phase = (i / 20 * 2 * pi) + (_ctrl.value * 2 * pi);
              final h = (sin(phase) * 0.5 + 0.5) * 22 + 2;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 50),
                width: 3,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: widget.color
                      .withValues(alpha: 0.4 + (h / 24) * 0.6),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

// ── Options bottom sheet ──────────────────────────────────────────────────────
class _PlayerOptionsSheet extends ConsumerWidget {
  const _PlayerOptionsSheet({required this.state});
  final AudioStateEntity state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.bedtime_outlined),
            title: const Text('Sleep Timer'),
            onTap: () {
              Navigator.pop(context);
              _showSleepTimer(context, ref);
            },
          ),
          ListTile(
            leading: const Icon(Icons.cancel_outlined),
            title: const Text('Cancel Sleep Timer'),
            enabled: state.sleepTimerRemaining != null,
            onTap: () {
              ref.read(audioPlayerServiceProvider).cancelSleepTimer();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showSleepTimer(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sleep Timer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.sleepTimerMinutes
              .map(
                (m) => ListTile(
                  title: Text('$m minutes'),
                  onTap: () {
                    ref
                        .read(audioPlayerServiceProvider)
                        .startSleepTimer(m);
                    Navigator.pop(context);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

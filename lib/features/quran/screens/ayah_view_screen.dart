import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/ayah_model.dart';
import '../../../data/repositories/ayah_repository.dart';
import '../../../data/repositories/bookmark_repository.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../services/audio_service.dart';

// ── Providers ─────────────────────────────────────────────────────────────────
final _surahAyahsProvider =
    StreamProvider.family<List<AyahModel>, int>((ref, surahNumber) {
  return ref.watch(ayahRepositoryProvider).watchSurah(surahNumber);
});

final _settingsStreamProvider = StreamProvider((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

class AyahViewScreen extends ConsumerStatefulWidget {
  const AyahViewScreen({
    super.key,
    required this.surahId,
    this.startAyah,
  });

  final int surahId;
  final int? startAyah;

  @override
  ConsumerState<AyahViewScreen> createState() => _AyahViewScreenState();
}

class _AyahViewScreenState extends ConsumerState<AyahViewScreen> {
  late final ScrollController _scroll;
  bool _autoScrolled = false;

  /// GlobalKey per ayah number for Scrollable.ensureVisible
  final Map<int, GlobalKey> _ayahKeys = {};

  /// Estimated average card height (px) used as fallback for off-screen items
  static const double _estimatedCardHeight = 200.0;
  static const double _headerHeight = 180.0; // SliverAppBar + Bismillah

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // ── Scroll helpers ─────────────────────────────────────────────────────────

  /// Scroll so ayah number is visible after initial data load.
  void _autoScrollToAyah(int ayahNumber, int totalAyahs) {
    if (_autoScrolled || ayahNumber <= 1) return;
    _autoScrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final approxOffset =
          (ayahNumber - 1) / totalAyahs * _scroll.position.maxScrollExtent;
      _scroll.animateTo(
        approxOffset.clamp(0.0, _scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
      );
    });
  }

  /// Keep the highlighted ayah card in viewport as audio advances.
  void _scrollToAyah(int ayahNumber) {
    final key = _ayahKeys[ayahNumber];
    if (key?.currentContext != null) {
      // Widget is rendered → scroll to it precisely
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        alignment: 0.25, // position card at 25% from top
      );
    } else if (_scroll.hasClients && ayahNumber > 0) {
      // Widget not rendered yet → estimate target offset
      final target =
          _headerHeight + (ayahNumber - 1) * _estimatedCardHeight;
      _scroll.animateTo(
        target.clamp(0.0, _scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final surah = SurahData.bySurahNumber(widget.surahId);
    final ayahsAsync = ref.watch(_surahAyahsProvider(widget.surahId));
    final settingsAsync = ref.watch(_settingsStreamProvider);
    final audioAsync = ref.watch(audioStateProvider);
    final currentAyah = audioAsync.valueOrNull?.ayahNumber ?? 0;
    final isCurrentSurah =
        audioAsync.valueOrNull?.surahNumber == widget.surahId;

    final settings = settingsAsync.valueOrNull;
    final font = settings?.arabicFont ?? 'ScheherazadeNew';
    final scale = settings?.arabicFontScale ?? 1.0;
    final showTrans = settings?.showTranslation ?? true;

    // ── Live scroll: follow audio playback ──────────────────────────────────
    ref.listen(audioStateProvider, (prev, next) {
      final prevAyah = prev?.valueOrNull?.ayahNumber;
      final nextAyah = next.valueOrNull?.ayahNumber;
      final nextSurah = next.valueOrNull?.surahNumber;
      if (nextSurah == widget.surahId &&
          nextAyah != null &&
          nextAyah != prevAyah) {
        _scrollToAyah(nextAyah);
      }
    });

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          // ── App bar ────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(surah.nameEn,
                    style: context.text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  '${surah.ayahCount} Ayahs • Juz ${surah.juz}',
                  style: context.text.labelSmall,
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Text(
                  surah.nameAr,
                  style: const TextStyle(
                      fontFamily: 'ScheherazadeNew', fontSize: 20),
                ),
                onPressed: null,
              ),
              // Play entire surah
              IconButton(
                icon: Icon(
                  (isCurrentSurah &&
                          (audioAsync.valueOrNull?.isPlaying ?? false))
                      ? Icons.pause_circle_rounded
                      : Icons.play_circle_rounded,
                  size: 32,
                ),
                onPressed: () async {
                  final svc = ref.read(audioPlayerServiceProvider);
                  if (isCurrentSurah) {
                    await svc.playPause();
                  } else {
                    await svc.playSurah(
                      surahNumber: widget.surahId,
                      reciterId: settings?.reciterId ?? 'mishary',
                    );
                    if (context.mounted) {
                      context.push(AppRoutes.player);
                    }
                  }
                },
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ── Bismillah ──────────────────────────────────────────────────
          if (widget.surahId != 9 && widget.surahId != 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                child: Text(
                  'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                  style: AppTheme.arabicLarge(family: font),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),

          // ── Ayah list ──────────────────────────────────────────────────
          ayahsAsync.when(
            data: (ayahs) {
              if (ayahs.isNotEmpty && widget.startAyah != null) {
                _autoScrollToAyah(widget.startAyah!, ayahs.length);
              }
              return SliverList.builder(
                itemCount: ayahs.length,
                itemBuilder: (ctx, i) {
                  final ayah = ayahs[i];
                  final isHighlighted =
                      isCurrentSurah && currentAyah == ayah.ayahNumber;
                  final key = _ayahKeys.putIfAbsent(
                    ayah.ayahNumber,
                    () => GlobalKey(),
                  );
                  return _AyahCard(
                    key: key,
                    ayah: ayah,
                    surahId: widget.surahId,
                    font: font,
                    scale: scale,
                    showTranslation: showTrans,
                    isHighlighted: isHighlighted,
                    onTap: () => ref
                        .read(audioPlayerServiceProvider)
                        .seekToAyah(ayah.ayahNumber),
                  ).animate().fadeIn(
                        delay: Duration(milliseconds: i * 15),
                        duration: 200.ms,
                      );
                },
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error: $e')),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

// ── Ayah Card ─────────────────────────────────────────────────────────────────
class _AyahCard extends ConsumerWidget {
  const _AyahCard({
    super.key,
    required this.ayah,
    required this.surahId,
    required this.font,
    required this.scale,
    required this.showTranslation,
    required this.isHighlighted,
    required this.onTap,
  });

  final AyahModel ayah;
  final int surahId;
  final String font;
  final double scale;
  final bool showTranslation;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final bookmarkRepo = ref.watch(bookmarkRepositoryProvider);
    final favoriteRepo = ref.watch(favoriteRepositoryProvider);
    final bm = bookmarkRepo.isBookmarked(surahId, ayah.ayahNumber);
    final fav = favoriteRepo.isFavorite(surahId, ayah.ayahNumber);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isHighlighted
            ? colors.primaryContainer
            : colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: isHighlighted
            ? Border.all(color: colors.primary, width: 1.5)
            : Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ]
            : null,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header row (ayah number + actions) ──────────────────
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? colors.primary
                          : colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${ayah.ayahNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isHighlighted
                            ? colors.onPrimary
                            : colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Bookmark
                  IconButton(
                    icon: Icon(
                      bm
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                      color: bm ? colors.primary : colors.onSurfaceVariant,
                    ),
                    onPressed: () async {
                      final repo = ref.read(bookmarkRepositoryProvider);
                      if (bm) {
                        await repo.removeBookmark(surahId, ayah.ayahNumber);
                      } else {
                        await repo.addBookmark(surahId, ayah.ayahNumber);
                      }
                    },
                  ),
                  // Favorite
                  IconButton(
                    icon: Icon(
                      fav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: fav ? Colors.redAccent : colors.onSurfaceVariant,
                    ),
                    onPressed: () => ref
                        .read(favoriteRepositoryProvider)
                        .toggle(surahId, ayah.ayahNumber),
                  ),
                  // Share
                  IconButton(
                    icon: Icon(Icons.share_outlined,
                        size: 18, color: colors.onSurfaceVariant),
                    onPressed: () {
                      Share.share(
                        '${ayah.arabicText}\n\n${ayah.englishText}\n\n— Surah ${SurahData.bySurahNumber(surahId).nameEn}, Ayah ${ayah.ayahNumber}',
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Arabic text ──────────────────────────────────────────
              Text(
                ayah.arabicText,
                style: AppTheme.arabicBody(
                  family: font,
                  fontSize: 26 * scale,
                  color: colors.onSurface,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),

              // ── English translation ──────────────────────────────────
              if (showTranslation) ...[
                const SizedBox(height: 10),
                Divider(color: colors.outlineVariant.withValues(alpha: 0.4)),
                const SizedBox(height: 8),
                Text(
                  ayah.englishText,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

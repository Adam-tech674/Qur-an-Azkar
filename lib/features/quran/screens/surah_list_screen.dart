import 'dart:async' show Timer, unawaited;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/ayah_model.dart';
import '../../../data/models/user_progress_model.dart';
import '../../../data/repositories/ayah_repository.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../services/download_service.dart';

// ── Providers ─────────────────────────────────────────────────────────────────
final _searchQueryProvider = StateProvider<String>((ref) => '');

final _filteredSurahsProvider = Provider<List<SurahMeta>>((ref) {
  final q = ref.watch(_searchQueryProvider).toLowerCase().trim();
  if (q.isEmpty) return SurahData.all;
  return SurahData.all
      .where((s) =>
          s.nameEn.toLowerCase().contains(q) ||
          s.nameAr.contains(q) ||
          s.nameEnTrans.toLowerCase().contains(q) ||
          s.number.toString() == q)
      .toList();
});

// Ayah text search — debounced via a separate state notifier
final _ayahQueryProvider = StateProvider<String>((ref) => '');

final _ayahSearchResultsProvider = Provider<List<AyahModel>>((ref) {
  final q = ref.watch(_ayahQueryProvider).trim();
  if (q.length < 3) return [];
  return ref.watch(ayahRepositoryProvider).search(q);
});

// Track per-surah download progress: surahNumber → progress 0.0–1.0 (or null = not downloading)
final _downloadProgressProvider =
    StateProvider<Map<int, double?>>((ref) => {});

// ── Screen ────────────────────────────────────────────────────────────────────
class SurahListScreen extends ConsumerStatefulWidget {
  const SurahListScreen({super.key});

  @override
  ConsumerState<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends ConsumerState<SurahListScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _surahCtrl;
  late final TextEditingController _ayahCtrl;
  late final TabController _tabCtrl;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _surahCtrl = TextEditingController();
    _ayahCtrl = TextEditingController();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _surahCtrl.dispose();
    _ayahCtrl.dispose();
    _tabCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onAyahQueryChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(_ayahQueryProvider.notifier).state = v;
    });
  }

  @override
  Widget build(BuildContext context) {
    final surahs = ref.watch(_filteredSurahsProvider);
    final progressList = ref.watch(_allProgressProvider);
    final ayahResults = ref.watch(_ayahSearchResultsProvider);
    final ayahQuery = ref.watch(_ayahQueryProvider);

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            pinned: true,
            title: const Text('Quran'),
            bottom: TabBar(
              controller: _tabCtrl,
              tabs: const [
                Tab(text: 'Surahs'),
                Tab(text: 'Search Ayahs'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            // ── Tab 1: Surah list ────────────────────────────────────────
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _surahCtrl,
                      builder: (_, value, __) => SearchBar(
                        controller: _surahCtrl,
                        hintText: 'Search Surah…',
                        leading: const Icon(Icons.search_rounded),
                        trailing: [
                          if (value.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _surahCtrl.clear();
                                ref
                                    .read(_searchQueryProvider.notifier)
                                    .state = '';
                              },
                            ),
                        ],
                        onChanged: (v) =>
                            ref.read(_searchQueryProvider.notifier).state = v,
                      ),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: surahs.length,
                  itemBuilder: (ctx, i) {
                    final surah = surahs[i];
                    final progress = progressList
                        .where((p) => p.surahNumber == surah.number)
                        .firstOrNull;
                    return _SurahTile(surah: surah, progress: progress)
                        .animate()
                        .fadeIn(
                          delay: Duration(milliseconds: i * 20),
                          duration: 250.ms,
                        );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),

            // ── Tab 2: Ayah full-text search ─────────────────────────────
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _ayahCtrl,
                      builder: (_, value, __) => SearchBar(
                        controller: _ayahCtrl,
                        hintText: 'Search ayah text…',
                        leading: const Icon(Icons.manage_search_rounded),
                        trailing: [
                          if (value.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _ayahCtrl.clear();
                                ref
                                    .read(_ayahQueryProvider.notifier)
                                    .state = '';
                              },
                            ),
                        ],
                        onChanged: _onAyahQueryChanged,
                      ),
                    ),
                  ),
                ),
                if (ayahQuery.length < 3 && ayahQuery.isEmpty)
                  SliverFillRemaining(
                    child: _AyahSearchEmptyHint(),
                  )
                else if (ayahQuery.length < 3)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'Type at least 3 characters…',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else if (ayahResults.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 48,
                              color: context.colors.onSurfaceVariant
                                  .withValues(alpha: 0.4)),
                          const SizedBox(height: 12),
                          Text('No ayahs found',
                              style: context.text.titleSmall),
                          const SizedBox(height: 4),
                          Text(
                            'Try different keywords',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        '${ayahResults.length} results',
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: ayahResults.length,
                    itemBuilder: (ctx, i) {
                      final ayah = ayahResults[i];
                      return _AyahSearchTile(ayah: ayah, query: ayahQuery)
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: i * 30),
                            duration: 200.ms,
                          );
                    },
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final _allProgressProvider = Provider<List<UserProgressModel>>((ref) {
  return ref.watch(progressRepositoryProvider).recents(limit: 114);
});

// ── Ayah search hint ──────────────────────────────────────────────────────────
class _AyahSearchEmptyHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.manage_search_rounded,
                size: 56, color: colors.onSurfaceVariant.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              'Search the Quran',
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Search in English translation or Arabic text.\nMinimum 3 characters.',
              textAlign: TextAlign.center,
              style: context.text.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Ayah search result tile ───────────────────────────────────────────────────
class _AyahSearchTile extends StatelessWidget {
  const _AyahSearchTile({required this.ayah, required this.query});
  final AyahModel ayah;
  final String query;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final surah = SurahData.bySurahNumber(ayah.surahNumber);

    return InkWell(
      onTap: () => context.push(
        AppRoutes.ayahViewPath(ayah.surahNumber, startAyah: ayah.ayahNumber),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Reference chip ───────────────────────────────────────
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${surah.nameEn} : ${ayah.ayahNumber}',
                    style: context.text.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Juz ${surah.juz}',
                  style: context.text.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right_rounded,
                    size: 18, color: colors.onSurfaceVariant),
              ],
            ),
            const SizedBox(height: 8),
            // ── Arabic ──────────────────────────────────────────────
            Text(
              ayah.arabicText,
              style: TextStyle(
                fontFamily: 'ScheherazadeNew',
                fontSize: 20,
                height: 1.8,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            // ── English (highlighted) ───────────────────────────────
            _HighlightedText(
              text: ayah.englishText,
              query: query,
              style: context.text.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
              highlightColor: colors.primary.withValues(alpha: 0.2),
              highlightStyle: context.text.bodySmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
                height: 1.5,
                backgroundColor: colors.primary.withValues(alpha: 0.12),
              ),
            ),
            const SizedBox(height: 8),
            Divider(height: 0, color: colors.outlineVariant.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }
}

// ── Inline text highlighter ───────────────────────────────────────────────────
class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightColor,
    required this.highlightStyle,
  });

  final String text;
  final String query;
  final TextStyle? style;
  final Color highlightColor;
  final TextStyle? highlightStyle;

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style, maxLines: 3, overflow: TextOverflow.ellipsis);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start), style: style));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index), style: style));
      }
      spans.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: highlightStyle,
      ));
      start = index + query.length;
    }

    return Text.rich(
      TextSpan(children: spans),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }
}

// ── Surah tile ────────────────────────────────────────────────────────────────
class _SurahTile extends ConsumerWidget {
  const _SurahTile({required this.surah, this.progress});
  final SurahMeta surah;
  final UserProgressModel? progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final pct = progress == null
        ? 0.0
        : progress!.completedAyahs / surah.ayahCount;

    final dlProgress = ref.watch(_downloadProgressProvider)[surah.number];
    final isDownloading = dlProgress != null;

    return InkWell(
      onTap: () => context.push(AppRoutes.ayahViewPath(surah.number)),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Number badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Name + meta
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        surah.nameEn,
                        style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: surah.isMeccan
                              ? colors.tertiaryContainer
                              : colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          surah.isMeccan ? 'Meccan' : 'Medinan',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: surah.isMeccan
                                ? colors.onTertiaryContainer
                                : colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${surah.nameEnTrans} • ${surah.ayahCount} Ayahs',
                    style: context.text.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  // Listening progress bar
                  if (pct > 0) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 3,
                        backgroundColor: colors.surfaceContainerHighest,
                        valueColor:
                            AlwaysStoppedAnimation(colors.primary),
                      ),
                    ),
                  ],
                  // Download progress bar
                  if (isDownloading) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: dlProgress,
                              minHeight: 3,
                              backgroundColor: colors.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation(
                                  colors.secondary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(dlProgress * 100).toInt()}%',
                          style: context.text.labelSmall?.copyWith(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Arabic name + download icon
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  surah.nameAr,
                  style: const TextStyle(
                    fontFamily: 'ScheherazadeNew',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                if (!kIsWeb)
                  _DownloadButton(surah: surah),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Download button ───────────────────────────────────────────────────────────
class _DownloadButton extends ConsumerWidget {
  const _DownloadButton({required this.surah});
  final SurahMeta surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final dlMap = ref.watch(_downloadProgressProvider);
    final pct = dlMap[surah.number];
    final isDownloading = pct != null;

    if (isDownloading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          value: pct,
          strokeWidth: 2,
          color: colors.secondary,
        ),
      );
    }

    final alreadyDone = ref
        .read(downloadServiceProvider)
        .isSurahDownloaded(surah.number, ref.read(settingsRepositoryProvider).getSettings().reciterId);

    return GestureDetector(
      onTap: alreadyDone ? null : () => _startDownload(context, ref),
      child: Icon(
        alreadyDone
            ? Icons.download_done_rounded
            : Icons.download_for_offline_outlined,
        size: 20,
        color: alreadyDone ? colors.primary : colors.onSurfaceVariant,
      ),
    );
  }

  Future<void> _startDownload(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsRepositoryProvider).getSettings();
    final reciterId = settings.reciterId;
    final svc = ref.read(downloadServiceProvider);

    if (svc.isSurahDownloaded(surah.number, reciterId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${surah.nameEn} is already downloaded.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('Downloading ${surah.nameEn} (${surah.ayahCount} ayahs)…'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );

    unawaited(
      svc.downloadSurah(
        surahNumber: surah.number,
        reciterId: reciterId,
        onProgress: (ayah, total, pct) {
          final overall = ((ayah - 1) + pct) / total;
          ref.read(_downloadProgressProvider.notifier).update(
                (m) => {...m, surah.number: overall},
              );
        },
      ).then((_) {
        ref.read(_downloadProgressProvider.notifier).update(
              (m) => Map.from(m)..remove(surah.number),
            );
      }),
    );
  }
}

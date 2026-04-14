import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/surah_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/bookmark_model.dart';
import '../../../data/models/favorite_model.dart';
import '../../../data/repositories/bookmark_repository.dart';
import '../../../data/repositories/favorite_repository.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (ctx, _) => [
            const SliverAppBar(
              pinned: true,
              title: Text('Library'),
              bottom: TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.bookmarks_outlined), text: 'Bookmarks'),
                  Tab(icon: Icon(Icons.favorite_outline), text: 'Favorites'),
                ],
              ),
            ),
          ],
          body: const TabBarView(
            children: [
              _BookmarksTab(),
              _FavoritesTab(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bookmarks tab ─────────────────────────────────────────────────────────────
class _BookmarksTab extends ConsumerWidget {
  const _BookmarksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(_bookmarksStreamProvider);

    return bookmarksAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return const _EmptyState(
            icon: Icons.bookmarks_outlined,
            label: 'No bookmarks yet',
            sub: 'Tap the bookmark icon on any ayah to save it here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 100),
          itemCount: list.length,
          itemBuilder: (_, i) => _BookmarkTile(bm: list[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}

final _bookmarksStreamProvider = StreamProvider(
    (ref) => ref.watch(bookmarkRepositoryProvider).watchAll());

class _BookmarkTile extends ConsumerWidget {
  const _BookmarkTile({required this.bm});
  final BookmarkModel bm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final surah = SurahData.bySurahNumber(bm.surahNumber);

    return Dismissible(
      key: ValueKey(bm.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Colors.redAccent,
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) =>
          ref.read(bookmarkRepositoryProvider).deleteById(bm.id),
      child: ListTile(
        onTap: () => context.push(
          AppRoutes.ayahViewPath(bm.surahNumber, startAyah: bm.ayahNumber),
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(Icons.bookmark_rounded,
              color: colors.onPrimaryContainer, size: 20),
        ),
        title: Text(
          '${surah.nameEn} : ${bm.ayahNumber}',
          style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (bm.note.isNotEmpty)
              Text(bm.note,
                  style: context.text.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant)),
            Text(
              Formatters.relativeDate(bm.createdAt),
              style: context.text.labelSmall,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

// ── Favorites tab ─────────────────────────────────────────────────────────────
class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favsAsync = ref.watch(_favsStreamProvider);

    return favsAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return const _EmptyState(
            icon: Icons.favorite_outline,
            label: 'No favorites yet',
            sub: 'Heart an ayah to save it here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 100),
          itemCount: list.length,
          itemBuilder: (_, i) => _FavoriteTile(fav: list[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}

final _favsStreamProvider = StreamProvider(
    (ref) => ref.watch(favoriteRepositoryProvider).watchAll());

class _FavoriteTile extends ConsumerWidget {
  const _FavoriteTile({required this.fav});
  final FavoriteModel fav;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surah = SurahData.bySurahNumber(fav.surahNumber);

    return Dismissible(
      key: ValueKey(fav.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Colors.redAccent,
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) =>
          ref.read(favoriteRepositoryProvider).deleteById(fav.id),
      child: ListTile(
        onTap: () => context.push(
          AppRoutes.ayahViewPath(fav.surahNumber, startAyah: fav.ayahNumber),
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.favorite_rounded,
              color: Colors.redAccent, size: 20),
        ),
        title: Text(
          '${surah.nameEn} : ${fav.ayahNumber}',
          style:
              context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          Formatters.relativeDate(fav.createdAt),
          style: context.text.labelSmall,
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.icon, required this.label, required this.sub});
  final IconData icon;
  final String label;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: colors.onSurfaceVariant.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(label,
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(sub,
                textAlign: TextAlign.center,
                style: context.text.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/extensions.dart';
import '../../../data/repositories/download_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/download_model.dart';
import '../../../services/download_service.dart';

class DownloadManagerScreen extends ConsumerWidget {
  const DownloadManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsAsync = ref.watch(_downloadsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Download Manager')),
      body: downloadsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.download_outlined,
                      size: 64,
                      color: context.colors.onSurfaceVariant.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('No downloads yet',
                      style: context.text.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Downloaded audio files will appear here.',
                    style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Group by surah
          final bySurah = <int, List<DownloadModel>>{};
          for (final dl in list) {
            bySurah.putIfAbsent(dl.surahNumber, () => []).add(dl);
          }
          final surahKeys = bySurah.keys.toList()..sort();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: surahKeys.length,
            itemBuilder: (_, i) {
              final surahNum = surahKeys[i];
              final items = bySurah[surahNum]!;
              final totalBytes = items.fold(0, (s, d) => s + d.sizeBytes);
              return _SurahDownloadGroup(
                surahNumber: surahNum,
                downloads: items,
                totalBytes: totalBytes,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}

final _downloadsStreamProvider = StreamProvider(
    (ref) => ref.watch(downloadRepositoryProvider).watchAll());

class _SurahDownloadGroup extends ConsumerWidget {
  const _SurahDownloadGroup({
    required this.surahNumber,
    required this.downloads,
    required this.totalBytes,
  });

  final int surahNumber;
  final List<DownloadModel> downloads;
  final int totalBytes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final completed =
        downloads.where((d) => d.progress >= 1.0).length;

    return Card(
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$surahNumber',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(
          'Surah $surahNumber',
          style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$completed/${downloads.length} ayahs • ${Formatters.byteSize(totalBytes)}',
          style: context.text.labelSmall,
        ),
        children: downloads
            .map(
              (dl) => ListTile(
                dense: true,
                title: Text('Ayah ${dl.ayahNumber}'),
                subtitle: Text(
                  dl.progress >= 1.0
                      ? Formatters.byteSize(dl.sizeBytes)
                      : '${(dl.progress * 100).toInt()}%',
                  style: context.text.labelSmall,
                ),
                leading: dl.progress >= 1.0
                    ? Icon(Icons.check_circle_rounded,
                        color: colors.primary, size: 20)
                    : SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          value: dl.progress,
                          strokeWidth: 2,
                        ),
                      ),
                trailing: dl.progress >= 1.0
                    ? IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 18),
                        onPressed: () => ref
                            .read(downloadServiceProvider)
                            .deleteDownload(
                              dl.surahNumber,
                              dl.ayahNumber,
                              dl.reciterId,
                            ),
                      )
                    : null,
              ),
            )
            .toList(),
      ),
    );
  }
}

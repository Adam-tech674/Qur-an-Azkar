import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/extensions.dart';
import '../../../data/models/azkar_model.dart';
import '../../../data/repositories/azkar_repository.dart';

class AzkarListScreen extends ConsumerWidget {
  const AzkarListScreen({super.key, required this.category});
  final String category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final azkarAsync = ref.watch(_azkarListProvider(category));

    return Scaffold(
      appBar: AppBar(
        title: Text(category),
      ),
      body: azkarAsync.when(
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (ctx, i) => _AzkarCard(azkar: list[i]),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

final _azkarListProvider = FutureProvider.family<List<AzkarModel>, String>((ref, cat) {
  return ref.read(azkarRepositoryProvider).getByCategory(cat);
});

class _AzkarCard extends StatefulWidget {
  const _AzkarCard({required this.azkar});
  final AzkarModel azkar;

  @override
  State<_AzkarCard> createState() => _AzkarCardState();
}

class _AzkarCardState extends State<_AzkarCard> {
  int _currentCount = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final done = _currentCount >= widget.azkar.count;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: done ? colors.primary.withValues(alpha: 0.3) : colors.outlineVariant.withValues(alpha: 0.5),
          width: done ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.azkar.count}x',
                  style: context.text.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (done)
                Icon(Icons.check_circle_rounded, color: colors.primary, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.azkar.arabic,
            style: const TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontSize: 24,
              height: 1.8,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 16),
          Text(
            widget.azkar.translation,
            style: context.text.bodyMedium?.copyWith(
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ref: ${widget.azkar.reference}',
            style: context.text.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          // Counter button
          GestureDetector(
            onTap: () {
              if (_currentCount < widget.azkar.count) {
                setState(() => _currentCount++);
                Feedback.forTap(context);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 52,
              decoration: BoxDecoration(
                color: done ? colors.primary.withValues(alpha: 0.1) : colors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                   // Progress bar behind text
                  if (!done)
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: _currentCount / widget.azkar.count,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        done ? 'COMPLETED' : '$_currentCount / ${widget.azkar.count}',
                        style: TextStyle(
                          color: done ? colors.primary : colors.onPrimary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      if (!done) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.touch_app_rounded, color: colors.onPrimary, size: 18),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

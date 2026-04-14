import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/extensions.dart';

class AzkarCategoryScreen extends ConsumerWidget {
  const AzkarCategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Azkar'),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _CategoryCard(
                  title: 'Morning Azkar',
                  subtitle: 'Al-Adhkar as-Sabah',
                  icon: Icons.wb_sunny_rounded,
                  color: Colors.orange,
                  onTap: () => _openCategory(context, 'Morning'),
                ).animate().fadeIn().slideX(),
                const SizedBox(height: 16),
                _CategoryCard(
                  title: 'Evening Azkar',
                  subtitle: 'Al-Adhkar al-Masa\'',
                  icon: Icons.nightlight_round,
                  color: Colors.indigo,
                  onTap: () => _openCategory(context, 'Evening'),
                ).animate().fadeIn(delay: 100.ms).slideX(),
                const SizedBox(height: 16),
                _CategoryCard(
                  title: 'After Prayer',
                  subtitle: 'Adhkar ba\'d as-Salah',
                  icon: Icons.mosque_rounded,
                  color: Colors.teal,
                  onTap: () => _openCategory(context, 'After Prayer'),
                ).animate().fadeIn(delay: 200.ms).slideX(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _openCategory(BuildContext context, String category) {
    // We'll create a generic list screen for categories
    context.push('/azkar/list?category=$category');
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

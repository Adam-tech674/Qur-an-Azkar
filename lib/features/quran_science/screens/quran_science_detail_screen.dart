import 'package:flutter/material.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/quran_science_model.dart';

class QuranScienceDetailScreen extends StatelessWidget {
  const QuranScienceDetailScreen({super.key, required this.article});
  final QuranScienceModel article;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(article.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              article.subtitle,
              style: context.text.titleLarge?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 24),
            ..._buildContent(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    final lines = article.content.split('\n');
    final widgets = <Widget>[];

    for (final line in lines) {
      if (line.startsWith('### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 8),
            child: Text(
              line.replaceFirst('### ', ''),
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: context.colors.onSurface,
              ),
            ),
          ),
        );
      } else if (line.startsWith('**') && line.endsWith('**')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              line.replaceAll('**', ''),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      } else if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 12));
      } else {
        // Handle bold start or bullet points
        var processedLine = line;
        bool isBullet = line.startsWith('- ') || line.startsWith('1. ');
        
        widgets.add(
          Padding(
            padding: EdgeInsets.only(left: isBullet ? 16 : 0, bottom: 4),
            child: Text(
              processedLine.replaceAll('**', ''),
              style: context.text.bodyMedium?.copyWith(
                height: 1.6,
                color: context.colors.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ),
        );
      }
    }

    return widgets;
  }
}

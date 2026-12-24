import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TvProgressSection extends StatelessWidget {
  final int watchedCount;
  final int totalCount;
  final double progress;
  final bool isCompleted;

  const TvProgressSection({
    super.key,
    required this.watchedCount,
    required this.totalCount,
    required this.progress,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    String status = 'Unwatched';
    Color color = AppTheme.mutedText;

    // a show with no episodes stays Unwatched
    if (totalCount > 0 && isCompleted) {
      status = 'Completed';
      color = Colors.green;
    } else if (watchedCount > 0) {
      status = 'Watching';
      color = AppTheme.primary;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '${(progress * 100).round()}%',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$watchedCount of $totalCount episodes',
          style: const TextStyle(color: AppTheme.mutedText),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppTheme.card,
            color: color,
          ),
        ),
      ],
    );
  }
}

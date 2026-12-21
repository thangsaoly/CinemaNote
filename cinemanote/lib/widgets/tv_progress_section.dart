import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — final polish lands in Track B.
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
    final isEmpty = totalCount == 0; // V7: never Completed with 0 episodes
    final safeWatched = isEmpty ? 0 : watchedCount;
    final clampedProgress = isEmpty ? 0.0 : progress.clamp(0.0, 1.0);
    final statusLabel = isEmpty
        ? 'Unwatched'
        : isCompleted
            ? 'Completed'
            : safeWatched > 0
                ? 'Watching'
                : 'Unwatched';
    final statusColor = isEmpty
        ? AppTheme.mutedText
        : isCompleted
            ? AppTheme.success
            : safeWatched > 0
                ? AppTheme.primary
                : AppTheme.mutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceSm,
                vertical: AppTheme.spaceXs,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: statusColor),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '${(clampedProgress * 100).round()}%',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          '$safeWatched of $totalCount episodes',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: LinearProgressIndicator(
            value: clampedProgress,
            minHeight: 8,
            backgroundColor: AppTheme.border,
            color: statusColor,
          ),
        ),
      ],
    );
  }
}

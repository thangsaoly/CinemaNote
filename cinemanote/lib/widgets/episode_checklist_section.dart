import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — full episode checklist lands in Track B.
class EpisodeChecklistSection extends StatelessWidget {
  final MediaTitle show;
  final ViewingService viewingService;
  final VoidCallback onChanged;

  const EpisodeChecklistSection({
    super.key,
    required this.show,
    required this.viewingService,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Episodes (${show.episodeCount})',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        const Text(
          'Episode checklist coming soon.',
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ],
    );
  }
}

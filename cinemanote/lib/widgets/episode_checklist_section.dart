import 'package:cinemanote/model/episode.dart';
import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Season-grouped episode checklist (rules V3-V10).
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

  Future<void> _toggleEpisode(BuildContext context, Episode episode) async {
    final watched =
        viewingService.record(show.id)?.watchedEpisodes ?? const <Episode>{};
    final isWatched = watched.contains(episode);

    // V10: unticking the only watched episode deletes the record + opinion.
    if (isWatched && watched.length == 1) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Remove from Diary?'),
          content: const Text(
            'Unticking the last watched episode will delete your viewing '
            'record and any saved rating or review.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove'),
            ),
          ],
        ),
      ) ?? false;
      if (!confirmed) return;
    }

    final error = isWatched
        ? viewingService.untickEpisode(show.id, episode.id)
        : viewingService.tickEpisode(show.id, episode.id);

    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final watched =
        viewingService.record(show.id)?.watchedEpisodes ?? const <Episode>{};

    final episodes = [...show.episodes]
      ..sort((a, b) {
        final bySeason = a.season.compareTo(b.season);
        if (bySeason != 0) return bySeason;
        return a.episodeNumber.compareTo(b.episodeNumber);
      });

    final bySeason = <int, List<Episode>>{};
    for (final episode in episodes) {
      (bySeason[episode.season] ??= []).add(episode);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Episodes (${watched.length}/${show.episodeCount})',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        if (episodes.isEmpty)
          const Text(
            'No episodes listed.',
            style: TextStyle(color: AppTheme.mutedText),
          )
        else
          for (final entry in bySeason.entries) ...[
            Padding(
              padding: const EdgeInsets.only(
                top: AppTheme.spaceSm,
                bottom: AppTheme.spaceXs,
              ),
              child: Text(
                'Season ${entry.key}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final episode in entry.value)
              CheckboxListTile(
                key: ValueKey('episode-${episode.id}'),
                value: watched.contains(episode),
                onChanged: (_) => _toggleEpisode(context, episode),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppTheme.primary,
                checkColor: AppTheme.background,
                title: Text(
                  '${episode.episodeNumber}. ${episode.title}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.textPrimary),
                ),
              ),
          ],
      ],
    );
  }
}

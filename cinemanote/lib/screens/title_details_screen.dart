import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/viewing_record.dart';
import 'package:cinemanote/screens/review_editor_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/utils/date_formatter.dart';
import 'package:cinemanote/widgets/episode_checklist_section.dart';
import 'package:cinemanote/widgets/poster_image.dart';
import 'package:cinemanote/widgets/star_rating_input.dart';
import 'package:cinemanote/widgets/tv_progress_section.dart';
import 'package:flutter/material.dart';

// Details for one movie or TV show.
class TitleDetailsScreen extends StatefulWidget {
  final MediaTitle title;
  final WatchlistService watchlistService;
  final ViewingService viewingService;
  final VoidCallback onDataChanged;

  const TitleDetailsScreen({
    super.key,
    required this.title,
    required this.watchlistService,
    required this.viewingService,
    required this.onDataChanged,
  });

  @override
  State<TitleDetailsScreen> createState() => _TitleDetailsScreenState();
}

class _TitleDetailsScreenState extends State<TitleDetailsScreen> {
  String get _id => widget.title.id;

  // redraw this screen and the tabs behind it
  void _refresh() {
    setState(() {});
    widget.onDataChanged();
  }

  // show the service's error, or refresh if it worked
  void _handle(String? error) {
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _refresh();
  }

  Future<void> _toggleWatchlist() async {
    if (widget.watchlistService.contains(_id)) {
      widget.watchlistService.remove(_id); // S5
      _refresh();
      return;
    }

    if (widget.viewingService.isCompleted(_id)) {
      final rewatch = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Already watched'),
          content: Text(
            'This ${widget.title.isMovie ? 'movie' : 'TV show'} is already '
            'watched. Do you want to rewatch it?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Yes'),
            ),
          ],
        ),
      );
      if (rewatch != true || !mounted) return;

      widget.viewingService.resetViewing(_id);
      _handle(widget.watchlistService.add(_id));
      return;
    }

    _handle(widget.watchlistService.add(_id)); // S3
  }

  void _rate(int? rating) {
    // pass the current review too, otherwise saveOpinion wipes it
    final review = widget.viewingService.record(_id)?.opinion?.review;
    _handle(
      widget.viewingService.saveOpinion(_id, rating: rating, review: review),
    );
  }

  Future<void> _openReviewEditor() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewEditorScreen(
          title: widget.title,
          viewingService: widget.viewingService,
        ),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final record = widget.viewingService.record(_id);
    final inWatchlist = widget.watchlistService.contains(_id);

    return Scaffold(
      appBar: AppBar(title: Text(title.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterImage(
                assetPath: title.posterAsset,
                width: 110,
                height: 165,
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceSm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        title.isMovie ? 'MOVIE' : 'TV',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSm),
                    Text(
                      title.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Text(
                      '${title.year}',
                      style: const TextStyle(color: AppTheme.mutedText),
                    ),
                    const SizedBox(height: AppTheme.spaceSm),
                    Text(
                      title.synopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),

          OutlinedButton.icon(
            onPressed: _toggleWatchlist,
            icon: Icon(inWatchlist ? Icons.bookmark_remove : Icons.add),
            label: Text(
              inWatchlist ? 'Remove from Watchlist' : 'Add to Watchlist',
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),

          // movie: "Mark as Watched" until watched, then the watched date
          if (title.isMovie && record == null)
            FilledButton(
              onPressed: () => _handle(
                widget.viewingService.markMovieWatched(_id),
              ), // V1, V2
              child: const Text('Mark as Watched'),
            ),
          if (title.isMovie && record != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceSm,
              ),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check, color: AppTheme.success, size: 18),
                  const SizedBox(width: AppTheme.spaceXs),
                  Flexible(
                    child: Text(
                      'Watched on ${formatDate(record.watchedAt)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

          // tv: progress
          if (!title.isMovie)
            TvProgressSection(
              watchedCount: record?.watchedCount ?? 0,
              totalCount: title.episodeCount,
              progress: widget.viewingService.progress(_id),
              isCompleted: widget.viewingService.isCompleted(_id),
            ),

          // rating and review, once something is watched
          if (record != null) _buildOpinion(record),

          // tv: episodes
          if (!title.isMovie) ...[
            const SizedBox(height: AppTheme.spaceLg),
            EpisodeChecklistSection(
              show: title,
              viewingService: widget.viewingService,
              onChanged: _refresh,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOpinion(ViewingRecord record) {
    final rating = record.opinion?.rating;
    final review = record.opinion?.review;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppTheme.spaceMd),
        Row(
          children: [
            StarRatingInput(
              rating: rating,
              size: 24,
              onChanged: _rate,
            ),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              '${rating ?? 0}/5',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const Spacer(),
            if (rating != null)
              OutlinedButton(
                onPressed: () => _rate(null),
                child: const Text('Clear'),
              ),
          ],
        ),
        if (review != null) ...[
          const SizedBox(height: AppTheme.spaceSm),
          Text(review),
        ],
        const SizedBox(height: AppTheme.spaceSm),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _openReviewEditor,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Rate or Review'),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

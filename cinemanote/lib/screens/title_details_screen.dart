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

  void _toggleWatchlist() {
    if (widget.watchlistService.contains(_id)) {
      widget.watchlistService.remove(_id); // S5
      _refresh();
    } else {
      _handle(widget.watchlistService.add(_id)); // S3, S4
    }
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
                width: 120,
                height: 180,
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Text(
                  '${title.isMovie ? 'MOVIE' : 'TV'} · ${title.year}\n\n${title.synopsis}',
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
            ListTile(
              leading: const Icon(Icons.check_circle, color: AppTheme.success),
              title: Text('Watched on ${formatDate(record.watchedAt)}'),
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
    final review = record.opinion?.review;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppTheme.spaceMd),
        StarRatingInput(
          rating: record.opinion?.rating,
          showClear: true,
          onChanged: _rate,
        ),
        if (review != null) Text(review),
        TextButton(
          onPressed: _openReviewEditor,
          child: const Text('Rate or Review'),
        ),
      ],
    );
  }
}

import 'package:cinemanote/model/viewing_record.dart';
import 'package:cinemanote/screens/title_details_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/utils/date_formatter.dart';
import 'package:cinemanote/widgets/empty_state_view.dart';
import 'package:cinemanote/widgets/poster_image.dart';
import 'package:cinemanote/widgets/star_rating_input.dart';
import 'package:flutter/material.dart';

class DiaryScreen extends StatefulWidget {
  final WatchlistService watchlistService;
  final ViewingService viewingService;
  final VoidCallback onDataChanged;
  final VoidCallback onBrowseDiscover;

  const DiaryScreen({
    super.key,
    required this.watchlistService,
    required this.viewingService,
    required this.onDataChanged,
    required this.onBrowseDiscover,
  });

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  Future<void> _openDetails(ViewingRecord record) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TitleDetailsScreen(
          title: record.media,
          watchlistService: widget.watchlistService,
          viewingService: widget.viewingService,
          onDataChanged: widget.onDataChanged,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    widget.onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final records = widget.viewingService.diary();

    return Scaffold(
      appBar: AppBar(title: const Text('Diary')),
      body: records.isEmpty
          ? EmptyStateView(
              icon: Icons.menu_book_outlined,
              title: 'Your diary is empty',
              message: 'Mark a movie watched or tick an episode to start.',
              actionLabel: 'Browse Discover',
              onAction: widget.onBrowseDiscover,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              itemCount: records.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppTheme.spaceSm),
              itemBuilder: (context, index) {
                final record = records[index];
                return _DiaryCard(
                  record: record,
                  isCompleted: widget.viewingService.isCompleted(record.media.id),
                  onTap: () => _openDetails(record),
                );
              },
            ),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  final ViewingRecord record;
  final bool isCompleted;
  final VoidCallback onTap;

  const _DiaryCard({
    required this.record,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final media = record.media;
    final opinion = record.opinion;
    final dateLabel = record.updatedAt == record.watchedAt
        ? 'Watched ${formatDate(record.watchedAt)}'
        : 'Updated ${formatDate(record.updatedAt)}';

    return Material(
      color: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: const BorderSide(color: AppTheme.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceSm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterImage(
                assetPath: media.posterAsset,
                width: 64,
                height: 96,
                borderRadius: AppTheme.radiusSm,
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      media.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Wrap(
                      spacing: AppTheme.spaceSm,
                      runSpacing: AppTheme.spaceXs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (opinion?.rating != null)
                          StarRatingInput(
                            rating: opinion!.rating,
                            readOnly: true,
                            size: 16,
                          ),
                      ],
                    ),
                    if (opinion?.review != null) ...[
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        '"${opinion!.review!}"',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (!media.isMovie) ...[
                      const SizedBox(height: AppTheme.spaceXs),
                      Wrap(
                        spacing: AppTheme.spaceSm,
                        runSpacing: AppTheme.spaceXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Progress: ${record.watchedCount} / ${media.episodeCount} eps',
                            style: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                            ),
                          ),
                          if (isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceSm,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                border: Border.all(color: AppTheme.success),
                              ),
                              child: const Text(
                                'Completed',
                                style: TextStyle(
                                  color: AppTheme.success,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

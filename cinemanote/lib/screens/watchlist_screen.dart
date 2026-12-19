import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/model/watchlist_entry.dart';
import 'package:cinemanote/screens/title_details_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/utils/date_formatter.dart';
import 'package:cinemanote/widgets/empty_state_view.dart';
import 'package:cinemanote/widgets/media_type_filter_bar.dart';
import 'package:cinemanote/widgets/poster_image.dart';
import 'package:flutter/material.dart';

// Tab 1: saved titles, newest first (US-2).
class WatchlistScreen extends StatefulWidget {
  final WatchlistService watchlistService;
  final ViewingService viewingService;
  final VoidCallback onDataChanged;
  final VoidCallback onBrowseDiscover;

  const WatchlistScreen({
    super.key,
    required this.watchlistService,
    required this.viewingService,
    required this.onDataChanged,
    required this.onBrowseDiscover,
  });

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  MediaType? _selectedType;

  void _remove(WatchlistEntry entry) {
    widget.watchlistService.remove(entry.title.id); // S5
    setState(() {});
    widget.onDataChanged();
  }

  Future<void> _openDetails(WatchlistEntry entry) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TitleDetailsScreen(
          title: entry.title,
          watchlistService: widget.watchlistService,
          viewingService: widget.viewingService,
          onDataChanged: widget.onDataChanged,
        ),
      ),
    );
    setState(() {}); // refresh when coming back
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.watchlistService.list(
      type: _selectedType,
    ); // S6: newest first

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MediaTypeFilterBar(
              selectedType: _selectedType,
              onChanged: (type) => setState(() => _selectedType = type),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Expanded(
              child: entries.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) =>
                          _buildRow(entries[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    // S7: nothing saved at all
    if (_selectedType == null) {
      return EmptyStateView(
        icon: Icons.bookmark_outline,
        title: 'Nothing saved yet',
        message: 'Titles you add from Discover show up here.',
        actionLabel: 'Browse Discover',
        onAction: widget.onBrowseDiscover,
      );
    }

    // only this filter is empty
    return EmptyStateView(
      icon: Icons.bookmark_outline,
      title: _selectedType == MediaType.movie
          ? 'No movies saved'
          : 'No TV shows saved',
      message: 'Switch back to All to see everything.',
      actionLabel: 'Show All',
      onAction: () => setState(() => _selectedType = null),
    );
  }

  Widget _buildRow(WatchlistEntry entry) {
    final title = entry.title;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => _openDetails(entry),
      leading: PosterImage(assetPath: title.posterAsset, width: 40, height: 60),
      title: Text(title.title),
      subtitle: Text(
        '${title.year} · ${title.isMovie ? 'MOVIE' : 'TV'}\n'
        'Added ${formatDate(entry.addedAt)}',
      ),
      isThreeLine: true,
      trailing: IconButton(
        tooltip: 'Remove from watchlist',
        icon: const Icon(Icons.close),
        onPressed: () => _remove(entry),
      ),
    );
  }
}

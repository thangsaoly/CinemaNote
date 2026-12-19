import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/screens/title_details_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/empty_state_view.dart';
import 'package:cinemanote/widgets/media_type_filter_bar.dart';
import 'package:cinemanote/widgets/poster_image.dart';
import 'package:flutter/material.dart';

// Tab 0: search the catalogue (US-1).
class DiscoverScreen extends StatefulWidget {
  final WatchlistService watchlistService;
  final ViewingService viewingService;
  final VoidCallback onDataChanged;

  const DiscoverScreen({
    super.key,
    required this.watchlistService,
    required this.viewingService,
    required this.onDataChanged,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  MediaType? _selectedType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _openDetails(MediaTitle title) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TitleDetailsScreen(
          title: title,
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
    final results = widget.watchlistService.search(
      _query,
      type: _selectedType,
    ); // S1

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search movies and TV shows',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            MediaTypeFilterBar(
              selectedType: _selectedType,
              onChanged: (type) => setState(() => _selectedType = type),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Expanded(
              child: results.isEmpty
                  ? EmptyStateView(
                      icon: Icons.search_off,
                      title: 'No matches for "$_query"',
                      message: 'Try another title.',
                      actionLabel: 'Clear Search',
                      onAction: _clearSearch,
                    )
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppTheme.spaceMd,
                            mainAxisSpacing: AppTheme.spaceMd,
                            childAspectRatio: 0.55, // poster + 2 lines of text
                          ),
                      itemCount: results.length,
                      itemBuilder: (context, index) =>
                          _buildTile(results[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(MediaTitle title) {
    return InkWell(
      onTap: () => _openDetails(title),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: PosterImage(
              assetPath: title.posterAsset,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(title.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            '${title.year} · ${title.isMovie ? 'MOVIE' : 'TV'}',
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

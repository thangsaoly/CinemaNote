import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — full Title Details screen lands in Track A.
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title.title)),
      body: const Center(
        child: Text(
          'Title details coming soon.',
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ),
    );
  }
}

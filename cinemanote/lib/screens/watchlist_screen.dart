import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — full Watchlist screen lands in Track A.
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: const Center(
        child: Text(
          'Watchlist screen coming soon.',
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ),
    );
  }
}

import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — full Discover screen lands in Track A.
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: const Center(
        child: Text(
          'Discover screen coming soon.',
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ),
    );
  }
}

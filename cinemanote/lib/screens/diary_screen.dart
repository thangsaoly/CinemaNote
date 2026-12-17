import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Phase 0 stub — full Diary screen lands in Track B.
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diary')),
      body: const Center(
        child: Text(
          'Diary screen coming soon.',
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ),
    );
  }
}

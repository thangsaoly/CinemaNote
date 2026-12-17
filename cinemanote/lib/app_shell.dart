import 'package:cinemanote/screens/diary_screen.dart';
import 'package:cinemanote/screens/discover_screen.dart';
import 'package:cinemanote/screens/watchlist_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/widgets/app_bottom_navigation.dart';
import 'package:flutter/material.dart';

// Root scaffold that hosts the three tabs and keeps them in sync.
class AppShell extends StatefulWidget {
  final WatchlistService watchlistService;
  final ViewingService viewingService;

  const AppShell({
    super.key,
    required this.watchlistService,
    required this.viewingService,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _onDataChanged() {
    setState(() {});
  }

  void _onBrowseDiscover() {
    setState(() => _currentIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DiscoverScreen(
            watchlistService: widget.watchlistService,
            viewingService: widget.viewingService,
            onDataChanged: _onDataChanged,
          ),
          WatchlistScreen(
            watchlistService: widget.watchlistService,
            viewingService: widget.viewingService,
            onDataChanged: _onDataChanged,
            onBrowseDiscover: _onBrowseDiscover,
          ),
          DiaryScreen(
            watchlistService: widget.watchlistService,
            viewingService: widget.viewingService,
            onDataChanged: _onDataChanged,
            onBrowseDiscover: _onBrowseDiscover,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTabSelected: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

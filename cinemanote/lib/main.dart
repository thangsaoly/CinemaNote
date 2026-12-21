import 'package:cinemanote/app_shell.dart';
import 'package:cinemanote/service/catalogue_loader.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/app_logo.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const CinemaNoteApp());
}

class CinemaNoteApp extends StatefulWidget {
  const CinemaNoteApp({super.key});

  @override
  State<CinemaNoteApp> createState() => _CinemaNoteAppState();
}

class _CinemaNoteAppState extends State<CinemaNoteApp> {
  bool _isLoading = true;
  Object? _error;
  WatchlistService? _watchlistService;
  ViewingService? _viewingService;

  @override
  void initState() {
    super.initState();
    _loadCatalogue();
  }

  Future<void> _loadCatalogue() async {
    try {
      final catalogue = await CatalogueLoader.loadFromAssets();
      final watchlistService = WatchlistService(catalogue);
      final viewingService = ViewingService(catalogue, watchlistService);
      watchlistService.isCompleted = viewingService.isCompleted;

      setState(() {
        _watchlistService = watchlistService;
        _viewingService = viewingService;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _loadCatalogue();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CinemaNote',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: 104),
              SizedBox(height: AppTheme.spaceLg),
              Text(
                'CinemaNote',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: AppTheme.spaceLg),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      );
    }

    final watchlistService = _watchlistService;
    final viewingService = _viewingService;
    if (_error != null || watchlistService == null || viewingService == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppTheme.danger,
                ),
                const SizedBox(height: AppTheme.spaceMd),
                const Text(
                  "Couldn't load catalogue",
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                const Text(
                  'Make sure assets/catalogue.json is available, then try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.mutedText),
                ),
                const SizedBox(height: AppTheme.spaceLg),
                FilledButton(
                  onPressed: _retry,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppShell(
      watchlistService: watchlistService,
      viewingService: viewingService,
    );
  }
}

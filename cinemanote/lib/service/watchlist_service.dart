import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/model/watchlist_entry.dart';

class WatchlistService {
  final List<MediaTitle> catalogue;
  final DateTime Function() now;
  final List<WatchlistEntry> _entries = [];

  // set to ViewingService.isCompleted later
  bool Function(String titleId) isCompleted = (_) => false;

  WatchlistService(this.catalogue, {this.now = DateTime.now});

  // Catalogue

  List<MediaTitle> search(String query, {MediaType? type}) {
    final text = query.trim().toLowerCase();
    final results = <MediaTitle>[];

    for (final title in catalogue) {
      if (type != null && title.type != type) continue;
      if (title.title.toLowerCase().contains(text)) results.add(title);
    }
    return results;
  }

  MediaTitle? findTitle(String titleId) {
    for (final title in catalogue) {
      if (title.id == titleId) return title;
    }
    return null;
  }

  // Watchlist

  String? add(String titleId) {
    final title = findTitle(titleId);

    if (title == null) return 'Title not found.';
    if (contains(titleId)) return 'Already in your watchlist.';
    if (isCompleted(titleId)) return 'You already watched this.';

    _entries.add(WatchlistEntry(title: title, addedAt: now()));
    return null;
  }

  void remove(String titleId) {
    _entries.removeWhere((entry) => entry.title.id == titleId);
  }

  bool contains(String titleId) {
    return _entries.any((entry) => entry.title.id == titleId);
  }

  List<WatchlistEntry> list({MediaType? type}) {
    final results = <WatchlistEntry>[];
    for (final entry in _entries) {
      if (type == null || entry.title.type == type) results.add(entry);
    }

    // newest first
    results.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return results;
  }
}

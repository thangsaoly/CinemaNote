import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/model/watchlist_entry.dart';

// Owns the watchlist and its rules. The screens only call these methods.
class WatchlistService {
  final List<MediaTitle> catalogue;
  final List<WatchlistEntry> _entries = []; // newest first

  // Gives the current time. Tests can pass their own function to fake the date.
  final DateTime Function() now;

  // Asks "is this title already watched?". ViewingService knows the answer,
  // so main.dart connects the two. Until then the answer is always no.
  bool Function(String titleId) isCompleted = (titleId) => false;

  WatchlistService(this.catalogue, {this.now = DateTime.now});

  // ----- Catalogue -----

  List<MediaTitle> search(String query, {MediaType? type}) {
    final text = query.trim().toLowerCase();
    final List<MediaTitle> results = [];

    for (final media in catalogue) {
      final nameMatches = media.title.toLowerCase().contains(text);
      final typeMatches = type == null || media.type == type; // null = All

      if (nameMatches && typeMatches) {
        results.add(media);
      }
    }
    return results;
  }

  MediaTitle? findTitle(String titleId) {
    for (final media in catalogue) {
      if (media.id == titleId) return media;
    }
    return null; // not found
  }

  // ----- Watchlist -----

  // Returns an error message, or null when the title was added.
  String? add(String titleId) {
    final media = findTitle(titleId);

    // check every rule first
    if (media == null) return 'Title not found.';
    if (contains(titleId)) return 'Already in your watchlist.';
    if (isCompleted(titleId)) return 'You already watched this.';

    // then change the list: position 0 keeps the newest on top
    _entries.insert(0, WatchlistEntry(title: media, addedAt: now()));
    return null;
  }

  void remove(String titleId) {
    _entries.removeWhere((entry) => entry.title.id == titleId);
  }

  bool contains(String titleId) {
    return _entries.any((entry) => entry.title.id == titleId);
  }

  List<WatchlistEntry> list({MediaType? type}) {
    final List<WatchlistEntry> results = [];

    for (final entry in _entries) {
      if (type == null || entry.title.type == type) {
        results.add(entry);
      }
    }
    return results;
  }
}

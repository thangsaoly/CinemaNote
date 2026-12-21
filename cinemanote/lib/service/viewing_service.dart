import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/opinion.dart';
import 'package:cinemanote/model/viewing_record.dart';
import 'package:cinemanote/service/watchlist_service.dart';

class ViewingService {
  final List<MediaTitle> catalogue;
  final WatchlistService watchlist;
  final DateTime Function() now;
  final Map<String, ViewingRecord> _records = {};

  ViewingService(this.catalogue, this.watchlist, {this.now = DateTime.now});

  MediaTitle? _findTitle(String titleId) {
    for (final title in catalogue) {
      if (title.id == titleId) return title;
    }
    return null;
  }

  // Movie

  String? markMovieWatched(String titleId) {
    final title = _findTitle(titleId);

    if (title == null) return 'Title not found.';              // V1
    if (!title.isMovie) return 'Not a movie.';                 // V1
    if (_records.containsKey(titleId)) return 'Already watched.'; // V1

    _records[titleId] = ViewingRecord(media: title, watchedAt: now()); // V2
    watchlist.remove(titleId);                                 // V2
    return null;
  }

  // TV episodes

  String? tickEpisode(String showId, String episodeId) {
    final show = _findTitle(showId);
    if (show == null) return 'Show not found.';
    final episode = show.findEpisode(episodeId);
    if (episode == null) return 'Episode not found.';          // V3 + V4

    final record = _records[showId];
    if (record == null) {
      // first tick creates the record; watchedAt = updatedAt = now
      _records[showId] = ViewingRecord(
        media: show,
        watchedAt: now(),
        watchedEpisodes: {episode},
      );
    } else {
      if (record.watchedEpisodes.contains(episode)) return null; // V5: no change
      record.watchedEpisodes.add(episode);
      record.updatedAt = now();
    }

    if (isCompleted(showId)) watchlist.remove(showId);         // V8
    return null;
  }

  String? untickEpisode(String showId, String episodeId) {
    final show = _findTitle(showId);
    if (show == null) return 'Show not found.';
    final episode = show.findEpisode(episodeId);
    if (episode == null) return 'Episode not found.';

    final record = _records[showId];
    if (record == null || !record.watchedEpisodes.contains(episode)) {
      return null;                                             // V6: nothing to untick
    }

    record.watchedEpisodes.remove(episode);
    if (record.watchedEpisodes.isEmpty) {
      _records.remove(showId);                                 // V10: record + opinion deleted
      // V9: never re-added to the watchlist
    } else {
      record.updatedAt = now();
    }
    return null;
  }

  double progress(String showId) {
    final show = _findTitle(showId);
    final record = _records[showId];

    if (show == null || record == null) return 0.0;
    if (show.isMovie) return 1.0;                              // a marked movie is fully watched
    if (show.episodeCount == 0) return 0.0;                    // V7
    return record.watchedCount / show.episodeCount;            // V7
  }

  bool isCompleted(String titleId) {
    final title = _findTitle(titleId);
    if (title == null) return false;

    final record = _records[titleId];
    if (record == null) return false;
    if (title.isMovie) return true;                            // movie completion rule
    return title.episodeCount > 0 && record.watchedCount >= title.episodeCount; // V7
  }

  // Record

  ViewingRecord? record(String titleId) {
    return _records[titleId];
  }

  /// Clears progress, dates and opinion so a title can be watched again.
  void resetViewing(String titleId) {
    _records.remove(titleId);
  }

  // Opinion

  String? saveOpinion(String titleId, {int? rating, String? review}) {
    if (_findTitle(titleId) == null) return 'Title not found.'; // V13
    final record = _records[titleId];
    if (record == null) return 'Mark it as watched first.';     // V13

    // validate everything before changing anything (V14)
    if (rating != null && (rating < 1 || rating > 5)) {
      return 'Rating must be between 1 and 5.';                 // V11
    }

    var text = review?.trim();                                  // V12
    if (text != null && text.isEmpty) text = null;
    if (text != null && text.length > 500) {
      return 'Review must be 500 characters or fewer.';
    }

    // sets rating and review together; null clears the field
    record.opinion = (rating == null && text == null)
        ? null
        : Opinion(rating: rating, review: text);
    record.updatedAt = now();
    return null;
  }

  void clearOpinion(String titleId) {
    final record = _records[titleId];
    if (record == null || record.opinion == null) return;
    record.opinion = null;                                      // V15
    record.updatedAt = now();
  }

  // Diary

  List<ViewingRecord> diary() {
    final records = _records.values.toList();
    records.sort((a, b) => b.updatedAt.compareTo(a.updatedAt)); // V16: newest first
    return records;
  }
}


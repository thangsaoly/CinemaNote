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

    if (title == null) return 'Title not found.';
    if (!title.isMovie) return 'Not a movie.';
    if (_records.containsKey(titleId)) return 'Already watched.';

    _records[titleId] = ViewingRecord(media: title, watchedAt: now());
    watchlist.remove(titleId);
    return null;
  }

  // TV episodes

  String? tickEpisode(String showId, String episodeId) {
    final show = _findTitle(showId);
    if (show == null) return 'Show not found.';
    final episode = show.findEpisode(episodeId);
    if (episode == null) return 'Episode not found.';

    final record = _records[showId];
    if (record == null) {
      // first episode ticked, so create the record
      _records[showId] = ViewingRecord(
        media: show,
        watchedAt: now(),
        watchedEpisodes: {episode},
      );
    } else {
      if (record.watchedEpisodes.contains(episode)) return null;
      record.watchedEpisodes.add(episode);
      record.updatedAt = now();
    }

    if (isCompleted(showId)) watchlist.remove(showId);
    return null;
  }

  String? untickEpisode(String showId, String episodeId) {
    final show = _findTitle(showId);
    if (show == null) return 'Show not found.';
    final episode = show.findEpisode(episodeId);
    if (episode == null) return 'Episode not found.';

    final record = _records[showId];
    if (record == null || !record.watchedEpisodes.contains(episode)) {
      return null;
    }

    record.watchedEpisodes.remove(episode);
    if (record.watchedEpisodes.isEmpty) {
      // no episodes left, so the record and its review are deleted
      _records.remove(showId);
    } else {
      record.updatedAt = now();
    }
    return null;
  }

  double progress(String showId) {
    final show = _findTitle(showId);
    final record = _records[showId];

    if (show == null || record == null) return 0.0;
    if (show.isMovie) return 1.0;
    if (show.episodeCount == 0) return 0.0;
    return record.watchedCount / show.episodeCount;
  }

  bool isCompleted(String titleId) {
    final title = _findTitle(titleId);
    if (title == null) return false;

    final record = _records[titleId];
    if (record == null) return false;
    if (title.isMovie) return true;
    return title.episodeCount > 0 && record.watchedCount >= title.episodeCount;
  }

  // Record

  ViewingRecord? record(String titleId) {
    return _records[titleId];
  }

  // used when the user wants to rewatch a title
  void resetViewing(String titleId) {
    _records.remove(titleId);
  }

  // Opinion

  String? saveOpinion(String titleId, {int? rating, String? review}) {
    if (_findTitle(titleId) == null) return 'Title not found.';
    final record = _records[titleId];
    if (record == null) return 'Mark it as watched first.';

    // check everything before saving
    if (rating != null && (rating < 1 || rating > 5)) {
      return 'Rating must be between 1 and 5.';
    }

    var text = review?.trim();
    if (text != null && text.isEmpty) text = null;
    if (text != null && text.length > 500) {
      return 'Review must be 500 characters or fewer.';
    }

    record.opinion = (rating == null && text == null)
        ? null
        : Opinion(rating: rating, review: text);
    record.updatedAt = now();
    return null;
  }

  void clearOpinion(String titleId) {
    final record = _records[titleId];
    if (record == null || record.opinion == null) return;
    record.opinion = null;
    record.updatedAt = now();
  }

  // Diary

  List<ViewingRecord> diary() {
    final records = _records.values.toList();
    records.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return records;
  }
}



import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/viewing_record.dart';
import 'package:cinemanote/service/watchlist_service.dart';

class ViewingService {
  ViewingService(List<MediaTitle> catalogue, WatchlistService watchlist,
      {DateTime Function() now = DateTime.now});

  // Movie
  String? markMovieWatched(String titleId);  // null = ok, string = error

  // TV episodes
  String? tickEpisode(String showId, String episodeId);
  String? untickEpisode(String showId, String episodeId);
  double progress(String showId);            // 0.0 to 1.0
  bool isCompleted(String titleId);          // used by WatchlistService

  // Record
  ViewingRecord? record(String titleId);     // null = not watched

  // Opinion
  String? saveOpinion(String titleId, {int? rating, String? review});
  void clearOpinion(String titleId);

  // Diary
  List<ViewingRecord> diary();
}




// i just copied the Function signatures in first and wait for thearith to finish WatchlistService first.


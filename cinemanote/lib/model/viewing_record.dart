import 'package:cinemanote/model/episode.dart';
import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/opinion.dart';

class ViewingRecord {
  final MediaTitle media;
  final DateTime watchedAt;
  DateTime updatedAt;  // refreshed on every change (episode tick, opinion)
  final Set<Episode> watchedEpisodes;
  Opinion? opinion;
  
  ViewingRecord({
    required this.media,
    required this.watchedAt,
    Set<Episode>? watchedEpisodes,
    this.opinion,
  })  : updatedAt = watchedAt,
        watchedEpisodes = watchedEpisodes ?? <Episode>{};

  int get watchedCount => watchedEpisodes.length;
}
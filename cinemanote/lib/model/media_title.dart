import 'package:cinemanote/model/episode.dart';
import 'package:cinemanote/model/media_type.dart';

class MediaTitle {

  // fields
  final String id;        // unique slug, e.g. "tt0068646"
  final String title;
  final MediaType type;
  final int year;
  final String synopsis;
  final String? posterAsset;      // null → show placeholder
  final List<Episode> episodes;   // empty for movies

  // Constructor
  MediaTitle({
    required this.id,
    required this.title,
    required this.type,
    required this.year,
    required this.synopsis,
    this.posterAsset,
    List<Episode> episodes = const [],
  }) : episodes = List.unmodifiable(episodes);

  // Methods
  bool get isMovie => type == MediaType.movie;
  int get episodeCount => episodes.length;
  Episode? findEpisode(String episodeId) {
    for (final episode in episodes) {
      if (episode.id == episodeId) return episode;
    }
    return null;
  }

}
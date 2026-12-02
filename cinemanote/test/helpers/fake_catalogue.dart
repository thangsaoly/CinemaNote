import 'package:cinemanote/model/episode.dart';
import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/media_type.dart';

List<MediaTitle> fakeCatalogue() => [
      MediaTitle(id: 'movie-1', title: 'Test Movie', type: MediaType.movie, year: 2020, synopsis: '...'),
      MediaTitle(id: 'movie-2', title: 'Other Movie', type: MediaType.movie, year: 2019, synopsis: '...'),
      MediaTitle(
        id: 'show-1',
        title: 'Test Show',
        type: MediaType.tv,
        year: 2021,
        synopsis: '...',
        episodes: const [
          Episode(id: 'show-1-s1e1', season: 1, episodeNumber: 1, title: 'Pilot'),
          Episode(id: 'show-1-s1e2', season: 1, episodeNumber: 2, title: 'Episode 2'),
        ],
      ),
      MediaTitle(
        id: 'show-2',
        title: 'Second Show',
        type: MediaType.tv,
        year: 2023,
        synopsis: '...',
        episodes: const [
          Episode(id: 'show-2-s1e1', season: 1, episodeNumber: 1, title: 'Start'),
        ],
      ),
      MediaTitle(id: 'show-empty', title: 'Empty Show', type: MediaType.tv, year: 2022, synopsis: '...'),
    ];

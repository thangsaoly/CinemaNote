import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_catalogue.dart';

void main() {
  late WatchlistService watchlist;
  late ViewingService service;
  var minute = 0;

  setUp(() {
    minute = 0;
    // fake clock: each call is 1 minute later, so the order is always the same
    watchlist = WatchlistService(fakeCatalogue(), now: () {
      minute++;
      return DateTime(2026, 1, 1, 0, minute);
    });
    service = ViewingService(fakeCatalogue(), watchlist, now: () {
      minute++;
      return DateTime(2026, 1, 1, 0, minute);
    });
    // same wiring as the app: the watchlist asks the viewing service
    watchlist.isCompleted = service.isCompleted;
  });

  List<String> diaryIds() => service.diary().map((r) => r.title.id).toList();

  group('V1 mark movie watched', () {
    test('marks a movie watched', () {
      expect(service.markMovieWatched('movie-1'), isNull);
      expect(service.record('movie-1'), isNotNull);
    });

    test('marking twice returns an error and keeps one record', () {
      expect(service.markMovieWatched('movie-1'), isNull);
      expect(service.markMovieWatched('movie-1'), isNotNull);
      expect(service.diary().length, 1);
    });

    test('refuses a TV id', () {
      expect(service.markMovieWatched('show-1'), isNotNull);
      expect(service.record('show-1'), isNull);
    });

    test('refuses an unknown id', () {
      expect(service.markMovieWatched('unknown'), isNotNull);
      expect(service.diary(), isEmpty);
    });
  });

  group('V2 watchedAt and watchlist removal', () {
    test('sets watchedAt to now', () {
      service.markMovieWatched('movie-1');
      expect(service.record('movie-1')!.watchedAt, DateTime(2026, 1, 1, 0, 1));
    });

    test('removes the entry from the watchlist', () {
      watchlist.add('movie-1');
      expect(watchlist.contains('movie-1'), isTrue);

      service.markMovieWatched('movie-1');
      expect(watchlist.contains('movie-1'), isFalse);
    });

    test('a watched movie can not be re-added to the watchlist', () {
      service.markMovieWatched('movie-1');
      expect(watchlist.add('movie-1'), isNotNull);
    });
  });

  group('V3 tick refuses another show\'s episode', () {
    test('show-2 episode on show-1 returns an error', () {
      expect(service.tickEpisode('show-1', 'show-2-s1e1'), isNotNull);
      expect(service.record('show-1'), isNull);
    });
  });

  group('V4 tick refuses unknown ids', () {
    test('unknown episode id', () {
      expect(service.tickEpisode('show-1', 'unknown-ep'), isNotNull);
      expect(service.record('show-1'), isNull);
    });

    test('unknown show id', () {
      expect(service.tickEpisode('unknown', 'show-1-s1e1'), isNotNull);
    });

    test('a movie and an empty show have no episodes to tick', () {
      expect(service.tickEpisode('movie-1', 'show-1-s1e1'), isNotNull);
      expect(service.tickEpisode('show-empty', 'show-1-s1e1'), isNotNull);
    });
  });

  group('V5 tick is idempotent', () {
    test('ticking twice: no error, no change, updatedAt untouched', () {
      service.tickEpisode('show-1', 'show-1-s1e1');
      final record = service.record('show-1')!;
      expect(record.updatedAt, DateTime(2026, 1, 1, 0, 1));

      expect(service.tickEpisode('show-1', 'show-1-s1e1'), isNull);
      expect(record.watchedCount, 1);
      expect(record.updatedAt, DateTime(2026, 1, 1, 0, 1));
    });
  });

  group('V6 untick is idempotent', () {
    test('unticking an unticked episode: no error, no record', () {
      expect(service.untickEpisode('show-1', 'show-1-s1e1'), isNull);
      expect(service.record('show-1'), isNull);
    });

    test('unticking a ticked episode removes it from the record', () {
      service.tickEpisode('show-1', 'show-1-s1e1');
      service.tickEpisode('show-1', 'show-1-s1e2');

      expect(service.untickEpisode('show-1', 'show-1-s1e1'), isNull);
      expect(service.record('show-1')!.watchedCount, 1);
    });
  });

  group('V7 progress', () {
    test('unwatched and unknown shows have 0%', () {
      expect(service.progress('show-2'), 0.0);
      expect(service.progress('unknown'), 0.0);
    });

    test('partial progress is watchedCount / episodeCount', () {
      service.tickEpisode('show-1', 'show-1-s1e1');
      expect(service.progress('show-1'), 0.5);
      expect(service.isCompleted('show-1'), isFalse);
    });

    test('all ticked is 100% and completed', () {
      service.tickEpisode('show-1', 'show-1-s1e1');
      service.tickEpisode('show-1', 'show-1-s1e2');
      expect(service.progress('show-1'), 1.0);
      expect(service.isCompleted('show-1'), isTrue);
    });

    test('a show with zero episodes is never completed', () {
      expect(service.progress('show-empty'), 0.0);
      expect(service.isCompleted('show-empty'), isFalse);
    });

    test('a marked movie is 100% and completed', () {
      service.markMovieWatched('movie-1');
      expect(service.progress('movie-1'), 1.0);
      expect(service.isCompleted('movie-1'), isTrue);
    });
  });

  group('V8 completing the last episode', () {
    test('removes the watchlist entry', () {
      watchlist.add('show-2');
      service.tickEpisode('show-2', 'show-2-s1e1');
      expect(watchlist.contains('show-2'), isFalse);
    });

    test('partial progress keeps the entry', () {
      watchlist.add('show-1');
      service.tickEpisode('show-1', 'show-1-s1e1');
      expect(watchlist.contains('show-1'), isTrue);
    });
  });

  group('V9 untick after completion', () {
    test('does not add the show back to the watchlist', () {
      watchlist.add('show-1');
      service.tickEpisode('show-1', 'show-1-s1e1');
      service.tickEpisode('show-1', 'show-1-s1e2');
      expect(watchlist.contains('show-1'), isFalse); // completion removed it

      service.untickEpisode('show-1', 'show-1-s1e2');
      expect(watchlist.contains('show-1'), isFalse);
      expect(service.progress('show-1'), 0.5);
    });
  });

  group('V10 unticking the only watched episode', () {
    test('deletes the record and its opinion', () {
      service.tickEpisode('show-2', 'show-2-s1e1');
      service.saveOpinion('show-2', rating: 5);
      expect(service.record('show-2'), isNotNull);

      service.untickEpisode('show-2', 'show-2-s1e1');
      expect(service.record('show-2'), isNull);
      expect(service.diary(), isEmpty);
    });
  });

  group('V11 rating', () {
    setUp(() {
      service.tickEpisode('show-2', 'show-2-s1e1');
    });

    test('0 returns an error and saves nothing', () {
      expect(service.saveOpinion('show-2', rating: 0), isNotNull);
      expect(service.record('show-2')!.opinion, isNull);
    });

    test('6 returns an error and saves nothing', () {
      expect(service.saveOpinion('show-2', rating: 6), isNotNull);
      expect(service.record('show-2')!.opinion, isNull);
    });

    test('3 is saved', () {
      expect(service.saveOpinion('show-2', rating: 3), isNull);
      expect(service.record('show-2')!.opinion!.rating, 3);
    });

    test('null clears the rating', () {
      service.saveOpinion('show-2', rating: 3);
      service.saveOpinion('show-2');
      expect(service.record('show-2')!.opinion, isNull);
    });
  });

  group('V12 review', () {
    setUp(() {
      service.tickEpisode('show-2', 'show-2-s1e1');
    });

    test('trims surrounding spaces', () {
      service.saveOpinion('show-2', review: '  hi  ');
      expect(service.record('show-2')!.opinion!.review, 'hi');
    });

    test('500 chars is saved', () {
      service.saveOpinion('show-2', review: 'a' * 500);
      expect(service.record('show-2')!.opinion!.review!.length, 500);
    });

    test('501 chars returns an error and changes nothing', () {
      service.saveOpinion('show-2', review: 'a' * 500);
      expect(service.saveOpinion('show-2', review: 'a' * 501), isNotNull);
      expect(service.record('show-2')!.opinion!.review!.length, 500);
    });

    test('only spaces means no review', () {
      service.saveOpinion('show-2', review: '   ');
      expect(service.record('show-2')!.opinion, isNull);
    });
  });

  group('V13 opinion only for watched titles', () {
    test('unwatched id returns an error', () {
      expect(service.saveOpinion('movie-1', rating: 3), isNotNull);
    });

    test('unknown id returns an error', () {
      expect(service.saveOpinion('unknown', rating: 3), isNotNull);
    });
  });

  group('V14 bad input changes nothing', () {
    test('invalid rating with a valid review saves neither', () {
      service.tickEpisode('show-2', 'show-2-s1e1');
      service.saveOpinion('show-2', rating: 3, review: 'good');

      expect(
          service.saveOpinion('show-2', rating: 9, review: 'new'), isNotNull);
      final opinion = service.record('show-2')!.opinion!;
      expect(opinion.rating, 3);
      expect(opinion.review, 'good');
    });
  });

  group('V15 clear opinion', () {
    test('clears the opinion but keeps progress', () {
      service.tickEpisode('show-1', 'show-1-s1e1');
      service.saveOpinion('show-1', rating: 4, review: 'nice');

      service.clearOpinion('show-1');
      expect(service.record('show-1')!.opinion, isNull);
      expect(service.record('show-1')!.watchedCount, 1);
    });

    test('clearing an empty opinion does nothing', () {
      service.tickEpisode('show-2', 'show-2-s1e1');
      service.clearOpinion('show-2'); // no crash
      expect(service.record('show-2'), isNotNull);
    });

    test('clearing an unwatched title does nothing', () {
      service.clearOpinion('movie-1'); // no crash
      expect(service.diary(), isEmpty);
    });
  });

  group('V16 diary', () {
    test('empty at first', () {
      expect(service.diary(), isEmpty);
    });

    test('newest updatedAt first', () {
      service.markMovieWatched('movie-1');           // minute 1
      service.markMovieWatched('movie-2');           // minute 2
      service.tickEpisode('show-2', 'show-2-s1e1');  // minute 3
      expect(diaryIds(), ['show-2', 'movie-2', 'movie-1']);

      // touching movie-1's opinion moves it to the front
      service.saveOpinion('movie-1', rating: 3);     // minute 4
      expect(diaryIds(), ['movie-1', 'show-2', 'movie-2']);
    });
  });
}

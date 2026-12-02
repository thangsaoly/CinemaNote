import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_catalogue.dart';

void main() {
  late WatchlistService service;

  setUp(() {
    // fake clock: each call is 1 minute later, so the order is always the same
    var minute = 0;
    service = WatchlistService(fakeCatalogue(), now: () {
      minute++;
      return DateTime(2026, 1, 1, 0, minute);
    });
  });

  List<String> searchIds(String query, {MediaType? type}) {
    return service.search(query, type: type).map((t) => t.id).toList();
  }

  List<String> watchlistIds({MediaType? type}) {
    return service.list(type: type).map((e) => e.title.id).toList();
  }

  group('S1 search', () {
    test('finds a title by name', () {
      expect(searchIds('Test Movie'), ['movie-1']);
    });

    test('ignores case and spaces', () {
      expect(searchIds('  test MOVIE  '), ['movie-1']);
    });

    test('blank or only spaces shows everything', () {
      expect(searchIds('').length, 5);
      expect(searchIds('   ').length, 5);
    });

    test('no match gives an empty list', () {
      expect(searchIds('zzz'), isEmpty);
    });

    test('filter by movie or tv', () {
      expect(searchIds('', type: MediaType.movie), ['movie-1', 'movie-2']);
      expect(searchIds('', type: MediaType.tv), ['show-1', 'show-2', 'show-empty']);
    });
  });

  test('S2 add refuses an unknown id', () {
    expect(service.add('unknown'), isNotNull);
    expect(service.list(), isEmpty);
  });

  test('S3 add refuses a duplicate', () {
    expect(service.add('movie-1'), isNull);
    expect(service.add('movie-1'), isNotNull);
    expect(service.list().length, 1);
  });

  test('S4 add refuses a completed title', () {
    service.isCompleted = (id) => id == 'movie-1';

    expect(service.add('movie-1'), isNotNull);
    expect(service.add('movie-2'), isNull);
    expect(watchlistIds(), ['movie-2']);
  });

  group('S5 remove', () {
    test('removes a title from the list', () {
      service.add('movie-1');
      service.remove('movie-1');
      expect(service.list(), isEmpty);
    });

    test('removing a title not on the list does nothing', () {
      service.add('movie-1');
      service.remove('movie-2');
      service.remove('unknown');
      expect(watchlistIds(), ['movie-1']);
    });
  });

  test('S6 list is newest first', () {
    service.add('movie-1');
    service.add('show-1');
    service.add('movie-2');

    expect(watchlistIds(), ['movie-2', 'show-1', 'movie-1']);
  });

  group('S7 filter watchlist', () {
    test('empty watchlist gives an empty list', () {
      expect(service.list(), isEmpty);
    });

    test('filter by movie, tv or all', () {
      service.add('movie-1');
      service.add('show-1');
      service.add('movie-2');

      expect(watchlistIds(type: MediaType.movie), ['movie-2', 'movie-1']);
      expect(watchlistIds(type: MediaType.tv), ['show-1']);
      expect(watchlistIds().length, 3);
    });

    test('filter with no match gives an empty list', () {
      service.add('movie-1');
      expect(watchlistIds(type: MediaType.tv), isEmpty);
    });
  });
}

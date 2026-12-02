import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/service/catalogue_loader.dart';
import 'package:flutter_test/flutter_test.dart';

// a catalogue with one title and the given type
String jsonWithType(String typeField) {
  return '''
  {
    "titles": [
      { "id": "x-1", "title": "X", $typeField "year": 2020, "synopsis": "...", "episodes": [] }
    ]
  }''';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('S8 load real catalogue', () {
    test('is not empty and all ids are unique', () async {
      final titles = await CatalogueLoader.loadFromAssets();
      final ids = titles.map((t) => t.id).toSet();

      expect(titles, isNotEmpty);
      expect(ids.length, titles.length);
    });

    test('has at least 12 movies and 3 tv shows', () async {
      final titles = await CatalogueLoader.loadFromAssets();
      final movies = titles.where((t) => t.type == MediaType.movie);
      final shows = titles.where((t) => t.type == MediaType.tv);

      expect(movies.length, greaterThanOrEqualTo(12));
      expect(shows.length, greaterThanOrEqualTo(3));
    });
  });

  test('S9 at least one title has no poster', () async {
    final titles = await CatalogueLoader.loadFromAssets();
    expect(titles.any((t) => t.posterAsset == null), isTrue);
  });

  group('S10 type check', () {
    test('"movie" and "tv" work', () {
      expect(CatalogueLoader.parse(jsonWithType('"type": "movie",')).first.type, MediaType.movie);
      expect(CatalogueLoader.parse(jsonWithType('"type": "tv",')).first.type, MediaType.tv);
    });

    test('"Movie" is an error', () {
      expect(() => CatalogueLoader.parse(jsonWithType('"type": "Movie",')), throwsFormatException);
    });

    test('"tvv" is an error', () {
      expect(() => CatalogueLoader.parse(jsonWithType('"type": "tvv",')), throwsFormatException);
    });

    test('missing type is an error', () {
      expect(() => CatalogueLoader.parse(jsonWithType('')), throwsFormatException);
    });
  });
}

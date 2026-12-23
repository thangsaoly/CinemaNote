import 'dart:convert';

import 'package:cinemanote/model/episode.dart';
import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/media_type.dart';
import 'package:flutter/services.dart';

// Reads assets/catalogue.json and turns it into MediaTitle objects.
class CatalogueLoader {
  // reading a file takes time, so we await it
  static Future<List<MediaTitle>> loadFromAssets() async {
    final json = await rootBundle.loadString('assets/catalogue.json');
    return parse(json);
  }

  // jsonDecode turns the text into maps and lists
  static List<MediaTitle> parse(String json) {
    final data = jsonDecode(json);
    final List titles = data['titles'];

    return titles.map((item) => _toMediaTitle(item)).toList();
  }

  static MediaTitle _toMediaTitle(Map<String, dynamic> item) {
    final List episodes = item['episodes'] ?? []; // no episodes = empty list

    return MediaTitle(
      id: item['id'],
      title: item['title'],
      type: _toMediaType(item['type']),
      year: item['year'],
      synopsis: item['synopsis'],
      posterAsset: item['posterAsset'],
      episodes: episodes.map((e) => _toEpisode(e)).toList(),
    );
  }

  static Episode _toEpisode(Map<String, dynamic> item) {
    return Episode(
      id: item['id'],
      season: item['season'],
      episodeNumber: item['episodeNumber'],
      title: item['title'],
    );
  }

  // only "movie" or "tv" is allowed
  static MediaType _toMediaType(dynamic type) {
    if (type == 'movie') return MediaType.movie;
    if (type == 'tv') return MediaType.tv;
    throw FormatException('Invalid type: $type');
  }
}

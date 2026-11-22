import 'package:cinemanote/model/media_title.dart';

class WatchlistEntry {
  final MediaTitle title;
  final DateTime addedAt;
  
  const WatchlistEntry({
    required this.title,
    required this.addedAt,
  });
  
}

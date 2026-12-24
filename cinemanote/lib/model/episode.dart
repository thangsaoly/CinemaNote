class Episode {
  final String id; // e.g. "breaking-bad-2008-s1e1"
  final int season;
  final int episodeNumber;
  final String title;

  const Episode({
    required this.id,
    required this.season,
    required this.episodeNumber,
    required this.title,
  });

  @override
  bool operator ==(Object other) => other is Episode && other.id == id;
  
  @override
  int get hashCode => id.hashCode;
}

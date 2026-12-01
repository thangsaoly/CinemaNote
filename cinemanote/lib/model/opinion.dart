class Opinion {
  final int? rating;  
  final String? review; 

  const Opinion({this.rating, this.review});

  bool get isEmpty => rating == null && review == null;
}
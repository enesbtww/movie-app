class Movie {
  final String id;
  final String title;
  final String imageUrl;
  final double rating;
  final String description;
  final String genre;
  bool isFavorited;

  Movie({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.rating,
    required this.description,
    required this.genre,
    this.isFavorited = false,
  });
}
import 'genre.dart';

/// Detailed movie model from GET /movie/{id}
class MovieDetail {
  final int id;
  final String? title;
  final String? originalTitle;
  final String? overview;
  final String? tagline;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int? voteCount;
  final String? releaseDate;
  final int? runtime;
  final String? status;
  final String? originalLanguage;
  final double? popularity;
  final bool adult;
  final List<Genre> genres;
  final int? budget;
  final int? revenue;
  final String? homepage;

  MovieDetail({
    required this.id,
    this.title,
    this.originalTitle,
    this.overview,
    this.tagline,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    this.voteCount,
    this.releaseDate,
    this.runtime,
    this.status,
    this.originalLanguage,
    this.popularity,
    required this.adult,
    this.genres = const [],
    this.budget,
    this.revenue,
    this.homepage,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final genresJson = json['genres'] as List<dynamic>? ?? [];
    return MovieDetail(
      id: json['id'] as int,
      title: json['title'] as String?,
      originalTitle: json['original_title'] as String?,
      overview: json['overview'] as String?,
      tagline: json['tagline'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: json['vote_count'] as int?,
      releaseDate: json['release_date'] as String?,
      runtime: json['runtime'] as int?,
      status: json['status'] as String?,
      originalLanguage: json['original_language'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble(),
      adult: json['adult'] as bool? ?? false,
      genres: genresJson
          .whereType<Map<String, dynamic>>()
          .map(Genre.fromJson)
          .toList(),
      budget: json['budget'] as int?,
      revenue: json['revenue'] as int?,
      homepage: json['homepage'] as String?,
    );
  }

  /// Get poster URL
  String? getPosterUrl({String size = 'w500'}) {
    return posterPath != null
        ? 'https://image.tmdb.org/t/p/$size$posterPath'
        : null;
  }

  /// Get backdrop URL
  String? getBackdropUrl({String size = 'w1280'}) {
    return backdropPath != null
        ? 'https://image.tmdb.org/t/p/$size$backdropPath'
        : null;
  }
}

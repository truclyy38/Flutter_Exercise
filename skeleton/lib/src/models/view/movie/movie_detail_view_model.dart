import 'movie_view_model.dart';

/// Cast member ViewModel — only fields needed by the UI
class CastMemberViewModel {
  final int id;
  final String name;
  final String? character;
  final String? profilePath;

  const CastMemberViewModel({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
  });

  String? getProfileUrl({String size = 'w185'}) {
    return profilePath != null
        ? 'https://image.tmdb.org/t/p/$size$profilePath'
        : null;
  }
}

/// Genre ViewModel
class GenreViewModel {
  final int id;
  final String name;

  const GenreViewModel({required this.id, required this.name});
}

/// Full movie detail ViewModel — the UI layer representation
class MovieDetailViewModel {
  final int id;
  final String title;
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
  final List<GenreViewModel> genres;
  final List<CastMemberViewModel> cast;
  final List<MovieViewModel> recommendations;

  const MovieDetailViewModel({
    required this.id,
    required this.title,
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
    this.genres = const [],
    this.cast = const [],
    this.recommendations = const [],
  });

  String? getPosterUrl({String size = 'w500'}) {
    return posterPath != null
        ? 'https://image.tmdb.org/t/p/$size$posterPath'
        : null;
  }

  String? getBackdropUrl({String size = 'w1280'}) {
    return backdropPath != null
        ? 'https://image.tmdb.org/t/p/$size$backdropPath'
        : null;
  }

  /// Release year only (e.g. "2024")
  String? get releaseYear {
    if (releaseDate == null || releaseDate!.length < 4) return null;
    return releaseDate!.substring(0, 4);
  }

  /// Human-readable runtime (e.g. "2h 15m")
  String? get runtimeFormatted {
    if (runtime == null || runtime == 0) return null;
    final hours = runtime! ~/ 60;
    final minutes = runtime! % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  /// Rating out of 10, formatted to 1 decimal place
  String get ratingFormatted => voteAverage.toStringAsFixed(1);
}

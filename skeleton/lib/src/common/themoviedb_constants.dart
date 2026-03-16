import 'secret_config.dart';

/// TheMovieDB API Constants
/// API Documentation: https://developer.themoviedb.org/docs/getting-started
/// Secrets (apiKey, readAccessToken, accountId) are loaded at runtime from
/// assets/config/secret.json via [SecretConfig].
abstract class TheMovieDBConstants {
  // API Configuration
  static const String apiBaseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  // Secrets — resolved at runtime from secret.json
  static String get apiKey => SecretConfig.apiKey;
  static String get apiReadAccessToken => SecretConfig.readAccessToken;
  static String get accountId => SecretConfig.accountId;

  // API Endpoints
  static const String movieNowPlaying = '/movie/now_playing';
  static const String moviePopular = '/movie/popular';
  static const String movieTopRated = '/movie/top_rated';
  static const String movieUpcoming = '/movie/upcoming';
  static const String movieDetails = '/movie';
  static String get accountLists => '/account/${SecretConfig.accountId}/lists';

  // Query Parameters
  static const String paramApiKey = 'api_key';
  static const String paramPage = 'page';
  static const String paramLanguage = 'language';
  static const String paramRegion = 'region';

  // Image Sizes
  static const String imageSizeSmall = 'w342';
  static const String imageSizeMedium = 'w500';
  static const String imageSizeLarge = 'w780';
  static const String imageSizeXLarge = 'w1280';
}

/// Movie category enum for different types
enum MovieCategory {
  nowPlaying('movies.now_playing', TheMovieDBConstants.movieNowPlaying),
  popular('movies.popular', TheMovieDBConstants.moviePopular),
  topRated('movies.top_rated', TheMovieDBConstants.movieTopRated),
  upcoming('movies.upcoming', TheMovieDBConstants.movieUpcoming);

  final String localizationKey;
  final String endpoint;

  const MovieCategory(this.localizationKey, this.endpoint);
}

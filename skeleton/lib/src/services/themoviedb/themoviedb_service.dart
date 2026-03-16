import 'dart:convert';

import 'package:dio/dio.dart';

import '../../base/services/base_service.dart';
import '../../common/themoviedb_constants.dart';
import '../../models/service/lists/account_lists_response.dart';
import '../../models/service/movie/credits_response.dart';
import '../../models/service/movie/movie_detail.dart';
import '../../models/service/movie/movies_response.dart';

/// Abstract interface for TheMovieDB API calls
abstract class TheMovieDBService extends BaseService {
  TheMovieDBService(super.restUtils);

  /// Get movies by category (now playing, popular, top rated, upcoming)
  Future<MoviesResponse> getMoviesByCategory(
    MovieCategory category, {
    int page = 1,
    String language = 'en-US',
  });

  /// Get now playing movies
  Future<MoviesResponse> getNowPlayingMovies({
    int page = 1,
    String language = 'en-US',
  });

  /// Get popular movies
  Future<MoviesResponse> getPopularMovies({
    int page = 1,
    String language = 'en-US',
  });

  /// Get top rated movies
  Future<MoviesResponse> getTopRatedMovies({
    int page = 1,
    String language = 'en-US',
  });

  /// Get upcoming movies
  Future<MoviesResponse> getUpcomingMovies({
    int page = 1,
    String language = 'en-US',
  });

  /// Get account lists
  Future<AccountListsResponse> getAccountLists({int page = 1});

  /// Get detailed information for a single movie
  Future<MovieDetail> getMovieDetail(
    int movieId, {
    String language = 'en-US',
  });

  /// Get cast & crew for a single movie
  Future<CreditsResponse> getMovieCredits(
    int movieId, {
    String language = 'en-US',
  });

  /// Get movie recommendations based on a movie
  Future<MoviesResponse> getMovieRecommendations(
    int movieId, {
    String language = 'en-US',
  });
}

/// Implementation of TheMovieDB service
class TheMovieDBServiceImpl extends TheMovieDBService {
  TheMovieDBServiceImpl(super.restUtils);

  // Dedicated Dio instance for account-level calls (uses TMDB Read Access Token).
  // Lazy so it is built after SecretConfig.load() has run.
  Dio? _tmdbDioInstance;
  Dio get _tmdbDio {
    return _tmdbDioInstance ??= Dio(
      BaseOptions(
        baseUrl: TheMovieDBConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
        contentType: Headers.jsonContentType,
        headers: {
          'Authorization': 'Bearer ${TheMovieDBConstants.apiReadAccessToken}',
          'accept': 'application/json',
        },
      ),
    );
  }

  @override
  Future<MoviesResponse> getMoviesByCategory(
    MovieCategory category, {
    int page = 1,
    String language = 'en-US',
  }) async {
    try {
      final response = await _tmdbDio.get<String>(
        category.endpoint,
        queryParameters: {
          TheMovieDBConstants.paramPage: page,
          'language': language,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonData =
            json.decode(response.data!) as Map<String, dynamic>;
        return MoviesResponse.fromJson(jsonData);
      }
      throw Exception('Failed to load movies (${response.statusCode})');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MoviesResponse> getNowPlayingMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return getMoviesByCategory(
      MovieCategory.nowPlaying,
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getPopularMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return getMoviesByCategory(
      MovieCategory.popular,
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getTopRatedMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return getMoviesByCategory(
      MovieCategory.topRated,
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getUpcomingMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return getMoviesByCategory(
      MovieCategory.upcoming,
      page: page,
      language: language,
    );
  }

  @override
  Future<AccountListsResponse> getAccountLists({int page = 1}) async {
    try {
      final response = await _tmdbDio.get<String>(
        TheMovieDBConstants.accountLists,
        queryParameters: {TheMovieDBConstants.paramPage: page},
      );
      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonData =
            json.decode(response.data!) as Map<String, dynamic>;
        return AccountListsResponse.fromJson(jsonData);
      }
      throw Exception('Failed to load account lists (${response.statusCode})');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MovieDetail> getMovieDetail(
    int movieId, {
    String language = 'en-US',
  }) async {
    try {
      final response = await _tmdbDio.get<String>(
        '${TheMovieDBConstants.movieDetails}/$movieId',
        queryParameters: {'language': language},
      );
      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonData =
            json.decode(response.data!) as Map<String, dynamic>;
        return MovieDetail.fromJson(jsonData);
      }
      throw Exception('Failed to load movie detail (${response.statusCode})');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<CreditsResponse> getMovieCredits(
    int movieId, {
    String language = 'en-US',
  }) async {
    try {
      final response = await _tmdbDio.get<String>(
        '${TheMovieDBConstants.movieDetails}/$movieId/credits',
        queryParameters: {'language': language},
      );
      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonData =
            json.decode(response.data!) as Map<String, dynamic>;
        return CreditsResponse.fromJson(jsonData);
      }
      throw Exception('Failed to load movie credits (${response.statusCode})');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MoviesResponse> getMovieRecommendations(
    int movieId, {
    String language = 'en-US',
  }) async {
    try {
      final response = await _tmdbDio.get<String>(
        '${TheMovieDBConstants.movieDetails}/$movieId/recommendations',
        queryParameters: {'language': language, 'page': 1},
      );
      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> jsonData =
            json.decode(response.data!) as Map<String, dynamic>;
        return MoviesResponse.fromJson(jsonData);
      }
      throw Exception(
          'Failed to load recommendations (${response.statusCode})');
    } catch (e) {
      rethrow;
    }
  }
}


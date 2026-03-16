import '../../common/themoviedb_constants.dart';
import '../../models/service/movie/credits_response.dart';
import '../../models/service/movie/movie_detail.dart';
import '../../models/service/movie/movies_response.dart';
import '../../models/view/movie/movie_detail_view_model.dart';
import '../../models/view/movie/movie_mapper.dart';
import '../../services/themoviedb/themoviedb_service.dart';
import 'movies_repository.dart';

/// Implementation of MoviesRepository
class MoviesRepositoryImpl implements MoviesRepository {
  final TheMovieDBService _theMovieDBService;

  MoviesRepositoryImpl(this._theMovieDBService);

  @override
  Future<MoviesResponse> getMoviesByCategory(
    MovieCategory category, {
    int page = 1,
    String language = 'en-US',
  }) {
    return _theMovieDBService.getMoviesByCategory(
      category,
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getNowPlayingMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return _theMovieDBService.getNowPlayingMovies(
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getPopularMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return _theMovieDBService.getPopularMovies(
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getTopRatedMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return _theMovieDBService.getTopRatedMovies(
      page: page,
      language: language,
    );
  }

  @override
  Future<MoviesResponse> getUpcomingMovies({
    int page = 1,
    String language = 'en-US',
  }) {
    return _theMovieDBService.getUpcomingMovies(
      page: page,
      language: language,
    );
  }

  @override
  Future<MovieDetailViewModel> getMovieDetailWithCast(
    int movieId, {
    String language = 'en-US',
  }) async {
    final results = await Future.wait<Object>([
      _theMovieDBService.getMovieDetail(movieId, language: language),
      _theMovieDBService.getMovieCredits(movieId, language: language),
      _theMovieDBService
          .getMovieRecommendations(movieId, language: language)
          .catchError((_) => MoviesResponse()),
    ]);

    final detail = results[0] as MovieDetail;
    final credits = results[1] as CreditsResponse;
    final recommendationsResp = results[2] as MoviesResponse;
    final mapper = MovieMapper();

    return MovieDetailViewModel(
      id: detail.id,
      title: detail.title ?? detail.originalTitle ?? '',
      originalTitle: detail.originalTitle,
      overview: detail.overview,
      tagline: detail.tagline,
      posterPath: detail.posterPath,
      backdropPath: detail.backdropPath,
      voteAverage: detail.voteAverage,
      voteCount: detail.voteCount,
      releaseDate: detail.releaseDate,
      runtime: detail.runtime,
      status: detail.status,
      genres: detail.genres
          .map((g) => GenreViewModel(id: g.id, name: g.name))
          .toList(),
      cast: credits.cast
          .take(15)
          .map(
            (c) => CastMemberViewModel(
              id: c.id,
              name: c.name,
              character: c.character,
              profilePath: c.profilePath,
            ),
          )
          .toList(),
      recommendations: (recommendationsResp.results ?? [])
          .take(10)
          .map(mapper.call)
          .toList(),
    );
  }
}

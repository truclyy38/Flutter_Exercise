import 'dart:developer' as developer;

import '../../base/bloc/base_cubit.dart';
import '../../repositories/movies/movies_repository.dart';
import 'movie_detail_state.dart';

/// BLoC for managing movie detail data and state
class MovieDetailCubit extends BaseCubit<MovieDetailState> {
  MovieDetailCubit(this._moviesRepository) : super(const MovieDetailInitial());

  final MoviesRepository _moviesRepository;

  Future<void> loadMovieDetail(int movieId) async {
    try {
      loadingSink.add(true);
      emit(const MovieDetailLoading());

      final detail = await _moviesRepository.getMovieDetailWithCast(movieId);
      emit(MovieDetailLoaded(detail: detail));
    } catch (e, stackTrace) {
      developer.log(
        'Load movie detail error',
        error: e,
        stackTrace: stackTrace,
      );
      final message = e.toString();
      emit(MovieDetailError(message: message));
      errorSink.add(message);
    } finally {
      loadingSink.add(false);
    }
  }
}

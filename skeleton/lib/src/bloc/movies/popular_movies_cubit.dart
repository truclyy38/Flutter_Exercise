import '../../repositories/movies/movies_repository.dart';
import 'movies_cubit.dart';

/// Thin wrapper around MoviesCubit used exclusively for the "Popular"
/// section so both cubits can be provided simultaneously without
/// type collision.
class PopularMoviesCubit extends MoviesCubit {
  PopularMoviesCubit(MoviesRepository moviesRepository)
      : super(moviesRepository);
}

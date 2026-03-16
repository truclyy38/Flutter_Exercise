import '../../models/view/movie/movie_detail_view_model.dart';

/// States for the movie detail screen
abstract class MovieDetailState {
  const MovieDetailState();
}

class MovieDetailInitial extends MovieDetailState {
  const MovieDetailInitial();
}

class MovieDetailLoading extends MovieDetailState {
  const MovieDetailLoading();
}

class MovieDetailLoaded extends MovieDetailState {
  final MovieDetailViewModel detail;

  const MovieDetailLoaded({required this.detail});
}

class MovieDetailError extends MovieDetailState {
  final String message;

  const MovieDetailError({this.message = ''});
}

extension MovieDetailStateX on MovieDetailState {
  T maybeWhen<T>({
    T Function()? initial,
    T Function()? loading,
    T Function(MovieDetailViewModel detail)? loaded,
    T Function(String message)? error,
    required T Function() orElse,
  }) {
    if (this is MovieDetailInitial) return initial?.call() ?? orElse();
    if (this is MovieDetailLoading) return loading?.call() ?? orElse();
    if (this is MovieDetailLoaded) {
      final s = this as MovieDetailLoaded;
      return loaded?.call(s.detail) ?? orElse();
    }
    if (this is MovieDetailError) {
      final s = this as MovieDetailError;
      return error?.call(s.message) ?? orElse();
    }
    return orElse();
  }
}

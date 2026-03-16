import '../../models/view/lists/list_view_model.dart';

abstract class ListsState {
  const ListsState();
}

class ListsInitial extends ListsState {
  const ListsInitial();
}

class ListsLoading extends ListsState {
  const ListsLoading();
}

class ListsLoaded extends ListsState {
  final List<ListViewModel> lists;
  final int currentPage;
  final int totalPages;
  final bool hasMorePages;

  const ListsLoaded({
    required this.lists,
    required this.currentPage,
    required this.totalPages,
    required this.hasMorePages,
  });
}

class ListsPaginationLoading extends ListsState {
  final List<ListViewModel> previousLists;
  final int currentPage;

  const ListsPaginationLoading({
    required this.previousLists,
    required this.currentPage,
  });
}

class ListsError extends ListsState {
  final String message;
  const ListsError({this.message = ''});
}

extension ListsStateX on ListsState {
  T maybeWhen<T>({
    T Function()? loading,
    T Function(List<ListViewModel> lists, int currentPage, int totalPages,
            bool hasMorePages)?
        loaded,
    T Function(List<ListViewModel> previousLists, int currentPage)?
        paginationLoading,
    T Function(String message)? error,
    required T Function() orElse,
  }) {
    if (this is ListsLoading) {
      return loading?.call() ?? orElse();
    } else if (this is ListsLoaded) {
      final s = this as ListsLoaded;
      return loaded?.call(
              s.lists, s.currentPage, s.totalPages, s.hasMorePages) ??
          orElse();
    } else if (this is ListsPaginationLoading) {
      final s = this as ListsPaginationLoading;
      return paginationLoading?.call(s.previousLists, s.currentPage) ??
          orElse();
    } else if (this is ListsError) {
      final s = this as ListsError;
      return error?.call(s.message) ?? orElse();
    }
    return orElse();
  }
}

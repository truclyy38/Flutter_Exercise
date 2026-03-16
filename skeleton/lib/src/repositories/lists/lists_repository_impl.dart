import '../../models/service/lists/account_lists_response.dart';
import '../../services/themoviedb/themoviedb_service.dart';
import 'lists_repository.dart';

class ListsRepositoryImpl implements ListsRepository {
  final TheMovieDBService _theMovieDBService;

  ListsRepositoryImpl(this._theMovieDBService);

  @override
  Future<AccountListsResponse> getAccountLists({int page = 1}) {
    return _theMovieDBService.getAccountLists(page: page);
  }
}

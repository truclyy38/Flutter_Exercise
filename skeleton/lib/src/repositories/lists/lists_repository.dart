import '../../models/service/lists/account_lists_response.dart';

/// Repository interface for TMDB account lists
abstract class ListsRepository {
  Future<AccountListsResponse> getAccountLists({int page = 1});
}

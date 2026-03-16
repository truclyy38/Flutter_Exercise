import '../../../base/mapping/base_mapping.dart';
import '../../service/lists/account_list.dart';
import 'list_view_model.dart';

/// Mapper from AccountList (service model) to ListViewModel (view model)
class ListMapper extends Mapper<AccountList, ListViewModel> {
  @override
  ListViewModel call(AccountList list) {
    return ListViewModel(
      id: list.id,
      name: list.name,
      description: list.description,
      posterPath: list.posterPath,
      itemCount: list.itemCount,
      listType: list.listType,
    );
  }
}

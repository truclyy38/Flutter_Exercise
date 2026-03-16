import 'account_list.dart';

/// Paginated account lists response from TMDB API
class AccountListsResponse {
  final int page;
  final List<AccountList> results;
  final int totalPages;
  final int totalResults;

  AccountListsResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory AccountListsResponse.fromJson(Map<String, dynamic> json) =>
      AccountListsResponse(
        page: json['page'] as int? ?? 1,
        results: (json['results'] as List<dynamic>?)
                ?.map((e) =>
                    AccountList.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        totalPages: json['total_pages'] as int? ?? 0,
        totalResults: json['total_results'] as int? ?? 0,
      );

  @override
  String toString() =>
      'AccountListsResponse(page: $page, results: ${results.length}, totalPages: $totalPages)';
}

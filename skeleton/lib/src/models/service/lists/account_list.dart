/// Single account list item from TMDB API
class AccountList {
  final int id;
  final String name;
  final String? description;
  final String? posterPath;
  final int favoriteCount;
  final int itemCount;
  final String? iso6391;
  final String? listType;

  AccountList({
    required this.id,
    required this.name,
    this.description,
    this.posterPath,
    required this.favoriteCount,
    required this.itemCount,
    this.iso6391,
    this.listType,
  });

  factory AccountList.fromJson(Map<String, dynamic> json) => AccountList(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        description: json['description'] as String?,
        posterPath: json['poster_path'] as String?,
        favoriteCount: json['favorite_count'] as int? ?? 0,
        itemCount: json['item_count'] as int? ?? 0,
        iso6391: json['iso_639_1'] as String?,
        listType: json['list_type'] as String?,
      );

  @override
  String toString() => 'AccountList(id: $id, name: $name, itemCount: $itemCount)';
}

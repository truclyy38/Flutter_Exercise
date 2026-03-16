/// ViewModel for a TMDB account list (presentation layer)
class ListViewModel {
  final int id;
  final String name;
  final String? description;
  final String? posterPath;
  final int itemCount;
  final String? listType;

  const ListViewModel({
    required this.id,
    required this.name,
    this.description,
    this.posterPath,
    required this.itemCount,
    this.listType,
  });

  String? getPosterUrl({String size = 'w342'}) {
    return posterPath != null
        ? 'https://image.tmdb.org/t/p/$size$posterPath'
        : null;
  }

  @override
  String toString() =>
      'ListViewModel(id: $id, name: $name, itemCount: $itemCount)';
}

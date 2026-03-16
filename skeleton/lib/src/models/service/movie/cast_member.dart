/// A single cast member from the movie credits endpoint
class CastMember {
  final int id;
  final String name;
  final String? character;
  final String? profilePath;
  final int order;

  CastMember({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
    required this.order,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      character: json['character'] as String?,
      profilePath: json['profile_path'] as String?,
      order: json['order'] as int? ?? 0,
    );
  }

  /// Full profile image URL
  String? getProfileUrl({String size = 'w185'}) {
    return profilePath != null
        ? 'https://image.tmdb.org/t/p/$size$profilePath'
        : null;
  }
}

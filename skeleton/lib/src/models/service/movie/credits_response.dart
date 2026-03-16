import 'cast_member.dart';

/// Credits response from GET /movie/{id}/credits
class CreditsResponse {
  final int id;
  final List<CastMember> cast;

  CreditsResponse({required this.id, required this.cast});

  factory CreditsResponse.fromJson(Map<String, dynamic> json) {
    final castJson = json['cast'] as List<dynamic>? ?? [];
    return CreditsResponse(
      id: json['id'] as int? ?? 0,
      cast: castJson
          .whereType<Map<String, dynamic>>()
          .map(CastMember.fromJson)
          .toList(),
    );
  }
}

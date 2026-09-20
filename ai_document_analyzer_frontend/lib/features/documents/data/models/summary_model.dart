

class SummaryResponse {
  final int id;
  final String summary;
  final bool cached;

  const SummaryResponse({
    required this.id,
    required this.summary,
    required this.cached,
  });

  factory SummaryResponse.fromJson(Map<String, dynamic> json) {
    return SummaryResponse(
      id: json['id'] as int,
      summary: json['summary'] as String,
      cached: json['cached'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'summary': summary,
      'cached': cached,
    };
  }
}
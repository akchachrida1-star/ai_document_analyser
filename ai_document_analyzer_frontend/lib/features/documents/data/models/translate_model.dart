

class TranslationResponse {
  final int id;
  final String targetLanguage;
  final String translation;

  const TranslationResponse({
    required this.id,
    required this.targetLanguage,
    required this.translation,
  });

  factory TranslationResponse.fromJson(Map<String, dynamic> json) {
    return TranslationResponse(
      id: json['id'] as int,
      targetLanguage: json['target_language'] as String,
      translation: json['translation'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'target_language': targetLanguage,
      'translation': translation,
    };
  }
}
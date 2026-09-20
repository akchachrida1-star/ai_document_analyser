class DocumentAnalyseResult {
  final int id;
  final String status;
  final String? extractedText;
  final String? errorMessage;
  final int charCount;

  const DocumentAnalyseResult({
    required this.id,
    required this.status,
    this.extractedText,
    this.errorMessage,
    this.charCount = 0,
  });

  factory DocumentAnalyseResult.fromJson(Map<String, dynamic> json) {
    return DocumentAnalyseResult(
      id: json['id'] as int,
      status: json['status'] as String,
      extractedText: json['extracted_text'] as String?,
      errorMessage: json['error_message'] as String?,
      charCount: json['char_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'extracted_text': extractedText,
      'error_message': errorMessage,
      'char_count': charCount,
    };
  }
}



class AnalysisStats {
  final int totalAnalyses;
  final int successfulAnalyses;

  AnalysisStats({
    required this.totalAnalyses,
    required this.successfulAnalyses,
  });

  factory AnalysisStats.fromJson(Map<String, dynamic> json) {
    return AnalysisStats(
      totalAnalyses: json['total_analyses'],
      successfulAnalyses: json['successful_analyses'],
    );
  }
}
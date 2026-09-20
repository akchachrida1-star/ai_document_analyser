
import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/home/data/model/documents_analysis_stats.dart';

class DocumentAnalysisStats {
  final ApiClient _client;

  DocumentAnalysisStats(this._client);

  Future<AnalysisStats> getAnalysisStats() async {
    try{
      final response = await _client.dio.get('/documents/AnalysisStats');
      return AnalysisStats.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }


}
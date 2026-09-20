
import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/documents/data/models/summary_model.dart';
import 'package:ai_document_analyzer/features/documents/data/models/translate_model.dart';


/// Wraps /analyse/{document_id}/summarize and /translate.
/// Requires the document to already be extracted (status == "ready") —
/// call ExtractService.analyseDocument first, or these will 400.
class AnalyseService {
  final ApiClient _client;

  AnalyseService(this._client);

  /// [force] bypasses the cached summary and regenerates it.
  Future<SummaryResponse> summarizeDocument(
      int documentId, {
        bool force = false,
      }) async {
    try {
      final response = await _client.dio.post(
        '/analyse/$documentId/summarize',
        queryParameters: {'force': force},
      );
      return SummaryResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// Translations aren't cached server-side (unlike summaries) —
  /// every call re-runs the translation.
  Future<TranslationResponse> translateDocument(
      int documentId, {
        String targetLanguage = 'Arabic',
      }) async {
    try {
      final response = await _client.dio.post(
        '/analyse/$documentId/translate',
        queryParameters: {'target_language': targetLanguage},
      );
      return TranslationResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }
}
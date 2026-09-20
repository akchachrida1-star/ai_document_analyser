import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_analyse_results.dart';


/// Wraps POST /extract/{document_id}/analyse.
/// This must succeed (document status becomes "ready") before
/// summarize/translate can be called on the same document.
class ExtractService {
  final ApiClient _client;

  ExtractService(this._client);

  /// [force] bypasses the cached extraction and re-runs it
  /// (e.g. after a re-upload).
  Future<DocumentAnalyseResult> analyseDocument(
      int documentId, {
        bool force = false,
      }) async {
    try {
      final response = await _client.dio.post(
        '/extract/$documentId/analyse',
        queryParameters: {'force': force},
      );
      return DocumentAnalyseResult.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }
}
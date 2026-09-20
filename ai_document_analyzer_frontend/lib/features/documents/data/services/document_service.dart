import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:dio/dio.dart';

class DocumentService {
  final ApiClient _client;

  DocumentService(this._client);

  /// POST /documents/ - multipart upload.

  Future<Document> uploadDocument({
    required String title,
    required String fileName,
    required List<int> fileBytes,
    int? pages,
  }) async {
    try {
      final formData = FormData.fromMap({
        'title': title,
        if (pages != null) 'pages': pages,
        'file': MultipartFile.fromBytes(fileBytes, filename: fileName),
      });
      final response = await _client.dio.post('/documents/', data: formData);
      return Document.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<List<Document>> listDocuments({int skip = 0, int limit = 100}) async {
    try {
      final response = await _client.dio.get(
        '/documents/',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      return (response.data as List)
          .map((e) => Document.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<Document> getDocument(int documentId) async {
    try {
      final response = await _client.dio.get('/documents/$documentId');
      return Document.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<void> deleteDocument(int documentId) async {
    try {
      await _client.dio.delete('/documents/$documentId');
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }
}
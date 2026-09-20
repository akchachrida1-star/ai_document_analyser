import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/chat/data/models/chat_message.dart';
import 'package:ai_document_analyzer/features/chat/data/models/chat_session.dart';
import 'package:dio/dio.dart';

/// Talks to the /documents/{id}/chat/sessions and /chat/sessions/* endpoints.
/// Mirrors DocumentService's shape: takes ApiClient, uses its `dio` field,
/// rethrows DioExceptions as ApiException via ApiClient.unwrap so callers
/// only ever need `on ApiException catch (e)`.
class ChatService {
  final ApiClient _apiClient;

  ChatService(this._apiClient);

  // ---------- Sessions ----------

  Future<ChatSession> createSession(int documentId, {String? title}) async {
    try {
      final response = await _apiClient.dio.post(
        '/documents/$documentId/chat/sessions',
        data: {'title': title},
      );
      return ChatSession.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<List<ChatSession>> listSessions(int documentId) async {
    try {
      final response = await _apiClient.dio.get(
        '/documents/$documentId/chat/sessions',
      );
      final data = response.data as List<dynamic>;
      return data
          .map((json) => ChatSession.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<ChatSessionWithMessages> getSession(int sessionId) async {
    try {
      final response = await _apiClient.dio.get('/chat/sessions/$sessionId');
      return ChatSessionWithMessages.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<ChatSession> renameSession(int sessionId, String title) async {
    try {
      final response = await _apiClient.dio.patch(
        '/chat/sessions/$sessionId',
        data: {'title': title},
      );
      return ChatSession.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  Future<void> deleteSession(int sessionId) async {
    try {
      await _apiClient.dio.delete('/chat/sessions/$sessionId');
    } on DioException catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  // ---------- Messages ----------

  /// Sends a question and gets back both the persisted user message and
  /// the assistant's reply in one round trip (backend does this in one call).
  Future<ChatAskResponse> sendMessage(int sessionId, String content) async {
    try {
      final response = await _apiClient.dio.post(
        '/chat/sessions/$sessionId/messages',
        data: {'content': content},
      );
      return ChatAskResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.unwrap(e);
    }
  }
}
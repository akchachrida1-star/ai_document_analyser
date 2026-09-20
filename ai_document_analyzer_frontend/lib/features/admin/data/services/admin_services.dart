import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/admin/data/models/dashboard_stats.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';

/// Admin-only operations. Every call here targets the /admin/* namespace,
/// which the backend gates behind `get_current_admin` — distinct from
/// UserService, which only ever touches self-service, non-prefixed routes.
///
/// If a call in this file 403s, that's the backend correctly rejecting a
/// non-admin token — don't "fix" it by pointing these methods at the
/// regular /users or /documents routes instead.
class AdminService {
  final ApiClient _client;

  AdminService(this._client);

  static const String _base = '/admin';

  ///-----------------------USERS---------------------------------

  /// POST /admin/users/ - create a user (admin-initiated, e.g. staff accounts)
  Future<User> createUser(UserCreateRequest request) async {
    try {
      final response = await _client.dio.post('$_base/users/', data: request.toJson());
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// GET /admin/users/ - list all users
  Future<List<User>> listUsers({int skip = 0, int limit = 100}) async {
    try {
      final response = await _client.dio.get(
        '$_base/users/',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      return (response.data as List)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// GET /admin/users/{user_id} - fetch any user's full info
  Future<User> getUser(int userId) async {
    try {
      final response = await _client.dio.get('$_base/users/$userId');
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// PATCH /admin/users/{user_id}/ - update role/status fields
  /// (is_active, is_verified, is_admin) that self-service updates can't touch.
  Future<User> updateUser(int userId, AdminUserUpdateRequest request) async {
    try {
      final response = await _client.dio.patch('$_base/users/$userId/', data: request.toJson());
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// DELETE /admin/users/{user_id}
  Future<void> deleteUser(int userId) async {
    try {
      await _client.dio.delete('$_base/users/$userId');
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  ///-----------------------DOCUMENTS---------------------------------

  /// GET /admin/documents/ - list every user's documents
  Future<List<Document>> listAllDocuments({int skip = 0, int limit = 100}) async {
    try {
      final response = await _client.dio.get(
        '$_base/documents/',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      return (response.data as List)
          .map((e) => Document.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// GET /admin/documents/{document_id} - fetch any document, regardless of owner
  Future<Document> getDocument(int documentId) async {
    try {
      final response = await _client.dio.get('$_base/documents/$documentId');
      return Document.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// DELETE /admin/documents/{document_id} - delete any user's document
  Future<void> deleteDocument(int documentId) async {
    try {
      await _client.dio.delete('$_base/documents/$documentId');
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }



  /// DASHBOARD STATS

  Future<DashboardStats> getDashboardStats() async {
    try{
      final response = await _client.dio.get('$_base/dashboardStats/stats');
      return DashboardStats.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

}
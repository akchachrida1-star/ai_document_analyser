import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';


/// Client-facing user operations only.
/// GET /users/ (list all users) is intentionally NOT exposed here —
/// that's an admin/back-office operation, not something a regular
/// mobile client needs.
class UserService {
  final ApiClient _client;

  UserService(this._client);

  /// POST /users/ - registration. No auth token required yet.
  Future<User> register(UserCreateRequest request) async {
    try {
      final response = await _client.dio.post('/users/', data: request.toJson());
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// GET /users/{id} - fetch a profile (typically the logged-in user's own,
  /// using the id you got back from register()/login flow).
  Future<User> getUser(int userId) async {
    try {
      final response = await _client.dio.get('/users/$userId');
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// PUT /users/{id} - partial update, only non-null fields in
  /// UserUpdateRequest are sent.
  ///
  /// Note: the current backend route has no auth guard on this endpoint
  /// (no `current_user` dependency), so nothing stops a client from
  /// updating another user's id today. Worth tightening server-side —
  /// scope it to `current_user.id` there rather than relying on the
  /// client to "behave".
  Future<User> updateUser(int userId, UserUpdateRequest request) async {
    try {
      final response = await _client.dio.put('/users/$userId', data: request.toJson());
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }

  /// DELETE /users/{id} - same caveat as above: the backend doesn't
  /// currently scope this to the logged-in user either.
  Future<void> deleteAccount(int userId) async {
    try {
      await _client.dio.delete('/users/$userId');
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }
}
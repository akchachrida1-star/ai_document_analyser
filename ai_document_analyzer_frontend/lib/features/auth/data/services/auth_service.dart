import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/core/storage/token_storage.dart';
import 'package:ai_document_analyzer/features/auth/data/models/auth_model.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';

import 'package:dio/dio.dart';

/// Wraps POST /auth/token.
///
/// Note this endpoint expects form-urlencoded fields (OAuth2PasswordRequestForm),
/// not JSON — handled internally, callers just pass username/password.
class AuthService {
  final ApiClient _client;
  final TokenStorage _storage;

  AuthService(this._client, this._storage);

  /// Logs in, stores the resulting token on the shared ApiClient so every
  /// subsequent authenticated call automatically includes it, and persists
  /// it to secure storage so the session survives an app restart.
  Future<AuthToken> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post(
        '/auth/token',
        data: {
          'username': username, // FastAPI's OAuth2 form always uses "username"
          'password': password,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final token = AuthToken.fromJson(response.data as Map<String, dynamic>);
      _client.setAccessToken(token.accessToken);
      await _storage.save(token.accessToken);
      return token;
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }


  Future<AuthToken> register(UserCreateRequest user) async {
    try {
      final response = await _client.dio.post(
        '/auth/register',
        data: {
          'username': user.username,
          'email': user.email,
          'full_name': user.fullName,
          'password': user.password
        },

      );
      final token = AuthToken.fromJson(response.data as Map<String, dynamic>);
      _client.setAccessToken(token.accessToken);
      await _storage.save(token.accessToken);
      return token;
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }


  Future<User> getCurrentUser() async {
    try {
      final response = await _client.dio.get('/auth/me');
      return User.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.unwrap(e);
    }
  }




  /// Called once on app startup (via AuthController.checkAuthStatus) to
  /// rehydrate the shared ApiClient from whatever's in secure storage.
  /// Returns the token if one was found, null otherwise.
  Future<String?> loadPersistedToken() async {
    final token = await _storage.read();
    if (token != null) {
      _client.setAccessToken(token);
    }
    return token;
  }

  Future<void> logout() async {
    _client.setAccessToken(null);
    await _storage.clear();
  }
}
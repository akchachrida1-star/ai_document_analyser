import 'package:ai_document_analyzer/features/auth/data/models/auth_model.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:ai_document_analyzer/features/auth/data/services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;
  AuthRepository(this._authService);

  Future<AuthToken> login({
    required String username,
    required String password,
  }) {
    return _authService.login(username: username, password: password);
  }

  Future<AuthToken> register(UserCreateRequest request) {
    return _authService.register(request);
  }

  Future<User> getCurrentUser(){
    return _authService.getCurrentUser();
  }

  /// Returns true if a persisted token was found and restored onto ApiClient.
  Future<bool> tryRestoreSession() async {
    final token = await _authService.loadPersistedToken();
    return token != null;
  }

  Future<void> logout() => _authService.logout();
}
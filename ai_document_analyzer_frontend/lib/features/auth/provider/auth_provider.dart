import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:ai_document_analyzer/core/storage/token_storage.dart';
import 'package:ai_document_analyzer/features/auth/data/models/auth_model.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:ai_document_analyzer/features/auth/data/repository/auth_repository.dart';
import 'package:ai_document_analyzer/features/auth/data/services/auth_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// ---------- data layer ----------

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(authServiceProvider));
});

// ---------- presentation state ----------

enum AuthStatus { unknown, loading, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final AuthToken? token;
  final String? errorMessage;
  final User? user ;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.token,
    this.errorMessage,
    this.user
  });

  AuthState copyWith({
    AuthStatus? status,
    AuthToken? token,
    String? errorMessage,
    User? user
  }) {
    return AuthState(
      status: status ?? this.status,
      token: token ?? this.token,
      errorMessage: errorMessage,
      user: user ?? this.user
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(const AuthState()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final restored = await _authRepository.tryRestoreSession();
    if (restored) {
      await getCurrentUser(); // sets status + user together
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login({required String username, required String password}) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final token = await _authRepository.login(username: username, password: password);
      final user = await _authRepository.getCurrentUser(); // fetch before flipping status
      state = state.copyWith(status: AuthStatus.authenticated, token: token, user: user);
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: apiError.message);
    }
  }

  Future<void> register(UserCreateRequest request) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final token = await _authRepository.register(request);
      // no separate persistToken call needed — AuthService.register already saved it
      state = AuthState(status: AuthStatus.authenticated, token: token);
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: apiError.message);
    }
  }

  Future<User?> getCurrentUser() async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final currentUser = await _authRepository.getCurrentUser();
      state = state.copyWith(status: AuthStatus.authenticated, user: currentUser);
      return currentUser;
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: apiError.message);
      return null;
    }
  }

  Future<User?> refreshCurrentUser() async {
    try {
      final currentUser = await _authRepository.getCurrentUser();
      state = state.copyWith(user: currentUser);
      return currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});
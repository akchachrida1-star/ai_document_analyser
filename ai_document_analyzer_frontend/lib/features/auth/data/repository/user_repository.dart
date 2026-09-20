

import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:ai_document_analyzer/features/auth/data/services/user_service.dart';

/// Domain-facing user/account operations.
class UserRepository {
  final UserService _userService;

  UserRepository(this._userService);

  /// Also keeps the freshly registered/fetched user around locally so the
  /// app doesn't need to refetch it right after register()/getUser() calls
  /// elsewhere (e.g. to populate a profile screen).
  User? currentUser;

  Future<User> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    final user = await _userService.register(UserCreateRequest(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
    ));
    currentUser = user;
    return user;
  }

  Future<User> getUser(int userId) async {
    final user = await _userService.getUser(userId);
    currentUser = user;
    return user;
  }

  Future<User> updateUser(
      int userId, {
        String? username,
        String? email,
        String? fullName,
        String? password,
      }) async {
    final user = await _userService.updateUser(
      userId,
      UserUpdateRequest(
        username: username,
        email: email,
        fullName: fullName,
        password: password,
      ),
    );
    currentUser = user;
    return user;
  }

  Future<void> deleteAccount(int userId) async {
    await _userService.deleteAccount(userId);
    if (currentUser?.id == userId) currentUser = null;
  }
}
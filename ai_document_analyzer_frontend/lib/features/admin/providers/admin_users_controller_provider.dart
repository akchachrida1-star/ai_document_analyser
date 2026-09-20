import 'package:ai_document_analyzer/features/admin/data/repository/admin_repository.dart';
import 'package:ai_document_analyzer/features/admin/providers/admin_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:flutter_riverpod/legacy.dart';

enum AdminUsersStatus { initial, loading, loaded, error }

class AdminUsersState {
  final AdminUsersStatus status;
  final List<User> users;
  final String? errorMessage;

  const AdminUsersState({
    this.status = AdminUsersStatus.initial,
    this.users = const [],
    this.errorMessage,
  });

  AdminUsersState copyWith({
    AdminUsersStatus? status,
    List<User>? users,
    String? errorMessage,
  }) {
    return AdminUsersState(
      status: status ?? this.status,
      users: users ?? this.users,
      errorMessage: errorMessage,
    );
  }
}

class AdminUsersController extends StateNotifier<AdminUsersState> {
  final AdminRepository _adminRepository;

  AdminUsersController(this._adminRepository) : super(const AdminUsersState()) {
    loadUsers();
  }

  Future<void> loadUsers() async {
    state = state.copyWith(status: AdminUsersStatus.loading, errorMessage: null);
    try {
      final users = await _adminRepository.listUsers();
      state = state.copyWith(status: AdminUsersStatus.loaded, users: users);
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminUsersStatus.error, errorMessage: apiError.message);
    }
  }

  /// Toggles is_admin for a single user and updates local state in place —
  /// avoids refetching the whole list just to flip one flag.
  Future<void> toggleAdmin(User user) async {
    try {
      final updated = await _adminRepository.updateUser(user.id, isAdmin: !user.isAdmin);
      state = state.copyWith(
        users: [for (final u in state.users) if (u.id == user.id) updated else u],
      );
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminUsersStatus.error, errorMessage: apiError.message);
    }
  }

  Future<void> toggleActive(User user) async {
    try {
      final updated = await _adminRepository.updateUser(user.id, isActive: !user.isActive);
      state = state.copyWith(
        users: [for (final u in state.users) if (u.id == user.id) updated else u],
      );
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminUsersStatus.error, errorMessage: apiError.message);
    }
  }

  Future<void> deleteUser(int userId) async {
    try {
      await _adminRepository.deleteUser(userId);
      state = state.copyWith(users: state.users.where((u) => u.id != userId).toList());
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminUsersStatus.error, errorMessage: apiError.message);
    }
  }
}

final adminUsersControllerProvider =
StateNotifierProvider<AdminUsersController, AdminUsersState>((ref) {
  return AdminUsersController(ref.watch(adminRepositoryProvider));
});
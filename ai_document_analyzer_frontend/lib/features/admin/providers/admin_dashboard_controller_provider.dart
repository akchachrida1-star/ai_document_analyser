import 'package:ai_document_analyzer/features/admin/providers/admin_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:ai_document_analyzer/features/admin/data/models/dashboard_stats.dart';
import 'package:ai_document_analyzer/features/admin/data/repository/admin_repository.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:flutter_riverpod/legacy.dart';

enum AdminDashboardStatus { initial, loading, loaded, error }

class AdminDashboardState {
  final AdminDashboardStatus status;
  final DashboardStats? stats;
  final List<User> recentUsers;
  final String? errorMessage;

  const AdminDashboardState({
    this.status = AdminDashboardStatus.initial,
    this.stats,
    this.recentUsers = const [],
    this.errorMessage,
  });

  AdminDashboardState copyWith({
    AdminDashboardStatus? status,
    DashboardStats? stats,
    List<User>? recentUsers,
    String? errorMessage,
  }) {
    return AdminDashboardState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      recentUsers: recentUsers ?? this.recentUsers,
      errorMessage: errorMessage,
    );
  }
}

class AdminDashboardController extends StateNotifier<AdminDashboardState> {
  final AdminRepository _adminRepository;

  AdminDashboardController(this._adminRepository) : super(const AdminDashboardState()) {
    load();
  }

  /// Fetches stats and users in parallel — no reason to wait on one before
  /// starting the other, they're unrelated calls.
  ///
  /// "Recent users" isn't its own backend endpoint yet, so it's derived
  /// client-side: take listUsers(), sort by createdAt descending, keep the
  /// top 5. If the user list grows large, swap this for a dedicated
  /// `?sort=created_at&limit=5` backend query instead of fetching everyone.
  Future<void> load() async {
    state = state.copyWith(status: AdminDashboardStatus.loading, errorMessage: null);
    try {
      final results = await Future.wait([
        _adminRepository.getDashboardStats(),
        _adminRepository.listUsers(),
      ]);

      final stats = results[0] as DashboardStats;
      final allUsers = results[1] as List<User>;

      final recentUsers = [...allUsers]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      state = state.copyWith(
        status: AdminDashboardStatus.loaded,
        stats: stats,
        recentUsers: recentUsers.take(5).toList(),
      );
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminDashboardStatus.error, errorMessage: apiError.message);
    }
  }
}

final adminDashboardControllerProvider =
StateNotifierProvider<AdminDashboardController, AdminDashboardState>((ref) {
  return AdminDashboardController(ref.watch(adminRepositoryProvider));
});
import 'package:ai_document_analyzer/features/admin/data/models/dashboard_stats.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:ai_document_analyzer/features/admin/data/services/admin_services.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';

/// Domain-facing admin operations. Thin wrapper over AdminService —
/// exists so screens depend on a repository (consistent with
/// AuthRepository/UserRepository) rather than reaching into a service
/// directly, and so admin-only state/caching can live here later without
/// touching the UI layer.
class AdminRepository {
  final AdminService _adminService;

  AdminRepository(this._adminService);

  /// Locally cached list from the last successful listUsers()/listAllDocuments()
  /// call, so an admin dashboard doesn't need to refetch just to redraw after
  /// a local action (e.g. optimistic removal after delete).
  List<User> users = [];
  List<Document> documents = [];

  ///-----------------------USERS---------------------------------

  Future<User> createUser({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    final user = await _adminService.createUser(UserCreateRequest(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
    ));
    users = [...users, user];
    return user;
  }

  Future<List<User>> listUsers({int skip = 0, int limit = 100}) async {
    final result = await _adminService.listUsers(skip: skip, limit: limit);
    users = result;
    return result;
  }

  Future<User> getUser(int userId) async {
    return _adminService.getUser(userId);
  }

  Future<User> updateUser(
      int userId, {
        String? username,
        String? email,
        String? fullName,
        String? password,
        bool? isActive,
        bool? isVerified,
        bool? isAdmin,
      }) async {
    final updated = await _adminService.updateUser(
      userId,
      AdminUserUpdateRequest(
        username: username,
        email: email,
        fullName: fullName,
        password: password,
        isActive: isActive,
        isVerified: isVerified,
        isAdmin: isAdmin,
      ),
    );
    users = [
      for (final u in users) if (u.id == userId) updated else u,
    ];
    return updated;
  }

  Future<void> deleteUser(int userId) async {
    await _adminService.deleteUser(userId);
    users = users.where((u) => u.id != userId).toList();
  }

  ///-----------------------DOCUMENTS---------------------------------

  Future<List<Document>> listAllDocuments({int skip = 0, int limit = 100}) async {
    final result = await _adminService.listAllDocuments(skip: skip, limit: limit);
    documents = result;
    return result;
  }

  Future<Document> getDocument(int documentId) async {
    return _adminService.getDocument(documentId);
  }

  Future<void> deleteDocument(int documentId) async {
    await _adminService.deleteDocument(documentId);
    documents = documents.where((d) => d.id != documentId).toList();
  }

  Future<DashboardStats> getDashboardStats() async{
    return _adminService.getDashboardStats();
  }
}
import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:ai_document_analyzer/features/admin/data/repository/admin_repository.dart';
import 'package:ai_document_analyzer/features/admin/data/services/admin_services.dart';
import 'package:ai_document_analyzer/features/auth/provider/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService(ref.watch(apiClientProvider));
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(adminServiceProvider));
});

final currentUserIsAdminProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider).user?.isAdmin ?? false;
});
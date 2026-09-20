import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:ai_document_analyzer/features/auth/data/repository/user_repository.dart';
import 'package:ai_document_analyzer/features/auth/data/services/user_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



final userServiceProvider = Provider<UserService>((ref) {
  return UserService(ref.watch(apiClientProvider));
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.watch(userServiceProvider));
});
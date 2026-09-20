import 'package:ai_document_analyzer/features/admin/data/repository/admin_repository.dart';
import 'package:ai_document_analyzer/features/admin/providers/admin_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:flutter_riverpod/legacy.dart';

enum AdminDocumentsStatus { initial, loading, loaded, error }

class AdminDocumentsState {
  final AdminDocumentsStatus status;
  final List<Document> documents;
  final String? errorMessage;

  const AdminDocumentsState({
    this.status = AdminDocumentsStatus.initial,
    this.documents = const [],
    this.errorMessage,
  });

  AdminDocumentsState copyWith({
    AdminDocumentsStatus? status,
    List<Document>? documents,
    String? errorMessage,
  }) {
    return AdminDocumentsState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      errorMessage: errorMessage,
    );
  }
}

class AdminDocumentsController extends StateNotifier<AdminDocumentsState> {
  final AdminRepository _adminRepository;

  AdminDocumentsController(this._adminRepository) : super(const AdminDocumentsState()) {
    loadDocuments();
  }

  Future<void> loadDocuments() async {
    state = state.copyWith(status: AdminDocumentsStatus.loading, errorMessage: null);
    try {
      final documents = await _adminRepository.listAllDocuments();
      state = state.copyWith(status: AdminDocumentsStatus.loaded, documents: documents);
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminDocumentsStatus.error, errorMessage: apiError.message);
    }
  }

  Future<void> deleteDocument(int documentId) async {
    try {
      await _adminRepository.deleteDocument(documentId);
      state = state.copyWith(
        documents: state.documents.where((d) => d.id != documentId).toList(),
      );
    } catch (e) {
      final apiError = ApiClient.unwrap(e);
      state = state.copyWith(status: AdminDocumentsStatus.error, errorMessage: apiError.message);
    }
  }
}

final adminDocumentsControllerProvider =
StateNotifierProvider<AdminDocumentsController, AdminDocumentsState>((ref) {
  return AdminDocumentsController(ref.watch(adminRepositoryProvider));
});
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:ai_document_analyzer/features/documents/data/repository/document_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:ai_document_analyzer/features/documents/provider/document_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

enum UploadStatus { idle, uploading, extracting, success, error }

class UploadState {
  final UploadStatus status;
  final Document? document;
  final String? errorMessage;

  const UploadState({
    this.status = UploadStatus.idle,
    this.document,
    this.errorMessage,
  });

  bool get isBusy =>
      status == UploadStatus.uploading || status == UploadStatus.extracting;

  UploadState copyWith({
    UploadStatus? status,
    Document? document,
    String? errorMessage,
  }) {
    return UploadState(
      status: status ?? this.status,
      document: document ?? this.document,
      errorMessage: errorMessage,
    );
  }
}

class UploadController extends StateNotifier<UploadState> {
  final DocumentRepository _repository;

  UploadController(this._repository) : super(const UploadState());

  /// Uploads the file (bytes + filename — works on every platform), then
  /// runs extraction so the document lands in "ready" status.
  Future<void> uploadAndAnalyze({
    required String title,
    required String fileName,
    required List<int> fileBytes,
    int? pages,
  }) async {
    state = state.copyWith(status: UploadStatus.uploading, errorMessage: null);
    try {
      debugPrint('Uploading document: $title');
      final uploaded = await _repository.uploadDocument(
        title: title,
        fileName: fileName,
        fileBytes: fileBytes,
        pages: pages,
      );

      state = state.copyWith(status: UploadStatus.extracting, document: uploaded);
      debugPrint('Extracting document ${uploaded.id}');
      await _repository.extractText(uploaded.id);

      final ready = await _repository.getDocument(uploaded.id);
      state = UploadState(status: UploadStatus.success, document: ready);
    } catch (e, st) {
      debugPrint('Upload failed: $e');
      debugPrint('$st');
      state = UploadState(status: UploadStatus.error, errorMessage: '$e');
    }
  }

  void reset() => state = const UploadState();
}

final uploadControllerProvider = StateNotifierProvider<UploadController, UploadState>((ref) {
  return UploadController(ref.watch(documentRepositoryProvider));
});
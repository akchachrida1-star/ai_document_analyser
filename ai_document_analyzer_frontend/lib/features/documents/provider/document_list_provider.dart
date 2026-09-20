import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:ai_document_analyzer/features/documents/provider/document_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current user's documents (GET /documents/). autoDispose so the list
/// is refetched fresh whenever the documents page is reopened — e.g. after
/// uploading a new document elsewhere — rather than staying cached forever.
///
/// To refresh: `ref.invalidate(documentsListProvider)` or, inside a
/// RefreshIndicator, `await ref.refresh(documentsListProvider.future)`.
final documentsListProvider = FutureProvider.autoDispose<List<Document>>((ref) {
  return ref.watch(documentRepositoryProvider).listDocuments();
});
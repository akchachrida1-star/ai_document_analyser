import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:ai_document_analyzer/features/documents/data/repository/document_repository.dart';
import 'package:ai_document_analyzer/features/documents/data/services/analyse_service.dart';
import 'package:ai_document_analyzer/features/documents/data/services/document_service.dart';
import 'package:ai_document_analyzer/features/documents/data/services/extract_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final documentServiceProvider = Provider<DocumentService>((ref) {
  return DocumentService(ref.watch(apiClientProvider));
});

final extractServiceProvider = Provider<ExtractService>((ref) {
  return ExtractService(ref.watch(apiClientProvider));
});

final analyseServiceProvider = Provider<AnalyseService>((ref) {
  return AnalyseService(ref.watch(apiClientProvider));
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository(
    ref.watch(documentServiceProvider),
    ref.watch(extractServiceProvider),
    ref.watch(analyseServiceProvider),
  );
});
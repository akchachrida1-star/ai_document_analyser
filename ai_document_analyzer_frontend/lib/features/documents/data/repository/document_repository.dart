

import 'package:ai_document_analyzer/features/documents/data/models/document_analyse_results.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:ai_document_analyzer/features/documents/data/models/summary_model.dart';
import 'package:ai_document_analyzer/features/documents/data/models/translate_model.dart';
import 'package:ai_document_analyzer/features/documents/data/services/analyse_service.dart';
import 'package:ai_document_analyzer/features/documents/data/services/document_service.dart';
import 'package:ai_document_analyzer/features/documents/data/services/extract_service.dart';

/// Domain-facing document operations. Combines three services
/// (upload/list/get/delete, text extraction, and AI summarize/translate)
/// into one API since they all act on the same Document entity —
/// UI code shouldn't need to know these are three separate backend routers.
class DocumentRepository {
  final DocumentService _documentService;
  final ExtractService _extractService;
  final AnalyseService _analyseService;

  DocumentRepository(
      this._documentService,
      this._extractService,
      this._analyseService,
      );

  // ---------- CRUD ----------

  Future<Document> uploadDocument({
    required String title,
    required String fileName,
    required List<int> fileBytes,
    int? pages
  }) {
    return _documentService.uploadDocument(title: title, fileName: fileName, fileBytes: fileBytes);
  }

  Future<List<Document>> listDocuments({int skip = 0, int limit = 100}) {
    return _documentService.listDocuments(skip: skip, limit: limit);
  }

  Future<Document> getDocument(int documentId) {
    return _documentService.getDocument(documentId);
  }

  Future<void> deleteDocument(int documentId) {
    return _documentService.deleteDocument(documentId);
  }

  // ---------- Extraction / AI ----------

  Future<DocumentAnalyseResult> extractText(int documentId, {bool force = false}) {
    return _extractService.analyseDocument(documentId, force: force);
  }

  Future<SummaryResponse> summarize(int documentId, {bool force = false}) {
    return _analyseService.summarizeDocument(documentId, force: force);
  }

  Future<TranslationResponse> translate(
      int documentId, {
        String targetLanguage = 'Arabic',
      }) {
    return _analyseService.translateDocument(documentId, targetLanguage: targetLanguage);
  }

  /// Convenience: uploads a document and runs extraction immediately in
  /// one call, for the common "upload -> extract" flow.
  Future<Document> uploadAndExtract({
    required String title,
    required String fileName,
    required List<int> fileBytes,
  }) async {
    final doc = await uploadDocument(title: title, fileName: fileName, fileBytes: fileBytes);
    await extractText(doc.id);
    return getDocument(doc.id);
  }
}
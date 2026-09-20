import 'package:ai_document_analyzer/features/documents/data/models/document_analyse_results.dart';
import 'package:ai_document_analyzer/features/documents/data/models/summary_model.dart';
import 'package:ai_document_analyzer/features/documents/data/models/translate_model.dart';
import 'package:ai_document_analyzer/features/documents/data/repository/document_repository.dart';
import 'package:ai_document_analyzer/features/documents/provider/document_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Which result tab the user is looking at.
enum ResultTab { extracted, summary, translate }

class ResultsState {
  final AsyncValue<DocumentAnalyseResult> extraction;
  // null = not requested yet (tab hasn't been opened / button hasn't been pressed).
  final AsyncValue<SummaryResponse>? summary;
  final AsyncValue<TranslationResponse>? translation;
  final String targetLanguage;

  const ResultsState({
    this.extraction = const AsyncValue.loading(),
    this.summary,
    this.translation,
    this.targetLanguage = 'Arabic',
  });
}

class ResultsController extends StateNotifier<ResultsState> {
  final DocumentRepository _repository;
  final int documentId;

  ResultsController(this._repository, this.documentId)
      : super(const ResultsState()) {
    loadExtraction();
  }

  Future<void> loadExtraction({bool force = false}) async {
    state = ResultsState(
      extraction: const AsyncValue.loading(),
      summary: state.summary,
      translation: state.translation,
      targetLanguage: state.targetLanguage,
    );
    try {
      final result = await _repository.extractText(documentId, force: force);
      state = ResultsState(
        extraction: AsyncValue.data(result),
        summary: state.summary,
        translation: state.translation,
        targetLanguage: state.targetLanguage,
      );
    } catch (e, st) {
      state = ResultsState(
        extraction: AsyncValue.error(e, st),
        summary: state.summary,
        translation: state.translation,
        targetLanguage: state.targetLanguage,
      );
    }
  }

  Future<void> loadSummary({bool force = false}) async {
    state = ResultsState(
      extraction: state.extraction,
      summary: const AsyncValue.loading(),
      translation: state.translation,
      targetLanguage: state.targetLanguage,
    );
    try {
      final result = await _repository.summarize(documentId, force: force);
      state = ResultsState(
        extraction: state.extraction,
        summary: AsyncValue.data(result),
        translation: state.translation,
        targetLanguage: state.targetLanguage,
      );
    } catch (e, st) {
      state = ResultsState(
        extraction: state.extraction,
        summary: AsyncValue.error(e, st),
        translation: state.translation,
        targetLanguage: state.targetLanguage,
      );
    }
  }

  Future<void> loadTranslation({String? targetLanguage}) async {
    final language = targetLanguage ?? state.targetLanguage;
    state = ResultsState(
      extraction: state.extraction,
      summary: state.summary,
      translation: const AsyncValue.loading(),
      targetLanguage: language,
    );
    try {
      final result = await _repository.translate(
        documentId,
        targetLanguage: language,
      );
      state = ResultsState(
        extraction: state.extraction,
        summary: state.summary,
        translation: AsyncValue.data(result),
        targetLanguage: language,
      );
    } catch (e, st) {
      state = ResultsState(
        extraction: state.extraction,
        summary: state.summary,
        translation: AsyncValue.error(e, st),
        targetLanguage: language,
      );
    }
  }
}

final resultsControllerProvider = StateNotifierProvider.family<
    ResultsController, ResultsState, int>((ref, documentId) {
  return ResultsController(ref.watch(documentRepositoryProvider), documentId);
});
import 'package:ai_document_analyzer/core/providers/api_client_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart'; // swap for your actual http client

import 'package:ai_document_analyzer/features/home/data/model/documents_analysis_stats.dart';
import 'package:ai_document_analyzer/features/home/data/repository/analysis_stats_repository.dart';
import 'package:ai_document_analyzer/features/home/data/services/service_anlysis_stats.dart';

/// Replace with your app's shared Dio/http client provider if you already have one.
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(baseUrl: 'https://your-api.com'));
});

final documentAnalysisStatsServiceProvider = Provider<DocumentAnalysisStats>((ref) {
  return DocumentAnalysisStats(ref.watch(apiClientProvider));
});

final analysisStatsRepositoryProvider = Provider<AnalysisStatsRepository>((ref) {
  return AnalysisStatsRepository(ref.watch(documentAnalysisStatsServiceProvider));
});

/// Fetches stats once and caches the result. Call `ref.invalidate(analysisStatsProvider)`
/// anywhere to force a refresh.
final analysisStatsProvider = FutureProvider<AnalysisStats>((ref) {
  return ref.watch(analysisStatsRepositoryProvider).getAnalysisStats();
});
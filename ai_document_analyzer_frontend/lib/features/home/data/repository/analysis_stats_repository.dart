

import 'package:ai_document_analyzer/features/home/data/model/documents_analysis_stats.dart';
import 'package:ai_document_analyzer/features/home/data/services/service_anlysis_stats.dart';

class AnalysisStatsRepository {
  final DocumentAnalysisStats _documentAnalysisStats;

  AnalysisStatsRepository(this._documentAnalysisStats);

  Future<AnalysisStats> getAnalysisStats(){
    return _documentAnalysisStats.getAnalysisStats();
  }

}
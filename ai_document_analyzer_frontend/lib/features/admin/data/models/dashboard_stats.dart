


class DashboardStats {

  final int totalUsers ;
  final int totalAnalyses ;
  final int totalFailedAnalyses;
  final int totalSuccessfulAnalyses ;
  
  const DashboardStats({
  required this.totalUsers ,
  required this.totalAnalyses , 
    required this.totalFailedAnalyses,
    required this.totalSuccessfulAnalyses
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
        totalUsers: json['total_users'] as int,
        totalAnalyses: json['total_analyses'] as int,
        totalFailedAnalyses: json['failed_analyses'] as int,
        totalSuccessfulAnalyses: json['successful_analyses'] as int
    );
  }
  
  
  
}
import '../../../core/network/api_client.dart';

class SubjectBreakdown {
  final String subjectName;
  final String color;
  final int minutes;

  SubjectBreakdown({
    required this.subjectName,
    required this.color,
    required this.minutes,
  });

  factory SubjectBreakdown.fromJson(Map<String, dynamic> json) {
    return SubjectBreakdown(
      subjectName: json['subject_name'] as String,
      color: json['color'] as String? ?? '#4F46E5',
      minutes: json['minutes'] as int? ?? 0,
    );
  }
}

class WeeklyMetric {
  final String day;
  final int focusMinutes;

  WeeklyMetric({
    required this.day,
    required this.focusMinutes,
  });

  factory WeeklyMetric.fromJson(Map<String, dynamic> json) {
    return WeeklyMetric(
      day: json['day'] as String,
      focusMinutes: json['focus_minutes'] as int? ?? 0,
    );
  }
}

class AnalyticsData {
  final int totalFocusMinutes;
  final int completedTasksCount;
  final int completionRatePercent;
  final double plannedVsActualRatio;
  final List<SubjectBreakdown> subjectBreakdown;
  final List<WeeklyMetric> weeklyFocus;

  AnalyticsData({
    required this.totalFocusMinutes,
    required this.completedTasksCount,
    required this.completionRatePercent,
    required this.plannedVsActualRatio,
    required this.subjectBreakdown,
    required this.weeklyFocus,
  });

  factory AnalyticsData.fromJson(Map<String, dynamic> json) {
    return AnalyticsData(
      totalFocusMinutes: json['total_focus_minutes'] as int? ?? 0,
      completedTasksCount: json['completed_tasks_count'] as int? ?? 0,
      completionRatePercent: json['completion_rate_percent'] as int? ?? 0,
      plannedVsActualRatio: (json['planned_vs_actual_ratio'] as num? ?? 1.0).toDouble(),
      subjectBreakdown: (json['subject_breakdown'] as List? ?? [])
          .map((e) => SubjectBreakdown.fromJson(e as Map<String, dynamic>))
          .toList(),
      weeklyFocus: (json['weekly_focus'] as List? ?? [])
          .map((e) => WeeklyMetric.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static AnalyticsData defaultFallback() {
    return AnalyticsData(
      totalFocusMinutes: 480,
      completedTasksCount: 14,
      completionRatePercent: 82,
      plannedVsActualRatio: 0.95,
      subjectBreakdown: [
        SubjectBreakdown(subjectName: 'DSA & Algorithms', color: '#4F46E5', minutes: 210),
        SubjectBreakdown(subjectName: 'DBMS Systems', color: '#06B6D4', minutes: 150),
        SubjectBreakdown(subjectName: 'Flutter App Dev', color: '#10B981', minutes: 120),
      ],
      weeklyFocus: [
        WeeklyMetric(day: 'Mon', focusMinutes: 60),
        WeeklyMetric(day: 'Tue', focusMinutes: 90),
        WeeklyMetric(day: 'Wed', focusMinutes: 45),
        WeeklyMetric(day: 'Thu', focusMinutes: 120),
        WeeklyMetric(day: 'Fri', focusMinutes: 75),
        WeeklyMetric(day: 'Sat', focusMinutes: 30),
        WeeklyMetric(day: 'Sun', focusMinutes: 60),
      ],
    );
  }
}

class AnalyticsRepository {
  final ApiClient _apiClient;

  AnalyticsRepository(this._apiClient);

  Future<AnalyticsData> fetchAnalytics() async {
    try {
      final response = await _apiClient.dio.get('/analytics');
      return AnalyticsData.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      return AnalyticsData.defaultFallback();
    }
  }
}

import '../../../core/network/api_client.dart';
import '../domain/daily_plan.dart';

class PlannerRepository {
  final ApiClient _apiClient;

  PlannerRepository(this._apiClient);

  Future<DailyPlan?> getTodayPlan() async {
    try {
      final response = await _apiClient.dio.get('/planner/today');
      if (response.data == null) return null;
      return DailyPlan.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<DailyPlan> generatePlan({
    required int availableMinutes,
    int startHour = 9,
    int startMinute = 0,
  }) async {
    final response = await _apiClient.dio.post(
      '/planner/generate',
      data: {
        'total_available_minutes': availableMinutes,
        'start_hour': startHour,
        'start_minute': startMinute,
      },
    );
    return DailyPlan.fromJson(response.data as Map<String, dynamic>);
  }
}

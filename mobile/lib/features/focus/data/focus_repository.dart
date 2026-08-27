import '../../../core/network/api_client.dart';

class FocusRepository {
  final ApiClient _apiClient;

  FocusRepository(this._apiClient);

  Future<void> logFocusSession({
    String? taskId,
    required int plannedDurationMinutes,
    required int actualDurationMinutes,
    bool completed = true,
  }) async {
    await _apiClient.dio.post(
      '/focus/sessions',
      data: {
        'task_id': taskId,
        'planned_duration_minutes': plannedDurationMinutes,
        'actual_duration_minutes': actualDurationMinutes,
        'completed': completed,
      },
    );
  }
}

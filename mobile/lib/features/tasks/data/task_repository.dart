import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../domain/task.dart';
import '../domain/subject.dart';

class TaskRepository {
  final ApiClient _apiClient;
  static const String _cachedTasksKey = 'ff_cached_tasks';

  TaskRepository(this._apiClient);

  Future<List<Task>> fetchTasks({
    String? status,
    String? priority,
    String? search,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/tasks',
        queryParameters: {
          if (status != null) 'status': status,
          if (priority != null) 'priority': priority,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

      final list = (response.data as List)
          .map((item) => Task.fromJson(item as Map<String, dynamic>))
          .toList();

      // Cache tasks for offline fallback
      final prefs = await SharedPreferences.getInstance();
      final jsonList = list.map((t) => t.toJson()).toList();
      await prefs.setString(_cachedTasksKey, jsonEncode(jsonList));

      return list;
    } on DioException {
      // Offline fallback: load cached tasks
      return getCachedTasks();
    }
  }

  Future<List<Task>> getCachedTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedStr = prefs.getString(_cachedTasksKey);
    if (cachedStr == null) return [];
    try {
      final decoded = jsonDecode(cachedStr) as List;
      return decoded.map((item) => Task.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Task> createTask({
    required String title,
    String? description,
    String? subjectId,
    required TaskPriority priority,
    required int difficulty,
    required int estimatedMinutes,
    required DateTime deadline,
  }) async {
    final response = await _apiClient.dio.post(
      '/tasks',
      data: {
        'title': title,
        'description': description,
        'subject_id': subjectId,
        'priority': priority.name,
        'difficulty': difficulty,
        'estimated_minutes': estimatedMinutes,
        'deadline': deadline.toIso8601String(),
      },
    );
    return Task.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Task> updateTaskStatus(String taskId, TaskStatus status) async {
    final response = await _apiClient.dio.patch(
      '/tasks/$taskId',
      data: {
        'status': status.name,
      },
    );
    return Task.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteTask(String taskId) async {
    await _apiClient.dio.delete('/tasks/$taskId');
  }

  Future<List<Subject>> fetchSubjects() async {
    try {
      final response = await _apiClient.dio.get('/subjects');
      return (response.data as List)
          .map((item) => Subject.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<Subject> createSubject(String name, String color) async {
    final response = await _apiClient.dio.post(
      '/subjects',
      data: {'name': name, 'color': color},
    );
    return Subject.fromJson(response.data as Map<String, dynamic>);
  }

  // AI Feature Integration
  Future<Map<String, dynamic>> parseTaskPrompt(String prompt) async {
    final response = await _apiClient.dio.post(
      '/ai/parse-task',
      data: {'prompt': prompt},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> decomposeGoal(String goal) async {
    final response = await _apiClient.dio.post(
      '/ai/decompose-goal',
      data: {'goal': goal},
    );
    return response.data as Map<String, dynamic>;
  }
}

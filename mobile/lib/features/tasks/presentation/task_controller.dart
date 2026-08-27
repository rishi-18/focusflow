import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';
import '../domain/subject.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.watch(apiClientProvider));
});

class TaskState {
  final bool isLoading;
  final List<Task> tasks;
  final List<Subject> subjects;
  final String? filterStatus;
  final String? filterPriority;
  final String searchQuery;
  final String? error;

  TaskState({
    this.isLoading = false,
    this.tasks = const [],
    this.subjects = const [],
    this.filterStatus,
    this.filterPriority,
    this.searchQuery = '',
    this.error,
  });

  TaskState copyWith({
    bool? isLoading,
    List<Task>? tasks,
    List<Subject>? subjects,
    String? filterStatus,
    String? filterPriority,
    String? searchQuery,
    String? error,
  }) {
    return TaskState(
      isLoading: isLoading ?? this.isLoading,
      tasks: tasks ?? this.tasks,
      subjects: subjects ?? this.subjects,
      filterStatus: filterStatus ?? this.filterStatus,
      filterPriority: filterPriority ?? this.filterPriority,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }
}

class TaskController extends StateNotifier<TaskState> {
  final TaskRepository _repository;

  TaskController(this._repository) : super(TaskState()) {
    loadTasksAndSubjects();
  }

  Future<void> loadTasksAndSubjects() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final tasks = await _repository.fetchTasks(
        status: state.filterStatus,
        priority: state.filterPriority,
        search: state.searchQuery,
      );
      final subjects = await _repository.fetchSubjects();
      state = state.copyWith(isLoading: false, tasks: tasks, subjects: subjects);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFilterStatus(String? status) {
    state = state.copyWith(filterStatus: status);
    loadTasksAndSubjects();
  }

  void setFilterPriority(String? priority) {
    state = state.copyWith(filterPriority: priority);
    loadTasksAndSubjects();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadTasksAndSubjects();
  }

  Future<bool> createTask({
    required String title,
    String? description,
    String? subjectId,
    required TaskPriority priority,
    required int difficulty,
    required int estimatedMinutes,
    required DateTime deadline,
  }) async {
    try {
      await _repository.createTask(
        title: title,
        description: description,
        subjectId: subjectId,
        priority: priority,
        difficulty: difficulty,
        estimatedMinutes: estimatedMinutes,
        deadline: deadline,
      );
      await loadTasksAndSubjects();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleTaskStatus(Task task) async {
    final newStatus = task.status == TaskStatus.COMPLETED
        ? TaskStatus.TODO
        : TaskStatus.COMPLETED;
    await _repository.updateTaskStatus(task.id, newStatus);
    await loadTasksAndSubjects();
  }

  Future<void> deleteTask(String taskId) async {
    await _repository.deleteTask(taskId);
    await loadTasksAndSubjects();
  }

  Future<Subject?> createSubject(String name, String color) async {
    try {
      final subject = await _repository.createSubject(name, color);
      await loadTasksAndSubjects();
      return subject;
    } catch (_) {
      return null;
    }
  }
}

final taskControllerProvider = StateNotifierProvider<TaskController, TaskState>((ref) {
  return TaskController(ref.watch(taskRepositoryProvider));
});

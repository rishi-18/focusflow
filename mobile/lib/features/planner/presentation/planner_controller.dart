import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/planner_repository.dart';
import '../domain/daily_plan.dart';

final plannerRepositoryProvider = Provider<PlannerRepository>((ref) {
  return PlannerRepository(ref.watch(apiClientProvider));
});

class PlannerState {
  final bool isLoading;
  final DailyPlan? plan;
  final int selectedAvailableMinutes;
  final String? error;

  PlannerState({
    this.isLoading = false,
    this.plan,
    this.selectedAvailableMinutes = 180, // default 3 hours
    this.error,
  });

  PlannerState copyWith({
    bool? isLoading,
    DailyPlan? plan,
    int? selectedAvailableMinutes,
    String? error,
  }) {
    return PlannerState(
      isLoading: isLoading ?? this.isLoading,
      plan: plan ?? this.plan,
      selectedAvailableMinutes: selectedAvailableMinutes ?? this.selectedAvailableMinutes,
      error: error,
    );
  }
}

class PlannerController extends StateNotifier<PlannerState> {
  final PlannerRepository _repository;

  PlannerController(this._repository) : super(PlannerState()) {
    loadTodayPlan();
  }

  Future<void> loadTodayPlan() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plan = await _repository.getTodayPlan();
      state = state.copyWith(isLoading: false, plan: plan);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setSelectedAvailableMinutes(int minutes) {
    state = state.copyWith(selectedAvailableMinutes: minutes);
  }

  Future<void> generateSchedule() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plan = await _repository.generatePlan(
        availableMinutes: state.selectedAvailableMinutes,
      );
      state = state.copyWith(isLoading: false, plan: plan);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to generate schedule.');
    }
  }
}

final plannerControllerProvider = StateNotifierProvider<PlannerController, PlannerState>((ref) {
  return PlannerController(ref.watch(plannerRepositoryProvider));
});

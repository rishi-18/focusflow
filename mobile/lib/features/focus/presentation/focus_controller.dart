import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/focus_repository.dart';

final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  return FocusRepository(ref.watch(apiClientProvider));
});

class FocusTimerState {
  final bool isRunning;
  final bool isPaused;
  final int totalSeconds;
  final int remainingSeconds;
  final String? selectedTaskId;

  FocusTimerState({
    this.isRunning = false,
    this.isPaused = false,
    this.totalSeconds = 25 * 60, // default 25 min Pomodoro
    this.remainingSeconds = 25 * 60,
    this.selectedTaskId,
  });

  double get progress => totalSeconds > 0 ? (totalSeconds - remainingSeconds) / totalSeconds : 0.0;

  FocusTimerState copyWith({
    bool? isRunning,
    bool? isPaused,
    int? totalSeconds,
    int? remainingSeconds,
    String? selectedTaskId,
  }) {
    return FocusTimerState(
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      selectedTaskId: selectedTaskId ?? this.selectedTaskId,
    );
  }
}

class FocusController extends StateNotifier<FocusTimerState> {
  final FocusRepository _repository;
  Timer? _timer;

  FocusController(this._repository) : super(FocusTimerState());

  void setDuration(int minutes) {
    if (state.isRunning) return;
    final sec = minutes * 60;
    state = state.copyWith(totalSeconds: sec, remainingSeconds: sec);
  }

  void setSelectedTask(String? taskId) {
    state = state.copyWith(selectedTaskId: taskId);
  }

  void startTimer() {
    if (state.isRunning && !state.isPaused) return;
    
    state = state.copyWith(isRunning: true, isPaused: false);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        stopTimer(completed: true);
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    state = state.copyWith(isPaused: true);
  }

  Future<void> stopTimer({bool completed = false}) async {
    _timer?.cancel();
    final elapsedMinutes = ((state.totalSeconds - state.remainingSeconds) / 60).round();
    final plannedMinutes = (state.totalSeconds / 60).round();

    if (elapsedMinutes > 0) {
      try {
        await _repository.logFocusSession(
          taskId: state.selectedTaskId,
          plannedDurationMinutes: plannedMinutes,
          actualDurationMinutes: elapsedMinutes,
          completed: completed,
        );
      } catch (_) {}
    }

    state = FocusTimerState(
      totalSeconds: state.totalSeconds,
      remainingSeconds: state.totalSeconds,
      selectedTaskId: state.selectedTaskId,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final focusControllerProvider = StateNotifierProvider<FocusController, FocusTimerState>((ref) {
  return FocusController(ref.watch(focusRepositoryProvider));
});

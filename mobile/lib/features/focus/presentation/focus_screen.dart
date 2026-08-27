import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'focus_controller.dart';

class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key});

  String _formatTime(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(focusControllerProvider);
    final controller = ref.read(focusControllerProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Timer Duration Preset Chips
              if (!timerState.isRunning) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [15, 25, 45, 50].map((mins) {
                    final isSelected = (timerState.totalSeconds ~/ 60) == mins;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ChoiceChip(
                        label: Text('$mins min'),
                        selected: isSelected,
                        onSelected: (_) => controller.setDuration(mins),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 40),
              ],

              // Circular Countdown Timer Display
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: timerState.progress,
                        strokeWidth: 12,
                        backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(timerState.remainingSeconds),
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          timerState.isRunning
                              ? (timerState.isPaused ? 'PAUSED' : 'DEEP FOCUS')
                              : 'READY',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Control Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!timerState.isRunning) ...[
                    ElevatedButton.icon(
                      onPressed: () => controller.startTimer(),
                      icon: const Icon(Icons.play_arrow, size: 28),
                      label: const Text('Start Focus Session', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ] else ...[
                    IconButton.filledTonal(
                      iconSize: 32,
                      icon: Icon(timerState.isPaused ? Icons.play_arrow : Icons.pause),
                      onPressed: () {
                        if (timerState.isPaused) {
                          controller.startTimer();
                        } else {
                          controller.pauseTimer();
                        }
                      },
                    ),
                    const SizedBox(width: 24),
                    IconButton.filledTonal(
                      iconSize: 32,
                      icon: const Icon(Icons.stop),
                      color: Colors.redAccent,
                      onPressed: () => controller.stopTimer(completed: false),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

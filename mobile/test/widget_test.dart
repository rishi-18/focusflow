import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focusflow/app.dart';
import 'package:focusflow/features/dashboard/presentation/dashboard_controller.dart';
import 'package:focusflow/features/dashboard/data/dashboard_repository.dart';

void main() {
  testWidgets('FocusFlowApp renders initial navigation shell cleanly', (WidgetTester tester) async {
    final mockDashboardData = DashboardData(
      userName: 'Test Student',
      todayProgressPercent: 50,
      completedTasksCount: 2,
      remainingTasksCount: 2,
      todayFocusMinutes: 90,
      currentStreakDays: 3,
      upcomingTasks: [],
      nextTask: null,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardStatsProvider.overrideWith((ref) async => mockDashboardData),
        ],
        child: const FocusFlowApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify main navigation elements
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Planner'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
  });
}

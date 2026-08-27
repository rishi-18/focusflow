import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/analytics_repository.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(ref.watch(apiClientProvider));
});

final analyticsDataProvider = FutureProvider<AnalyticsData>((ref) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.fetchAnalytics();
});

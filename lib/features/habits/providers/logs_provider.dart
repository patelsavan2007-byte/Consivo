import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../models/habit_log.dart';
import 'habits_provider.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) {
  return AppDateUtils.today();
});

final todayLogStreamProvider = StreamProvider<HabitLog?>((ref) {
  final date = ref.watch(selectedDateProvider);
  final key = AppDateUtils.toDateKey(date);
  return ref.watch(firestoreServiceProvider).watchLogForDate(key);
});

final todayLogProvider = Provider<HabitLog?>((ref) {
  final date = ref.watch(selectedDateProvider);
  final key = AppDateUtils.toDateKey(date);
  return ref.watch(todayLogStreamProvider).valueOrNull ??
      HabitLog.empty(key);
});

final recentLogsStreamProvider = StreamProvider<Map<String, HabitLog>>((ref) {
  final end = AppDateUtils.today();
  final start = end.subtract(const Duration(days: 90));
  return ref.watch(firestoreServiceProvider).watchLogsInRange(
        start: start,
        end: end,
      );
});

final recentLogsProvider = Provider<Map<String, HabitLog>>((ref) {
  return ref.watch(recentLogsStreamProvider).valueOrNull ?? {};
});

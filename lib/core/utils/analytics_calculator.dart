import '../../features/habits/models/habit.dart';
import '../../features/habits/models/habit_log.dart';
import 'date_utils.dart';

enum AnalyticsPeriod { week, month, year }

abstract final class AnalyticsCalculator {
  static List<DateTime> periodDates(AnalyticsPeriod period, {DateTime? end}) {
    final anchor = end ?? AppDateUtils.today();
    final days = switch (period) {
      AnalyticsPeriod.week => 7,
      AnalyticsPeriod.month => 30,
      AnalyticsPeriod.year => 365,
    };
    return AppDateUtils.lastNDays(days, end: anchor);
  }

  static double scorePercent({
    required List<Habit> habits,
    required Map<String, HabitLog> logs,
    required List<DateTime> dates,
  }) {
    var scheduled = 0;
    var completed = 0;
    for (final date in dates) {
      for (final habit in habits.where((h) => h.isScheduledOn(date))) {
        scheduled++;
        final log = logs[AppDateUtils.toDateKey(date)];
        if (log != null && log.isCompleted(habit)) completed++;
      }
    }
    if (scheduled == 0) return 0;
    return (completed / scheduled) * 100;
  }

  static List<double> dailyRates({
    required List<Habit> habits,
    required Map<String, HabitLog> logs,
    required List<DateTime> dates,
  }) {
    return dates.map((date) {
      final dayHabits = habits.where((h) => h.isScheduledOn(date)).toList();
      if (dayHabits.isEmpty) return 0.0;
      final log = logs[AppDateUtils.toDateKey(date)];
      final done = dayHabits.where((h) => log?.isCompleted(h) ?? false).length;
      return done / dayHabits.length;
    }).toList();
  }

  static Map<String, double> habitCompletionRates({
    required List<Habit> habits,
    required Map<String, HabitLog> logs,
    required List<DateTime> dates,
  }) {
    final result = <String, double>{};
    for (final habit in habits) {
      var scheduled = 0;
      var done = 0;
      for (final date in dates) {
        if (!habit.isScheduledOn(date)) continue;
        scheduled++;
        final log = logs[AppDateUtils.toDateKey(date)];
        if (log?.isCompleted(habit) ?? false) done++;
      }
      result[habit.id] = scheduled == 0 ? 0 : (done / scheduled) * 100;
    }
    return result;
  }

  static int heatmapLevel({
    required List<Habit> habits,
    required HabitLog? log,
    required DateTime date,
  }) {
    final scheduled = habits.where((h) => h.isScheduledOn(date)).toList();
    if (scheduled.isEmpty) return 0;
    if (log == null) return 0;
    final done = scheduled.where((h) => log.isCompleted(h)).length;
    if (done == 0) return 0;
    final ratio = done / scheduled.length;
    if (ratio >= 1) return 4;
    if (ratio >= 0.75) return 3;
    if (ratio >= 0.5) return 2;
    return 1;
  }

  static List<MapEntry<DateTime, int>> monthlyBarCounts({
    required List<Habit> habits,
    required Map<String, HabitLog> logs,
    int months = 6,
  }) {
    final now = AppDateUtils.today();
    return List.generate(months, (i) {
      final monthStart = DateTime(now.year, now.month - (months - 1 - i), 1);
      final monthEnd = DateTime(monthStart.year, monthStart.month + 1, 0);
      var count = 0;
      for (var d = monthStart;
          !d.isAfter(monthEnd) && !d.isAfter(now);
          d = d.add(const Duration(days: 1))) {
        final log = logs[AppDateUtils.toDateKey(d)];
        if (log == null) continue;
        for (final h in habits) {
          if (h.isScheduledOn(d) && log.isCompleted(h)) count++;
        }
      }
      return MapEntry(monthStart, count);
    });
  }
}

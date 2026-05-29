import '../../features/habits/models/habit.dart';
import '../../features/habits/models/habit_log.dart';
import 'date_utils.dart';

abstract final class StreakCalculator {
  /// Overall streak: consecutive days where all scheduled habits were completed.
  static int overallStreak({
    required List<Habit> habits,
    required Map<String, HabitLog> logsByDate,
    DateTime? through,
  }) {
    final active = habits.where((h) => h.isActive).toList();
    if (active.isEmpty) return 0;

    var date = through ?? AppDateUtils.today();
    var streak = 0;

    while (true) {
      if (!_dayFullyComplete(active, logsByDate, date)) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static bool _dayFullyComplete(
    List<Habit> habits,
    Map<String, HabitLog> logs,
    DateTime date,
  ) {
    final scheduled = habits.where((h) => h.isScheduledOn(date)).toList();
    if (scheduled.isEmpty) return false;

    final key = AppDateUtils.toDateKey(date);
    final log = logs[key];
    if (log == null) return false;

    for (final habit in scheduled) {
      if (!log.isCompleted(habit)) return false;
    }
    return true;
  }

  /// Per-habit streak ending on [through].
  static int habitStreak({
    required Habit habit,
    required Map<String, HabitLog> logsByDate,
    DateTime? through,
  }) {
    var date = through ?? AppDateUtils.today();
    var streak = 0;

    while (true) {
      if (!habit.isScheduledOn(date)) {
        date = date.subtract(const Duration(days: 1));
        continue;
      }
      final log = logsByDate[AppDateUtils.toDateKey(date)];
      if (log == null || !log.isCompleted(habit)) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Last [days] completion flags (oldest → newest) for streak dots.
  static List<bool> lastSevenDays({
    required List<Habit> habits,
    required Map<String, HabitLog> logsByDate,
  }) {
    return AppDateUtils.lastNDays(7).map((date) {
      return _dayFullyComplete(
        habits.where((h) => h.isActive).toList(),
        logsByDate,
        date,
      );
    }).toList();
  }

  static int? milestoneReached(int previous, int current) {
    const milestones = [7, 14, 30];
    for (final m in milestones) {
      if (previous < m && current >= m) return m;
    }
    return null;
  }
}

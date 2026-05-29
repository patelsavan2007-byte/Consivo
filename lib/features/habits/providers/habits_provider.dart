import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firestore_service.dart';
import '../models/habit.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final habitsStreamProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(firestoreServiceProvider).watchHabits();
});

final allHabitsStreamProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(firestoreServiceProvider).watchAllHabits();
});

final habitsProvider = Provider<List<Habit>>((ref) {
  return ref.watch(habitsStreamProvider).valueOrNull ?? [];
});

enum HabitTimeFilter { all, morning, afternoon, evening, custom }

final habitFilterProvider = StateProvider<HabitTimeFilter>((ref) {
  return HabitTimeFilter.all;
});

List<Habit> filterHabitsByTime(List<Habit> habits, HabitTimeFilter filter) {
  if (filter == HabitTimeFilter.all) return habits;

  return habits.where((habit) {
    final period = habit.reminderTime != null
        ? _periodFromReminder(habit.reminderTime!)
        : null;

    switch (filter) {
      case HabitTimeFilter.morning:
        return period == 'morning';
      case HabitTimeFilter.afternoon:
        return period == 'afternoon';
      case HabitTimeFilter.evening:
        return period == 'evening';
      case HabitTimeFilter.custom:
        return habit.reminderTime == null || period == null;
      case HabitTimeFilter.all:
        return true;
    }
  }).toList();
}

String? _periodFromReminder(String time) {
  final parts = time.split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]) ?? 0;
  if (hour < 12) return 'morning';
  if (hour < 17) return 'afternoon';
  return 'evening';
}

List<Habit> habitsForToday(List<Habit> habits, DateTime date) {
  return habits.where((h) => h.isScheduledOn(date)).toList();
}

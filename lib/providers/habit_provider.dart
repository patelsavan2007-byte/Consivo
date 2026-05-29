import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/habit.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

enum DayStatus { future, empty, partial, complete, missed }

class HabitProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<Habit> _habits = [];
  String _userName = 'Friend';
  bool _notificationsEnabled = true;
  int _lastCelebratedStreak = 0;
  int _lifetimeCompletions = 0;
  bool _loaded = false;

  List<Habit> get habits => List.unmodifiable(_habits);
  String get userName => _userName;
  bool get notificationsEnabled => _notificationsEnabled;
  int get lastCelebratedStreak => _lastCelebratedStreak;
  int get lifetimeCompletions => _lifetimeCompletions;
  bool get isLoaded => _loaded;

  List<Habit> get activeHabits => _habits.where((h) => h.isActive).toList();

  Future<void> load() async {
    _userName = StorageService.userName;
    _notificationsEnabled = StorageService.notificationsEnabled;
    _lastCelebratedStreak = StorageService.lastCelebratedStreak;
    _lifetimeCompletions = StorageService.lifetimeCompletions;
    _habits = StorageService.loadHabits().map(Habit.fromJson).toList();
    _loaded = true;
    notifyListeners();
    await NotificationService.rescheduleAll(_habits, _notificationsEnabled);
  }

  Future<void> _persist() async {
    await StorageService.saveHabits(_habits.map((h) => h.toJson()).toList());
    notifyListeners();
  }

  List<Habit> habitsForDate(DateTime date) {
    return activeHabits.where((h) => h.isScheduledOn(date)).toList();
  }

  List<Habit> todayHabits() => habitsForDate(DateTime.now());

  int todayCompletedCount() {
    final today = DateTime.now();
    return todayHabits().where((h) => h.isCompletedOn(today)).length;
  }

  int todayTotalCount() => todayHabits().length;

  double todayProgress() {
    final total = todayTotalCount();
    if (total == 0) return 0;
    return todayCompletedCount() / total;
  }

  bool _dayFullyComplete(DateTime date) {
    final scheduled = habitsForDate(date);
    if (scheduled.isEmpty) return false;
    return scheduled.every((h) => h.isCompletedOn(date));
  }

  bool _dayHadScheduledHabits(DateTime date) {
    return habitsForDate(date).isNotEmpty;
  }

  int get currentStreak {
    var streak = 0;
    var day = Habit.dateOnly(DateTime.now());

    if (_dayHadScheduledHabits(day) && !_dayFullyComplete(day)) {
      day = day.subtract(const Duration(days: 1));
    }

    final earliest = _earliestTrackingDate();
    while (!day.isBefore(earliest)) {
      if (_dayFullyComplete(day)) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else if (!_dayHadScheduledHabits(day)) {
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int get bestStreak {
    if (_habits.isEmpty) return 0;
    var best = 0;
    var run = 0;
    final start = _earliestTrackingDate();
    final end = Habit.dateOnly(DateTime.now());
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      if (_dayFullyComplete(d)) {
        run++;
        if (run > best) best = run;
      } else if (_dayHadScheduledHabits(d)) {
        run = 0;
      }
    }
    return best;
  }

  DateTime _earliestTrackingDate() {
    if (_habits.isEmpty) return Habit.dateOnly(DateTime.now());
    final created = _habits.map((h) => Habit.dateOnly(h.createdAt)).reduce(
          (a, b) => a.isBefore(b) ? a : b,
        );
    return created;
  }

  int get daysTracked {
    final start = _earliestTrackingDate();
    final end = Habit.dateOnly(DateTime.now());
    return end.difference(start).inDays + 1;
  }

  double get completionRate {
    var scheduled = 0;
    var completed = 0;
    final start = _earliestTrackingDate();
    final end = Habit.dateOnly(DateTime.now());
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      final dayHabits = habitsForDate(d);
      scheduled += dayHabits.length;
      completed += dayHabits.where((h) => h.isCompletedOn(d)).length;
    }
    if (scheduled == 0) return 0;
    return (completed / scheduled) * 100;
  }

  List<bool> weeklyCompletion() {
    final result = <bool>[];
    final today = Habit.dateOnly(DateTime.now());
    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final scheduled = habitsForDate(day);
      if (scheduled.isEmpty) {
        result.add(false);
      } else {
        result.add(scheduled.every((h) => h.isCompletedOn(day)));
      }
    }
    return result;
  }

  double habitCompletionPercent(Habit habit) {
    var scheduled = 0;
    var completed = 0;
    final start = Habit.dateOnly(habit.createdAt);
    final end = Habit.dateOnly(DateTime.now());
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      if (habit.isScheduledOn(d)) {
        scheduled++;
        if (habit.isCompletedOn(d)) completed++;
      }
    }
    if (scheduled == 0) return 0;
    return completed / scheduled;
  }

  DayStatus dayStatus(DateTime date) {
    final today = Habit.dateOnly(DateTime.now());
    final target = Habit.dateOnly(date);
    if (target.isAfter(today)) return DayStatus.future;

    final scheduled = habitsForDate(target);
    if (scheduled.isEmpty) return DayStatus.empty;

    final done = scheduled.where((h) => h.isCompletedOn(target)).length;
    if (done == scheduled.length) return DayStatus.complete;
    if (target.isAtSameMomentAs(today)) {
      return done > 0 ? DayStatus.partial : DayStatus.empty;
    }
    if (done == 0) return DayStatus.missed;
    return DayStatus.partial;
  }

  Future<Habit> addHabit({
    required String name,
    required String icon,
    required String color,
    required List<int> frequency,
    TimeOfDay? reminderTime,
  }) async {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      icon: icon,
      color: color,
      frequency: frequency,
      reminderTime: reminderTime,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    await _persist();
    await NotificationService.scheduleHabit(habit, enabled: _notificationsEnabled);
    return habit;
  }

  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    await _persist();
    await NotificationService.scheduleHabit(habit, enabled: _notificationsEnabled);
  }

  Future<void> deleteHabit(String id) async {
    final habit = _habits.firstWhere((h) => h.id == id);
    await NotificationService.cancelHabitNotifications(habit);
    _habits.removeWhere((h) => h.id == id);
    await _persist();
  }

  Future<bool> toggleComplete(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return false;

    final habit = _habits[index];
    final today = Habit.dateOnly(DateTime.now());
    final dates = List<DateTime>.from(habit.completedDates);
    final wasCompleted = habit.isCompletedOn(today);
    final milestoneHit = <int>[];

    if (wasCompleted) {
      dates.removeWhere((d) => Habit.dateOnly(d) == today);
    } else {
      dates.add(today);
      _lifetimeCompletions++;
      await StorageService.setLifetimeCompletions(_lifetimeCompletions);
    }

    _habits[index] = habit.copyWith(completedDates: dates);
    await _persist();

    final streak = currentStreak;
    for (final milestone in [7, 14, 30]) {
      if (streak >= milestone && _lastCelebratedStreak < milestone) {
        milestoneHit.add(milestone);
        _lastCelebratedStreak = milestone;
        await StorageService.setLastCelebratedStreak(milestone);
      }
    }

    return milestoneHit.isNotEmpty;
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim().isEmpty ? 'Friend' : name.trim();
    await StorageService.setUserName(_userName);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await StorageService.setNotificationsEnabled(value);
    await NotificationService.rescheduleAll(_habits, value);
    notifyListeners();
  }

  bool hasAchievement(String id) {
    switch (id) {
      case 'first_habit':
        return _habits.isNotEmpty;
      case 'streak_7':
        return bestStreak >= 7 || currentStreak >= 7;
      case 'streak_30':
        return bestStreak >= 30 || currentStreak >= 30;
      default:
        return false;
    }
  }

  String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> refresh() async {
    await load();
  }
}

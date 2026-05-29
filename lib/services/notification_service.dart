import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/habit.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(settings);
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  static int _notificationId(String habitId, int weekday) {
    return habitId.hashCode.abs() % 100000 + weekday * 1000;
  }

  static Future<void> cancelHabitNotifications(Habit habit) async {
    for (var day = 0; day < 7; day++) {
      await _plugin.cancel(_notificationId(habit.id, day));
    }
  }

  static Future<void> scheduleHabit(Habit habit, {required bool enabled}) async {
    await cancelHabitNotifications(habit);
    if (!enabled || habit.reminderTime == null || !habit.isActive) return;

    final time = habit.reminderTime!;
    for (final weekday in habit.frequency) {
      final id = _notificationId(habit.id, weekday);
      await _plugin.zonedSchedule(
        id,
        'Consivo reminder',
        'Time for "${habit.name}" ${habit.icon}',
        _nextInstance(weekday, time),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'habit_reminders',
            'Habit Reminders',
            channelDescription: 'Daily habit reminder notifications',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  static tz.TZDateTime _nextInstance(int weekdayIndex, TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var candidate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    while (candidate.weekday - 1 != weekdayIndex) {
      candidate = candidate.add(const Duration(days: 1));
    }
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }

  static Future<void> rescheduleAll(List<Habit> habits, bool enabled) async {
    for (final habit in habits) {
      await scheduleHabit(habit, enabled: enabled);
    }
  }
}

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../features/habits/models/habit.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    _initialized = true;
  }

  static int _notificationId(String habitId) =>
      habitId.hashCode.abs() % 100000;

  static Future<void> scheduleHabitReminder(Habit habit) async {
    if (!_initialized) await init();
    final time = habit.reminderTime;
    if (time == null) return;

    final parts = time.split(':');
    if (parts.length < 2) return;
    final hour = int.tryParse(parts[0]) ?? 7;
    final minute = int.tryParse(parts[1]) ?? 0;

    await cancelHabitReminder(habit.id);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'habit_reminders',
      'Habit Reminders',
      channelDescription: 'Daily habit reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      _notificationId(habit.id),
      'Consivo',
      '${habit.icon} Time for ${habit.name}',
      scheduled,
      const NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelHabitReminder(String habitId) async {
    if (!_initialized) return;
    await _plugin.cancel(_notificationId(habitId));
  }

  static Future<void> rescheduleAll(List<Habit> habits) async {
    for (final habit in habits) {
      if (habit.reminderTime != null) {
        await scheduleHabitReminder(habit);
      }
    }
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }
}

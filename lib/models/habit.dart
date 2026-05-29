import 'package:flutter/material.dart';

class Habit {
  final String id;
  final String name;
  final String icon;
  final String color;
  final List<int> frequency;
  final TimeOfDay? reminderTime;
  final DateTime createdAt;
  final List<DateTime> completedDates;
  final bool isActive;

  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.frequency,
    this.reminderTime,
    required this.createdAt,
    this.completedDates = const [],
    this.isActive = true,
  });

  Habit copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    List<int>? frequency,
    TimeOfDay? reminderTime,
    bool clearReminder = false,
    DateTime? createdAt,
    List<DateTime>? completedDates,
    bool? isActive,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      frequency: frequency ?? this.frequency,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
      createdAt: createdAt ?? this.createdAt,
      completedDates: completedDates ?? this.completedDates,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'frequency': frequency,
        'reminderHour': reminderTime?.hour,
        'reminderMinute': reminderTime?.minute,
        'createdAt': createdAt.toIso8601String(),
        'completedDates':
            completedDates.map((d) => DateTime(d.year, d.month, d.day).toIso8601String()).toList(),
        'isActive': isActive,
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    TimeOfDay? reminder;
    if (json['reminderHour'] != null && json['reminderMinute'] != null) {
      reminder = TimeOfDay(
        hour: json['reminderHour'] as int,
        minute: json['reminderMinute'] as int,
      );
    }
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '✅',
      color: json['color'] as String? ?? '#7F77DD',
      frequency: List<int>.from(json['frequency'] as List? ?? [0, 1, 2, 3, 4, 5, 6]),
      reminderTime: reminder,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedDates: (json['completedDates'] as List? ?? [])
          .map((e) => DateTime.parse(e as String))
          .toList(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool isScheduledOn(DateTime date) {
    if (!isActive) return false;
    final weekday = date.weekday - 1;
    return frequency.contains(weekday);
  }

  bool isCompletedOn(DateTime date) {
    final target = dateOnly(date);
    return completedDates.any((d) => dateOnly(d) == target);
  }

  Color get colorValue {
    final hex = color.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

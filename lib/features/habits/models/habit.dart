import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum HabitType { yesNo, measurable }

extension HabitTypeX on HabitType {
  String get firestoreValue => this == HabitType.yesNo ? 'yesno' : 'measurable';

  static HabitType fromFirestore(String? value) {
    return value == 'measurable' ? HabitType.measurable : HabitType.yesNo;
  }
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
    required this.type,
    this.unit = '',
    this.targetValue = 1,
    required this.frequency,
    this.reminderTime,
    required this.createdAt,
    this.isActive = true,
    this.currentStreak = 0,
    this.bestStreak = 0,
  });

  final String id;
  final String name;
  final String icon;
  final String colorHex;
  final HabitType type;
  final String unit;
  final double targetValue;
  final List<int> frequency;
  final String? reminderTime;
  final DateTime createdAt;
  final bool isActive;
  final int currentStreak;
  final int bestStreak;

  Color get color {
    final hex = colorHex.replaceFirst('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    }
    return const Color(0xFF4A9EFF);
  }

  bool isScheduledOn(DateTime date) {
    if (!isActive) return false;
    if (frequency.isEmpty) return true;
    return frequency.contains(date.weekday - 1);
  }

  Habit copyWith({
    String? name,
    String? icon,
    String? colorHex,
    HabitType? type,
    String? unit,
    double? targetValue,
    List<int>? frequency,
    String? reminderTime,
    bool? isActive,
    int? currentStreak,
    int? bestStreak,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colorHex: colorHex ?? this.colorHex,
      type: type ?? this.type,
      unit: unit ?? this.unit,
      targetValue: targetValue ?? this.targetValue,
      frequency: frequency ?? this.frequency,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'icon': icon,
        'color': colorHex,
        'type': type.firestoreValue,
        'unit': unit,
        'targetValue': targetValue,
        'frequency': frequency,
        'reminderTime': reminderTime,
        'createdAt': Timestamp.fromDate(createdAt),
        'isActive': isActive,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
      };

  factory Habit.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final created = data['createdAt'];
    return Habit(
      id: doc.id,
      name: data['name'] as String? ?? '',
      icon: data['icon'] as String? ?? '✅',
      colorHex: data['color'] as String? ?? '#4A9EFF',
      type: HabitTypeX.fromFirestore(data['type'] as String?),
      unit: data['unit'] as String? ?? '',
      targetValue: (data['targetValue'] as num?)?.toDouble() ?? 1,
      frequency: List<int>.from(data['frequency'] as List<dynamic>? ?? []),
      reminderTime: data['reminderTime'] as String?,
      createdAt: created is Timestamp
          ? created.toDate()
          : DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
      currentStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (data['bestStreak'] as num?)?.toInt() ?? 0,
    );
  }
}

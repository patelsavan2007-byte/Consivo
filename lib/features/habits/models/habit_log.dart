import 'package:cloud_firestore/cloud_firestore.dart';

import 'habit.dart';

class HabitLog {
  const HabitLog({
    required this.date,
    required this.completions,
  });

  final String date;
  final Map<String, dynamic> completions;

  bool isCompleted(Habit habit) {
    final value = completions[habit.id];
    if (value == null) return false;
    if (habit.type == HabitType.yesNo) {
      return value == true;
    }
    if (value is num) {
      return value >= habit.targetValue;
    }
    return false;
  }

  dynamic valueFor(String habitId) => completions[habitId];

  HabitLog copyWithCompletion(String habitId, dynamic value) {
    final next = Map<String, dynamic>.from(completions);
    if (value == null) {
      next.remove(habitId);
    } else {
      next[habitId] = value;
    }
    return HabitLog(date: date, completions: next);
  }

  Map<String, dynamic> toFirestore() => {
        'date': date,
        'completions': completions,
      };

  factory HabitLog.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return HabitLog(
      date: data['date'] as String? ?? doc.id,
      completions: Map<String, dynamic>.from(
        data['completions'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  factory HabitLog.empty(String date) => HabitLog(date: date, completions: {});
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class DayCell extends StatelessWidget {
  const DayCell({
    super.key,
    required this.habit,
    required this.date,
    required this.log,
    required this.onTap,
  });

  final Habit habit;
  final DateTime date;
  final HabitLog? log;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheduled = habit.isScheduledOn(date);
    if (!scheduled) {
      return const SizedBox(width: 32, height: 32);
    }

    final isToday = AppDateUtils.isToday(date);
    final completed = log?.isCompleted(habit) ?? false;
    final value = log?.valueFor(habit.id);
    final missed = AppDateUtils.isPast(date) && !isToday && !completed;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Center(child: _content(completed, missed, isToday, value)),
      ),
    );
  }

  Widget _content(bool completed, bool missed, bool isToday, dynamic value) {
    if (habit.type == HabitType.measurable && value is num && value > 0) {
      return Text(
        value == value.roundToDouble() ? '${value.round()}' : '$value',
        style: const TextStyle(
          fontSize: 10,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    if (completed) {
      return const Icon(Icons.check, size: 16, color: AppColors.primary);
    }
    if (missed) {
      return Icon(Icons.close, size: 14, color: AppColors.textMuted.withValues(alpha: 0.8));
    }
    if (isToday) {
      return Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

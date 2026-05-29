import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import 'day_cell.dart';

class HabitGridRow extends StatelessWidget {
  const HabitGridRow({
    super.key,
    required this.habit,
    required this.dates,
    required this.logsByDate,
    required this.onNameTap,
    required this.onCellTap,
  });

  final Habit habit;
  final List<DateTime> dates;
  final Map<String, HabitLog> logsByDate;
  final VoidCallback onNameTap;
  final void Function(DateTime date) onCellTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: GestureDetector(
              onTap: onNameTap,
              child: Row(
                children: [
                  Text(habit.icon, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      habit.name,
                      style: AppTextStyles.caption(context).copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...dates.map((date) {
            final key = AppDateUtils.toDateKey(date);
            return DayCell(
              habit: habit,
              date: date,
              log: logsByDate[key],
              onTap: () => onCellTap(date),
            );
          }),
        ],
      ),
    );
  }
}

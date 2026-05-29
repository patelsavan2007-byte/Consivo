import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/analytics_calculator.dart';
import '../../../core/utils/date_utils.dart';
import '../../habits/models/habit.dart';
import '../../habits/models/habit_log.dart';

class HeatmapCalendar extends StatelessWidget {
  const HeatmapCalendar({
    super.key,
    required this.habits,
    required this.logs,
    this.weeks = 12,
  });

  final List<Habit> habits;
  final Map<String, HabitLog> logs;
  final int weeks;

  Color _colorForLevel(int level) => switch (level) {
        0 => AppColors.heatmap0,
        1 => AppColors.heatmap1,
        2 => AppColors.heatmap2,
        3 => AppColors.heatmap3,
        _ => AppColors.heatmap4,
      };

  @override
  Widget build(BuildContext context) {
    final totalDays = weeks * 7;
    final dates = AppDateUtils.lastNDays(totalDays);

    return Wrap(
      spacing: 3,
      runSpacing: 3,
      children: dates.map((date) {
        final log = logs[AppDateUtils.toDateKey(date)];
        final level = AnalyticsCalculator.heatmapLevel(
          habits: habits,
          log: log,
          date: date,
        );
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _colorForLevel(level),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }).toList(),
    );
  }
}

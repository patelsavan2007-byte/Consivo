import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/habit_checkbox.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.log,
    required this.viewDate,
    required this.onToggle,
    required this.onMeasurableTap,
  });

  final Habit habit;
  final HabitLog? log;
  final DateTime viewDate;
  final VoidCallback onToggle;
  final VoidCallback onMeasurableTap;

  bool get _completed => log?.isCompleted(habit) ?? false;

  bool get _missed =>
      AppDateUtils.isPast(viewDate) && !AppDateUtils.isToday(viewDate) && !_completed;

  String get _timeSubtitle {
    if (habit.reminderTime != null) return habit.reminderTime!;
    return 'Anytime';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
        boxShadow: _completed
            ? null
            : null,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border(
            left: BorderSide(
              color: _completed ? AppColors.success : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: habit.color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(habit.icon, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: AppTextStyles.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _timeSubtitle,
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              if (habit.type == HabitType.measurable)
                _MeasurableControl(
                  habit: habit,
                  log: log,
                  onTap: onMeasurableTap,
                  missed: _missed,
                )
              else
                HabitCheckbox(
                  checked: _completed,
                  missed: _missed,
                  onTap: onToggle,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeasurableControl extends StatelessWidget {
  const _MeasurableControl({
    required this.habit,
    required this.log,
    required this.onTap,
    required this.missed,
  });

  final Habit habit;
  final HabitLog? log;
  final VoidCallback onTap;
  final bool missed;

  @override
  Widget build(BuildContext context) {
    final value = log?.valueFor(habit.id);
    final completed = log?.isCompleted(habit) ?? false;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(
            color: completed
                ? AppColors.success
                : missed
                    ? AppColors.danger
                    : AppColors.primary,
          ),
          color: completed
              ? AppColors.success.withValues(alpha: 0.15)
              : AppColors.surface,
        ),
        child: Text(
          value != null ? '$value ${habit.unit}' : 'Log',
          style: AppTextStyles.caption(context).copyWith(
            color: completed ? AppColors.success : AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

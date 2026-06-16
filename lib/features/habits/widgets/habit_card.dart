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
                    if (habit.type == HabitType.measurable) ...[
                      const SizedBox(height: 4),
                      _ProgressIndicator(
                        value: log?.valueFor(habit.id) ?? 0,
                        target: habit.targetValue,
                        color: habit.color,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${log?.valueFor(habit.id) ?? 0} / ${habit.targetValue} ${habit.unit}',
                        style: AppTextStyles.caption(context),
                      ),
                    ] else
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          color: completed
              ? AppColors.success.withValues(alpha: 0.15)
              : AppColors.primary.withValues(alpha: 0.1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              completed ? Icons.check_circle : Icons.add_circle_outline,
              size: 16,
              color: completed ? AppColors.success : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              completed ? 'Done' : 'Add',
              style: AppTextStyles.caption(context).copyWith(
                color: completed ? AppColors.success : AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator({
    required this.value,
    required this.target,
    required this.color,
  });

  final double value;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = (value / target).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 4,
        backgroundColor: AppColors.border,
        color: color,
      ),
    );
  }
}

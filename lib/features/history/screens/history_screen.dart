import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../habits/models/habit.dart';
import '../../habits/models/habit_log.dart';
import '../../habits/providers/habits_provider.dart';
import '../../habits/providers/logs_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  DateTime _focused = AppDateUtils.today();

  Color? _dayStatusColor(
    List<Habit> habits,
    Map<String, HabitLog> logs,
    DateTime day,
  ) {
    final scheduled = habits.where((h) => h.isScheduledOn(day)).toList();
    if (scheduled.isEmpty) return null;

    final log = logs[AppDateUtils.toDateKey(day)];
    if (log == null) {
      return day.isBefore(AppDateUtils.today()) ? AppColors.danger : null;
    }

    var completed = 0;
    for (final h in scheduled) {
      if (log.isCompleted(h)) completed++;
    }
    if (completed == 0) return AppColors.danger;
    if (completed == scheduled.length) return AppColors.success;
    return AppColors.primary;
  }

  void _showDaySheet(
    BuildContext context,
    DateTime day,
    List<Habit> habits,
    Map<String, HabitLog> logs,
  ) {
    final key = AppDateUtils.toDateKey(day);
    final log = logs[key];
    final scheduled = habits.where((h) => h.isScheduledOn(day)).toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.horizontal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(day),
                style: AppTextStyles.title(context),
              ),
              const SizedBox(height: 12),
              if (scheduled.isEmpty)
                Text('No habits scheduled', style: AppTextStyles.caption(context))
              else
                ...scheduled.map((habit) {
                  final done = log?.isCompleted(habit) ?? false;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text(habit.icon),
                    title: Text(habit.name),
                    trailing: Icon(
                      done ? Icons.check_circle : Icons.cancel_outlined,
                      color: done ? AppColors.success : AppColors.danger,
                    ),
                  );
                }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final logs = ref.watch(recentLogsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.horizontal,
                8,
                AppSpacing.horizontal,
                0,
              ),
              child: Text('History', style: AppTextStyles.largeTitle(context)),
            ),
            TableCalendar(
              firstDay: DateTime.utc(2020),
              lastDay: AppDateUtils.today().add(const Duration(days: 1)),
              focusedDay: _focused,
              calendarStyle: CalendarStyle(
                defaultTextStyle: AppTextStyles.body(context),
                weekendTextStyle: AppTextStyles.body(context),
                outsideTextStyle: AppTextStyles.caption(context),
                todayDecoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: HeaderStyle(
                titleTextStyle: AppTextStyles.title(context),
                formatButtonVisible: false,
              ),
              onDaySelected: (selected, focused) {
                setState(() => _focused = focused);
                _showDaySheet(context, selected, habits, logs);
              },
              onPageChanged: (focused) => setState(() => _focused = focused),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, day, events) {
                  final color = _dayStatusColor(habits, logs, day);
                  if (color == null) return null;
                  return Positioned(
                    bottom: 4,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  'Tap a day to see completions',
                  style: AppTextStyles.caption(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

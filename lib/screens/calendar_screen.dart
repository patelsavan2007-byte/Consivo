import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDay;

  void _prevMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    });
  }

  Color _dotColor(DayStatus status) {
    switch (status) {
      case DayStatus.complete:
        return AppColors.success;
      case DayStatus.partial:
        return AppColors.warning;
      case DayStatus.missed:
        return AppColors.danger;
      case DayStatus.future:
      case DayStatus.empty:
        return Colors.transparent;
    }
  }

  void _showDayDetail(BuildContext context, HabitProvider provider, DateTime day) {
    final habits = provider.habitsForDate(day);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat.yMMMEd().format(day),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                Text(
                  'No habits scheduled',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                )
              else
                ...habits.map((habit) {
                  final done = habit.isCompletedOn(day);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text(habit.icon, style: const TextStyle(fontSize: 24)),
                    title: Text(habit.name),
                    trailing: Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done ? AppColors.success : AppColors.textSecondary,
                    ),
                  );
                }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
        final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
        final startWeekday = firstDay.weekday % 7;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calendar',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: _prevMonth, icon: const Icon(Icons.chevron_left)),
                    Text(
                      DateFormat.yMMMM().format(_focusedMonth),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    IconButton(onPressed: _nextMonth, icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                      .map((d) => Text(
                            d,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: startWeekday + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < startWeekday) return const SizedBox.shrink();
                      final dayNum = index - startWeekday + 1;
                      final date = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
                      final status = provider.dayStatus(date);
                      final isSelected = _selectedDay != null &&
                          Habit.dateOnly(_selectedDay!) == Habit.dateOnly(date);
                      final isToday = Habit.dateOnly(date) == Habit.dateOnly(DateTime.now());

                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedDay = date);
                          _showDayDetail(context, provider, date);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: 0.2)
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isToday ? AppColors.primary : AppColors.border,
                              width: isToday ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNum',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _dotColor(status),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _legend(AppColors.success, 'All done'),
                    _legend(AppColors.warning, 'Partial'),
                    _legend(AppColors.danger, 'Missed'),
                    _legend(AppColors.border, 'No habits'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
        ),
      ],
    );
  }
}

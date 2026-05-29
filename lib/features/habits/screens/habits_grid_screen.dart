import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/page_transitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/empty_state.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';
import '../providers/logs_provider.dart';
import '../widgets/habit_grid_row.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';

class HabitsGridScreen extends ConsumerWidget {
  const HabitsGridScreen({super.key});

  Future<void> _toggleCell(
    WidgetRef ref,
    Habit habit,
    DateTime date,
  ) async {
    if (habit.type == HabitType.measurable) {
      return;
    }
    final key = AppDateUtils.toDateKey(date);
    final logs = ref.read(recentLogsProvider);
    final log = logs[key];
    final done = log?.isCompleted(habit) ?? false;
    await ref.read(firestoreServiceProvider).setCompletion(
          habitId: habit.id,
          habit: habit,
          dateKey: key,
          value: done ? null : true,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final logs = ref.watch(recentLogsProvider);
    final dates = AppDateUtils.lastNDays(5);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.horizontal,
                8,
                8,
                0,
              ),
              child: Row(
                children: [
                  Text('Habits', style: AppTextStyles.largeTitle(context)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.filter_list, color: AppColors.textSecondary),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: AppColors.primary),
                    onPressed: () => openAddHabitScreen(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 100, right: AppSpacing.horizontal),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: dates.map((d) {
                  return SizedBox(
                    width: 32,
                    child: Text(
                      AppDateUtils.gridHeader(d),
                      style: AppTextStyles.caption(context).copyWith(
                        color: AppColors.textMuted,
                        fontSize: 9,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: habits.isEmpty
                  ? EmptyState(
                      title: 'No habits yet',
                      subtitle: 'Create your first habit',
                      action: TextButton(
                        onPressed: () => openAddHabitScreen(context),
                        child: const Text('Add Habit'),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.horizontal,
                      ),
                      itemCount: habits.length,
                      itemBuilder: (context, index) {
                        final habit = habits[index];
                        return HabitGridRow(
                          habit: habit,
                          dates: dates,
                          logsByDate: logs,
                          onNameTap: () => Navigator.of(context).push(
                            FadeSlidePageRoute<void>(
                              page: HabitDetailScreen(habitId: habit.id),
                            ),
                          ),
                          onCellTap: (date) => _toggleCell(ref, habit, date),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openAddHabitScreen(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

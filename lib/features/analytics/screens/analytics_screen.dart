import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/analytics_calculator.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../habits/providers/habits_provider.dart';
import '../../habits/providers/logs_provider.dart';
import '../../profile/providers/user_profile_provider.dart';
import '../widgets/heatmap_calendar.dart';
import '../widgets/score_chart.dart';
import '../widgets/stats_card.dart';

final analyticsPeriodProvider = StateProvider<AnalyticsPeriod>((ref) {
  return AnalyticsPeriod.week;
});

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(analyticsPeriodProvider);
    final habits = ref.watch(habitsProvider);
    final logs = ref.watch(recentLogsProvider);
    final profile = ref.watch(userProfileProvider);
    final dates = AnalyticsCalculator.periodDates(period);

    final score = AnalyticsCalculator.scorePercent(
      habits: habits,
      logs: logs,
      dates: dates,
    );
    final rates = AnalyticsCalculator.dailyRates(
      habits: habits,
      logs: logs,
      dates: dates,
    );
    final avgRate = rates.isEmpty
        ? 0.0
        : rates.reduce((a, b) => a + b) / rates.length * 100;

    final streak = StreakCalculator.overallStreak(
      habits: habits,
      logsByDate: logs,
    );
    final habitRates = AnalyticsCalculator.habitCompletionRates(
      habits: habits,
      logs: logs,
      dates: dates,
    );
    final sortedHabits = [...habits]
      ..sort((a, b) =>
          (habitRates[b.id] ?? 0).compareTo(habitRates[a.id] ?? 0));

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  8,
                  AppSpacing.horizontal,
                  0,
                ),
                child: Text('Analytics', style: AppTextStyles.largeTitle(context)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.horizontal),
                child: Row(
                  children: AnalyticsPeriod.values.map((p) {
                    final selected = period == p;
                    final label = p.name[0].toUpperCase() + p.name.substring(1);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) =>
                            ref.read(analyticsPeriodProvider.notifier).state = p,
                        selectedColor: AppColors.primary,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.horizontal),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.4,
                ),
                delegate: SliverChildListDelegate([
                  StatsCard(
                    label: 'Score',
                    value: '${score.round()}%',
                    color: AppColors.primary,
                  ),
                  StatsCard(
                    label: 'Streak',
                    value: '$streak',
                    color: AppColors.streak,
                    icon: '🔥',
                  ),
                  StatsCard(
                    label: 'Total done',
                    value: '${profile?.totalCompleted ?? 0}',
                    color: AppColors.success,
                  ),
                  StatsCard(
                    label: 'Active habits',
                    value: '${habits.length}',
                    color: AppColors.textPrimary,
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.horizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Activity rate', style: AppTextStyles.title(context)),
                    const SizedBox(height: 8),
                    ScoreChart(rates: rates, averagePercent: avgRate),
                    const SizedBox(height: 20),
                    Text('Completion heatmap', style: AppTextStyles.title(context)),
                    const SizedBox(height: 8),
                    HeatmapCalendar(habits: habits, logs: logs),
                    const SizedBox(height: 20),
                    Text('Top habits', style: AppTextStyles.title(context)),
                    const SizedBox(height: 8),
                    ...sortedHabits.take(5).map((habit) {
                      final pct = habitRates[habit.id] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(habit.icon),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    habit.name,
                                    style: AppTextStyles.body(context),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${pct.round()}%',
                                  style: AppTextStyles.caption(context).copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (pct / 100).clamp(0, 1),
                                minHeight: 6,
                                backgroundColor: AppColors.border,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

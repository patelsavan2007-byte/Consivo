import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/analytics_calculator.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../../core/widgets/progress_ring.dart';
import '../providers/habits_provider.dart';
import '../providers/logs_provider.dart';
import 'add_habit_screen.dart';

enum _ChartRange { week, month, year }

class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  _ChartRange _range = _ChartRange.week;

  @override
  Widget build(BuildContext context) {
    final habitList = ref.watch(allHabitsStreamProvider).maybeWhen(
          data: (list) => list,
          orElse: () => ref.watch(habitsProvider),
        );
    final matches = habitList.where((h) => h.id == widget.habitId);
    final habit = matches.isEmpty ? null : matches.first;
    final logs = ref.watch(recentLogsProvider);

    if (habit == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final period = switch (_range) {
      _ChartRange.week => AnalyticsPeriod.week,
      _ChartRange.month => AnalyticsPeriod.month,
      _ChartRange.year => AnalyticsPeriod.year,
    };
    final dates = AnalyticsCalculator.periodDates(period);
    final score = AnalyticsCalculator.scorePercent(
      habits: [habit],
      logs: logs,
      dates: dates,
    );

    final monthDates = AnalyticsCalculator.periodDates(AnalyticsPeriod.month);
    final prevMonthEnd = AppDateUtils.today().subtract(const Duration(days: 30));
    final monthChange = AnalyticsCalculator.scorePercent(
          habits: [habit],
          logs: logs,
          dates: monthDates,
        ) -
        AnalyticsCalculator.scorePercent(
          habits: [habit],
          logs: logs,
          dates: AppDateUtils.lastNDays(30, end: prevMonthEnd),
        );

    final streak = StreakCalculator.habitStreak(habit: habit, logsByDate: logs);
    final rates = AnalyticsCalculator.dailyRates(
      habits: [habit],
      logs: logs,
      dates: dates,
    );
    final bars = AnalyticsCalculator.monthlyBarCounts(habits: [habit], logs: logs);

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => openAddHabitScreen(context, habit: habit),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') {
                await ref.read(firestoreServiceProvider).deleteHabit(habit.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'delete', child: Text('Archive habit')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.horizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OverviewCard(
              score: score,
              monthChange: monthChange,
              total: logs.values
                  .where((l) => l.isCompleted(habit))
                  .length,
              streak: streak,
            ),
            const SizedBox(height: 16),
            _RangeToggle(
              range: _range,
              onChanged: (r) => setState(() => _range = r),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        rates.length,
                        (i) => FlSpot(i.toDouble(), rates[i] * 100),
                      ),
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primary.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                  minY: 0,
                  maxY: 100,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Monthly activity', style: AppTextStyles.title(context)),
            const SizedBox(height: 8),
            SizedBox(
              height: 140,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i < 0 || i >= bars.length) return const SizedBox.shrink();
                          return Text(
                            DateFormat('MMM').format(bars[i].key),
                            style: AppTextStyles.caption(context).copyWith(fontSize: 9),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(bars.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: bars[i].value.toDouble(),
                          color: AppColors.primary,
                          width: 14,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    );
                  }),
                  maxY: bars.map((e) => e.value).fold(1, (a, b) => a > b ? a : b).toDouble() * 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Calendar', style: AppTextStyles.title(context)),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 60,
                itemBuilder: (_, i) {
                  final date = AppDateUtils.today().subtract(Duration(days: 59 - i));
                  if (!habit.isScheduledOn(date)) {
                    return const SizedBox(width: 14);
                  }
                  final log = logs[AppDateUtils.toDateKey(date)];
                  final done = log?.isCompleted(habit) ?? false;
                  final isToday = AppDateUtils.isToday(date);
                  return Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: done
                          ? AppColors.primary
                          : AppColors.border,
                      border: isToday
                          ? Border.all(color: AppColors.textPrimary, width: 1)
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text('Best streaks', style: AppTextStyles.title(context)),
            const SizedBox(height: 8),
            _StreakRow(
              label: 'Current',
              days: streak,
              maxDays: habit.bestStreak > 0 ? habit.bestStreak : streak,
              highlight: false,
            ),
            _StreakRow(
              label: 'Best',
              days: habit.bestStreak,
              maxDays: habit.bestStreak,
              highlight: true,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.score,
    required this.monthChange,
    required this.total,
    required this.streak,
  });

  final double score;
  final double monthChange;
  final int total;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ProgressRing(percent: score),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat('Month', '${monthChange >= 0 ? '+' : ''}${monthChange.round()}%'),
              _Stat('Year', '${score.round()}%'),
              _Stat('Total', '$total'),
              _Stat('Streak', '$streak'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
        Text(label, style: AppTextStyles.caption(context)),
      ],
    );
  }
}

class _RangeToggle extends StatelessWidget {
  const _RangeToggle({required this.range, required this.onChanged});
  final _ChartRange range;
  final ValueChanged<_ChartRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _ChartRange.values.map((r) {
        final selected = range == r;
        final label = r.name[0].toUpperCase() + r.name.substring(1);
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onChanged(r),
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({
    required this.label,
    required this.days,
    required this.maxDays,
    required this.highlight,
  });

  final String label;
  final int days;
  final int maxDays;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final fraction = maxDays == 0 ? 0.0 : days / maxDays;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text(label, style: AppTextStyles.caption(context))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction.clamp(0, 1),
                minHeight: 8,
                backgroundColor: AppColors.border,
                color: highlight ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$days d', style: AppTextStyles.caption(context)),
        ],
      ),
    );
  }
}

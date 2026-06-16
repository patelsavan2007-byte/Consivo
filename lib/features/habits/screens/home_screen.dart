import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/streak_banner.dart';
import '../../profile/providers/user_profile_provider.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';
import '../providers/logs_provider.dart';
import '../widgets/habit_card.dart';
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

import '../../../core/utils/motivational_quotes.dart';

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ConfettiController _confettiController;
  late final String _dailyQuote;
  int _lastStreak = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _dailyQuote = MotivationalQuotes.getRandom();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _maybeCelebrate(int streak) {
    final milestone = StreakCalculator.milestoneReached(_lastStreak, streak);
    _lastStreak = streak;
    if (milestone != null) {
      _confettiController.play();
    }
  }

  Future<void> _toggleHabit(Habit habit, bool completed) async {
    final date = ref.read(selectedDateProvider);
    final key = AppDateUtils.toDateKey(date);
    await ref.read(firestoreServiceProvider).setCompletion(
          habitId: habit.id,
          habit: habit,
          dateKey: key,
          value: completed ? null : true,
        );
  }

  Future<void> _logMeasurable(Habit habit) async {
    final currentLog = ref.read(todayLogProvider)?.valueFor(habit.id) ?? 0;
    final controller = TextEditingController();
    
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Log ${habit.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goal: ${habit.targetValue} ${habit.unit}',
              style: AppTextStyles.caption(context),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Add amount',
                suffixText: habit.unit,
                hintText: 'e.g. 1.5',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            Text(
              'Current: $currentLog ${habit.unit}',
              style: AppTextStyles.caption(context).copyWith(color: AppColors.primary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final added = double.tryParse(controller.text.trim()) ?? 0;
              Navigator.pop(ctx, currentLog + added);
            },
            child: const Text('Save Progress'),
          ),
        ],
      ),
    );
    if (value == null || !mounted) return;

    final key = AppDateUtils.toDateKey(ref.read(selectedDateProvider));
    await ref.read(firestoreServiceProvider).setCompletion(
          habitId: habit.id,
          habit: habit,
          dateKey: key,
          value: value,
        );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final allHabits = ref.watch(habitsProvider);
    final filter = ref.watch(habitFilterProvider);
    final viewDate = ref.watch(selectedDateProvider);
    final log = ref.watch(todayLogProvider);
    final recentLogs = ref.watch(recentLogsProvider);

    final todayHabits = habitsForToday(
      filterHabitsByTime(allHabits, filter),
      viewDate,
    );

    final completedCount =
        todayHabits.where((h) => log?.isCompleted(h) ?? false).length;
    final total = todayHabits.length;
    final progress = total == 0 ? 0.0 : completedCount / total;

    final streak = StreakCalculator.overallStreak(
      habits: allHabits,
      logsByDate: recentLogs,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeCelebrate(streak));

    final weekDots = StreakCalculator.lastSevenDays(
      habits: allHabits,
      logsByDate: recentLogs,
    );

    final name = profile?.name ?? 'there';

    return Stack(
      children: [
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontal,
                  16,
                  AppSpacing.horizontal,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppDateUtils.greeting()} 👋',
                      style: AppTextStyles.caption(context).copyWith(fontSize: 14),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: AppTextStyles.largeTitle(context).copyWith(fontSize: 28),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lightbulb_outline, color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _dailyQuote,
                              style: AppTextStyles.caption(context).copyWith(
                                color: Theme.of(context).textTheme.bodyMedium?.color,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.horizontal),
                child: StreakBanner(
                  streakDays: streak,
                  weekDots: weekDots,
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.horizontal,
                  ),
                  children: HabitTimeFilter.values.map((f) {
                    final selected = filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_filterLabel(f)),
                        selected: selected,
                        onSelected: (_) =>
                            ref.read(habitFilterProvider.notifier).state = f,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: selected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        backgroundColor: Colors.transparent,
                        selectedColor: AppColors.primary,
                        side: BorderSide(
                          color: selected ? AppColors.primary : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: todayHabits.isEmpty
                    ? EmptyState(
                        title: 'No habits for today',
                        subtitle: filter == HabitTimeFilter.all
                            ? 'Tap + on Habits to create one'
                            : 'Try a different filter',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.horizontal,
                        ),
                        itemCount: todayHabits.length,
                        itemBuilder: (context, index) {
                          final habit = todayHabits[index];
                          final done = log?.isCompleted(habit) ?? false;
                          return HabitCard(
                            habit: habit,
                            log: log,
                            viewDate: viewDate,
                            onToggle: () => _toggleHabit(habit, done),
                            onMeasurableTap: () => _logMeasurable(habit),
                          );
                        },
                      ),
              ),
              _DailyProgressBar(
                completed: completedCount,
                total: total,
                progress: progress,
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AppColors.primary,
              AppColors.streak,
              AppColors.success,
            ],
          ),
        ),
      ],
    );
  }

  String _filterLabel(HabitTimeFilter f) {
    return switch (f) {
      HabitTimeFilter.all => 'All',
      HabitTimeFilter.morning => 'Morning',
      HabitTimeFilter.afternoon => 'Afternoon',
      HabitTimeFilter.evening => 'Evening',
      HabitTimeFilter.custom => 'Custom',
    };
  }
}

class _DailyProgressBar extends StatelessWidget {
  const _DailyProgressBar({
    required this.completed,
    required this.total,
    required this.progress,
  });

  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.horizontal,
        12,
        AppSpacing.horizontal,
        16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed of $total habits done today',
                style: AppTextStyles.caption(context),
              ),
              Text(
                '$pct%',
                style: AppTextStyles.caption(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(color: AppColors.border),
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                    widthFactor: progress.clamp(0.0, 1.0),
                    alignment: Alignment.centerLeft,
                    child: Container(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

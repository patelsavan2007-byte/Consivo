import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../analytics/screens/analytics_screen.dart';
import '../habits/providers/habits_provider.dart';
import '../habits/screens/habits_grid_screen.dart';
import '../habits/screens/home_screen.dart';
import '../history/screens/history_screen.dart';
import '../profile/screens/profile_screen.dart';
import '../../services/notification_service.dart';
import '../settings/providers/settings_provider.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;
  bool _remindersScheduled = false;

  static const _tabs = [
    _Tab('Home', Icons.home_outlined, Icons.home),
    _Tab('Habits', Icons.grid_view_outlined, Icons.grid_view),
    _Tab('Analytics', Icons.bar_chart_outlined, Icons.bar_chart),
    _Tab('History', Icons.calendar_month_outlined, Icons.calendar_month),
    _Tab('Profile', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final settings = ref.watch(settingsProvider);

    if (!_remindersScheduled &&
        settings.notificationsEnabled &&
        habits.isNotEmpty) {
      _remindersScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        NotificationService.rescheduleAll(habits);
      });
    }

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          HabitsGridScreen(),
          AnalyticsScreen(),
          HistoryScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.2),
        destinations: _tabs
            .map(
              (t) => NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon, color: AppColors.primary),
                label: t.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _Tab {
  const _Tab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

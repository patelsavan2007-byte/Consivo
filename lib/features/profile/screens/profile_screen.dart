import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/page_transitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../services/notification_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../habits/providers/habits_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../models/user_profile.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/achievement_badge.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  List<({String title, String icon, bool unlocked})> _achievements(
    UserProfile? profile,
    int habitCount,
    int streak,
  ) {
    final total = profile?.totalCompleted ?? 0;
    return [
      (title: 'First Habit', icon: '🌱', unlocked: habitCount >= 1),
      (title: '7-day streak', icon: '🔥', unlocked: streak >= 7),
      (title: '30-day streak', icon: '⭐', unlocked: streak >= 30),
      (title: '100 completions', icon: '💯', unlocked: total >= 100),
      (title: '1 year', icon: '🏆', unlocked: false),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(userProfileProvider);
    final habits = ref.watch(habitsProvider);
    final settings = ref.watch(settingsProvider);

    final name = profile?.name ?? user?.displayName ?? 'User';
    final email = profile?.email ?? user?.email ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : '?';
    final streak = profile?.longestStreak ?? 0;
    final achievements = _achievements(profile, habits.length, streak);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.horizontal),
          children: [
            const SizedBox(height: 8),
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                backgroundImage:
                    profile?.photoUrl.isNotEmpty == true
                        ? NetworkImage(profile!.photoUrl)
                        : null,
                child: profile?.photoUrl.isNotEmpty == true
                    ? null
                    : Text(
                        initials,
                        style: AppTextStyles.title(context).copyWith(
                          color: AppColors.primary,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text(name, style: AppTextStyles.title(context))),
            Center(
              child: Text(email, style: AppTextStyles.caption(context)),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatColumn('Total Done', '${profile?.totalCompleted ?? 0}'),
                _StatColumn('Best Streak', '${profile?.longestStreak ?? 0}'),
                _StatColumn('Active', '${habits.length}'),
              ],
            ),
            const SizedBox(height: 24),
            Text('Achievements', style: AppTextStyles.title(context)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: achievements
                  .map(
                    (a) => AchievementBadge(
                      title: a.title,
                      icon: a.icon,
                      unlocked: a.unlocked,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            Text('Settings', style: AppTextStyles.title(context)),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Notifications', style: AppTextStyles.body(context)),
              value: settings.notificationsEnabled,
              onChanged: (v) async {
                await ref.read(settingsProvider.notifier).setNotifications(v);
                if (!v) {
                  await NotificationService.cancelAll();
                } else {
                  await NotificationService.rescheduleAll(habits);
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Default reminder', style: AppTextStyles.body(context)),
              subtitle: Text(
                settings.defaultReminderTime,
                style: AppTextStyles.caption(context),
              ),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
              onTap: () async {
                final parts = settings.defaultReminderTime.split(':');
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: int.tryParse(parts[0]) ?? 7,
                    minute: int.tryParse(parts[1]) ?? 0,
                  ),
                );
                if (picked != null) {
                  final t =
                      '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                  await ref.read(settingsProvider.notifier).setDefaultReminder(t);
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Data sync', style: AppTextStyles.body(context)),
              subtitle: Text(
                'Firestore · Real-time',
                style: AppTextStyles.caption(context).copyWith(
                  color: AppColors.success,
                ),
              ),
              leading: const Icon(Icons.cloud_done_outlined, color: AppColors.success),
            ),
            const SizedBox(height: 16),
            Text('Danger zone', style: AppTextStyles.title(context)),
            const SizedBox(height: 8),
            CustomButton(
              label: 'Sign out',
              outlined: true,
              onPressed: () async {
                await ref.read(authServiceProvider).signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  FadeSlidePageRoute(page: const LoginScreen()),
                  (_) => false,
                );
              },
            ),
            const SizedBox(height: 10),
            CustomButton(
              label: 'Delete account',
              outlined: true,
              danger: true,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete account?'),
                    content: const Text(
                      'This permanently deletes your habits and history.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm != true) return;
                await ref.read(authServiceProvider).deleteAccount();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  FadeSlidePageRoute(page: const LoginScreen()),
                  (_) => false,
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.title(context)),
        Text(label, style: AppTextStyles.caption(context)),
      ],
    );
  }
}

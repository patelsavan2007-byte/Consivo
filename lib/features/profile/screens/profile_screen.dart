import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/page_transitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../habits/providers/habits_provider.dart';
import '../../settings/screens/settings_screen.dart';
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

    final name = profile?.name ?? user?.displayName ?? 'User';
    final email = profile?.email ?? user?.email ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : '?';
    final streak = profile?.longestStreak ?? 0;
    final achievements = _achievements(profile, habits.length, streak);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              FadeSlidePageRoute(page: const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.horizontal),
          children: [
            const SizedBox(height: 12),
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                backgroundImage:
                    profile?.photoUrl.isNotEmpty == true
                        ? NetworkImage(profile!.photoUrl)
                        : null,
                child: profile?.photoUrl.isNotEmpty == true
                    ? null
                    : Text(
                        initials,
                        style: AppTextStyles.largeTitle(context).copyWith(
                          fontSize: 32,
                          color: AppColors.primary,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Center(child: Text(name, style: AppTextStyles.title(context).copyWith(fontSize: 22))),
            Center(
              child: Text(email, style: AppTextStyles.body(context).copyWith(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatColumn('Total Done', '${profile?.totalCompleted ?? 0}'),
                  _StatColumn('Best Streak', '${profile?.longestStreak ?? 0}'),
                  _StatColumn('Active', '${habits.length}'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Achievements', style: AppTextStyles.title(context)),
                TextButton(
                  onPressed: () {},
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: achievements
                    .map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: AchievementBadge(
                          title: a.title,
                          icon: a.icon,
                          unlocked: a.unlocked,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 32),
            Text('Account', style: AppTextStyles.title(context)),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Sign out', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
              onTap: () async {
                await ref.read(authServiceProvider).signOut();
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
        Text(value, style: AppTextStyles.title(context).copyWith(fontSize: 20)),
        Text(label, style: AppTextStyles.caption(context)),
      ],
    );
  }
}

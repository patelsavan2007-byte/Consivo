import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class StreakBanner extends StatelessWidget {
  const StreakBanner({
    super.key,
    required this.streakDays,
    required this.weekDots,
  });

  final int streakDays;
  final List<bool> weekDots;

  @override
  Widget build(BuildContext context) {
    final subtitle = streakDays > 0 ? 'Keep going!' : 'Come back stronger!';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.horizontal),
      decoration: BoxDecoration(
        color: AppColors.streakBannerBg,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.streak.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                '$streakDays Day Streak',
                style: AppTextStyles.title(context).copyWith(
                  color: AppColors.streak,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.caption(context),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(weekDots.length, (i) {
              final done = weekDots[i];
              return Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? AppColors.streak
                      : AppColors.border,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

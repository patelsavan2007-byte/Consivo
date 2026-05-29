import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.title,
    required this.icon,
    required this.unlocked,
  });

  final String title;
  final String icon;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: unlocked
                ? AppColors.primary.withValues(alpha: 0.15)
                : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: unlocked ? AppColors.primary : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            icon,
            style: TextStyle(
              fontSize: 24,
              color: unlocked ? null : AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 72,
          child: Text(
            title,
            style: AppTextStyles.caption(context).copyWith(
              color: unlocked ? AppColors.textSecondary : AppColors.textMuted,
              fontSize: 9,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}

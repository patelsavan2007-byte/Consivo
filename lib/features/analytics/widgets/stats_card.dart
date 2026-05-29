import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (icon != null) Text(icon!, style: const TextStyle(fontSize: 18)),
          if (icon != null) const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.title(context).copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.caption(context)),
        ],
      ),
    );
  }
}

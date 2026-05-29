import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.percent,
    this.size = 120,
    this.color = AppColors.primary,
  });

  final double percent;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100).toDouble();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: size * 0.38,
              startDegreeOffset: -90,
              sections: [
                PieChartSectionData(
                  value: clamped,
                  color: color,
                  radius: size * 0.12,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: 100 - clamped,
                  color: AppColors.border,
                  radius: size * 0.12,
                  showTitle: false,
                ),
              ],
            ),
          ),
          Text(
            '${clamped.round()}%',
            style: AppTextStyles.title(context).copyWith(fontSize: 20),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Consivo design system colors (dark theme only).
abstract final class AppColors {
  static const background = Color(0xFF0A0A0A);
  static const surface = Color(0xFF141414);
  static const card = Color(0xFF141414);
  static const border = Color(0xFF222222);
  static const primary = Color(0xFF4A9EFF);
  static const streak = Color(0xFFFF6B22);
  static const success = Color(0xFF3DD68C);
  static const danger = Color(0xFFFF5C5C);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF888888);
  static const textMuted = Color(0xFF444444);

  /// Streak banner tint.
  static const streakBannerBg = Color(0xFF1A1208);

  /// Heatmap contribution levels.
  static const heatmap0 = Color(0xFF141414);
  static const heatmap1 = Color(0xFF0D2847);
  static const heatmap2 = Color(0xFF1A4A8A);
  static const heatmap3 = Color(0xFF2D6BBF);
  static const heatmap4 = Color(0xFF4A9EFF);
}

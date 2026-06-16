import 'package:flutter/material.dart';

/// Consivo design system colors.
abstract final class AppColors {
  // Dark Theme Colors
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

  // Light Theme Colors
  static const backgroundLight = Color(0xFFF8F9FA);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const cardLight = Color(0xFFFFFFFF);
  static const borderLight = Color(0xFFE9ECEF);
  static const textPrimaryLight = Color(0xFF1A1D1E);
  static const textSecondaryLight = Color(0xFF6C757D);
  static const textMutedLight = Color(0xFFADB5BD);

  /// Streak banner tint.
  static const streakBannerBg = Color(0xFF1A1208);
  static const streakBannerBgLight = Color(0xFFFFF7ED);

  /// Heatmap contribution levels.
  static const heatmap0 = Color(0xFF141414);
  static const heatmap1 = Color(0xFF0D2847);
  static const heatmap2 = Color(0xFF1A4A8A);
  static const heatmap3 = Color(0xFF2D6BBF);
  static const heatmap4 = Color(0xFF4A9EFF);

  static const heatmap0Light = Color(0xFFE9ECEF);
  static const heatmap1Light = Color(0xFFD0EBFF);
  static const heatmap2Light = Color(0xFFA5D8FF);
  static const heatmap3Light = Color(0xFF74C0FC);
  static const heatmap4Light = Color(0xFF4A9EFF);
}

import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base, {bool isDark = false}) {
    final onSurface = isDark ? const Color(0xFFF0F0F0) : AppColors.onSurfaceDark;
    final muted = isDark ? const Color(0xFF9AA5B2) : Colors.grey;

    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
        color: onSurface,
      ),
      bodySmall: base.bodySmall?.copyWith(fontSize: 13, color: muted),
      labelSmall: base.labelSmall?.copyWith(fontSize: 10, color: muted),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
    );
  }
}

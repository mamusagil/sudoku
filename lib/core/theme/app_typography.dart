import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
        color: AppColors.onSurfaceDark,
      ),
      bodySmall: base.bodySmall?.copyWith(fontSize: 13, color: Colors.grey),
      labelSmall: base.labelSmall?.copyWith(fontSize: 10, color: Colors.grey),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.onSurfaceDark,
      ),
    );
  }
}

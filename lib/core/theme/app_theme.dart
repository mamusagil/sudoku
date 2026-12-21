import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';
import 'sudoku_colors.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final board = isDark ? SudokuColors.dark : SudokuColors.light;
    final container = isDark ? board.cellHighlight : board.cellSelected;
    final onContainer = isDark ? Colors.white : AppColors.onSurfaceDark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      // Material's generated accent roles do not preserve the seed color.
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: container,
      onPrimaryContainer: onContainer,
      primaryFixed: AppColors.cellHighlight,
      primaryFixedDim: AppColors.cellSelected,
      onPrimaryFixed: AppColors.onSurfaceDark,
      onPrimaryFixedVariant: AppColors.primaryDark,
      secondary: AppColors.primary,
      onSecondary: Colors.white,
      secondaryContainer: container,
      onSecondaryContainer: onContainer,
      secondaryFixed: AppColors.cellHighlight,
      secondaryFixedDim: AppColors.cellSelected,
      onSecondaryFixed: AppColors.onSurfaceDark,
      onSecondaryFixedVariant: AppColors.primaryDark,
      tertiary: isDark ? AppColors.primaryLight : AppColors.primaryDark,
      onTertiary: isDark ? AppColors.onSurfaceDark : Colors.white,
      tertiaryContainer: container,
      onTertiaryContainer: onContainer,
      tertiaryFixed: AppColors.cellHighlight,
      tertiaryFixedDim: AppColors.cellSelected,
      onTertiaryFixed: AppColors.onSurfaceDark,
      onTertiaryFixedVariant: AppColors.primaryDark,
      inversePrimary: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      surfaceTint: AppColors.primary,
      surface: isDark ? const Color(0xFF141414) : Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      primaryColor: AppColors.primary,
      primaryColorLight: AppColors.primaryLight,
      primaryColorDark: AppColors.primaryDark,
      secondaryHeaderColor: board.cellHighlight,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF000000)
          : AppColors.scaffoldBackground,
    );

    return base.copyWith(
      textTheme: AppTypography.textTheme(base.textTheme, isDark: isDark),
      extensions: [board],
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: base.textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

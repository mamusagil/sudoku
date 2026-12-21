import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Platform-aware digit typography for Sudoku board and number pad.
class SudokuBoardTypography {
  const SudokuBoardTypography._();

  /// Board grid digits — ~30pt at typical phone cell sizes.
  static const double boardDigitSizeFactor = 0.50;

  /// Number pad digits — smaller and lighter than the grid.
  static const double padDigitSizeFactor = 0.40;

  static const double fallbackDigitFontSize = 23;

  static TextStyle boardDigitTextStyle({
    required BuildContext context,
    required double cellSize,
    required Color color,
    double? sizeFactor,
  }) {
    final fontSize = cellSize * (sizeFactor ?? boardDigitSizeFactor);
    return TextStyle(
      fontFamily: _platformDigitFontFamily(),
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      height: 1.0,
      letterSpacing: -0.5,
      color: color,
    );
  }

  static TextStyle padDigitTextStyle({
    required BuildContext context,
    required double slotWidth,
    required Color color,
    double? sizeFactor,
  }) {
    final fontSize = slotWidth * (sizeFactor ?? padDigitSizeFactor);
    return TextStyle(
      fontFamily: _platformDigitFontFamily(),
      fontSize: fontSize,
      fontWeight: FontWeight.w300,
      height: 1.0,
      letterSpacing: 0,
      color: color,
    );
  }

  static String? _platformDigitFontFamily() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return '.AppleSystemUIFont';
      case TargetPlatform.android:
        return 'Roboto';
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return null;
    }
  }
}
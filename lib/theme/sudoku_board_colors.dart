import 'package:material_ui/material_ui.dart';

import 'sudoku_board_typography.dart';

/// Sudoku game surface, chrome, and board colors for light and dark appearance.
class SudokuBoardColors {
  const SudokuBoardColors({
    required this.scaffoldBackground,
    required this.chromeTitle,
    required this.chromeSubtitle,
    required this.chromeStatusLabel,
    required this.chromeStatusValue,
    required this.chromeIcon,
    required this.settingsButtonFill,
    required this.difficultyChipFill,
    required this.difficultyChipSelectedFill,
    required this.difficultyChipText,
    required this.difficultyChipTextSelected,
    required this.primaryButtonFill,
    required this.primaryButtonText,
    required this.boardBackground,
    required this.boardBorder,
    required this.cellBaseA,
    required this.cellBaseB,
    required this.selectedFill,
    required this.selectedDigit,
    required this.relatedHighlight,
    required this.givenDigit,
    required this.enteredDigit,
    required this.gridLineThin,
    required this.gridLineThick,
    required this.mistakeDigit,
    required this.numberPadBackground,
    required this.numberPadForeground,
    required this.toolBarBackground,
    required this.toolAccentIndicator,
    required this.enableBlockShading,
    required this.enableRelatedHighlight,
    this.digitSizeFactor = SudokuBoardTypography.boardDigitSizeFactor,
    this.padDigitSizeFactor = SudokuBoardTypography.padDigitSizeFactor,
  });

  factory SudokuBoardColors.light() {
    const accent = Color(0xFF5267E8);
    return const SudokuBoardColors(
      scaffoldBackground: Color(0xFFF5F6FA),
      chromeTitle: Color(0xFF252B45),
      chromeSubtitle: Colors.grey,
      chromeStatusLabel: Colors.grey,
      chromeStatusValue: Color(0xFF252B45),
      chromeIcon: accent,
      settingsButtonFill: Colors.white,
      difficultyChipFill: Colors.white,
      difficultyChipSelectedFill: accent,
      difficultyChipText: Colors.black54,
      difficultyChipTextSelected: Colors.white,
      primaryButtonFill: accent,
      primaryButtonText: Colors.white,
      boardBackground: Colors.white,
      boardBorder: Color(0xFF252B45),
      cellBaseA: Colors.white,
      cellBaseB: Colors.white,
      selectedFill: Color(0xFFDCE2FF),
      selectedDigit: Color(0xFF252B45),
      relatedHighlight: Colors.white,
      givenDigit: Color(0xFF252B45),
      enteredDigit: accent,
      gridLineThin: Color(0xFFE0E0E0),
      gridLineThick: Color(0xFF252B45),
      mistakeDigit: Color(0xFFE53935),
      numberPadBackground: Colors.white,
      numberPadForeground: accent,
      toolBarBackground: Color(0xFFF5F6FA),
      toolAccentIndicator: accent,
      enableBlockShading: false,
      enableRelatedHighlight: false,
    );
  }

  factory SudokuBoardColors.dark() {
    return const SudokuBoardColors(
      scaffoldBackground: Color(0xFF000000),
      chromeTitle: Color(0xFFFFFFFF),
      chromeSubtitle: Color(0xFF8E8E93),
      chromeStatusLabel: Color(0xFF8E8E93),
      chromeStatusValue: Color(0xFFFFFFFF),
      chromeIcon: Color(0xFFFFFFFF),
      settingsButtonFill: Color(0xFF1C1C1E),
      difficultyChipFill: Color(0xFF1C1C1E),
      difficultyChipSelectedFill: Color(0xFF007AFF),
      difficultyChipText: Color(0xFFAEAEB2),
      difficultyChipTextSelected: Colors.white,
      primaryButtonFill: Color(0xFF007AFF),
      primaryButtonText: Colors.white,
      boardBackground: Color(0xFF1C1C1E),
      boardBorder: Color(0xFF48484A),
      cellBaseA: Color(0xFF1C1C1E),
      cellBaseB: Color(0xFF1C1C1E),
      selectedFill: Color(0xFF007AFF),
      selectedDigit: Colors.white,
      relatedHighlight: Color(0xFF1C1C1E),
      givenDigit: Color(0xFFE5E5E7),
      enteredDigit: Color(0xFFE5E5E7),
      gridLineThin: Color(0xFF3A3A3C),
      gridLineThick: Color(0xFF48484A),
      mistakeDigit: Color(0xFFFF453A),
      numberPadBackground: Color(0xFF000000),
      numberPadForeground: Color(0xFF00B4FF),
      toolBarBackground: Color(0xFF000000),
      toolAccentIndicator: Color(0xFFFFD60A),
      enableBlockShading: false,
      enableRelatedHighlight: false,
    );
  }

  static SudokuBoardColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? SudokuBoardColors.dark()
        : SudokuBoardColors.light();
  }

  final Color scaffoldBackground;
  final Color chromeTitle;
  final Color chromeSubtitle;
  final Color chromeStatusLabel;
  final Color chromeStatusValue;
  final Color chromeIcon;
  final Color settingsButtonFill;
  final Color difficultyChipFill;
  final Color difficultyChipSelectedFill;
  final Color difficultyChipText;
  final Color difficultyChipTextSelected;
  final Color primaryButtonFill;
  final Color primaryButtonText;
  final Color boardBackground;
  final Color boardBorder;
  final Color cellBaseA;
  final Color cellBaseB;
  final Color selectedFill;
  final Color selectedDigit;
  final Color relatedHighlight;
  final Color givenDigit;
  final Color enteredDigit;
  final Color gridLineThin;
  final Color gridLineThick;
  final Color mistakeDigit;
  final Color numberPadBackground;
  final Color numberPadForeground;
  final Color toolBarBackground;
  final Color toolAccentIndicator;
  final bool enableBlockShading;
  final bool enableRelatedHighlight;
  final double digitSizeFactor;
  final double padDigitSizeFactor;

  double digitFontSizeForCell(double cellSize) => cellSize * digitSizeFactor;

  Color cellBackground({
    required int row,
    required int col,
    required int selectedIndex,
  }) {
    final index = row * 9 + col;
    if (index == selectedIndex) {
      return selectedFill;
    }
    if (enableRelatedHighlight && selectedIndex >= 0) {
      if (_isRelated(row, col, selectedIndex)) {
        return relatedHighlight;
      }
    }
    if (enableBlockShading) {
      final blockParity = (row ~/ 3 + col ~/ 3) % 2;
      return blockParity == 0 ? cellBaseA : cellBaseB;
    }
    return cellBaseA;
  }

  Color digitColor({
    required int row,
    required int col,
    required int value,
    required bool isGiven,
    required int selectedIndex,
    required bool isMistake,
  }) {
    if (value == 0) {
      return enteredDigit;
    }
    final index = row * 9 + col;
    if (index == selectedIndex) {
      return selectedDigit;
    }
    if (isMistake) {
      return mistakeDigit;
    }
    return isGiven ? givenDigit : enteredDigit;
  }

  bool _isRelated(int row, int col, int selectedIndex) {
    final selRow = selectedIndex ~/ 9;
    final selCol = selectedIndex % 9;
    if (row == selRow || col == selCol) {
      return true;
    }
    final boxRow = row ~/ 3;
    final boxCol = col ~/ 3;
    final selBoxRow = selRow ~/ 3;
    final selBoxCol = selCol ~/ 3;
    return boxRow == selBoxRow && boxCol == selBoxCol;
  }
}
import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class SudokuColors extends ThemeExtension<SudokuColors> {
  const SudokuColors({
    required this.boardBackground,
    required this.cellFill,
    required this.cellSelected,
    required this.cellHighlight,
    required this.cellPeer,
    required this.padKey,
    required this.padKeyNotes,
    required this.headerChip,
    required this.gridThin,
    required this.gridThick,
    required this.overlayScrim,
    required this.givenDigit,
    required this.userDigit,
    required this.selectedDigit,
  });

  final Color boardBackground;
  final Color cellFill;
  final Color cellSelected;
  final Color cellHighlight;
  final Color cellPeer;
  final Color padKey;
  final Color padKeyNotes;
  final Color headerChip;
  final Color gridThin;
  final Color gridThick;
  final Color overlayScrim;
  final Color givenDigit;
  final Color userDigit;
  final Color selectedDigit;

  static const SudokuColors light = SudokuColors(
    boardBackground: Color(0xFFF8FAFD),
    cellFill: Color(0xFFF8FAFD),
    cellSelected: AppColors.cellSelected,
    cellHighlight: AppColors.cellHighlight,
    cellPeer: Color(0xFFE9F2FC),
    padKey: Colors.white,
    padKeyNotes: Color(0xE6FFFFFF),
    headerChip: Colors.white,
    gridThin: Color(0xFFE0E0E0),
    gridThick: AppColors.onSurfaceDark,
    overlayScrim: Color(0xB8FFFFFF),
    givenDigit: AppColors.onSurfaceDark,
    userDigit: AppColors.userDigit,
    selectedDigit: AppColors.onSurfaceDark,
  );

  /// Reference-style dark board: near-black grid, light digits, blue selection.
  static const SudokuColors dark = SudokuColors(
    boardBackground: Color(0xFF121212),
    cellFill: Color(0xFF1A1A1A),
    cellSelected: AppColors.primary,
    cellHighlight: Color(0xFF28384A),
    cellPeer: Color(0xFF24303D),
    padKey: Color(0xFF161616),
    padKeyNotes: Color(0xFF161616),
    headerChip: Color(0xFF1A1A1A),
    gridThin: Color(0xFF333333),
    gridThick: Color(0xFF8A8A8A),
    overlayScrim: Color(0xE6000000),
    givenDigit: Color(0xFFF2F2F2),
    userDigit: AppColors.userDigit,
    selectedDigit: Color(0xFFE8E8E8),
  );

  static SudokuColors of(BuildContext context) {
    return Theme.of(context).extension<SudokuColors>() ?? light;
  }

  @override
  SudokuColors copyWith({
    Color? boardBackground,
    Color? cellFill,
    Color? cellSelected,
    Color? cellHighlight,
    Color? cellPeer,
    Color? padKey,
    Color? padKeyNotes,
    Color? headerChip,
    Color? gridThin,
    Color? gridThick,
    Color? overlayScrim,
    Color? givenDigit,
    Color? userDigit,
    Color? selectedDigit,
  }) {
    return SudokuColors(
      boardBackground: boardBackground ?? this.boardBackground,
      cellFill: cellFill ?? this.cellFill,
      cellSelected: cellSelected ?? this.cellSelected,
      cellHighlight: cellHighlight ?? this.cellHighlight,
      cellPeer: cellPeer ?? this.cellPeer,
      padKey: padKey ?? this.padKey,
      padKeyNotes: padKeyNotes ?? this.padKeyNotes,
      headerChip: headerChip ?? this.headerChip,
      gridThin: gridThin ?? this.gridThin,
      gridThick: gridThick ?? this.gridThick,
      overlayScrim: overlayScrim ?? this.overlayScrim,
      givenDigit: givenDigit ?? this.givenDigit,
      userDigit: userDigit ?? this.userDigit,
      selectedDigit: selectedDigit ?? this.selectedDigit,
    );
  }

  @override
  SudokuColors lerp(ThemeExtension<SudokuColors>? other, double t) {
    if (other is! SudokuColors) {
      return this;
    }
    return SudokuColors(
      boardBackground:
          Color.lerp(boardBackground, other.boardBackground, t)!,
      cellFill: Color.lerp(cellFill, other.cellFill, t)!,
      cellSelected: Color.lerp(cellSelected, other.cellSelected, t)!,
      cellHighlight: Color.lerp(cellHighlight, other.cellHighlight, t)!,
      cellPeer: Color.lerp(cellPeer, other.cellPeer, t)!,
      padKey: Color.lerp(padKey, other.padKey, t)!,
      padKeyNotes: Color.lerp(padKeyNotes, other.padKeyNotes, t)!,
      headerChip: Color.lerp(headerChip, other.headerChip, t)!,
      gridThin: Color.lerp(gridThin, other.gridThin, t)!,
      gridThick: Color.lerp(gridThick, other.gridThick, t)!,
      overlayScrim: Color.lerp(overlayScrim, other.overlayScrim, t)!,
      givenDigit: Color.lerp(givenDigit, other.givenDigit, t)!,
      userDigit: Color.lerp(userDigit, other.userDigit, t)!,
      selectedDigit: Color.lerp(selectedDigit, other.selectedDigit, t)!,
    );
  }
}
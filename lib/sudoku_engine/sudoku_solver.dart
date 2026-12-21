import 'dart:math';

import 'sudoku_validator.dart';

abstract final class SudokuSolver {
  static bool solve(List<int> grid, {Random? random}) {
    final rng = random ?? Random();
    final emptyIndex = _firstEmpty(grid);
    if (emptyIndex == -1) {
      return true;
    }

    final digits = List<int>.generate(9, (i) => i + 1)..shuffle(rng);
    for (final digit in digits) {
      if (SudokuValidator.isValidPlacement(grid, emptyIndex, digit)) {
        grid[emptyIndex] = digit;
        if (solve(grid, random: rng)) {
          return true;
        }
        grid[emptyIndex] = 0;
      }
    }
    return false;
  }

  static List<int>? generateCompleteGrid({Random? random}) {
    final grid = List<int>.filled(SudokuValidator.cellCount, 0);
    final solved = solve(grid, random: random ?? Random());
    return solved ? List<int>.from(grid) : null;
  }

  static final _units = [
    for (var n = 0; n < 9; n++) ...[
      [for (var i = 0; i < 9; i++) n * 9 + i],
      [for (var i = 0; i < 9; i++) i * 9 + n],
      [
        for (var i = 0; i < 9; i++)
          n ~/ 3 * 27 + n % 3 * 3 + i ~/ 3 * 9 + i % 3,
      ],
    ],
  ];

  /// Every move is forced by the givens and earlier moves, so a valid finish
  /// also proves uniqueness. Never consults an answer or tries a branch.
  /// Apply simultaneous moves so the grade is independent of scan order.
  static ({List<int> solution, int hiddenRounds})? solveLogically(
    List<int> cells,
  ) {
    if (cells.length != SudokuValidator.cellCount ||
        cells.any((digit) => digit < 0 || digit > 9)) {
      return null;
    }
    final grid = List.of(cells);
    final masks = List.filled(grid.length, 0);
    var hiddenRounds = 0;
    while (grid.contains(0)) {
      for (var i = 0; i < grid.length; i++) {
        masks[i] = grid[i] == 0 ? 0x3fe : 0; // Bits 1..9.
      }
      for (final unit in _units) {
        var used = 0;
        for (final i in unit) {
          used |= 1 << grid[i];
        }
        for (final i in unit) {
          masks[i] &= ~used;
        }
      }

      var changed = false;
      for (var i = 0; i < grid.length; i++) {
        if (grid[i] != 0) continue;
        final mask = masks[i];
        if (mask == 0) return null;
        if (mask & (mask - 1) == 0) {
          grid[i] = mask.bitLength - 1;
          changed = true;
        }
      }
      if (changed) continue;

      // Hidden singles: a digit has exactly one place in a row, column or box.
      for (final unit in _units) {
        var seen = 0;
        var repeated = 0;
        for (final i in unit) {
          repeated |= seen & masks[i];
          seen |= masks[i];
        }
        final unique = seen & ~repeated;
        if (unique == 0) continue;
        for (final i in unit) {
          final forced = masks[i] & unique;
          if (forced == 0) continue;
          if (forced & (forced - 1) != 0) return null;
          final digit = forced.bitLength - 1;
          if (grid[i] != 0 && grid[i] != digit) return null;
          grid[i] = digit;
          changed = true;
        }
      }
      if (!changed) return null;
      hiddenRounds++;
    }
    if (!SudokuValidator.isSolved(grid)) return null;
    return (solution: grid, hiddenRounds: hiddenRounds);
  }

  /// Beginner and Easy require naked singles alone.
  static bool canSolveBySingles(List<int> cells, List<int> solution) {
    final result = solveLogically(cells);
    if (result == null ||
        result.hiddenRounds != 0 ||
        solution.length != SudokuValidator.cellCount) {
      return false;
    }
    for (var i = 0; i < solution.length; i++) {
      if (result.solution[i] != solution[i]) return false;
    }
    return true;
  }

  static int _firstEmpty(List<int> grid) {
    for (var i = 0; i < grid.length; i++) {
      if (grid[i] == 0) {
        return i;
      }
    }
    return -1;
  }
}

import 'dart:math';

import 'sudoku_difficulty.dart';
import 'sudoku_patterns.dart';
import 'sudoku_solver.dart';
import 'sudoku_validator.dart';

class GeneratedPuzzle {
  const GeneratedPuzzle({
    required this.cells,
    required this.givens,
    required this.solution,
    required this.difficulty,
  });

  final List<int> cells;
  final List<bool> givens;
  final List<int> solution;
  final SudokuDifficulty difficulty;

  /// Check externally supplied boards before creating a playable game.
  bool get isValid {
    final expected = SudokuGenerator._verifiedSolution(difficulty, cells);
    if (expected == null ||
        givens.length != expected.length ||
        solution.length != expected.length) {
      return false;
    }
    for (var i = 0; i < expected.length; i++) {
      if (givens[i] != (cells[i] != 0) || solution[i] != expected[i]) {
        return false;
      }
    }
    return true;
  }
}

abstract final class SudokuGenerator {
  static GeneratedPuzzle generate(
    SudokuDifficulty difficulty, {
    Random? random,
  }) {
    final rng = random ?? Random();
    // A 22-clue grid rarely survives random removal. Use a randomized
    // low-clue pattern instead of doing an unbounded search on the UI thread.
    if (difficulty != SudokuDifficulty.cetin) {
      final solution = SudokuSolver.generateCompleteGrid(random: rng);
      if (solution != null) {
        final puzzle = _removeClues(difficulty, solution, rng);
        if (puzzle != null) return puzzle;
      }
    }

    final cells = SudokuPatterns.randomized(difficulty, rng);
    return _verifiedPuzzle(difficulty, cells) ??
        (throw StateError('Invalid Sudoku pattern for ${difficulty.name}.'));
  }

  static GeneratedPuzzle? _removeClues(
    SudokuDifficulty difficulty,
    List<int> solution,
    Random rng,
  ) {
    final incremental =
        difficulty == SudokuDifficulty.medium ||
        difficulty == SudokuDifficulty.hard;
    final attempts = incremental ? 4 : 16;
    final indices = List<int>.generate(SudokuValidator.cellCount, (i) => i);
    for (var attempt = 0; attempt < attempts; attempt++) {
      indices.shuffle(rng);
      final cells = List<int>.of(solution);
      var clues = cells.length;
      for (final index in indices) {
        cells[index] = 0;
        if (incremental && SudokuSolver.solveLogically(cells) == null) {
          cells[index] = solution[index];
          continue;
        }
        if (--clues == difficulty.clueCount) break;
      }
      final puzzle = _verifiedPuzzle(difficulty, cells);
      if (puzzle != null) return puzzle;
    }
    return null;
  }

  static List<int>? _verifiedSolution(
    SudokuDifficulty difficulty,
    List<int> cells,
  ) {
    if (cells.where((digit) => digit != 0).length != difficulty.clueCount) {
      return null;
    }
    final result = SudokuSolver.solveLogically(cells);
    if (result == null) return null;
    final rounds = result.hiddenRounds;
    final matchesLevel = switch (difficulty) {
      SudokuDifficulty.beginner || SudokuDifficulty.easy => rounds == 0,
      SudokuDifficulty.medium => rounds == 1 || rounds == 2,
      SudokuDifficulty.hard => rounds == 3 || rounds == 4,
      SudokuDifficulty.cetin => rounds >= 5,
    };
    return matchesLevel ? result.solution : null;
  }

  static GeneratedPuzzle? _verifiedPuzzle(
    SudokuDifficulty difficulty,
    List<int> cells,
  ) {
    // Store only the result derived from the givens, never a guessed answer.
    final solution = _verifiedSolution(difficulty, cells);
    if (solution == null) return null;
    final givens = List<bool>.generate(
      SudokuValidator.cellCount,
      (index) => cells[index] != 0,
    );

    return GeneratedPuzzle(
      cells: List<int>.unmodifiable(cells),
      givens: List<bool>.unmodifiable(givens),
      solution: List<int>.unmodifiable(solution),
      difficulty: difficulty,
    );
  }
}

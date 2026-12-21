import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/sudoku/presentation/cubit/sudoku_home_cubit.dart';
import 'package:sudoku/sudoku_engine/sudoku_engine.dart';

void main() {
  test('a missing or invalid answer cannot pass the singles check', () {
    final invalid = List.filled(81, 1);
    expect(SudokuSolver.canSolveBySingles([], []), isFalse);
    expect(SudokuSolver.canSolveBySingles(invalid, invalid), isFalse);
  });

  test('rejects the reported 1/7 rectangle with either stored answer', () {
    final givens = _digits(
      '020693001000271436630004297'
      '100408023846930000293705864'
      '510000648064859000000106359',
    );
    final remaining = _digits(
      '427693581958271436631584297'
      '175468923846932005293715864'
      '519327648364859002782146359',
    );
    expect(_countSolutions(givens), 2);
    expect(_countSolutions(remaining), 2);
    for (final digit in [1, 7]) {
      final answer = List.of(remaining)
        ..[42] = digit
        ..[43] = 8 - digit
        ..[69] = 8 - digit
        ..[70] = digit;
      expect(SudokuValidator.isSolved(answer), isTrue);
      expect(SudokuSolver.canSolveBySingles(givens, answer), isFalse);
      expect(SudokuSolver.canSolveBySingles(remaining, answer), isFalse);
      expect(SudokuSolver.solveLogically(givens), isNull);
      expect(
        () => SudokuGame.fromPuzzle(
          GeneratedPuzzle(
            cells: givens,
            givens: givens.map((d) => d != 0).toList(),
            solution: answer,
            difficulty: SudokuDifficulty.beginner,
          ),
        ),
        throwsArgumentError,
      );
    }
  });

  test('2/5/7 cycle stalls from both the transcribed clues and screen', () {
    final clues = _digits(
      '003104289000030006201809040'
      '068090023732481065190623804'
      '046010708819306452527040631',
    );
    final remaining = _digits(
      '673154289984030516251869347'
      '468090123732481965195623874'
      '346010798819376452527948631',
    );
    // The transcription contains 53 dark digits, not the original 50.
    expect(clues.where((d) => d != 0), hasLength(53));
    for (final board in [clues, remaining]) {
      expect(_countSolutions(board), 2);
      expect(_solveSingles(board), isNull);
      expect(SudokuSolver.solveLogically(board), isNull);
    }
    for (final cycle in ['277552', '725725']) {
      final solved = List.of(remaining);
      const holes = [12, 14, 30, 32, 57, 59];
      for (var i = 0; i < holes.length; i++) {
        solved[holes[i]] = int.parse(cycle[i]);
      }
      expect(SudokuValidator.isSolved(solved), isTrue);
      expect(SudokuSolver.canSolveBySingles(clues, solved), isFalse);
    }
  });

  test('rejects a mismatched stored answer or clue mask on import', () {
    final puzzle = SudokuGenerator.generate(
      SudokuDifficulty.easy,
      random: Random(9),
    );
    for (final corruptMask in [true, false]) {
      final imported = GeneratedPuzzle(
        cells: puzzle.cells,
        givens: corruptMask
            ? (List.of(puzzle.givens)..[0] = !puzzle.givens.first)
            : puzzle.givens,
        solution: corruptMask
            ? puzzle.solution
            : puzzle.solution.map((d) => 10 - d).toList(),
        difficulty: puzzle.difficulty,
      );
      expect(() => SudokuGame.fromPuzzle(imported), throwsArgumentError);
    }
  });

  test(
    'preview, lobby, start, switch and retry all produce verified games',
    () {
      final preview = SudokuGame.preview(random: Random(0));
      expect(_solveSingles(preview.cells)?.solution, preview.solution);
      final cubit = SudokuHomeCubit();
      addTearDown(cubit.close);
      void check(SudokuDifficulty level) {
        final state = cubit.state;
        expect(state.difficulty, level);
        _checkPuzzle(
          GeneratedPuzzle(
            cells: state.cells,
            solution: state.solution,
            givens: state.givens,
            difficulty: level,
          ),
          level.clueCount,
        );
      }

      check(SudokuDifficulty.medium);
      for (final level in SudokuDifficulty.values) {
        cubit.setPreviewDifficulty(level);
        check(level);
        cubit.confirmStartGame();
        check(level);
        cubit.retryGame();
        check(level);
        final next = SudokuDifficulty.values[(level.index + 1) % 5];
        cubit.setDifficulty(next);
        check(next);
        cubit.returnToLobby();
        check(next);
      }
    },
  );

  for (final (level, clues) in [
    (SudokuDifficulty.beginner, 50),
    (SudokuDifficulty.easy, 42),
    (SudokuDifficulty.medium, 34),
    (SudokuDifficulty.hard, 28),
    (SudokuDifficulty.cetin, 22),
  ]) {
    group(level.name, () {
      test('seed 0 no longer returns an ambiguous puzzle', () {
        final puzzle = SudokuGenerator.generate(level, random: Random(0));
        _checkPuzzle(puzzle, clues);
        final wrongAnswer = puzzle.solution.map((d) => 10 - d).toList();
        expect(
          SudokuSolver.canSolveBySingles(puzzle.cells, wrongAnswer),
          isFalse,
        );
      });

      test('varied seeds give unique puzzles solvable without branching', () {
        final masks = <String>{};
        final solutions = <String>{};
        for (var seed = 1; seed < 100; seed++) {
          final puzzle = SudokuGenerator.generate(level, random: Random(seed));
          _checkPuzzle(puzzle, clues);
          masks.add(puzzle.givens.join());
          solutions.add(puzzle.solution.join());
        }
        expect(masks.length, greaterThan(90));
        expect(solutions.length, greaterThan(90));
      });

      test('adverse randomness still produces a verified puzzle', () {
        final random = _NoShuffle();
        final puzzle = SudokuGenerator.generate(level, random: random);
        if (level != SudokuDifficulty.cetin) {
          expect(random.removalAttempts, greaterThan(1));
        }
        _checkPuzzle(puzzle, clues);
      });
    });
  }
}

List<int> _digits(String text) => text.split('').map(int.parse).toList();

void _checkPuzzle(GeneratedPuzzle puzzle, int clues) {
  expect(puzzle.cells.where((d) => d != 0).length, clues);
  expect(puzzle.givens, puzzle.cells.map((d) => d != 0));
  expect(SudokuValidator.isSolved(puzzle.solution), isTrue);
  expect(_countSolutions(puzzle.cells), 1);
  final logical = _solveSingles(puzzle.cells)!;
  expect(logical.solution, puzzle.solution);
  final rounds = switch (puzzle.difficulty) {
    SudokuDifficulty.beginner || SudokuDifficulty.easy => equals(0),
    SudokuDifficulty.medium => inInclusiveRange(1, 2),
    SudokuDifficulty.hard => inInclusiveRange(3, 4),
    SudokuDifficulty.cetin => greaterThanOrEqualTo(5),
  };
  expect(logical.hiddenRounds, rounds);
  expect(
    SudokuSolver.canSolveBySingles(puzzle.cells, puzzle.solution),
    logical.hiddenRounds == 0,
  );
  expect(puzzle.isValid, isTrue);
}

// Independent of the engine's solver, validator and stored answer.
Set<int> _candidates(List<int> grid, int index) {
  final options = {1, 2, 3, 4, 5, 6, 7, 8, 9};
  final row = index ~/ 9;
  final column = index % 9;
  final boxStart = row ~/ 3 * 27 + column ~/ 3 * 3;
  for (var i = 0; i < 9; i++) {
    options.remove(grid[row * 9 + i]);
    options.remove(grid[i * 9 + column]);
    options.remove(grid[boxStart + i ~/ 3 * 9 + i % 3]);
  }
  return options;
}

({List<int> solution, int hiddenRounds})? _solveSingles(List<int> cells) {
  final grid = List.of(cells);
  var rounds = 0;
  while (grid.contains(0)) {
    final moves = <int, int>{};
    final places = <(int, int), List<int>>{};
    for (var i = 0; i < grid.length; i++) {
      if (grid[i] != 0) continue;
      final options = _candidates(grid, i);
      if (options.length == 1) moves[i] = options.single;
      for (final digit in options) {
        final units = [i ~/ 9, 9 + i % 9, 18 + i ~/ 27 * 3 + i % 9 ~/ 3];
        for (final unit in units) {
          (places[(unit, digit)] ??= []).add(i);
        }
      }
    }
    if (moves.isEmpty) {
      rounds++;
      places.forEach((key, positions) {
        if (positions.length == 1) moves[positions.single] = key.$2;
      });
    }
    if (moves.isEmpty) return null;
    moves.forEach((i, digit) => grid[i] = digit);
  }
  return (solution: grid, hiddenRounds: rounds);
}

// Search the smallest candidate set first and stop after the second answer.
int _countSolutions(List<int> grid) {
  var index = -1;
  Set<int>? best;
  for (var i = 0; i < grid.length; i++) {
    if (grid[i] != 0) continue;
    final options = _candidates(grid, i);
    if (best == null || options.length < best.length) {
      index = i;
      best = options;
      if (best.length <= 1) break;
    }
  }
  if (best == null) return 1;
  var count = 0;
  for (final digit in best) {
    count += _countSolutions(List.of(grid)..[index] = digit);
    if (count >= 2) return 2;
  }
  return count;
}

// Leave the shuffled indices in order: removing entire rows is ambiguous.
class _NoShuffle implements Random {
  int removalAttempts = 0;

  @override
  int nextInt(int max) {
    if (max == 81 && ++removalAttempts > 32) {
      fail('Generator did not bound its removal attempts.');
    }
    return max - 1;
  }

  @override
  bool nextBool() => throw UnsupportedError('Unexpected nextBool');

  @override
  double nextDouble() => throw UnsupportedError('Unexpected nextDouble');
}

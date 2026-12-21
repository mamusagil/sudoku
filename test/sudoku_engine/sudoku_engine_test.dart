import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/sudoku_engine/sudoku_engine.dart';

void main() {
  group('SudokuValidator', () {
    test('rejects duplicate in row', () {
      final grid = List<int>.filled(81, 0);
      grid[0] = 5;
      expect(SudokuValidator.isValidPlacement(grid, 1, 5), isFalse);
    });

    test('detects solved grid', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(7),
      );
      expect(SudokuValidator.isSolved(puzzle.solution), isTrue);
    });
  });

  group('SudokuGenerator', () {
    test('generates puzzle with expected clue count', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.medium,
        random: Random(42),
      );

      final clues = puzzle.cells.where((cell) => cell != 0).length;
      expect(clues, SudokuDifficulty.medium.clueCount);
      expect(puzzle.givens.where((given) => given).length, clues);
    });
  });

  group('SudokuGame', () {
    test('does not allow editing givens', () {
      final game = SudokuGame.generate(SudokuDifficulty.easy);
      final givenIndex = game.givens.indexWhere((given) => given);
      expect(game.place(givenIndex, 1), PlaceResult.invalid);
    });

    test('counts mistakes against solution', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(99),
      );
      final game = SudokuGame.fromPuzzle(puzzle);
      final emptyIndex = puzzle.cells.indexWhere((cell) => cell == 0);
      final correct = puzzle.solution[emptyIndex];

      final wrongDigit = correct == 9 ? 8 : correct + 1;
      expect(wrongDigit, isNot(correct));

      game.place(emptyIndex, wrongDigit);
      expect(game.mistakes, 1);
    });

    test('counts each wrong placement including consecutive edits', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(77),
      );
      final game = SudokuGame.fromPuzzle(puzzle);

      final empties = <int>[
        for (var i = 0; i < SudokuValidator.cellCount; i++)
          if (puzzle.cells[i] == 0) i,
      ];
      expect(empties.length, greaterThanOrEqualTo(2));

      final first = empties[0];
      final boxRow = (first ~/ 9) ~/ 3;
      final boxCol = (first % 9) ~/ 3;
      final second = empties.firstWhere(
        (i) =>
            i != first &&
            (i ~/ 9) ~/ 3 == boxRow &&
            (i % 9) ~/ 3 == boxCol,
        orElse: () => empties[1],
      );

      int wrongFor(int index) {
        final correct = puzzle.solution[index];
        return correct == 9 ? 8 : correct + 1;
      }

      int altWrongFor(int index) {
        final primary = wrongFor(index);
        return primary == 8 ? 7 : 8;
      }

      game.place(first, wrongFor(first));
      game.place(second, wrongFor(second));
      expect(game.mistakes, 2);

      game.place(first, altWrongFor(first));
      expect(game.mistakes, 3);
    });

    test('applyHint fills empty cell and locks it', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(30),
      );
      final game = SudokuGame.fromPuzzle(puzzle);
      final emptyIndex = puzzle.cells.indexWhere((cell) => cell == 0);
      final before = game.hintsRemaining;

      expect(game.applyHint(emptyIndex), isTrue);
      expect(game.cells[emptyIndex], puzzle.solution[emptyIndex]);
      expect(game.isGiven(emptyIndex), isFalse);
      expect(game.isHinted(emptyIndex), isTrue);
      expect(game.hintsRemaining, before - 1);
    });

    test('toggleNote adds and removes pencil marks', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(21),
      );
      final game = SudokuGame.fromPuzzle(puzzle);
      final emptyIndex = puzzle.cells.indexWhere((cell) => cell == 0);

      expect(game.toggleNote(emptyIndex, 4), isTrue);
      expect(game.notesSnapshot()[emptyIndex], [4]);
      expect(game.toggleNote(emptyIndex, 4), isTrue);
      expect(game.notesSnapshot()[emptyIndex], isEmpty);
    });

    test('eraseCell clears value and notes', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(22),
      );
      final game = SudokuGame.fromPuzzle(puzzle);
      final emptyIndex = puzzle.cells.indexWhere((cell) => cell == 0);
      final digit = puzzle.solution[emptyIndex];

      game.toggleNote(emptyIndex, 2);
      game.place(emptyIndex, digit);
      game.eraseCell(emptyIndex);

      expect(game.cells[emptyIndex], 0);
      expect(game.notesSnapshot()[emptyIndex], isEmpty);
    });

    test('placementsRemaining still allows digit after wrong entry elsewhere', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(31),
      );
      final game = SudokuGame.fromPuzzle(puzzle);
      final emptyIndex = puzzle.cells.indexWhere((cell) => cell == 0);
      final correct = puzzle.solution[emptyIndex];
      final wrong = correct == 9 ? 8 : correct + 1;

      game.place(emptyIndex, wrong);

      expect(game.placementsRemainingForDigit(correct), greaterThan(0));
    });

    test('clear removes user-entered values only', () {
      final puzzle = SudokuGenerator.generate(
        SudokuDifficulty.easy,
        random: Random(11),
      );
      final game = SudokuGame.fromPuzzle(puzzle);
      final emptyIndex = puzzle.cells.indexWhere((cell) => cell == 0);
      final digit = puzzle.solution[emptyIndex];

      game.place(emptyIndex, digit);
      expect(game.cells[emptyIndex], digit);
      expect(game.clear(emptyIndex), isTrue);
      expect(game.cells[emptyIndex], 0);
    });
  });
}

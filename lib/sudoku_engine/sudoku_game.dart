import 'dart:math';

import 'sudoku_difficulty.dart';
import 'sudoku_generator.dart';
import 'sudoku_validator.dart';

enum PlaceResult { unchanged, placed, invalid }

abstract final class SudokuGameLimits {
  static const int maxHints = 3;
}

class SudokuGame {
  SudokuGame._({
    required List<int> cells,
    required List<bool> givens,
    required List<int> solution,
    required this.difficulty,
  }) : _cells = List<int>.from(cells),
       _givens = List<bool>.from(givens),
       _solution = List<int>.from(solution),
       _hinted = List.filled(SudokuValidator.cellCount, false),
       _notes = List.generate(SudokuValidator.cellCount, (_) => <int>{});

  factory SudokuGame.generate(SudokuDifficulty difficulty) {
    return SudokuGame.fromPuzzle(SudokuGenerator.generate(difficulty));
  }

  /// Preview boards use the same verification as playable ones.
  factory SudokuGame.preview({Random? random}) {
    return SudokuGame.fromPuzzle(
      SudokuGenerator.generate(SudokuDifficulty.medium, random: random),
    );
  }

  factory SudokuGame.fromPuzzle(GeneratedPuzzle puzzle) {
    if (!puzzle.isValid) {
      throw ArgumentError('Puzzle does not match its difficulty or solution.');
    }
    return SudokuGame._(
      cells: puzzle.cells,
      givens: puzzle.givens,
      solution: puzzle.solution,
      difficulty: puzzle.difficulty,
    );
  }

  final List<bool> _givens;
  final List<bool> _hinted;
  final List<int> _solution;
  final SudokuDifficulty difficulty;
  final List<int> _cells;
  final List<Set<int>> _notes;
  int mistakes = 0;
  int hintsRemaining = SudokuGameLimits.maxHints;

  List<int> get cells => List<int>.unmodifiable(_cells);
  List<int> get solution => List<int>.unmodifiable(_solution);
  List<bool> get givens => List<bool>.unmodifiable(_givens);

  /// How many cells still need [digit] to match the puzzle solution.
  int placementsRemainingForDigit(int digit) {
    var remaining = 0;
    for (var i = 0; i < SudokuValidator.cellCount; i++) {
      if (_solution[i] == digit && _cells[i] != digit) {
        remaining++;
      }
    }
    return remaining;
  }

  List<bool> get hinted => List<bool>.unmodifiable(_hinted);

  List<List<int>> notesSnapshot() {
    return List.generate(
      SudokuValidator.cellCount,
      (index) => List<int>.from(_notes[index])..sort(),
      growable: false,
    );
  }

  bool isGiven(int index) => _givens[index];

  bool isHinted(int index) => _hinted[index];

  bool isEditable(int index) => !_givens[index] && !_hinted[index];

  bool isWrongAt(int index) {
    final value = _cells[index];
    if (value == 0 || _givens[index] || _hinted[index]) {
      return false;
    }
    return value != _solution[index];
  }

  bool get isSolved {
    for (var i = 0; i < SudokuValidator.cellCount; i++) {
      if (_cells[i] != _solution[i]) {
        return false;
      }
    }
    return true;
  }


  PlaceResult place(int index, int value) {
    if (index < 0 || index >= SudokuValidator.cellCount) {
      return PlaceResult.invalid;
    }
    if (!isEditable(index) || value < 1 || value > 9) {
      return PlaceResult.invalid;
    }
    if (_cells[index] == value) {
      return PlaceResult.unchanged;
    }

    _cells[index] = value;
    _notes[index].clear();
    if (_cells[index] != _solution[index]) {
      mistakes += 1;
    }
    return PlaceResult.placed;
  }

  bool clear(int index) {
    if (!isEditable(index)) {
      return false;
    }
    if (_cells[index] == 0) {
      return false;
    }
    _cells[index] = 0;
    return true;
  }

  bool toggleNote(int index, int digit) {
    if (!isEditable(index) || _cells[index] != 0) {
      return false;
    }
    if (digit < 1 || digit > 9) {
      return false;
    }
    if (_notes[index].contains(digit)) {
      _notes[index].remove(digit);
    } else {
      _notes[index].add(digit);
    }
    return true;
  }

  bool applyHint(int index) {
    if (hintsRemaining <= 0) {
      return false;
    }
    if (!isEditable(index) || _cells[index] != 0) {
      return false;
    }

    _cells[index] = _solution[index];
    _hinted[index] = true;
    _notes[index].clear();
    hintsRemaining -= 1;
    return true;
  }

  bool eraseCell(int index) {
    if (!isEditable(index)) {
      return false;
    }
    var changed = false;
    if (_cells[index] != 0) {
      _cells[index] = 0;
      changed = true;
    }
    if (_notes[index].isNotEmpty) {
      _notes[index].clear();
      changed = true;
    }
    return changed;
  }
}

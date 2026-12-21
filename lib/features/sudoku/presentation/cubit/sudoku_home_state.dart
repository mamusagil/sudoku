import 'package:flutter/foundation.dart';

import '../../../../sudoku_engine/sudoku_engine.dart';

export '../../../../sudoku_engine/sudoku_difficulty.dart';

@immutable
class SudokuHomeState {
  const SudokuHomeState({
    required this.selectedCell,
    required this.difficulty,
    required this.cells,
    required this.solution,
    required this.givens,
    required this.hinted,
    required this.mistakes,
    required this.isSolved,
    required this.incorrectCells,
    required this.cellNotes,
    required this.notesMode,
    required this.hintsRemaining,
    required this.elapsedSeconds,
    required this.isPaused,
    required this.gameStarted,
    this.highlightedDigit,
    this.inGameMenuOpen = false,
  });

  final int selectedCell;
  final SudokuDifficulty difficulty;
  final List<int> cells;
  final List<int> solution;
  final List<bool> givens;
  final List<bool> hinted;
  final int mistakes;
  final bool isSolved;
  final List<bool> incorrectCells;
  final List<List<int>> cellNotes;
  final bool notesMode;
  final int hintsRemaining;
  final int elapsedSeconds;
  final bool isPaused;
  final bool gameStarted;
  final int? highlightedDigit;
  final bool inGameMenuOpen;

  static const int _gridSize = 9;
  int valueAt(int row, int col) => cells[row * _gridSize + col];

  bool isGivenAt(int row, int col) => givens[row * _gridSize + col];

  bool isEditableAt(int row, int col) {
    final index = row * _gridSize + col;
    return !givens[index] && !hinted[index];
  }

  bool isIncorrectAt(int row, int col) => incorrectCells[row * _gridSize + col];

  bool isPeerOfSelected(int row, int col) {
    final selectedRow = selectedCell ~/ _gridSize;
    final selectedCol = selectedCell % _gridSize;
    if (row == selectedRow && col == selectedCol) {
      return false;
    }
    final sameRow = row == selectedRow;
    final sameCol = col == selectedCol;
    final sameBox =
        row ~/ 3 == selectedRow ~/ 3 && col ~/ 3 == selectedCol ~/ 3;
    return sameRow || sameCol || sameBox;
  }

  List<int> notesAt(int row, int col) => cellNotes[row * _gridSize + col];

  int remainingForDigit(int digit) {
    var remaining = 0;
    for (var i = 0; i < cells.length; i++) {
      if (solution[i] == digit && cells[i] != digit) {
        remaining++;
      }
    }
    return remaining;
  }

  bool isDigitCompleteOnBoard(int digit) => remainingForDigit(digit) <= 0;

  int get maxMistakes => difficulty.maxMistakes;


  String get formattedElapsed {
    final minutes = elapsedSeconds ~/ 60;
    final seconds = elapsedSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  factory SudokuHomeState.fromGame(
    SudokuGame game, {
    int selectedCell = 0,
    int? highlightedDigit,
    bool notesMode = false,
    int elapsedSeconds = 0,
    bool isPaused = false,
    bool gameStarted = true,
  }) {
    return SudokuHomeState(
      selectedCell: selectedCell,
      difficulty: game.difficulty,
      cells: game.cells,
      solution: game.solution,
      givens: game.givens,
      hinted: game.hinted,
      mistakes: game.mistakes,
      isSolved: game.isSolved,
      incorrectCells: List<bool>.generate(
        SudokuValidator.cellCount,
        game.isWrongAt,
        growable: false,
      ),
      cellNotes: game.notesSnapshot(),
      notesMode: notesMode,
      hintsRemaining: game.hintsRemaining,
      elapsedSeconds: elapsedSeconds,
      isPaused: isPaused,
      gameStarted: gameStarted,
      highlightedDigit: highlightedDigit,
    );
  }

  SudokuHomeState copyWith({
    int? selectedCell,
    SudokuDifficulty? difficulty,
    List<int>? cells,
    List<int>? solution,
    List<bool>? givens,
    List<bool>? hinted,
    int? mistakes,
    bool? isSolved,
    List<bool>? incorrectCells,
    List<List<int>>? cellNotes,
    bool? notesMode,
    int? hintsRemaining,
    int? elapsedSeconds,
    bool? isPaused,
    bool? gameStarted,
    int? highlightedDigit,
    bool? inGameMenuOpen,
    bool clearHighlightedDigit = false,
  }) {
    return SudokuHomeState(
      selectedCell: selectedCell ?? this.selectedCell,
      difficulty: difficulty ?? this.difficulty,
      cells: cells ?? this.cells,
      solution: solution ?? this.solution,
      givens: givens ?? this.givens,
      hinted: hinted ?? this.hinted,
      mistakes: mistakes ?? this.mistakes,
      isSolved: isSolved ?? this.isSolved,
      incorrectCells: incorrectCells ?? this.incorrectCells,
      cellNotes: cellNotes ?? this.cellNotes,
      notesMode: notesMode ?? this.notesMode,
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isPaused: isPaused ?? this.isPaused,
      gameStarted: gameStarted ?? this.gameStarted,
      highlightedDigit: clearHighlightedDigit
          ? null
          : (highlightedDigit ?? this.highlightedDigit),
      inGameMenuOpen: inGameMenuOpen ?? this.inGameMenuOpen,
    );
  }
}

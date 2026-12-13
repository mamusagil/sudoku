import 'package:flutter/foundation.dart';

enum SudokuDifficulty { easy, medium, hard }

@immutable
class SudokuHomeState {
  const SudokuHomeState({
    required this.selectedCell,
    required this.difficulty,
    required this.board,
  });

  final int selectedCell;
  final SudokuDifficulty difficulty;
  final List<List<int>> board;

  static final List<List<int>> initialBoard = [
    [5, 3, 0, 0, 7, 0, 0, 0, 0],
    [6, 0, 0, 1, 9, 5, 0, 0, 0],
    [0, 9, 8, 0, 0, 0, 0, 6, 0],
    [8, 0, 0, 0, 6, 0, 0, 0, 3],
    [4, 0, 0, 8, 0, 3, 0, 0, 1],
    [7, 0, 0, 0, 2, 0, 0, 0, 6],
    [0, 6, 0, 0, 0, 0, 2, 8, 0],
    [0, 0, 0, 4, 1, 9, 0, 0, 5],
    [0, 0, 0, 0, 8, 0, 0, 7, 9],
  ];

  factory SudokuHomeState.initial() {
    return SudokuHomeState(
      selectedCell: 4,
      difficulty: SudokuDifficulty.medium,
      board: initialBoard
          .map((row) => List<int>.from(row))
          .toList(growable: false),
    );
  }

  SudokuHomeState copyWith({
    int? selectedCell,
    SudokuDifficulty? difficulty,
    List<List<int>>? board,
  }) {
    return SudokuHomeState(
      selectedCell: selectedCell ?? this.selectedCell,
      difficulty: difficulty ?? this.difficulty,
      board: board ?? this.board,
    );
  }
}

enum SudokuDifficulty {
  beginner,
  easy,
  medium,
  hard,
  cetin;

  /// Target number of given (clue) cells for generated puzzles.
  int get clueCount => switch (this) {
        SudokuDifficulty.beginner => 50,
        SudokuDifficulty.easy => 42,
        SudokuDifficulty.medium => 34,
        SudokuDifficulty.hard => 28,
        SudokuDifficulty.cetin => 22,
      };

  /// Wrong placements allowed before the puzzle is considered lost.
  int get maxMistakes => switch (this) {
        SudokuDifficulty.beginner => 6,
        SudokuDifficulty.easy => 5,
        SudokuDifficulty.medium => 4,
        SudokuDifficulty.hard => 3,
        SudokuDifficulty.cetin => 2,
      };
}

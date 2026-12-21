// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sudoku';

  @override
  String get headerTitle => 'Sudoku';

  @override
  String get tagline => 'Mind training starts here';

  @override
  String get difficultyBeginner => 'Beginner';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyCetin => 'Expert';

  @override
  String get difficultySelect => 'Level';

  @override
  String get statTime => 'TIME';

  @override
  String get statMistakes => 'Mistakes';

  @override
  String get statHints => 'HINTS';

  @override
  String get newGame => 'New Game';

  @override
  String get startGame => 'Start';

  @override
  String get puzzleComplete => 'Congratulations! Puzzle solved.';

  @override
  String get victoryTitle => 'Congratulations, you finished!';

  @override
  String get victoryDone => 'Done';

  @override
  String get erase => 'Erase';

  @override
  String get notes => 'Notes';

  @override
  String get hintNeedsEmptyCell => 'Select an empty cell to use a hint.';

  @override
  String get hintNoneLeft => 'No hints remaining.';

  @override
  String get resumeGame => 'Resume';

  @override
  String get gameMenuRestart => 'Start new game';

  @override
  String get gameMenuExit => 'Leave game';

  @override
  String get gameOverTitle => 'Game over';

  @override
  String get gameOverMessage => 'You have no mistakes left.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsRules => 'Game rules';

  @override
  String get rulesClose => 'Close';

  @override
  String get rulesBody =>
      'Sudoku is played on a 9×9 grid. Fill the grid so each row, column, and 3×3 box contains the digits 1–9 exactly once.\n\n• Dark/given numbers are clues and cannot be changed.\n• Tap an empty cell, then pick a number from the pad.\n• Tap the same number again to clear the cell.\n• Use Notes mode for pencil marks in the smaller row.\n• Tap the timer control to pause or resume.\n• Choose New Game and pick Beginner, Easy, Medium, Hard, or Expert for different clue and mistake limits.\n• When mistakes run out, the game ends; use Try again to restart.';

  @override
  String get blockPuzzleEntry => 'Block Sudoku';

  @override
  String get blockPuzzleTitle => 'Block Sudoku';

  @override
  String get blockPuzzleScore => 'Score';

  @override
  String get blockPuzzleBest => 'Best';

  @override
  String get blockPuzzleGameOverTitle => 'No moves left';

  @override
  String get blockPuzzlePlayAgain => 'Play again';

  @override
  String get blockPuzzleHint =>
      'Drag the blocks onto the grid. Fill a row, a column or a 3×3 box to clear it.';
}

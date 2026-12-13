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
  String get headerTitle => 'SUDOKU';

  @override
  String get tagline => 'Mind training starts here';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get statTime => 'TIME';

  @override
  String get statMistakes => 'MISTAKES';

  @override
  String get statHints => 'HINTS';

  @override
  String get newGame => 'New Game';
}

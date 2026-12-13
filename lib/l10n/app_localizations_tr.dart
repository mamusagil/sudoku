// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Sudoku';

  @override
  String get headerTitle => 'SUDOKU';

  @override
  String get tagline => 'Zihin antrenmanı burada başlar';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get statTime => 'SÜRE';

  @override
  String get statMistakes => 'HATA';

  @override
  String get statHints => 'İPUCU';

  @override
  String get newGame => 'Yeni Oyun';
}

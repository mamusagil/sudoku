import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sudoku'**
  String get appTitle;

  /// No description provided for @headerTitle.
  ///
  /// In en, this message translates to:
  /// **'Sudoku'**
  String get headerTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Mind training starts here'**
  String get tagline;

  /// No description provided for @difficultyBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get difficultyBeginner;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyCetin.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get difficultyCetin;

  /// No description provided for @difficultySelect.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get difficultySelect;

  /// No description provided for @statTime.
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get statTime;

  /// No description provided for @statMistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get statMistakes;

  /// No description provided for @statHints.
  ///
  /// In en, this message translates to:
  /// **'HINTS'**
  String get statHints;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startGame;

  /// No description provided for @puzzleComplete.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Puzzle solved.'**
  String get puzzleComplete;

  /// No description provided for @victoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, you finished!'**
  String get victoryTitle;

  /// No description provided for @victoryDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get victoryDone;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @hintNeedsEmptyCell.
  ///
  /// In en, this message translates to:
  /// **'Select an empty cell to use a hint.'**
  String get hintNeedsEmptyCell;

  /// No description provided for @hintNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'No hints remaining.'**
  String get hintNoneLeft;

  /// No description provided for @resumeGame.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeGame;

  /// No description provided for @gameMenuRestart.
  ///
  /// In en, this message translates to:
  /// **'Start new game'**
  String get gameMenuRestart;

  /// No description provided for @gameMenuExit.
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get gameMenuExit;

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOverTitle;

  /// No description provided for @gameOverMessage.
  ///
  /// In en, this message translates to:
  /// **'You have no mistakes left.'**
  String get gameOverMessage;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsRules.
  ///
  /// In en, this message translates to:
  /// **'Game rules'**
  String get settingsRules;

  /// No description provided for @rulesClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get rulesClose;

  /// No description provided for @rulesBody.
  ///
  /// In en, this message translates to:
  /// **'Sudoku is played on a 9×9 grid. Fill the grid so each row, column, and 3×3 box contains the digits 1–9 exactly once.\n\n• Dark/given numbers are clues and cannot be changed.\n• Tap an empty cell, then pick a number from the pad.\n• Tap the same number again to clear the cell.\n• Use Notes mode for pencil marks in the smaller row.\n• Tap the timer control to pause or resume.\n• Choose New Game and pick Beginner, Easy, Medium, Hard, or Expert for different clue and mistake limits.\n• When mistakes run out, the game ends; use Try again to restart.'**
  String get rulesBody;

  /// No description provided for @blockPuzzleEntry.
  ///
  /// In en, this message translates to:
  /// **'Block Sudoku'**
  String get blockPuzzleEntry;

  /// No description provided for @blockPuzzleTitle.
  ///
  /// In en, this message translates to:
  /// **'Block Sudoku'**
  String get blockPuzzleTitle;

  /// No description provided for @blockPuzzleScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get blockPuzzleScore;

  /// No description provided for @blockPuzzleBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get blockPuzzleBest;

  /// No description provided for @blockPuzzleGameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get blockPuzzleGameOverTitle;

  /// No description provided for @blockPuzzlePlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get blockPuzzlePlayAgain;

  /// No description provided for @blockPuzzleHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the blocks onto the grid. Fill a row, a column or a 3×3 box to clear it.'**
  String get blockPuzzleHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

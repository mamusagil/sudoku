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
  String get headerTitle => 'Sudoku';

  @override
  String get tagline => 'Zihin antrenmanı burada başlar';

  @override
  String get difficultyBeginner => 'Başlangıç';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get difficultyCetin => 'Uzman';

  @override
  String get difficultySelect => 'Seviye';

  @override
  String get statTime => 'SÜRE';

  @override
  String get statMistakes => 'Hatalar';

  @override
  String get statHints => 'İPUCU';

  @override
  String get newGame => 'Yeni Oyun';

  @override
  String get startGame => 'Başlat';

  @override
  String get puzzleComplete => 'Tebrikler! Bulmacayı çözdün.';

  @override
  String get victoryTitle => 'Tebrikler, bitirdiniz!';

  @override
  String get victoryDone => 'Bitti';

  @override
  String get erase => 'Sil';

  @override
  String get notes => 'Not';

  @override
  String get hintNeedsEmptyCell => 'İpucu için boş bir hücre seç.';

  @override
  String get hintNoneLeft => 'İpucu hakkın kalmadı.';

  @override
  String get resumeGame => 'Devam et';

  @override
  String get gameMenuRestart => 'Yeni oyun başlat';

  @override
  String get gameMenuExit => 'Oyundan çık';

  @override
  String get gameOverTitle => 'Oyun bitti';

  @override
  String get gameOverMessage => 'Hata hakkın doldu.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsDarkMode => 'Koyu tema';

  @override
  String get settingsRules => 'Oyun kuralları';

  @override
  String get rulesClose => 'Kapat';

  @override
  String get rulesBody =>
      'Sudoku, 9×9 karede oynanır. Amaç her satır, sütun ve 3×3 bölgede 1–9 rakamlarını yalnızca bir kez kullanmaktır.\n\n• Gri/koyu rakamlar başlangıç ipuçlarıdır; değiştirilemez.\n• Boş kareye dokunup alttan rakam seçerek doldur.\n• Aynı rakamı tekrar seçersen hücreyi silersin.\n• Not modunda küçük rakam satırı ile aday notları yaz.\n• Süre simgesine dokunarak oyunu duraklat.\n• Yeni Oyun ile zorluk seç; Başlangıç, Kolay, Orta, Zor ve Uzman farklı ipucu ve hata hakkı sunar.\n• Hata hakkın bitince oyun biter; Tekrar dene ile yeniden başla.';

  @override
  String get blockPuzzleEntry => 'Blok Sudoku';

  @override
  String get blockPuzzleTitle => 'Blok Sudoku';

  @override
  String get blockPuzzleScore => 'Skor';

  @override
  String get blockPuzzleBest => 'En iyi';

  @override
  String get blockPuzzleGameOverTitle => 'Hamle kalmadı';

  @override
  String get blockPuzzlePlayAgain => 'Tekrar oyna';

  @override
  String get blockPuzzleHint =>
      'Blokları ızgaraya sürükle. Bir satırı, sütunu ya da 3×3 kutuyu doldurunca silinir.';
}

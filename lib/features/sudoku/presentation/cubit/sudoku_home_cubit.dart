import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../sudoku_engine/sudoku_engine.dart';
import 'sudoku_home_state.dart';

class SudokuHomeCubit extends Cubit<SudokuHomeState> {
  SudokuHomeCubit()
    : this._(
        SudokuGame.generate(SudokuDifficulty.medium),
        gameStarted: false,
      );

  SudokuHomeCubit._(SudokuGame game, {required bool gameStarted})
    : _game = game,
      super(
        SudokuHomeState.fromGame(
          game,
          selectedCell: _firstEditableOrZero(game),
          gameStarted: gameStarted,
          isPaused: !gameStarted,
        ),
      ) {
    if (gameStarted) {
      _startTimer();
    }
  }

  SudokuGame _game;
  Timer? _timer;

  bool get _blocksPlay =>
      !state.gameStarted || state.isPaused || state.isSolved;

  static int _firstEditableOrZero(SudokuGame game) {
    for (var i = 0; i < SudokuValidator.cellCount; i++) {
      if (game.isEditable(i)) {
        return i;
      }
    }
    return 0;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.gameStarted || state.isPaused || state.isSolved) {
        return;
      }
      emit(state.copyWith(elapsedSeconds: state.elapsedSeconds + 1));
    });
  }

  void _beginGame(SudokuDifficulty difficulty) {
    _game = SudokuGame.generate(difficulty);
    _timer?.cancel();
    emit(
      SudokuHomeState.fromGame(
        _game,
        selectedCell: _firstEditableOrZero(_game),
        notesMode: false,
        elapsedSeconds: 0,
        isPaused: false,
        gameStarted: true,
      ),
    );
    _startTimer();
  }

  void _publish({
    int? selectedCell,
    int? highlightedDigit,
    bool clearHighlight = false,
    bool forceUnpause = false,
  }) {
    emit(
      SudokuHomeState.fromGame(
        _game,
        selectedCell: selectedCell ?? state.selectedCell,
        highlightedDigit: clearHighlight
            ? null
            : highlightedDigit ?? state.highlightedDigit,
        notesMode: state.notesMode,
        elapsedSeconds: state.elapsedSeconds,
        isPaused: forceUnpause ? false : state.isPaused,
        gameStarted: state.gameStarted,
      ),
    );
  }

  void togglePause() {
    if (!state.gameStarted || state.isSolved) {
      return;
    }
    if (state.isPaused) {
      emit(state.copyWith(isPaused: false));
    } else {
      emit(state.copyWith(isPaused: true));
    }
  }

  void pauseGame() {
    if (!state.isPaused) {
      togglePause();
    }
  }

  void resumeGame() {
    if (state.isPaused) {
      togglePause();
    }
  }

  void retryGame() {
    _beginGame(state.difficulty);
  }

  void returnToLobby() {
    _timer?.cancel();
    _game = SudokuGame.generate(state.difficulty);
    emit(
      SudokuHomeState.fromGame(
        _game,
        selectedCell: _firstEditableOrZero(_game),
        notesMode: false,
        elapsedSeconds: 0,
        isPaused: true,
        gameStarted: false,
      ),
    );
  }

  void openInGameMenu() {
    if (!state.gameStarted || state.inGameMenuOpen) {
      return;
    }
    emit(
      state.copyWith(
        isPaused: state.isSolved ? state.isPaused : true,
        inGameMenuOpen: true,
      ),
    );
  }

  void continueFromInGameMenu() {
    if (!state.inGameMenuOpen) {
      return;
    }
    emit(state.copyWith(inGameMenuOpen: false, isPaused: false));
  }

  void restartFromInGameMenu() {
    if (!state.inGameMenuOpen) {
      return;
    }
    emit(state.copyWith(inGameMenuOpen: false, isPaused: false));
    retryGame();
  }

  void exitFromInGameMenu() {
    if (!state.inGameMenuOpen) {
      return;
    }
    emit(state.copyWith(inGameMenuOpen: false));
    returnToLobby();
  }

  void dismissInGameMenu() => continueFromInGameMenu();

  void setPreviewDifficulty(SudokuDifficulty difficulty) {
    if (state.gameStarted) {
      return;
    }
    _game = SudokuGame.generate(difficulty);
    emit(
      SudokuHomeState.fromGame(
        _game,
        selectedCell: _firstEditableOrZero(_game),
        gameStarted: false,
        isPaused: true,
      ),
    );
  }

  void confirmStartGame() {
    if (state.gameStarted) {
      return;
    }
    _beginGame(state.difficulty);
  }

  void selectCell(int index) {
    if (state.gameStarted &&
        (state.isPaused || state.isSolved)) {
      return;
    }
    final digit = state.cells[index] != 0 ? state.cells[index] : null;
    emit(
      state.copyWith(
        selectedCell: index,
        highlightedDigit: digit,
        clearHighlightedDigit: digit == null,
      ),
    );
  }

  void setDifficulty(SudokuDifficulty difficulty) {
    if (!state.gameStarted) {
      setPreviewDifficulty(difficulty);
      return;
    }
    if (difficulty == state.difficulty) {
      return;
    }
    _beginGame(difficulty);
  }

  void toggleNotesMode() {
    if (_blocksPlay) {
      return;
    }
    emit(state.copyWith(notesMode: !state.notesMode));
  }

  void placeNumber(int number) {
    if (_blocksPlay) {
      return;
    }
    final index = state.selectedCell;
    if (!_game.isEditable(index)) {
      return;
    }

    if (state.cells[index] == number) {
      if (_game.clear(index)) {
        _publish(clearHighlight: true);
      }
      return;
    }

    final result = _game.place(index, number);
    if (result == PlaceResult.placed) {
      _publish(highlightedDigit: number);
    }
  }

  void toggleNote(int number) {
    if (_blocksPlay) {
      return;
    }
    if (_game.toggleNote(state.selectedCell, number)) {
      _publish();
    }
  }

  void eraseSelected() {
    if (_blocksPlay) {
      return;
    }
    if (_game.eraseCell(state.selectedCell)) {
      _publish(clearHighlight: true);
    }
  }

  void clearSelectedCell() {
    eraseSelected();
  }

  bool useHint() {
    if (_blocksPlay) {
      return false;
    }
    final index = state.selectedCell;
    if (!_game.applyHint(index)) {
      return false;
    }
    _publish(clearHighlight: true);
    return true;
  }
}
import 'package:flutter_bloc/flutter_bloc.dart';

import 'sudoku_home_state.dart';

class SudokuHomeCubit extends Cubit<SudokuHomeState> {
  SudokuHomeCubit() : super(SudokuHomeState.initial());

  void selectCell(int index) {
    emit(state.copyWith(selectedCell: index));
  }

  void setDifficulty(SudokuDifficulty difficulty) {
    emit(state.copyWith(difficulty: difficulty));
  }

  void placeNumber(int number) {
    final row = state.selectedCell ~/ 9;
    final col = state.selectedCell % 9;
    final updatedBoard = state.board
        .map((r) => List<int>.from(r))
        .toList(growable: false);
    updatedBoard[row][col] = number;
    emit(state.copyWith(board: updatedBoard));
  }

  void resetSelection() {
    emit(state.copyWith(selectedCell: 4));
  }
}

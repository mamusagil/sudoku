import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/block_board.dart';
import '../../domain/block_piece.dart';
import 'block_puzzle_state.dart';

class BlockPuzzleCubit extends Cubit<BlockPuzzleState> {
  BlockPuzzleCubit({Random? random})
      : _generator = BlockPieceGenerator(random),
        super(
          BlockPuzzleState(
            board: BlockBoard.empty(),
            tray: const [null, null, null],
          ),
        ) {
    _start();
  }

  final BlockPieceGenerator _generator;

  void _start({int bestScore = 0}) {
    emit(
      BlockPuzzleState(
        board: BlockBoard.empty(),
        tray: _generator.nextTray(),
        bestScore: bestScore,
      ),
    );
  }

  void restart() => _start(bestScore: state.bestScore);

  bool canPlace(int slot, int row, int col) {
    final piece = state.tray[slot];
    return !state.isGameOver &&
        piece != null &&
        state.board.canPlace(piece, row, col);
  }

  /// Places the tray piece in [slot] at ([row], [col]). Returns whether it
  /// was placed.
  bool place(int slot, int row, int col) {
    final piece = state.tray[slot];
    if (state.isGameOver || piece == null) return false;

    final result = state.board.place(piece, row, col);
    if (result == null) return false;

    var tray = List<BlockPiece?>.of(state.tray)..[slot] = null;
    if (tray.every((p) => p == null)) tray = _generator.nextTray();

    final groups = result.clearedGroups;
    final gained = piece.size + groups * groups * 10;
    final score = state.score + gained;

    final isOver = tray.whereType<BlockPiece>().every(
          (p) => !result.board.canPlaceAnywhere(p),
        );

    emit(
      state.copyWith(
        board: result.board,
        tray: tray,
        score: score,
        bestScore: max(state.bestScore, score),
        isGameOver: isOver,
      ),
    );
    return true;
  }
}

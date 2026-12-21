import '../../domain/block_board.dart';
import '../../domain/block_piece.dart';

class BlockPuzzleState {
  const BlockPuzzleState({
    required this.board,
    required this.tray,
    this.score = 0,
    this.bestScore = 0,
    this.isGameOver = false,
  });

  final BlockBoard board;

  /// Three slots; a slot is null once its piece has been placed.
  final List<BlockPiece?> tray;
  final int score;
  final int bestScore;
  final bool isGameOver;

  BlockPuzzleState copyWith({
    BlockBoard? board,
    List<BlockPiece?>? tray,
    int? score,
    int? bestScore,
    bool? isGameOver,
  }) {
    return BlockPuzzleState(
      board: board ?? this.board,
      tray: tray ?? this.tray,
      score: score ?? this.score,
      bestScore: bestScore ?? this.bestScore,
      isGameOver: isGameOver ?? this.isGameOver,
    );
  }
}

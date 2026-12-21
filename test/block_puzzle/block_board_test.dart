import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/features/block_puzzle/domain/block_board.dart';
import 'package:sudoku/features/block_puzzle/domain/block_piece.dart';

BlockPiece shape(List<String> rows) => BlockPiece('t', _cells(rows), 0);

List<({int row, int col})> _cells(List<String> rows) => [
      for (var r = 0; r < rows.length; r++)
        for (var c = 0; c < rows[r].length; c++)
          if (rows[r][c] == '#') (row: r, col: c),
    ];

void main() {
  final dot = shape(['#']);
  final h9 = shape(['#########']);

  test('rejects out-of-bounds and overlapping placement', () {
    final board = BlockBoard.empty();
    expect(board.canPlace(h9, 0, 1), isFalse);
    expect(board.canPlace(dot, 9, 0), isFalse);
    final placed = board.place(dot, 0, 0)!.board;
    expect(placed.canPlace(dot, 0, 0), isFalse);
    expect(placed.place(dot, 0, 0), isNull);
  });

  test('clears a full row', () {
    final result = BlockBoard.empty().place(h9, 4, 0)!;
    expect(result.clearedLines, 1);
    expect(result.board.isFilled(4, 0), isFalse);
  });

  test('clears a completed 3x3 box', () {
    final board = BlockBoard.empty().place(shape(['###', '###', '###']), 3, 3)!;
    expect(board.clearedBoxes, 1);
    expect(board.clearedCells, 9);
  });

  test('row and box cleared together count once per cell', () {
    var board = BlockBoard.empty();
    board = board.place(shape(['###', '###']), 0, 0)!.board;
    final result = board.place(h9, 2, 0)!;
    // Row 2 is full; box (0,0) needs row 2 cols 0-2 -> also complete.
    expect(result.clearedLines, 1);
    expect(result.clearedBoxes, 1);
    expect(result.clearedCells, 9 + 6);
  });

  test('previewClear reports cells that would vanish', () {
    final preview = BlockBoard.empty().previewClear(h9, 0, 0);
    expect(preview.length, 9);
  });

  test('every catalogue piece is normalised and non-empty', () {
    for (final p in blockCatalogue) {
      expect(p.cells, isNotEmpty);
      expect(p.cells.map((c) => c.row).reduce((a, b) => a < b ? a : b), 0);
      expect(p.cells.map((c) => c.col).reduce((a, b) => a < b ? a : b), 0);
      expect(BlockBoard.empty().canPlaceAnywhere(p), isTrue);
    }
  });
}

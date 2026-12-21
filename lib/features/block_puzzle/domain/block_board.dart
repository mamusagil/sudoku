import 'block_piece.dart';

/// Result of placing a piece on the board.
class PlacementResult {
  const PlacementResult({
    required this.board,
    required this.clearedLines,
    required this.clearedBoxes,
    required this.clearedCells,
  });

  final BlockBoard board;
  final int clearedLines;
  final int clearedBoxes;
  final int clearedCells;

  int get clearedGroups => clearedLines + clearedBoxes;
}

/// Immutable 9x9 board. A cell holds 0 when empty, otherwise colorIndex + 1.
///
/// Sudoku twist: besides full rows and columns, a completed 3x3 box is cleared.
class BlockBoard {
  BlockBoard._(this._cells);

  factory BlockBoard.empty() => BlockBoard._(List.filled(size * size, 0));

  static const int size = 9;
  static const int boxSize = 3;

  final List<int> _cells;

  int at(int row, int col) => _cells[row * size + col];
  bool isFilled(int row, int col) => at(row, col) != 0;

  bool canPlace(BlockPiece piece, int row, int col) {
    for (final cell in piece.cells) {
      final r = row + cell.row;
      final c = col + cell.col;
      if (r < 0 || r >= size || c < 0 || c >= size) return false;
      if (isFilled(r, c)) return false;
    }
    return true;
  }

  bool canPlaceAnywhere(BlockPiece piece) {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (canPlace(piece, r, c)) return true;
      }
    }
    return false;
  }

  /// Places [piece] with its top-left at ([row], [col]) and clears completed
  /// rows, columns and 3x3 boxes. Returns null when the placement is illegal.
  PlacementResult? place(BlockPiece piece, int row, int col) {
    if (!canPlace(piece, row, col)) return null;

    final cells = List<int>.of(_cells);
    for (final cell in piece.cells) {
      cells[(row + cell.row) * size + (col + cell.col)] = piece.colorIndex + 1;
    }

    bool full(Iterable<int> indices) => indices.every((i) => cells[i] != 0);

    final toClear = <int>{};
    var lines = 0;
    var boxes = 0;

    for (var i = 0; i < size; i++) {
      final rowIdx = [for (var c = 0; c < size; c++) i * size + c];
      if (full(rowIdx)) {
        toClear.addAll(rowIdx);
        lines++;
      }
      final colIdx = [for (var r = 0; r < size; r++) r * size + i];
      if (full(colIdx)) {
        toClear.addAll(colIdx);
        lines++;
      }
    }

    for (var br = 0; br < size; br += boxSize) {
      for (var bc = 0; bc < size; bc += boxSize) {
        final boxIdx = [
          for (var r = 0; r < boxSize; r++)
            for (var c = 0; c < boxSize; c++) (br + r) * size + (bc + c),
        ];
        if (full(boxIdx)) {
          toClear.addAll(boxIdx);
          boxes++;
        }
      }
    }

    for (final i in toClear) {
      cells[i] = 0;
    }

    return PlacementResult(
      board: BlockBoard._(cells),
      clearedLines: lines,
      clearedBoxes: boxes,
      clearedCells: toClear.length,
    );
  }

  /// Indices (row * size + col) that would be cleared if [piece] were placed
  /// at ([row], [col]). Empty when nothing would clear or placement is illegal.
  Set<int> previewClear(BlockPiece piece, int row, int col) {
    final result = place(piece, row, col);
    if (result == null || result.clearedCells == 0) return const {};
    final cleared = <int>{};
    final placed = <int>{
      for (final cell in piece.cells)
        (row + cell.row) * size + (col + cell.col),
    };
    for (var i = 0; i < size * size; i++) {
      final wasFilled = _cells[i] != 0 || placed.contains(i);
      final nowFilled = result.board._cells[i] != 0;
      if (wasFilled && !nowFilled) cleared.add(i);
    }
    return cleared;
  }
}

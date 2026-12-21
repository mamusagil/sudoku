import 'dart:math';

/// A placeable block shape described by its filled cells, normalised so the
/// top-left of its bounding box is (0, 0).
class BlockPiece {
  const BlockPiece(this.id, this.cells, this.colorIndex);

  final String id;
  final List<({int row, int col})> cells;
  final int colorIndex;

  int get height => cells.map((c) => c.row).reduce(max) + 1;
  int get width => cells.map((c) => c.col).reduce(max) + 1;
  int get size => cells.length;
}

/// Shape catalogue. Rows are strings where `#` marks a filled cell.
const List<List<String>> _shapes = [
  ['#'],
  ['##'],
  ['#', '#'],
  ['###'],
  ['#', '#', '#'],
  ['####'],
  ['#', '#', '#', '#'],
  ['#####'],
  ['#', '#', '#', '#', '#'],
  ['##', '##'],
  ['###', '###', '###'],
  ['##', '#.'],
  ['##', '.#'],
  ['#.', '##'],
  ['.#', '##'],
  ['#..', '#..', '###'],
  ['..#', '..#', '###'],
  ['###', '#..', '#..'],
  ['###', '..#', '..#'],
  ['##', '##', '##'],
  ['###', '###'],
  ['###', '.#.'],
  ['.#.', '###'],
  ['#.', '##', '#.'],
  ['.#', '##', '.#'],
  ['##.', '.##'],
  ['.##', '##.'],
];

const int blockColorCount = 6;

List<({int row, int col})> _parse(List<String> rows) {
  final cells = <({int row, int col})>[];
  for (var r = 0; r < rows.length; r++) {
    for (var c = 0; c < rows[r].length; c++) {
      if (rows[r][c] == '#') cells.add((row: r, col: c));
    }
  }
  return cells;
}

final List<BlockPiece> blockCatalogue = [
  for (var i = 0; i < _shapes.length; i++)
    BlockPiece('shape$i', _parse(_shapes[i]), i % blockColorCount),
];

/// Draws random pieces from the catalogue.
class BlockPieceGenerator {
  BlockPieceGenerator([Random? random]) : _random = random ?? Random();

  final Random _random;

  BlockPiece next() => blockCatalogue[_random.nextInt(blockCatalogue.length)];

  List<BlockPiece> nextTray([int count = 3]) =>
      List.generate(count, (_) => next());
}

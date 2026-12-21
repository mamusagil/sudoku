abstract final class SudokuValidator {
  static const int gridSize = 9;
  static const int cellCount = 81;

  static bool isValidPlacement(List<int> grid, int index, int value) {
    if (value < 1 || value > 9) {
      return false;
    }
    final row = index ~/ gridSize;
    final col = index % gridSize;

    for (var c = 0; c < gridSize; c++) {
      if (c != col && grid[row * gridSize + c] == value) {
        return false;
      }
    }
    for (var r = 0; r < gridSize; r++) {
      if (r != row && grid[r * gridSize + col] == value) {
        return false;
      }
    }

    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (var r = boxRow; r < boxRow + 3; r++) {
      for (var c = boxCol; c < boxCol + 3; c++) {
        final i = r * gridSize + c;
        if (i != index && grid[i] == value) {
          return false;
        }
      }
    }
    return true;
  }

  static bool isFilled(List<int> grid) {
    for (final value in grid) {
      if (value == 0) {
        return false;
      }
    }
    return true;
  }

  static bool isSolved(List<int> grid) {
    if (!isFilled(grid)) {
      return false;
    }
    for (var i = 0; i < cellCount; i++) {
      final value = grid[i];
      if (!isValidPlacement(grid, i, value)) {
        return false;
      }
    }
    return true;
  }
}

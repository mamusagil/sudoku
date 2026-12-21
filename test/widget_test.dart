import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku/main.dart';
import 'package:sudoku/theme/sudoku_board_colors.dart';
import 'package:sudoku/theme/sudoku_board_typography.dart';

void main() {
  testWidgets('Sudoku home renders title and grid', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SudokuApp());
    await tester.pumpAndSettle();

    expect(find.text('SUDOKU'), findsOneWidget);
    expect(find.text('5'), findsWidgets);
  });

  test('SudokuBoardColors.dark matches reference palette', () {
    final colors = SudokuBoardColors.dark();

    expect(colors.scaffoldBackground, const Color(0xFF000000));
    expect(colors.selectedFill, const Color(0xFF007AFF));
    expect(colors.selectedDigit, Colors.white);
    expect(colors.givenDigit, const Color(0xFFE5E5E7));
    expect(colors.gridLineThin, const Color(0xFF3A3A3C));
    expect(colors.gridLineThick, const Color(0xFF48484A));
    expect(colors.cellBaseA, const Color(0xFF1C1C1E));
    expect(colors.cellBaseB, const Color(0xFF1C1C1E));
    expect(colors.numberPadForeground, const Color(0xFF00B4FF));
    expect(colors.numberPadBackground, const Color(0xFF000000));
    expect(colors.chromeStatusValue, const Color(0xFFFFFFFF));
    expect(colors.digitSizeFactor, SudokuBoardTypography.boardDigitSizeFactor);
  });

  test('digit font size scales with cell edge length', () {
    final colors = SudokuBoardColors.dark();
    expect(colors.digitFontSizeForCell(56), closeTo(28.0, 0.01));
  });
}
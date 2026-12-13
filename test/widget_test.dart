import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku/app.dart';
import 'package:sudoku/core/di/injection.dart';

void main() {
  setUp(() async {
    await sl.reset();
    configureDependencies();
  });

  testWidgets('Sudoku home page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuApp());
    await tester.pump();

    expect(find.text('SUDOKU'), findsOneWidget);
    expect(find.text('Yeni Oyun'), findsOneWidget);
  });
}

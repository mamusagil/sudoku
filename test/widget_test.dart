import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku/app.dart';
import 'package:sudoku/core/di/injection.dart';
import 'package:sudoku/core/settings/app_settings_cubit.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    configureDependencies();
    await sl<AppSettingsCubit>().load();
  });

  testWidgets('Sudoku home page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuApp());
    await tester.pump();

    expect(find.text('Sudoku'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}

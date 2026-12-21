import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/core/di/injection.dart';
import 'package:sudoku/core/theme/app_theme.dart';
import 'package:sudoku/core/theme/sudoku_colors.dart';
import 'package:sudoku/features/sudoku/presentation/cubit/sudoku_home_cubit.dart';
import 'package:sudoku/features/sudoku/presentation/pages/sudoku_home_page.dart';
import 'package:sudoku/l10n/app_localizations.dart';

final _band = find.byKey(const ValueKey('victory-sweep'));
final _cup = find.byIcon(Icons.emoji_events_rounded);

Future<SudokuHomeCubit> _oneMoveLeft(
  WidgetTester tester, {
  bool dark = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  sl.registerFactory<SudokuHomeCubit>(SudokuHomeCubit.new);
  addTearDown(sl.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SudokuHomePage(),
    ),
  );
  await tester.tap(find.text('Start'));
  await tester.pump();
  final cubit = tester.element(find.byType(Scaffold)).read<SudokuHomeCubit>();
  final puzzle = cubit.state;
  final last = puzzle.selectedCell;
  for (var i = 0; i < puzzle.cells.length; i++) {
    if (puzzle.givens[i] || i == last) continue;
    cubit.selectCell(i);
    cubit.placeNumber(puzzle.solution[i]);
  }
  cubit.selectCell(last);
  await tester.pump();
  return cubit;
}

void main() {
  testWidgets(
    'last correct digit sweeps down and back before results slide up',
    (tester) async {
      final game = await _oneMoveLeft(tester);
      final digit = game.state.solution[game.state.selectedCell];
      game.placeNumber(digit % 9 + 1);
      await tester.pump(const Duration(seconds: 3));
      expect(_band, findsNothing);
      expect(_cup, findsNothing);
      expect(game.state.mistakes, 1);

      await tester.tap(find.text('$digit').last);
      await tester.pump();
      expect(game.state.isSolved, isTrue);
      final won = game.state;
      game.placeNumber(digit);
      expect(game.useHint(), isFalse);
      expect(game.state, same(won));
      final board = tester.getRect(
        find.byWidgetPredicate((w) => w is AspectRatio && w.aspectRatio == 1),
      );
      final row = board.height / 9;
      void expectRow(double index) {
        expect(_cup, findsNothing);
        final rect = tester.getRect(_band);
        expect(rect.width, closeTo(board.width, .01));
        expect(rect.height, closeTo(row, .01));
        expect(rect.top, closeTo(board.top + row * index, .01));
      }

      expectRow(0);
      expect(
        tester.widget<ColoredBox>(_band).color,
        const Color(0xFF007AFF).withValues(alpha: .30),
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is ColoredBox &&
              (w.color == SudokuColors.light.cellPeer ||
                  w.color == SudokuColors.light.cellSelected),
        ),
        findsNothing,
      );
      await tester.pump(const Duration(microseconds: 283500));
      expectRow(4);
      await tester.pump(const Duration(microseconds: 283500));
      expectRow(8);
      await tester.pump(const Duration(milliseconds: 133));
      expectRow(8);
      await tester.pump(const Duration(microseconds: 283500));
      expectRow(4);
      await tester.pump(const Duration(microseconds: 283500));
      expectRow(0);
      await tester.pump(const Duration(milliseconds: 66));
      expectRow(0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(_band, findsNothing);
      final start = tester.getCenter(_cup).dy;
      expect(start, greaterThan(844));
      await tester.pump(const Duration(milliseconds: 240));
      final halfway = tester.getCenter(_cup).dy;
      await tester.pump(const Duration(milliseconds: 240));
      final end = tester.getCenter(_cup).dy;
      expect(halfway, inExclusiveRange(end, (start + end) / 2));
      expect(start - end, closeTo(844, .01));
      expect(find.text('00:03'), findsNWidgets(2));
      expect(game.state, same(won));
      expect(_cup, findsOneWidget);
      await tester.tap(find.text('New Game'));
      await tester.pump(const Duration(seconds: 1));
      expect(_cup, findsNothing);
      expect(game.state.isSolved, isFalse);
      expect(game.state.gameStarted, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'last hint, small dark screen and reduced motion show static results',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final game = await _oneMoveLeft(
        tester,
        dark: true,
        size: const Size(320, 480),
      );
      final hints = game.state.hintsRemaining;
      await tester.tap(find.byIcon(Icons.lightbulb_outline));
      await tester.pump();
      expect(game.state.isSolved, isTrue);
      expect(game.state.hintsRemaining, hints - 1);
      expect(_band, findsNothing);
      expect(_cup.hitTestable(), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Leave game'));
      await tester.tap(find.text('Leave game'));
      await tester.pumpAndSettle();
      expect(find.text('Start'), findsOneWidget);
      expect(_cup, findsNothing);
    },
  );

  testWidgets('resetting during the sweep cancels the pending result', (
    tester,
  ) async {
    final game = await _oneMoveLeft(tester);
    expect(game.useHint(), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_band, findsOneWidget);
    game.returnToLobby();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(_band, findsNothing);
    expect(_cup, findsNothing);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('reducing motion mid-sweep finishes once without replaying', (
    tester,
  ) async {
    final game = await _oneMoveLeft(tester);
    game.placeNumber(game.state.solution[game.state.selectedCell]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_band, findsOneWidget);
    final platform = tester.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(_band, findsNothing);
    expect(_cup.hitTestable(), findsOneWidget);
    platform.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    expect(_band, findsNothing);
    expect(_cup.hitTestable(), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
  });
}

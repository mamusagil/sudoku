import 'package:go_router/go_router.dart';

import '../../features/sudoku/presentation/pages/sudoku_home_page.dart';

abstract final class AppRouter {
  static const String home = '/';

  static GoRouter create() {
    return GoRouter(
      initialLocation: home,
      routes: [
        GoRoute(
          path: home,
          name: 'home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SudokuHomePage()),
        ),
      ],
    );
  }
}

import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../../features/sudoku/presentation/cubit/sudoku_home_cubit.dart';

final GetIt sl = GetIt.instance;

void configureDependencies() {
  if (sl.isRegistered<GoRouter>()) {
    return;
  }

  sl.registerLazySingleton<GoRouter>(AppRouter.create);

  sl.registerFactory<SudokuHomeCubit>(SudokuHomeCubit.new);
}

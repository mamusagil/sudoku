import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../settings/app_settings_cubit.dart';
import '../settings/app_settings_storage.dart';
import '../../features/block_puzzle/presentation/cubit/block_puzzle_cubit.dart';
import '../../features/sudoku/presentation/cubit/sudoku_home_cubit.dart';

final GetIt sl = GetIt.instance;

void configureDependencies() {
  if (sl.isRegistered<GoRouter>()) {
    return;
  }

  sl.registerLazySingleton<GoRouter>(AppRouter.create);

  sl.registerLazySingleton<AppSettingsStorage>(AppSettingsStorage.new);
  sl.registerLazySingleton<AppSettingsCubit>(
    () => AppSettingsCubit(sl<AppSettingsStorage>()),
  );

  sl.registerFactory<SudokuHomeCubit>(SudokuHomeCubit.new);
  sl.registerFactory<BlockPuzzleCubit>(BlockPuzzleCubit.new);
}

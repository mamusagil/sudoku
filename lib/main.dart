import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/settings/app_settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  await sl<AppSettingsCubit>().load();
  runApp(const SudokuApp());
}

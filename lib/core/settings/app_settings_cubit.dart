import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_settings_state.dart';
import 'app_settings_storage.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._storage) : super(const AppSettingsState());

  final AppSettingsStorage _storage;

  Future<void> load() => _storage.load().then(emit);

  void setLocale(Locale locale) {
    emit(state.copyWith(locale: locale));
    _storage.saveLocale(locale);
  }

  void setThemeMode(ThemeMode themeMode) {
    emit(state.copyWith(themeMode: themeMode));
    _storage.saveThemeMode(themeMode);
  }

  void toggleDarkMode(bool enabled) {
    setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}
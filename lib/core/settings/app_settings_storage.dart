import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings_state.dart';

class AppSettingsStorage {
  static const _themeModeKey = 'settings_theme_mode';
  static const _localeKey = 'settings_locale';

  Future<AppSettingsState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeMode = switch (prefs.getString(_themeModeKey)) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => const AppSettingsState().themeMode,
    };
    final localeCode = prefs.getString(_localeKey);
    final locale = localeCode != null && localeCode.isNotEmpty
        ? Locale(localeCode)
        : const AppSettingsState().locale;
    return AppSettingsState(locale: locale, themeMode: themeMode);
  }

  Future<void> saveThemeMode(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = themeMode == ThemeMode.dark ? 'dark' : 'light';
    await prefs.setString(_themeModeKey, value);
  }

  Future<void> saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }
}
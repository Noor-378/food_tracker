import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localization/app_language.dart';

class SettingsService extends GetxService {
  SettingsService(this._preferences);

  static const String languageKey = 'app_language';
  static const String themeModeKey = 'app_theme_mode';

  final SharedPreferences _preferences;

  AppLanguage get language => AppLanguage.fromCode(_preferences.getString(languageKey));

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
        (mode) => mode.name == _preferences.getString(themeModeKey),
        orElse: () => ThemeMode.system,
      );

  Future<void> saveLanguage(AppLanguage language) async {
    final saved = await _preferences.setString(languageKey, language.languageCode);
    if (!saved) throw StateError('SharedPreferences rejected $languageKey');
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final saved = await _preferences.setString(themeModeKey, mode.name);
    if (!saved) throw StateError('SharedPreferences rejected $themeModeKey');
  }

  Map<String, String> exportPreferences() => {
        languageKey: language.languageCode,
        themeModeKey: themeMode.name,
      };
}

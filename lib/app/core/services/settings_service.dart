import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localization/app_language.dart';
import '../../theme/app_theme.dart';

class SettingsService extends GetxService {
  SettingsService(this._preferences);

  static const String languageKey = 'app_language';
  static const String themeModeKey = 'app_theme_mode';
  static const String mainColorKey = 'app_main_color';

  final SharedPreferences _preferences;

  static String encodeColor(Color color) =>
      color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();

  static Color? decodeColor(String? value) {
    if (value == null || !RegExp(r'^[0-9a-fA-F]{8}$').hasMatch(value)) return null;
    return Color(int.parse(value, radix: 16)).withAlpha(0xFF);
  }

  Color get mainColor => decodeColor(_preferences.getString(mainColorKey)) ?? AppTheme.defaultSeed;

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

  Future<void> saveMainColor(Color color) async {
    final saved = await _preferences.setString(mainColorKey, encodeColor(color));
    if (!saved) throw StateError('SharedPreferences rejected $mainColorKey');
  }

  Map<String, String> exportPreferences() => {
        languageKey: language.languageCode,
        themeModeKey: themeMode.name,
        mainColorKey: encodeColor(mainColor),
      };
}

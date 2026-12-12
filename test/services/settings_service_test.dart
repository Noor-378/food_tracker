import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SettingsService> createService([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return SettingsService(await SharedPreferences.getInstance());
  }

  test('defaults to English and the system theme', () async {
    final service = await createService();
    expect(service.language, AppLanguage.english);
    expect(service.themeMode, ThemeMode.system);
  });

  test('ignores unknown stored values', () async {
    final service = await createService({
      SettingsService.languageKey: 'xx',
      SettingsService.themeModeKey: 'neon',
    });
    expect(service.language, AppLanguage.english);
    expect(service.themeMode, ThemeMode.system);
  });

  test('persists language and theme', () async {
    final service = await createService();
    await service.saveLanguage(AppLanguage.arabic);
    await service.saveThemeMode(ThemeMode.dark);

    final reloaded = SettingsService(await SharedPreferences.getInstance());
    expect(reloaded.language, AppLanguage.arabic);
    expect(reloaded.themeMode, ThemeMode.dark);
  });

  test('exports preferences for backup', () async {
    final service = await createService({
      SettingsService.languageKey: 'ar',
      SettingsService.themeModeKey: 'light',
    });
    expect(service.exportPreferences(), {
      SettingsService.languageKey: 'ar',
      SettingsService.themeModeKey: 'light',
      SettingsService.mainColorKey: 'FF2E7D32',
    });
  });

  test('the main color defaults to the app green and ignores invalid values', () async {
    expect((await createService()).mainColor, AppTheme.defaultSeed);
    expect((await createService({SettingsService.mainColorKey: 'purple'})).mainColor, AppTheme.defaultSeed);
    expect((await createService({SettingsService.mainColorKey: 'FF12'})).mainColor, AppTheme.defaultSeed);
  });

  test('persists a custom main color and always keeps it opaque', () async {
    final service = await createService();
    await service.saveMainColor(const Color(0x80123ABC));

    final reloaded = SettingsService(await SharedPreferences.getInstance());
    expect(reloaded.mainColor, const Color(0xFF123ABC));
    expect(reloaded.exportPreferences()[SettingsService.mainColorKey], 'FF123ABC');
  });
}

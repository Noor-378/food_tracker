import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/theme/app_theme.dart';
import 'package:food_tracker/modules/settings/settings_controller.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

class _FailingSettingsService extends SettingsService {
  _FailingSettingsService(super.preferences);

  @override
  Future<void> saveLanguage(AppLanguage language) => Future.error(StateError('disk full'));

  @override
  Future<void> saveThemeMode(ThemeMode mode) => Future.error(StateError('disk full'));

  @override
  Future<void> saveMainColor(Color color) => Future.error(StateError('disk full'));
}

void main() {
  late List<Locale> appliedLocales;
  late List<ThemeMode> appliedThemes;
  late List<Color> appliedColors;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() {
    resetGetX();
    appliedLocales = [];
    appliedThemes = [];
    appliedColors = [];
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    AppFormatters.setLocale('en');
    Get.reset();
  });

  SettingsController createController(SettingsService service) {
    final controller = SettingsController(
      service,
      applyLocale: (locale) async => appliedLocales.add(locale),
      applyThemeMode: appliedThemes.add,
      applyMainColor: appliedColors.add,
    );
    controller.onInit();
    return controller;
  }

  test('initial state comes from stored settings', () async {
    final controller = createController(
      await createTestSettings(language: AppLanguage.arabic, themeMode: ThemeMode.dark),
    );
    expect(controller.language, AppLanguage.arabic);
    expect(controller.themeMode, ThemeMode.dark);
  });

  test('changing language persists it, applies the locale and updates only its section', () async {
    final settings = await createTestSettings();
    final controller = createController(settings);
    var languageUpdates = 0;
    var themeUpdates = 0;
    controller.addListenerId(SettingsController.languageId, () => languageUpdates++);
    controller.addListenerId(SettingsController.themeId, () => themeUpdates++);

    await controller.changeLanguage(AppLanguage.arabic);

    expect(controller.language, AppLanguage.arabic);
    expect(settings.language, AppLanguage.arabic);
    expect(appliedLocales, [AppLanguage.arabic.locale]);
    expect(AppFormatters.locale, 'ar');
    expect(languageUpdates, 1);
    expect(themeUpdates, 0);
  });

  test('changing theme persists it and applies the theme mode', () async {
    final settings = await createTestSettings();
    final controller = createController(settings);
    var themeUpdates = 0;
    controller.addListenerId(SettingsController.themeId, () => themeUpdates++);

    await controller.changeThemeMode(ThemeMode.dark);

    expect(controller.themeMode, ThemeMode.dark);
    expect(settings.themeMode, ThemeMode.dark);
    expect(appliedThemes, [ThemeMode.dark]);
    expect(themeUpdates, 1);
  });

  test('selecting the current value does nothing', () async {
    final controller = createController(await createTestSettings());
    await controller.changeLanguage(AppLanguage.english);
    await controller.changeThemeMode(ThemeMode.light);
    await controller.changeMainColor(AppTheme.defaultSeed);
    expect(appliedLocales, isEmpty);
    expect(appliedThemes, isEmpty);
    expect(appliedColors, isEmpty);
  });

  test('changing the main color persists it, applies it and updates only its section', () async {
    final settings = await createTestSettings();
    final controller = createController(settings);
    var colorUpdates = 0;
    var themeUpdates = 0;
    controller.addListenerId(SettingsController.mainColorId, () => colorUpdates++);
    controller.addListenerId(SettingsController.themeId, () => themeUpdates++);
    expect(controller.mainColor, AppTheme.defaultSeed);
    expect(controller.isCustomMainColor, isFalse);

    await controller.changeMainColor(const Color(0xFF1E88E5));

    expect(controller.mainColor, const Color(0xFF1E88E5));
    expect(controller.isCustomMainColor, isFalse);
    expect(settings.mainColor, const Color(0xFF1E88E5));
    expect(appliedColors, [const Color(0xFF1E88E5)]);
    expect(colorUpdates, 1);
    expect(themeUpdates, 0);
  });

  test('a color outside the presets is a custom main color', () async {
    final controller = createController(await createTestSettings());
    await controller.changeMainColor(const Color(0xFF123ABC));
    expect(controller.isCustomMainColor, isTrue);
  });

  test('a storage failure keeps the previous state and logs the error', () async {
    SharedPreferences.setMockInitialValues({});
    final failing = _FailingSettingsService(await SharedPreferences.getInstance());
    final controller = createController(failing);

    await controller.changeLanguage(AppLanguage.arabic);
    await controller.changeThemeMode(ThemeMode.dark);
    await controller.changeMainColor(const Color(0xFF1E88E5));

    expect(controller.language, AppLanguage.english);
    expect(controller.themeMode, ThemeMode.system);
    expect(controller.mainColor, AppTheme.defaultSeed);
    expect(appliedLocales, isEmpty);
    expect(appliedThemes, isEmpty);
    expect(appliedColors, isEmpty);
    expect(logs, hasLength(3));
    expect(logs.first, contains('Controller: SettingsController'));
    expect(logs.first, contains('Function: changeLanguage'));
    expect(logs[1], contains('Function: changeThemeMode'));
    expect(logs.last, contains('Function: changeMainColor'));
  });
}

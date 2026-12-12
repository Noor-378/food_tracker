import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/services/settings_service.dart';
import '../../app/core/utils/app_formatters.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/localization/app_language.dart';
import '../../app/localization/locale_applier.dart';
import '../../app/routes/app_routes.dart';

typedef LocaleApplier = Future<void> Function(Locale locale);
typedef ThemeModeApplier = void Function(ThemeMode mode);

class SettingsController extends GetxController {
  SettingsController(
    this._settings, {
    LocaleApplier? applyLocale,
    ThemeModeApplier? applyThemeMode,
  })  : _applyLocale = applyLocale ?? applyAppLocale,
        _applyThemeMode = applyThemeMode ?? Get.changeThemeMode;

  static const String languageId = 'language';
  static const String themeId = 'theme';

  final SettingsService _settings;
  final LocaleApplier _applyLocale;
  final ThemeModeApplier _applyThemeMode;

  late AppLanguage language;
  late ThemeMode themeMode;

  @override
  void onInit() {
    super.onInit();
    language = _settings.language;
    themeMode = _settings.themeMode;
  }

  Future<void> changeLanguage(AppLanguage newLanguage) async {
    if (newLanguage == language) return;
    try {
      await _settings.saveLanguage(newLanguage);
      language = newLanguage;
      AppFormatters.setLocale(newLanguage.languageCode);
      update([languageId]);
      await _applyLocale(newLanguage.locale);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'SettingsController',
        function: 'changeLanguage',
        error: error,
        stackTrace: stackTrace,
      );
      AppFeedback.error('error_settings_save'.tr);
    }
  }

  void openCategories() => Get.toNamed(AppRoutes.categories);

  void openTemplates() => Get.toNamed(AppRoutes.templates);

  void openGoals() => Get.toNamed(AppRoutes.goals);

  void openPlanner() => Get.toNamed(AppRoutes.planner);

  void openShopping() => Get.toNamed(AppRoutes.shopping);

  void openWater() => Get.toNamed(AppRoutes.water);

  void openWeight() => Get.toNamed(AppRoutes.weight);

  void openMeasurements() => Get.toNamed(AppRoutes.measurements);

  void openJournal() => Get.toNamed(AppRoutes.journal);

  void openFasting() => Get.toNamed(AppRoutes.fasting);

  void openReminders() => Get.toNamed(AppRoutes.reminders);

  void openBackup() => Get.toNamed(AppRoutes.backup);

  Future<void> changeThemeMode(ThemeMode newMode) async {
    if (newMode == themeMode) return;
    try {
      await _settings.saveThemeMode(newMode);
      themeMode = newMode;
      update([themeId]);
      _applyThemeMode(newMode);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'SettingsController',
        function: 'changeThemeMode',
        error: error,
        stackTrace: stackTrace,
      );
      AppFeedback.error('error_settings_save'.tr);
    }
  }
}

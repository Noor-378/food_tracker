import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/app/theme/app_theme.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size phoneSurfaceSize = Size(360, 690);

Future<SettingsService> createTestSettings({
  AppLanguage language = AppLanguage.english,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  SharedPreferences.setMockInitialValues({
    SettingsService.languageKey: language.languageCode,
    SettingsService.themeModeKey: themeMode.name,
  });
  return SettingsService(await SharedPreferences.getInstance());
}

void resetGetX() {
  Get.reset();
  Get.testMode = true;
}

const double phonePixelRatio = 3;

Future<void> setPhoneSurface(WidgetTester tester, {Size size = phoneSurfaceSize, double textScale = 1}) async {
  tester.view.devicePixelRatio = phonePixelRatio;
  tester.view.physicalSize = size * phonePixelRatio;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Widget buildTestApp({
  Widget? home,
  String? initialRoute,
  List<GetPage<dynamic>>? getPages,
  Bindings? initialBinding,
  AppLanguage language = AppLanguage.english,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return GetMaterialApp(
    home: home,
    initialRoute: initialRoute,
    getPages: getPages,
    initialBinding: initialBinding,
    translations: AppTranslations(),
    locale: language.locale,
    fallbackLocale: AppLanguage.english.locale,
    supportedLocales: AppLanguage.supportedLocales,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: themeMode,
    debugShowCheckedModeBanner: false,
  );
}

Future<void> pumpTestApp(
  WidgetTester tester, {
  Widget? home,
  String? initialRoute,
  List<GetPage<dynamic>>? getPages,
  Bindings? initialBinding,
  AppLanguage language = AppLanguage.english,
  ThemeMode themeMode = ThemeMode.light,
  Size size = phoneSurfaceSize,
  double textScale = 1,
}) async {
  await setPhoneSurface(tester, size: size, textScale: textScale);
  await tester.pumpWidget(
    buildTestApp(
      home: home,
      initialRoute: initialRoute,
      getPages: getPages,
      initialBinding: initialBinding,
      language: language,
      themeMode: themeMode,
    ),
  );
  await tester.pumpAndSettle();
}

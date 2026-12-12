import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/theme/app_theme.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/repositories/app_settings_repository.dart';
import 'package:food_tracker/modules/body/units_controller.dart';
import 'package:food_tracker/modules/settings/settings_controller.dart';
import 'package:food_tracker/modules/settings/views/settings_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_database.dart';

class _TestSettingsBinding extends Bindings {
  _TestSettingsBinding(this.settings, this.appSettings);

  final SettingsService settings;
  final AppSettingsRepository appSettings;

  @override
  void dependencies() {
    Get.put<SettingsService>(settings);
    Get.lazyPut<SettingsController>(() => SettingsController(Get.find<SettingsService>()));
    Get.lazyPut<UnitsController>(() => UnitsController(appSettings));
  }
}

void main() {
  setUp(resetGetX);
  tearDown(() {
    AppFormatters.setLocale('en');
    Get.reset();
  });

  late AppSettingsRepository appSettings;

  Future<SettingsService> pumpSettings(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeMode themeMode = ThemeMode.light,
    bool showAppearance = true,
  }) async {
    final settings = await createTestSettings(language: language, themeMode: themeMode);
    final database = createTestDatabase();
    addTearDown(database.close);
    appSettings = AppSettingsRepository(database, DataChangeNotifier());
    await pumpTestApp(
      tester,
      home: const SettingsView(),
      initialBinding: _TestSettingsBinding(settings, appSettings),
      language: language,
      themeMode: themeMode,
    );
    if (showAppearance) {
      await tester.scrollUntilVisible(find.byKey(const ValueKey('theme_selector')), 200);
      await tester.pumpAndSettle();
    }
    return settings;
  }

  testWidgets('shows the current language and theme selections', (tester) async {
    await pumpSettings(tester, themeMode: ThemeMode.dark);
    final language = tester.widget<SegmentedButton<AppLanguage>>(
      find.byKey(const ValueKey('language_selector')),
    );
    final theme = tester.widget<SegmentedButton<ThemeMode>>(
      find.byKey(const ValueKey('theme_selector')),
    );
    expect(language.selected, {AppLanguage.english});
    expect(theme.selected, {ThemeMode.dark});
  });

  testWidgets('switching to Arabic translates the screen and flips it to RTL', (tester) async {
    final settings = await pumpSettings(tester);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SettingsView))), TextDirection.rtl);
    expect(settings.language, AppLanguage.arabic);
  });

  testWidgets('switching back to English restores LTR', (tester) async {
    await pumpSettings(tester, language: AppLanguage.arabic);
    expect(Directionality.of(tester.element(find.byType(SettingsView))), TextDirection.rtl);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SettingsView))), TextDirection.ltr);
  });

  testWidgets('choosing dark theme applies it to the app and stores it', (tester) async {
    final settings = await pumpSettings(tester);
    expect(Theme.of(tester.element(find.byType(SettingsView))).brightness, Brightness.light);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(find.byType(SettingsView))).brightness, Brightness.dark);
    expect(settings.themeMode, ThemeMode.dark);
    final theme = tester.widget<SegmentedButton<ThemeMode>>(
      find.byKey(const ValueKey('theme_selector')),
    );
    expect(theme.selected, {ThemeMode.dark});
  });

  Future<void> revealMainColors(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.byKey(const ValueKey('main_color_custom')), 200);
    await tester.pumpAndSettle();
  }

  Color primaryOnScreen(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsView))).colorScheme.primary;

  Color primaryFor(Color seed) => ColorScheme.fromSeed(seedColor: seed).primary;

  testWidgets('the 8 preset colors and a custom option are offered', (tester) async {
    await pumpSettings(tester);
    await revealMainColors(tester);
    for (final option in AppTheme.presets) {
      expect(find.byKey(ValueKey('main_color_${option.nameKey}')), findsOneWidget);
    }
    expect(find.text('Main color'), findsOneWidget);
    expect(primaryOnScreen(tester), primaryFor(AppTheme.defaultSeed));
  });

  testWidgets('choosing a preset recolors the whole app and stores it', (tester) async {
    final settings = await pumpSettings(tester);
    await revealMainColors(tester);

    await tester.tap(find.byKey(const ValueKey('main_color_color_purple')));
    await tester.pumpAndSettle();

    expect(settings.mainColor, const Color(0xFF8E24AA));
    expect(primaryOnScreen(tester), primaryFor(const Color(0xFF8E24AA)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picker applies any color typed as a hex code', (tester) async {
    final settings = await pumpSettings(tester);
    await revealMainColors(tester);

    await tester.tap(find.byKey(const ValueKey('main_color_custom')));
    await tester.pumpAndSettle();
    expect(find.text('Pick a main color'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('main_color_hex')), '123abc');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('main_color_picker_save')));
    await tester.pumpAndSettle();

    expect(settings.mainColor, const Color(0xFF123ABC));
    expect(Get.find<SettingsController>().isCustomMainColor, isTrue);
    expect(primaryOnScreen(tester), primaryFor(const Color(0xFF123ABC)));
  });

  testWidgets('the picker sliders change the color and cancel keeps the old one', (tester) async {
    final settings = await pumpSettings(tester);
    await revealMainColors(tester);

    await tester.tap(find.byKey(const ValueKey('main_color_custom')));
    await tester.pumpAndSettle();
    final before = tester.widget<TextField>(find.byKey(const ValueKey('main_color_hex'))).controller!.text;
    await tester.drag(find.byKey(const ValueKey('main_color_hue')), const Offset(80, 0));
    await tester.pumpAndSettle();
    final after = tester.widget<TextField>(find.byKey(const ValueKey('main_color_hex'))).controller!.text;
    expect(after, isNot(before));

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(settings.mainColor, AppTheme.defaultSeed);
    expect(primaryOnScreen(tester), primaryFor(AppTheme.defaultSeed));
  });

  testWidgets('the main color section works in Arabic and dark mode', (tester) async {
    final settings = await pumpSettings(tester, language: AppLanguage.arabic, themeMode: ThemeMode.dark);
    await revealMainColors(tester);
    expect(find.text('اللون الرئيسي'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('main_color_color_orange')));
    await tester.pumpAndSettle();

    expect(settings.mainColor, const Color(0xFFF4511E));
    final scheme = Theme.of(tester.element(find.byType(SettingsView))).colorScheme;
    expect(scheme.brightness, Brightness.dark);
    expect(
      scheme.primary,
      ColorScheme.fromSeed(seedColor: const Color(0xFFF4511E), brightness: Brightness.dark).primary,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('unit selectors store weight and length units', (tester) async {
    await pumpSettings(tester, showAppearance: false);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('length_unit_selector')), 200);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SegmentedButton<WeightUnit>>(find.byKey(const ValueKey('weight_unit_selector'))).selected,
      {WeightUnit.kilogram},
    );
    await tester.ensureVisible(find.text('lb'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('lb'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('in'));
    await tester.pumpAndSettle();
    expect(await appSettings.weightUnit(), WeightUnit.pound);
    expect(await appSettings.lengthUnit(), LengthUnit.inch);
    expect(
      tester.widget<SegmentedButton<LengthUnit>>(find.byKey(const ValueKey('length_unit_selector'))).selected,
      {LengthUnit.inch},
    );
  });
}

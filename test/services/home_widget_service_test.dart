import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/home_widget_data.dart';
import 'package:food_tracker/app/core/services/home_widget_gateway.dart';
import 'package:food_tracker/app/core/services/home_widget_service.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_environment.dart';

class _FakeHomeWidgetGateway implements HomeWidgetGateway {
  _FakeHomeWidgetGateway({this.isSupported = true});

  @override
  final bool isSupported;

  final List<Map<String, String>> saved = [];
  final Map<String, String> stored = {};
  final List<List<DateTime>> scheduled = [];
  int refreshes = 0;
  bool failOnSave = false;

  Map<String, String> get last => stored;

  @override
  Future<void> save(Map<String, String> data) async {
    if (failOnSave) throw StateError('widget storage unavailable');
    saved.add(Map.of(data));
    stored.addAll(data);
  }

  @override
  Future<void> refresh() async => refreshes++;

  @override
  Future<void> scheduleRefreshes(List<DateTime> times) async => scheduled.add(times);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());

  late List<String> logs;
  late LogSink originalSink;
  final today = DayKey.fromDate(testNow);

  setUp(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    AppFormatters.setLocale('en');
  });

  Future<(HomeWidgetService, _FakeHomeWidgetGateway)> startService(
    TestEnvironment environment, {
    bool supported = true,
  }) async {
    final gateway = _FakeHomeWidgetGateway(isSupported: supported);
    final service = HomeWidgetService(
      entries: environment.entries,
      goals: environment.goals,
      settings: environment.settings,
      notifier: environment.notifier,
      gateway: gateway,
      clock: () => testNow,
    );
    addTearDown(service.onClose);
    await service.start();
    return (service, gateway);
  }

  Future<void> saveGoal(TestEnvironment environment, {double? calories = 2000}) =>
      environment.goals.saveFrom(
        NutritionGoal(effectiveFromDayKey: today, calories: calories, protein: 120, carbs: 250, fat: 70),
      );

  test('today shows calories and macros against the goal, without planned meals', () async {
    final environment = await TestEnvironment.create();
    await saveGoal(environment);
    await environment.entries.add(sampleEntry(calories: 500, protein: 30));
    final templateId = await environment.templates.save(sampleTemplate(title: 'Planned pasta'));
    final template = (await environment.templates.getById(templateId))!;
    await environment.plans.addItem(MealPlanItem.fromTemplate(template, dayKey: today, mealType: MealType.dinner));

    final (_, gateway) = await startService(environment);

    final data = gateway.last;
    expect(data[HomeWidgetData.dayKey], '20261211');
    expect(data[HomeWidgetData.title], 'Today');
    expect(data[HomeWidgetData.caloriesValue], '500');
    expect(data[HomeWidgetData.caloriesUnit], '/ 2,000 kcal');
    expect(data[HomeWidgetData.caloriesNote], 'Remaining: 1,500 kcal');
    expect(data[HomeWidgetData.caloriesProgress], '25');
    expect(data[HomeWidgetData.caloriesOver], 'false');
    expect(data[HomeWidgetData.valueOf(NutrientKey.protein)], startsWith('30'));
    expect(data[HomeWidgetData.progressOf(NutrientKey.protein)], '25');
    expect(data[HomeWidgetData.valueOf(NutrientKey.carbs)], startsWith('— / 250'));
    expect(data[HomeWidgetData.progressOf(NutrientKey.carbs)], '0');
    expect(data[HomeWidgetData.labelOf(NutrientKey.fat)], 'Fat');
    expect(data[HomeWidgetData.rtl], 'false');
    expect(data[HomeWidgetData.incompleteNote], isEmpty);
    expect(gateway.refreshes, 1);
  });

  test('missing calories are shown as a dash, never as 0', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry(calories: null, protein: null));

    final (_, gateway) = await startService(environment);

    expect(gateway.last[HomeWidgetData.caloriesValue], '—');
    expect(gateway.last[HomeWidgetData.caloriesUnit], 'kcal');
    expect(gateway.last[HomeWidgetData.caloriesNote], 'Target: Not set');
    expect(gateway.last[HomeWidgetData.caloriesProgress], '0');
    expect(gateway.last[HomeWidgetData.valueOf(NutrientKey.protein)], '—');
  });

  test('foods without calories are flagged and going over the goal is marked', () async {
    final environment = await TestEnvironment.create();
    await saveGoal(environment);
    await environment.entries.add(sampleEntry(calories: 2500));
    await environment.entries.add(sampleEntry(calories: null));

    final (_, gateway) = await startService(environment);

    expect(gateway.last[HomeWidgetData.caloriesValue], '2,500');
    expect(gateway.last[HomeWidgetData.caloriesOver], 'true');
    expect(gateway.last[HomeWidgetData.caloriesNote], 'Over by 500 kcal');
    expect(gateway.last[HomeWidgetData.caloriesProgress], '100');
    expect(gateway.last[HomeWidgetData.incompleteNote], 'Some foods have no calories');
  });

  test('Arabic uses Arabic text, right-to-left and the chosen main color', () async {
    final environment = await TestEnvironment.create(language: AppLanguage.arabic);
    Get.locale = AppLanguage.arabic.locale;
    AppFormatters.setLocale('ar');
    await environment.settings.saveMainColor(const Color(0xFF1E88E5));

    final (_, gateway) = await startService(environment);

    expect(gateway.last[HomeWidgetData.language], 'ar');
    expect(gateway.last[HomeWidgetData.rtl], 'true');
    expect(gateway.last[HomeWidgetData.title], 'اليوم');
    expect(gateway.last[HomeWidgetData.caloriesLabel], 'السعرات الحرارية');
    expect(gateway.last[HomeWidgetData.staleNote], 'افتح التطبيق لتحديث بيانات اليوم');
    expect(gateway.last[HomeWidgetData.mainColor], '${0xFF1E88E5}');
  });

  test('logging food updates the widget right away', () async {
    final environment = await TestEnvironment.create();
    final (service, gateway) = await startService(environment);
    expect(gateway.last[HomeWidgetData.caloriesValue], '—');

    await environment.entries.add(sampleEntry(calories: 320));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await service.refresh();

    expect(gateway.last[HomeWidgetData.caloriesValue], '320');
    expect(service.lastData, gateway.last);
    expect(gateway.saved.last, {
      HomeWidgetData.caloriesValue: '320',
      HomeWidgetData.valueOf(NutrientKey.protein): '5 g',
    });
  });

  test('refreshing without changes sends nothing and schedules midnights once', () async {
    final environment = await TestEnvironment.create();
    final (service, gateway) = await startService(environment);
    final saves = gateway.saved.length;
    final refreshes = gateway.refreshes;

    await service.refresh();
    await service.refresh();

    expect(gateway.saved, hasLength(saves));
    expect(gateway.refreshes, refreshes);
    expect(gateway.scheduled, hasLength(1));
  });

  test('the widget is refreshed just after each of the next 7 midnights', () async {
    final environment = await TestEnvironment.create();
    final (_, gateway) = await startService(environment);

    expect(gateway.scheduled.single, hasLength(HomeWidgetService.scheduledDays));
    expect(gateway.scheduled.single.first, DateTime(2026, 12, 12, 0, 1));
    expect(gateway.scheduled.single.last, DateTime(2026, 12, 18, 0, 1));
    expect(HomeWidgetService.nextMidnights(DateTime(2026, 12, 31, 23, 59)).first, DateTime(2027, 1, 1, 0, 1));
  });

  test('nothing is sent where home screen widgets are not supported', () async {
    final environment = await TestEnvironment.create();
    final (_, gateway) = await startService(environment, supported: false);
    expect(gateway.saved, isEmpty);
    expect(gateway.refreshes, 0);
  });

  test('a widget storage failure is logged and never breaks the app', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeHomeWidgetGateway()..failOnSave = true;
    final service = HomeWidgetService(
      entries: environment.entries,
      goals: environment.goals,
      settings: environment.settings,
      notifier: environment.notifier,
      gateway: gateway,
      clock: () => testNow,
    );
    addTearDown(service.onClose);

    await service.start();

    expect(gateway.refreshes, 0);
    expect(service.lastData, isNull);
    expect(logs.single, contains('Service: HomeWidgetService'));
    expect(logs.single, contains('Function: refresh'));
  });
}

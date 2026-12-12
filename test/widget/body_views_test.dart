import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/modules/body/views/measurements_views.dart';
import 'package:food_tracker/modules/body/views/water_view.dart';
import 'package:food_tracker/modules/body/views/weight_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  DateTime daysAgo(int days, {int hour = 8}) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - days, hour);
  }

  Future<TestEnvironment> open(
    WidgetTester tester,
    String route, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
    Object? arguments,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    environment.waterClock = DateTime.now;
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, route, arguments: arguments);
    return environment;
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  group('Settings and dashboard entry points', () {
    testWidgets('settings opens each tracker', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.pumpApp(tester);
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
      await tester.pumpAndSettle();
      for (final (key, type) in [
        ('settings_water', WaterView),
        ('settings_weight', WeightView),
        ('settings_measurements', MeasurementsView),
      ]) {
        await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).last);
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        expect(find.byType(type), findsOneWidget);
        Get.back<void>();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('dashboard shows the latest weight and opens the water history', (tester) async {
      final environment = await TestEnvironment.create();
      environment.waterClock = DateTime.now;
      await environment.weight.add(WeightLog.at(weightKg: 80, loggedAt: daysAgo(3)));
      await environment.weight.add(WeightLog.at(weightKg: 79.4, loggedAt: daysAgo(0)));
      await environment.pumpApp(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('dashboard_weight_latest')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(textOf(tester, 'dashboard_weight_latest'), '79.4 kg');
      expect(textOf(tester, 'dashboard_weight_change'), '-0.6 kg');
      await tester.tap(find.byKey(const ValueKey('dashboard_open_weight')));
      await tester.pumpAndSettle();
      expect(find.byType(WeightView), findsOneWidget);
      Get.back<void>();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('dashboard_water_history')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('dashboard_water_history')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dashboard_water_history')));
      await tester.pumpAndSettle();
      expect(find.byType(WaterView), findsOneWidget);
    });
  });

  group('Water screen', () {
    testWidgets('shows today, adds water and undoes a delete', (tester) async {
      final environment = await open(tester, AppRoutes.water);
      expect(textOf(tester, 'water_today_total'), '0 / 2,000 ml');
      expect(find.text('No water logged today.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('water_screen_add_250')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'water_today_total'), '250 / 2,000 ml');
      final log = (await environment.water.logsForDay(DayKey.today())).single;

      await tester.tap(find.byKey(ValueKey('water_log_delete_${log.id}')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'water_today_total'), '0 / 2,000 ml');
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'water_today_total'), '250 / 2,000 ml');
    });

    testWidgets('custom amount is validated', (tester) async {
      await open(tester, AppRoutes.water);
      await tester.tap(find.byKey(const ValueKey('water_screen_custom')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('water_custom_field')), '0');
      await tester.tap(find.byKey(const ValueKey('water_custom_submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('water_custom_field')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('water_custom_field')), '400');
      await tester.tap(find.byKey(const ValueKey('water_custom_submit')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'water_today_total'), '400 / 2,000 ml');
    });

    testWidgets('history chart and stats follow the selected range', (tester) async {
      await open(tester, AppRoutes.water, seed: (environment) async {
        await environment.water.add(2000, at: daysAgo(1));
        await environment.water.add(1000, at: daysAgo(20));
      });
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('water_days_summary')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(BarChart), findsOneWidget);
      expect(textOf(tester, 'water_days_summary'), 'Tracked 1 of 7 days · goal reached on 1');
      expect(textOf(tester, 'water_average'), 'Average on tracked days: 2,000 ml');
      await tester.tap(find.byKey(const ValueKey('range_month')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'water_days_summary'), 'Tracked 2 of 30 days · goal reached on 1');
      expect(textOf(tester, 'water_average'), 'Average on tracked days: 1,500 ml');
    });
  });

  group('Weight screen', () {
    testWidgets('empty state asks for a first log and BMI needs height', (tester) async {
      await open(tester, AppRoutes.weight);
      expect(textOf(tester, 'weight_latest'), 'No weight logged yet.');
      expect(find.text('Add your height in the profile to see your BMI.'), findsOneWidget);
      expect(find.text('No data in this period.'), findsOneWidget);
    });

    testWidgets('logging a weight updates the summary, chart and list', (tester) async {
      final environment = await open(tester, AppRoutes.weight, seed: (environment) async {
        await environment.weight.add(WeightLog.at(weightKg: 82, loggedAt: daysAgo(10)));
      });
      await tester.tap(find.byKey(const ValueKey('weight_add')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('weight_value_field')), '81.2');
      await tester.enterText(find.byKey(const ValueKey('weight_notes_field')), 'morning');
      await tester.tap(find.byKey(const ValueKey('weight_submit')));
      await tester.pumpAndSettle();

      expect(textOf(tester, 'weight_latest'), '81.2 kg');
      expect(textOf(tester, 'weight_change_previous'), '-0.8 kg');
      expect(find.byType(LineChart), findsOneWidget);
      expect((await environment.weight.recent()).first.notes, 'morning');
    });

    testWidgets('invalid weight keeps the dialog open', (tester) async {
      final environment = await open(tester, AppRoutes.weight);
      await tester.tap(find.byKey(const ValueKey('weight_add')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('weight_value_field')), '1');
      await tester.tap(find.byKey(const ValueKey('weight_submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a realistic weight'), findsOneWidget);
      expect(await environment.weight.recent(), isEmpty);
    });

    testWidgets('profile sets height and target and shows BMI with a disclaimer', (tester) async {
      await open(tester, AppRoutes.weight, seed: (environment) async {
        await environment.weight.add(WeightLog.at(weightKg: 70, loggedAt: daysAgo(0)));
      });
      await tester.tap(find.byKey(const ValueKey('weight_profile')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('profile_height_field')), '175');
      await tester.enterText(find.byKey(const ValueKey('profile_target_field')), '68');
      await tester.tap(find.byKey(const ValueKey('profile_submit')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'weight_bmi'), '22.9 · Normal range');
      expect(textOf(tester, 'weight_target'), '68 kg');
      expect(textOf(tester, 'weight_to_target'), '-2 kg');
      expect(find.text('BMI is for general information only and is not a medical assessment.'), findsOneWidget);
    });

    testWidgets('pounds are shown when chosen and edits keep the unit', (tester) async {
      final environment = await open(tester, AppRoutes.weight, seed: (environment) async {
        await environment.appSettings.setWeightUnit(WeightUnit.pound);
        await environment.weight.add(WeightLog.at(weightKg: 80, loggedAt: daysAgo(1)));
      });
      expect(textOf(tester, 'weight_latest'), '176.4 lb');
      final log = (await environment.weight.recent()).single;
      await tester.drag(find.byKey(const ValueKey('weight_list')), const Offset(0, -1500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('weight_log_${log.id}')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(
          find.descendant(of: find.byKey(const ValueKey('weight_value_field')), matching: find.byType(EditableText)),
        ).controller.text,
        '176.4',
      );
      await tester.enterText(find.byKey(const ValueKey('weight_value_field')), '170');
      await tester.tap(find.byKey(const ValueKey('weight_submit')));
      await tester.pumpAndSettle();
      expect((await environment.weight.recent()).single.weightKg, closeTo(77.11, 0.01));
    });

    testWidgets('delete offers undo', (tester) async {
      final environment = await open(tester, AppRoutes.weight, seed: (environment) async {
        await environment.weight.add(WeightLog.at(weightKg: 80, loggedAt: daysAgo(1)));
      });
      final log = (await environment.weight.recent()).single;
      await tester.drag(find.byKey(const ValueKey('weight_list')), const Offset(0, -1500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('weight_log_menu_${log.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(await environment.weight.recent(), isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await environment.weight.recent(), hasLength(1));
    });
  });

  group('Measurements screens', () {
    testWidgets('empty list and adding a custom measurement', (tester) async {
      final environment = await open(tester, AppRoutes.measurements);
      expect(find.text('No measurements yet. Add your first one.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('measurements_add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('measurement_type_field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('measurement_value_field')), '17');
      await tester.tap(find.byKey(const ValueKey('measurement_submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('measurement_name_field')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('measurement_name_field')), 'Wrist');
      await tester.tap(find.byKey(const ValueKey('measurement_submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('measurement_series_custom:Wrist')), findsOneWidget);
      expect(find.text('17 cm'), findsOneWidget);
      expect(await environment.measurements.customNames(), ['Wrist']);
    });

    testWidgets('list shows change and opens history with a chart', (tester) async {
      await open(tester, AppRoutes.measurements, seed: (environment) async {
        await environment.measurements.add(
          BodyMeasurement.at(type: MeasurementType.waist, valueCm: 90, measuredAt: daysAgo(30)),
        );
        await environment.measurements.add(
          BodyMeasurement.at(type: MeasurementType.waist, valueCm: 88.5, measuredAt: daysAgo(1)),
        );
      });
      expect(find.text('88.5 cm'), findsOneWidget);
      expect(find.text('-1.5 cm'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('measurement_series_waist')));
      await tester.pumpAndSettle();
      expect(find.byType(MeasurementHistoryView), findsOneWidget);
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.text('90 cm'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('measurement_history_add')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<DropdownButtonFormField<MeasurementType>>(find.byKey(const ValueKey('measurement_type_field'))).onChanged,
        isNull,
      );
      await tester.enterText(find.byKey(const ValueKey('measurement_value_field')), '87');
      await tester.tap(find.byKey(const ValueKey('measurement_submit')));
      await tester.pumpAndSettle();
      expect(find.text('87 cm'), findsOneWidget);
    });

    testWidgets('compare shows the difference between two dates', (tester) async {
      await open(tester, AppRoutes.measurements, seed: (environment) async {
        await environment.measurements.add(
          BodyMeasurement.at(type: MeasurementType.waist, valueCm: 92, measuredAt: daysAgo(40)),
        );
        await environment.measurements.add(
          BodyMeasurement.at(type: MeasurementType.waist, valueCm: 89, measuredAt: daysAgo(2)),
        );
      });
      await tester.tap(find.byKey(const ValueKey('measurements_compare')));
      await tester.pumpAndSettle();
      expect(find.byType(MeasurementCompareView), findsOneWidget);
      expect(textOf(tester, 'compare_difference_waist'), '-3 cm');
      await tester.tap(find.byKey(const ValueKey('compare_swap')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'compare_difference_waist'), '+3 cm');
    });

    testWidgets('inches are used when chosen', (tester) async {
      await open(tester, AppRoutes.measurements, seed: (environment) async {
        await environment.appSettings.setLengthUnit(LengthUnit.inch);
        await environment.measurements.add(
          BodyMeasurement.at(type: MeasurementType.chest, valueCm: 101.6, measuredAt: daysAgo(1)),
        );
      });
      expect(find.text('40 in'), findsOneWidget);
    });
  });

  for (final route in [AppRoutes.water, AppRoutes.weight, AppRoutes.measurements]) {
    testWidgets('$route renders right to left in Arabic', (tester) async {
      await open(tester, route, language: AppLanguage.arabic);
      expect(Directionality.of(tester.element(find.byType(Scaffold).last)), TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  }
}

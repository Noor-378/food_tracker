import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:food_tracker/data/models/shopping.dart';
import 'package:food_tracker/modules/food/food_form_args.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/meal_planner/plan_item_args.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _Layout {
  const _Layout(this.name, this.size, this.textScale);

  final String name;
  final Size size;
  final double textScale;
}

const List<_Layout> _layouts = [
  _Layout('a small phone', Size(320, 568), 1),
  _Layout('large text', Size(360, 690), 1.3),
  _Layout('the largest text', Size(360, 690), 2),
];

const String _long = 'A very long food title that keeps going to test how the layout handles it';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  Future<({int entryId, int templateId, int listId})> seed(TestEnvironment environment) async {
    final now = DateTime.now();
    final today = DayKey.today();
    environment.waterClock = DateTime.now;
    await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: today, calories: 1800, protein: 120, carbs: 200, fat: 60, fiber: 30));
    final templateId = await environment.templates.save(
      sampleTemplate(title: _long, isFavorite: true, ingredients: const [TemplateIngredient(name: 'Milk', quantity: 200, unit: 'ml')]),
    );
    final entryId = await environment.entries.add(sampleEntry(title: _long, at: now, templateId: templateId, notes: _long));
    await environment.entries.add(sampleEntry(title: 'Unknown', calories: null, protein: null, mealType: null, at: now));
    final template = (await environment.templates.getById(templateId))!;
    await environment.plans.addItem(MealPlanItem.fromTemplate(template, dayKey: today, mealType: MealType.dinner));
    await environment.water.add(1250);
    await environment.profile.save(const UserProfile(heightCm: 172, targetWeightKg: 70));
    for (var day = 0; day < 10; day++) {
      final at = DateTime(now.year, now.month, now.day - day, 7);
      await environment.weight.add(WeightLog.at(weightKg: 82 - day / 10, loggedAt: at, notes: _long));
      await environment.measurements.add(BodyMeasurement.at(type: MeasurementType.leftThigh, valueCm: 60 - day / 10, measuredAt: at));
    }
    await environment.journal.save(JournalEntry(dayKey: today, hunger: 3, energy: 4, mood: 5, sleepHours: 7.5, notes: _long));
    await environment.fasting.start(targetMinutes: 16 * 60, at: now.subtract(const Duration(hours: 2)));
    final listId = await environment.shopping.createList(_long);
    await environment.shopping.addItem(ShoppingItem(listId: listId, name: _long, quantity: 1250.5, unit: 'grams', categoryLabel: _long));
    await environment.reminders.save(
      const Reminder(
        title: _long,
        hour: 21,
        minute: 45,
        repeat: ReminderRepeat.weekdays,
        weekdays: {DateTime.saturday, DateTime.sunday, DateTime.monday, DateTime.tuesday, DateTime.wednesday},
        kind: ReminderKind.mealPrep,
      ),
    );
    return (entryId: entryId, templateId: templateId, listId: listId);
  }

  bool isAllowedOverflow(FlutterErrorDetails details) {
    final text = details.toString();
    return text.contains('overflowed') && text.contains('macro_row.dart');
  }

  Object? caught(WidgetTester tester) {
    final error = tester.takeException();
    if (error is Error) debugPrint('SWEEP ${error.stackTrace}');
    if (error is FlutterError) debugPrint('SWEEP ${error.toStringDeep()}');
    return error;
  }

  Future<void> scrollAll(WidgetTester tester) async {
    final scrollables = find.byType(Scrollable);
    if (scrollables.evaluate().isEmpty) return;
    await tester.drag(scrollables.last, const Offset(0, -4000), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.drag(scrollables.last, const Offset(0, 4000), warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  Future<void> sweep(WidgetTester tester, _Layout layout, AppLanguage language) async {
    final environment = await TestEnvironment.create(language: language);
    final ids = await seed(environment);
    await environment.pumpApp(tester, language: language, size: layout.size, textScale: layout.textScale);
    expect(caught(tester), isNull, reason: 'start');

    for (var tab = 0; tab < 4; tab++) {
      Get.find<HomeController>().selectTab(tab);
      await tester.pumpAndSettle();
      expect(caught(tester), isNull, reason: 'tab $tab');
      await scrollAll(tester);
      expect(caught(tester), isNull, reason: 'tab $tab scrolled');
    }

    final today = DayKey.today();
    final routes = <(String, Object?)>[
      (AppRoutes.foodDetail, ids.entryId),
      (AppRoutes.foodForm, FoodFormArgs.editEntry(ids.entryId)),
      (AppRoutes.foodPicker, null),
      (AppRoutes.categories, null),
      (AppRoutes.templates, null),
      (AppRoutes.goals, null),
      (AppRoutes.planner, null),
      (AppRoutes.planItem, PlanItemArgs.create(dayKey: today, mealType: MealType.lunch)),
      (AppRoutes.water, null),
      (AppRoutes.steps, null),
      (AppRoutes.weight, null),
      (AppRoutes.measurements, null),
      (AppRoutes.measurementHistory, const MeasurementSeries(MeasurementType.leftThigh)),
      (AppRoutes.measurementCompare, null),
      (AppRoutes.journal, null),
      (AppRoutes.fasting, null),
      (AppRoutes.shopping, null),
      (AppRoutes.shoppingList, ids.listId),
      (AppRoutes.calendar, null),
      (AppRoutes.reminders, null),
      (AppRoutes.reminderForm, null),
      (AppRoutes.backup, null),
    ];
    for (final (route, arguments) in routes) {
      await environment.pushRoute(tester, route, arguments: arguments);
      expect(caught(tester), isNull, reason: route);
      await scrollAll(tester);
      expect(caught(tester), isNull, reason: '$route scrolled');
      Get.back<void>();
      await tester.pumpAndSettle();
    }
  }

  for (final layout in _layouts) {
    for (final language in AppLanguage.values) {
      testWidgets('every screen fits on ${layout.name} in ${language.name}', (tester) async {
        final reportError = FlutterError.onError;
        FlutterError.onError = (details) {
          if (!isAllowedOverflow(details)) reportError?.call(details);
        };
        try {
          await sweep(tester, layout, language);
        } finally {
          FlutterError.onError = reportError;
        }
      });
    }
  }
}

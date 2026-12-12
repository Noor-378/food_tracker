import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/modules/meal_planner/views/meal_planner_view.dart';
import 'package:food_tracker/modules/meal_planner/views/plan_item_view.dart';
import 'package:food_tracker/modules/templates/views/templates_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  int today() => DayKey.today();

  Future<FoodTemplate> savedTemplate(TestEnvironment environment, {String title = 'Greek yogurt'}) async {
    final id = await environment.templates.save(sampleTemplate(title: title));
    return (await environment.templates.getById(id))!;
  }

  Future<int> plan(TestEnvironment environment, int dayKey, {MealType mealType = MealType.breakfast}) async =>
      environment.plans.addItem(
        MealPlanItem.fromTemplate(await savedTemplate(environment), dayKey: dayKey, mealType: mealType),
      );

  Future<TestEnvironment> openPlanner(
    WidgetTester tester, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
    int? dayKey,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    environment.waterClock = DateTime.now;
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, AppRoutes.planner, arguments: dayKey);
    return environment;
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }

  testWidgets('opens from settings', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_planner')));
    await tester.pumpAndSettle();
    expect(find.byType(MealPlannerView), findsOneWidget);
  });

  testWidgets('an empty day lists every meal with nothing planned', (tester) async {
    await openPlanner(tester);
    expect(find.byKey(ValueKey('planner_day_${today()}')), findsOneWidget);
    expect(find.text('Nothing planned'), findsWidgets);
    expect(find.text('Planned food is not counted as eaten until you log it.'), findsOneWidget);
  });

  testWidgets('adding a saved food plans it with its portion', (tester) async {
    final environment = await openPlanner(tester, seed: (environment) async {
      await savedTemplate(environment, title: 'Lentil soup');
    });
    await scrollTo(tester, find.byKey(const ValueKey('planner_add_lunch')));
    await tester.tap(find.byKey(const ValueKey('planner_add_lunch')));
    await tester.pumpAndSettle();
    expect(find.byType(PlanItemView), findsOneWidget);

    await tester.tap(find.text('Lentil soup'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('plan_item_preview')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('plan_item_quantity')), '300');
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('plan_preview_calories'))).data,
      '180 kcal',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('plan_item_save')));
    await tester.tap(find.byKey(const ValueKey('plan_item_save')));
    await tester.pumpAndSettle();

    expect(find.byType(MealPlannerView), findsOneWidget);
    final items = await environment.plans.itemsForDay(today());
    await tester.drag(find.byKey(const ValueKey('planner_day_list')), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(items.single.mealType, MealType.lunch);
    expect(items.single.plannedQuantity, 300);
    expect(tester.widget<Text>(find.byKey(const ValueKey('planner_calories'))).data, '180 kcal');
    await scrollTo(tester, find.text('Lentil soup'));
    expect(find.text('Lentil soup'), findsOneWidget);
  });

  testWidgets('with no saved foods the add screen points to templates', (tester) async {
    await openPlanner(tester);
    await tester.tap(find.byKey(const ValueKey('planner_add_breakfast')));
    await tester.pumpAndSettle();
    expect(find.text('No saved foods yet. Save a food as a template to plan it.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan_item_open_templates')));
    await tester.pumpAndSettle();
    expect(find.byType(TemplatesView), findsOneWidget);
  });

  testWidgets('logging today marks the item logged and adds it to the diary', (tester) async {
    late int id;
    final environment = await openPlanner(tester, seed: (environment) async => id = await plan(environment, today()));
    await scrollTo(tester, find.byKey(ValueKey('plan_item_log_$id')));
    await tester.tap(find.byKey(ValueKey('plan_item_log_$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('plan_item_logged_$id')), findsOneWidget);
    expect(find.text('Logged to your diary'), findsOneWidget);
    expect(await environment.entries.entriesForDay(today()), hasLength(1));
  });

  testWidgets('future days cannot be logged', (tester) async {
    final tomorrow = DayKey.addDays(today(), 1);
    late int id;
    await openPlanner(tester, dayKey: tomorrow, seed: (environment) async => id = await plan(environment, tomorrow));
    await scrollTo(tester, find.byKey(ValueKey('plan_item_log_$id')));
    expect(tester.widget<IconButton>(find.byKey(ValueKey('plan_item_log_$id'))).onPressed, isNull);
  });

  testWidgets('mark as not eaten asks first and then removes the diary entry', (tester) async {
    late int id;
    final environment = await openPlanner(tester, seed: (environment) async {
      id = await plan(environment, today());
      await environment.plans.markConsumed(id, consumedAt: DateTime.now());
    });
    await scrollTo(tester, find.byKey(ValueKey('plan_item_menu_$id')));
    await tester.tap(find.byKey(ValueKey('plan_item_menu_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as not eaten').last);
    await tester.pumpAndSettle();
    expect(find.text('The diary entry created from this plan will be removed.'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Mark as not eaten')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('plan_item_log_$id')), findsOneWidget);
    expect(await environment.entries.entriesForDay(today()), isEmpty);
  });

  testWidgets('delete offers undo', (tester) async {
    late int id;
    final environment = await openPlanner(tester, seed: (environment) async => id = await plan(environment, today()));
    await scrollTo(tester, find.byKey(ValueKey('plan_item_menu_$id')));
    await tester.tap(find.byKey(ValueKey('plan_item_menu_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('plan_item_$id')), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await environment.plans.getItem(id), isNotNull);
    await scrollTo(tester, find.byKey(ValueKey('plan_item_$id')));
    expect(find.byKey(ValueKey('plan_item_$id')), findsOneWidget);
  });

  testWidgets('tapping a planned item opens the editor and saves the new portion', (tester) async {
    late int id;
    final environment = await openPlanner(tester, seed: (environment) async => id = await plan(environment, today()));
    await scrollTo(tester, find.byKey(ValueKey('plan_item_$id')));
    await tester.tap(find.text('Greek yogurt'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanItemView), findsOneWidget);
    expect(find.byKey(const ValueKey('plan_item_change')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('plan_item_quantity')), '50');
    await tester.ensureVisible(find.byKey(const ValueKey('plan_item_save')));
    await tester.tap(find.byKey(const ValueKey('plan_item_save')));
    await tester.pumpAndSettle();
    expect((await environment.plans.getItem(id))!.totals.calories, 30);
  });

  testWidgets('week strip shows planned calories and moves between weeks', (tester) async {
    await openPlanner(tester, seed: (environment) async => plan(environment, today()));
    expect(
      find.descendant(of: find.byKey(ValueKey('planner_day_${today()}')), matching: find.text('90')),
      findsOneWidget,
    );
    final label = tester.widget<Text>(find.byKey(const ValueKey('planner_week_label'))).data;
    await tester.tap(find.byKey(const ValueKey('planner_next_week')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('planner_week_label'))).data, isNot(label));
    expect(find.byKey(ValueKey('planner_day_${DayKey.addDays(today(), 7)}')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('planner_today')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('planner_week_label'))).data, label);
  });

  testWidgets('planned totals are compared with the goal', (tester) async {
    await openPlanner(tester, seed: (environment) async {
      await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: today(), calories: 1000));
      await plan(environment, today());
    });
    expect(tester.widget<Text>(find.byKey(const ValueKey('planner_calories'))).data, '90 kcal / 1,000 kcal');
    expect(find.text('Plan is 910 kcal under the goal'), findsOneWidget);
  });

  testWidgets('dashboard plan card logs planned food for today', (tester) async {
    final environment = await TestEnvironment.create();
    environment.waterClock = DateTime.now;
    final id = await plan(environment, today());
    await environment.pumpApp(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('meal_snack')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(ValueKey('dashboard_plan_log_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('dashboard_plan_log_$id')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('dashboard_plan_item_$id')), findsNothing);
    expect(await environment.entries.entriesForDay(today()), hasLength(1));
    await tester.scrollUntilVisible(
      find.text("Nothing left to log from today's plan."),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("Nothing left to log from today's plan."), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('dashboard_open_planner')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard_open_planner')));
    await tester.pumpAndSettle();
    expect(find.byType(MealPlannerView), findsOneWidget);
  });

  testWidgets('copy this day copies the plan to the picked date', (tester) async {
    final environment = await openPlanner(tester);
    await tester.tap(find.byKey(const ValueKey('planner_copy_day')));
    await tester.pumpAndSettle();
    expect(find.text('There is nothing planned on this day to copy.'), findsOneWidget);

    await plan(environment, today());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('planner_copy_day')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Items copied: 1'), findsOneWidget);
    expect(await environment.plans.itemsForDay(DayKey.addDays(today(), 1)), hasLength(1));
  });

  testWidgets('renders right to left in Arabic', (tester) async {
    await openPlanner(tester, language: AppLanguage.arabic, seed: (environment) async => plan(environment, today()));
    expect(Directionality.of(tester.element(find.byType(MealPlannerView))), TextDirection.rtl);
    expect(find.text('مخطط الوجبات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

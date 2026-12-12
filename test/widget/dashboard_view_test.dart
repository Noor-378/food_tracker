import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/modules/food/food_picker_controller.dart';
import 'package:food_tracker/modules/food/views/food_detail_view.dart';
import 'package:food_tracker/modules/food/views/food_form_view.dart';
import 'package:food_tracker/modules/food/views/food_picker_view.dart';
import 'package:food_tracker/modules/food_diary/views/food_diary_view.dart';
import 'package:food_tracker/modules/nutrition/views/goals_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  DateTime todayAt(int hour) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour);
  }

  int today() => DayKey.today();

  String? consumedText(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('dashboard_calories_consumed'))).data;

  Future<TestEnvironment> openDashboard(
    WidgetTester tester, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    environment.waterClock = DateTime.now;
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    return environment;
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }

  testWidgets('without a goal shows consumed calories and a prompt to set goals', (tester) async {
    await openDashboard(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(calories: 420, at: todayAt(8)));
    });
    expect(find.byKey(const ValueKey('dashboard_calories_consumed')), findsOneWidget);
    expect(consumedText(tester), '420');
    expect(find.text('Not set'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_set_goals')), findsOneWidget);
  });

  testWidgets('with a goal shows remaining calories and flags incomplete data', (tester) async {
    await openDashboard(tester, seed: (environment) async {
      await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: today(), calories: 2000, protein: 100));
      await environment.entries.add(sampleEntry(calories: 500, protein: 25, at: todayAt(8)));
      await environment.entries.add(sampleEntry(title: 'Unknown', calories: null, protein: null, at: todayAt(9)));
    });
    expect(find.text('1,500 kcal'), findsOneWidget);
    expect(find.text('2,000 kcal'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_set_goals')), findsNothing);
    expect(
      find.descendant(of: find.byKey(const ValueKey('dashboard_calories')), matching: find.text('Incomplete')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('incomplete_protein')), findsOneWidget);
    expect(find.text('25 g / 100 g'), findsOneWidget);
  });

  testWidgets('going over the calorie goal shows the excess', (tester) async {
    await openDashboard(tester, seed: (environment) async {
      await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: today(), calories: 1000));
      await environment.entries.add(sampleEntry(calories: 1250, at: todayAt(8)));
    });
    expect(find.text('Over by'), findsOneWidget);
    expect(find.text('250 kcal'), findsOneWidget);
  });

  testWidgets('only unknown calories show the unknown message instead of zero', (tester) async {
    await openDashboard(tester, seed: (environment) async {
      await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: today(), calories: 2000));
      await environment.entries.add(sampleEntry(calories: null, at: todayAt(8)));
    });
    expect(find.text("Calories are not recorded for today's entries."), findsOneWidget);
    expect(consumedText(tester), '—');
  });

  testWidgets('quick water buttons add water, redraw the card and offer undo', (tester) async {
    final environment = await openDashboard(tester);
    await scrollTo(tester, find.byKey(const ValueKey('water_add_250')));
    expect(find.text('0 / 2,000 ml'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('water_add_250')));
    await tester.pumpAndSettle();
    expect(find.text('250 / 2,000 ml'), findsOneWidget);
    expect(find.text('Added 250 ml of water'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('water_add_500')));
    await tester.pumpAndSettle();
    expect(find.text('750 / 2,000 ml'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('250 / 2,000 ml'), findsOneWidget);
    expect(await environment.water.totalForDay(today()), 250);
  });

  testWidgets('custom water amount is validated before it is added', (tester) async {
    final environment = await openDashboard(tester);
    await scrollTo(tester, find.byKey(const ValueKey('water_add_custom')));
    await tester.tap(find.byKey(const ValueKey('water_add_custom')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('water_custom_field')), '9000');
    await tester.tap(find.byKey(const ValueKey('water_custom_submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('water_custom_field')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('water_custom_field')), '330');
    await tester.tap(find.byKey(const ValueKey('water_custom_submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('water_custom_field')), findsNothing);
    expect(find.text('330 / 2,000 ml'), findsOneWidget);
    expect(await environment.water.totalForDay(today()), 330);
  });

  testWidgets('meal overview shows counts and opens the add sheet for that meal', (tester) async {
    await openDashboard(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(mealType: MealType.lunch, calories: 300, at: todayAt(12)));
      await environment.entries.add(sampleEntry(mealType: MealType.lunch, calories: 200, at: todayAt(13)));
    });
    await scrollTo(tester, find.byKey(const ValueKey('meal_snack')));
    expect(
      find.descendant(of: find.byKey(const ValueKey('meal_lunch')), matching: find.text('2 items')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('meal_lunch')), matching: find.text('500 kcal')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('meal_dinner')), matching: find.text('Nothing logged')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('meal_add_dinner')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard_add_saved')));
    await tester.pumpAndSettle();
    expect(find.byType(FoodPickerView), findsOneWidget);
    expect(Get.find<FoodPickerController>().args.mealType, MealType.dinner);
  });

  testWidgets('add food button opens the form for a new entry', (tester) async {
    await openDashboard(tester);
    await tester.tap(find.byKey(const ValueKey('dashboard_add_food')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard_add_new')));
    await tester.pumpAndSettle();
    expect(find.byType(FoodFormView), findsOneWidget);
  });

  testWidgets('recent entries open details and see all switches to the diary', (tester) async {
    await openDashboard(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Falafel wrap', at: todayAt(12)));
    });
    await scrollTo(tester, find.text('Falafel wrap'));
    await tester.tap(find.text('Falafel wrap'));
    await tester.pumpAndSettle();
    expect(find.byType(FoodDetailView), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const ValueKey('dashboard_see_all')));
    await tester.tap(find.byKey(const ValueKey('dashboard_see_all')));
    await tester.pumpAndSettle();
    expect(find.byType(FoodDiaryView), findsOneWidget);
  });

  testWidgets('an empty day says nothing was logged', (tester) async {
    await openDashboard(tester);
    await scrollTo(tester, find.text('No food logged today yet.'));
    expect(find.byKey(const ValueKey('dashboard_see_all')), findsNothing);
  });

  testWidgets('saving a goal on the goals screen refreshes the dashboard', (tester) async {
    await openDashboard(tester);
    await tester.tap(find.byKey(const ValueKey('dashboard_goals')));
    await tester.pumpAndSettle();
    expect(find.byType(GoalsView), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('goal_calories')), '1800');
    await tester.ensureVisible(find.byKey(const ValueKey('goals_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals_save')));
    await tester.pumpAndSettle();
    Get.back<void>();
    await tester.pumpAndSettle();
    expect(find.text('1,800 kcal'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('dashboard_set_goals')), findsNothing);
  });

  testWidgets('a new food entry updates the calorie card', (tester) async {
    final environment = await openDashboard(tester);
    await environment.entries.add(sampleEntry(calories: 333, at: DateTime.now()));
    await tester.pumpAndSettle();
    expect(consumedText(tester), '333');
  });

  testWidgets('renders right to left in Arabic', (tester) async {
    await openDashboard(tester, language: AppLanguage.arabic, seed: (environment) async {
      await environment.entries.add(sampleEntry(calories: 100, at: todayAt(8)));
    });
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('dashboard_calories')))), TextDirection.rtl);
    expect(find.text('السعرات الحرارية'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

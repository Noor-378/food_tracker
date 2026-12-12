import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/theme/app_colors.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/shopping.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:food_tracker/modules/reminders/views/reminders_view.dart';
import 'package:food_tracker/modules/backup/views/backup_view.dart';
import 'package:food_tracker/modules/food/food_form_args.dart';
import 'package:food_tracker/modules/food/views/food_form_view.dart';
import 'package:food_tracker/modules/health/views/fasting_view.dart';
import 'package:food_tracker/modules/health/views/journal_view.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/home/views/home_view.dart';
import 'package:food_tracker/modules/statistics/views/calendar_view.dart';
import 'package:food_tracker/modules/meal_planner/plan_item_args.dart';
import 'package:food_tracker/modules/meal_planner/views/meal_planner_view.dart';
import 'package:food_tracker/modules/meal_planner/views/plan_item_view.dart';
import 'package:food_tracker/modules/nutrition/views/goals_view.dart';
import 'package:food_tracker/modules/shopping/views/shopping_lists_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  for (final language in AppLanguage.values) {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final variant = '${language.name} with ${themeMode.name} theme';
      final translations = AppTranslations().keys['${language.languageCode}_${language.countryCode}']!;

      testWidgets('every main tab renders in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        await environment.entries.add(sampleEntry(title: 'Long food title that should be truncated nicely', at: DateTime.now()));
        await environment.entries.add(sampleEntry(title: 'Unknown nutrition', calories: null, mealType: null, at: DateTime.now()));
        await environment.pumpApp(tester, language: language, themeMode: themeMode);

        final context = tester.element(find.byType(HomeView));
        expect(Directionality.of(context), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        final theme = Theme.of(context);
        expect(theme.brightness, themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light);
        expect(theme.extension<AppColors>(), isNotNull);

        for (final key in ['nav_dashboard', 'nav_diary', 'nav_statistics', 'nav_settings']) {
          await tester.tap(
            find.descendant(of: find.byType(NavigationBar), matching: find.text(translations[key]!)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            find.descendant(of: find.byType(AppBar), matching: find.text(translations[key]!)),
            findsOneWidget,
          );
        }
      });

      testWidgets('dashboard with goals and the goals screen render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        environment.waterClock = DateTime.now;
        await environment.goals.saveFrom(
          NutritionGoal(effectiveFromDayKey: DayKey.today(), calories: 1200, protein: 90, carbs: 150, fat: 40, fiber: 25),
        );
        await environment.entries.add(sampleEntry(calories: 1500, protein: 120, at: DateTime.now()));
        await environment.entries.add(sampleEntry(calories: null, protein: null, mealType: null, at: DateTime.now()));
        await environment.water.add(2500);
        await environment.pumpApp(tester, language: language, themeMode: themeMode);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await environment.pushRoute(tester, AppRoutes.goals);
        expect(find.byType(GoalsView), findsOneWidget);
        expect(Directionality.of(tester.element(find.byType(GoalsView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('meal planner and plan item editor render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        final today = DayKey.today();
        await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: today, calories: 100));
        final templateId = await environment.templates.save(
          sampleTemplate(title: 'A very long planned food title that must not overflow the tile'),
        );
        final template = (await environment.templates.getById(templateId))!;
        final logged = await environment.plans.addItem(MealPlanItem.fromTemplate(template, dayKey: today, mealType: MealType.lunch));
        await environment.plans.addItem(MealPlanItem.fromTemplate(template, dayKey: today, mealType: MealType.dinner));
        await environment.plans.addItem(const MealPlanItem(dayKey: 20200101, mealType: MealType.snack, title: 'x'));
        await environment.plans.markConsumed(logged, consumedAt: DateTime.now());
        await environment.pumpApp(tester, language: language, themeMode: themeMode);

        await environment.pushRoute(tester, AppRoutes.planner);
        expect(find.byType(MealPlannerView), findsOneWidget);
        expect(Directionality.of(tester.element(find.byType(MealPlannerView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await environment.pushRoute(tester, AppRoutes.planItem, arguments: PlanItemArgs.create(dayKey: today, mealType: MealType.lunch));
        expect(find.byType(PlanItemView), findsOneWidget);
        await tester.tap(find.byKey(ValueKey('plan_template_$templateId')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('water, weight and measurement screens render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        environment.waterClock = DateTime.now;
        final now = DateTime.now();
        await environment.water.add(750);
        await environment.profile.save(const UserProfile(heightCm: 172, targetWeightKg: 70));
        for (var day = 0; day < 20; day++) {
          await environment.weight.add(
            WeightLog.at(weightKg: 82 - day / 10, loggedAt: DateTime(now.year, now.month, now.day - day, 7), notes: 'note $day'),
          );
          await environment.measurements.add(
            BodyMeasurement.at(type: MeasurementType.waist, valueCm: 90 - day / 10, measuredAt: DateTime(now.year, now.month, now.day - day, 7)),
          );
        }
        await environment.measurements.add(
          BodyMeasurement.at(
            type: MeasurementType.custom,
            customName: 'A long custom measurement name',
            valueCm: 30,
            measuredAt: DateTime(now.year, now.month, now.day - 40),
          ),
        );
        await environment.pumpApp(tester, language: language, themeMode: themeMode);

        for (final (route, arguments) in [
          (AppRoutes.water, null),
          (AppRoutes.weight, null),
          (AppRoutes.measurements, null),
          (AppRoutes.measurementHistory, const MeasurementSeries(MeasurementType.waist)),
          (AppRoutes.measurementCompare, null),
        ]) {
          await environment.pushRoute(tester, route, arguments: arguments);
          expect(tester.takeException(), isNull, reason: route);
          await tester.drag(find.byType(Scrollable).last, const Offset(0, -3000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: route);
          Get.back<void>();
          await tester.pumpAndSettle();
        }
      });

      testWidgets('journal and fasting screens render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        final now = DateTime.now();
        for (var day = 0; day < 15; day++) {
          await environment.journal.save(
            JournalEntry(
              dayKey: DayKey.addDays(DayKey.today(), -day),
              hunger: 1 + day % 5,
              energy: 5 - day % 5,
              mood: 3,
              sleepHours: 6 + day / 4,
              notes: 'A long journal note for day $day that should wrap or be truncated without overflowing',
            ),
          );
        }
        for (var day = 1; day <= 8; day++) {
          final start = DateTime(now.year, now.month, now.day - day - 1, 20);
          final id = await environment.fasting.start(targetMinutes: 16 * 60, at: start);
          await environment.fasting.finish(id, at: start.add(Duration(hours: 12 + day)));
        }
        await environment.fasting.start(targetMinutes: 18 * 60, at: now.subtract(const Duration(hours: 3)));
        await environment.pumpApp(tester, language: language, themeMode: themeMode);

        await environment.pushRoute(tester, AppRoutes.journal);
        expect(Directionality.of(tester.element(find.byType(JournalView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        await tester.drag(find.byKey(const ValueKey('journal_entry_list')), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('journal_tab_trends')));
        await tester.pumpAndSettle();
        await tester.drag(find.byKey(const ValueKey('journal_history_list')), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Get.back<void>();
        await tester.pumpAndSettle();

        await environment.pushRoute(tester, AppRoutes.fasting);
        expect(find.byType(FastingView), findsOneWidget);
        await tester.drag(find.byKey(const ValueKey('fasting_list')), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Get.back<void>();
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -1500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('shopping screens render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        final listId = await environment.shopping.createList('A very long shopping list name that should not overflow the card');
        for (var index = 0; index < 25; index++) {
          await environment.shopping.addItem(
            ShoppingItem(
              listId: listId,
              name: 'Item $index with a fairly long descriptive name',
              quantity: index == 0 ? null : index * 1.25,
              unit: index.isEven ? 'kg' : null,
              categoryLabel: index % 3 == 0 ? null : 'Section ${index % 3}',
              purchased: index % 4 == 0,
            ),
          );
        }
        await environment.shopping.createList('Empty');
        await environment.pumpApp(tester, language: language, themeMode: themeMode);

        await environment.pushRoute(tester, AppRoutes.shopping);
        expect(Directionality.of(tester.element(find.byType(ShoppingListsView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        expect(tester.takeException(), isNull);
        await environment.pushRoute(tester, AppRoutes.shoppingList, arguments: listId);
        await tester.drag(find.byKey(const ValueKey('shopping_items')), const Offset(0, -4000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('shopping_add_item')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('statistics and calendar render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        final today = DayKey.today();
        await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: DayKey.addDays(today, -100), calories: 1800));
        final now = DateTime.now();
        for (var day = 0; day < 40; day++) {
          await environment.entries.add(
            sampleEntry(
              title: 'Frequently eaten food with a long descriptive title ${day % 6}',
              mealType: MealType.values[day % MealType.values.length],
              calories: day % 5 == 0 ? null : 1500 + day * 20,
              at: DateTime(now.year, now.month, now.day - day, 12),
            ),
          );
        }
        await environment.pumpApp(tester, language: language, themeMode: themeMode);
        Get.find<HomeController>().selectTab(2);
        await tester.pumpAndSettle();
        for (final range in ['range_week', 'range_month', 'range_quarter']) {
          await tester.tap(find.text(translations[range]!));
          await tester.pumpAndSettle();
          await tester.drag(find.byKey(const ValueKey('stats_list')), const Offset(0, -4000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: range);
          await tester.drag(find.byKey(const ValueKey('stats_list')), const Offset(0, 4000));
          await tester.pumpAndSettle();
        }
        await environment.pushRoute(tester, AppRoutes.calendar);
        expect(Directionality.of(tester.element(find.byType(CalendarView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        await tester.tap(find.byKey(const ValueKey('cal_prev')));
        await tester.pumpAndSettle();
        await tester.drag(find.byKey(const ValueKey('cal_list')), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('reminders render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        environment.scheduler.enabled = false;
        final tomorrow = DayKey.addDays(DayKey.today(), 1);
        for (var index = 0; index < 12; index++) {
          await environment.reminders.save(
            Reminder(
              title: 'A long reminder title number $index that should be truncated nicely',
              body: 'Body $index',
              hour: index % 24,
              minute: index * 5 % 60,
              repeat: ReminderRepeat.values[index % ReminderRepeat.values.length],
              weekdays: const {DateTime.saturday, DateTime.monday, DateTime.wednesday, DateTime.friday},
              onceDayKey: tomorrow,
              kind: ReminderKind.values[index % ReminderKind.values.length],
              enabled: index.isEven,
            ),
          );
        }
        await environment.pumpApp(tester, language: language, themeMode: themeMode);
        await environment.pushRoute(tester, AppRoutes.reminders);
        expect(Directionality.of(tester.element(find.byType(RemindersView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        expect(find.byKey(const ValueKey('reminders_permission')), findsOneWidget);
        await tester.drag(find.byKey(const ValueKey('reminders_list')), const Offset(0, -4000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('reminders_add')));
        await tester.pumpAndSettle();
        for (final repeat in ['weekdays', 'once']) {
          await tester.tap(find.byKey(ValueKey('reminder_repeat_$repeat')), warnIfMissed: false);
          await tester.pumpAndSettle();
          await tester.drag(find.byKey(const ValueKey('reminder_form_list')), const Offset(0, -2000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: repeat);
          await tester.drag(find.byKey(const ValueKey('reminder_form_list')), const Offset(0, 2000));
          await tester.pumpAndSettle();
        }
      });

      testWidgets('backup and export render in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        await environment.pumpApp(tester, language: language, themeMode: themeMode);
        await environment.pushRoute(tester, AppRoutes.backup);
        expect(Directionality.of(tester.element(find.byType(BackupView))), language.isRtl ? TextDirection.rtl : TextDirection.ltr);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byKey(const ValueKey('backup_list')), const Offset(0, -3000));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('export_dataset_measurements')));
        await tester.tap(find.byKey(const ValueKey('export_range_all')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('every food form step renders in $variant', (tester) async {
        final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
        final templateId = await environment.templates.save(
          sampleTemplate(ingredients: const [TemplateIngredient(name: 'Milk', quantity: 200, unit: 'ml')]),
        );
        await environment.pumpApp(tester, language: language, themeMode: themeMode);
        await environment.pushRoute(tester, AppRoutes.foodForm, arguments: FoodFormArgs.editTemplate(templateId));
        expect(find.byType(FoodFormView), findsOneWidget);

        for (final step in ['basic', 'nutrition', 'portion', 'details']) {
          await tester.tap(find.byKey(ValueKey('step_$step')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}

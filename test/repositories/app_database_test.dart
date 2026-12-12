import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/constants/default_categories.dart';
import 'package:food_tracker/app/core/database/app_database.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase database;
  final now = testTimestamp();

  setUp(() => database = createTestDatabase());
  tearDown(() => database.close());

  Future<int> insertCategory() => database.into(database.categories).insert(
        CategoriesCompanion.insert(nameEn: 'Test', nameAr: 'تجربة', createdAt: now, updatedAt: now),
      );

  Future<int> insertTemplate({int? categoryId}) => database.into(database.foodTemplates).insert(
        FoodTemplatesCompanion.insert(
          title: 'Oats',
          categoryId: Value(categoryId),
          createdAt: now,
          updatedAt: now,
        ),
      );

  Future<int> insertEntry({
    int? categoryId,
    int? templateId,
    double? caloriesTotal,
    int dayKey = 20260115,
  }) =>
      database.into(database.foodEntries).insert(
            FoodEntriesCompanion.insert(
              title: 'Entry',
              categoryId: Value(categoryId),
              templateId: Value(templateId),
              caloriesTotal: Value(caloriesTotal),
              consumedAt: now,
              dayKey: dayKey,
              createdAt: now,
              updatedAt: now,
            ),
          );

  Future<int> insertFasting({required int start, int? end}) =>
      database.into(database.fastingSessions).insert(
            FastingSessionsCompanion.insert(
              startUtc: start,
              endUtc: Value(end),
              targetMinutes: 960,
              createdAt: now,
              updatedAt: now,
            ),
          );

  group('creation', () {
    test('seeds the default categories in order', () async {
      final rows = await (database.select(database.categories)
            ..orderBy([(table) => OrderingTerm.asc(table.sortOrder)]))
          .get();
      expect(rows.map((row) => row.nameEn), DefaultCategories.all.map((c) => c.nameEn));
      expect(rows.map((row) => row.nameAr), DefaultCategories.all.map((c) => c.nameAr));
      expect(rows.every((row) => row.isDefault), isTrue);
    });

    test('enables foreign key enforcement', () async {
      final result = await database.customSelect('PRAGMA foreign_keys').getSingle();
      expect(result.data.values.single, 1);
    });

    test('creates the expected indexes', () async {
      final rows = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'")
          .get();
      final names = rows.map((row) => row.read<String>('name')).toSet();
      expect(
        names,
        containsAll(<String>[
          'idx_food_entries_day_meal',
          'idx_food_entries_category',
          'idx_food_entries_template',
          'idx_food_entries_title',
          'idx_food_templates_title',
          'idx_food_templates_favorite',
          'idx_water_logs_day',
          'idx_weight_logs_day',
          'idx_body_measurements_type_day',
          'idx_meal_plan_items_plan',
          'idx_shopping_items_list_purchased',
          'idx_fasting_single_active',
        ]),
      );
    });

    test('day queries on food entries use the day index', () async {
      final plan = await database
          .customSelect('EXPLAIN QUERY PLAN SELECT * FROM food_entries WHERE day_key = 20260115')
          .get();
      final detail = plan.map((row) => row.data['detail'].toString()).join(' ');
      expect(detail, contains('idx_food_entries_day_meal'));
    });

    test('schema version is 1', () {
      expect(database.schemaVersion, 1);
    });
  });

  group('missing nutrition is not zero', () {
    test('unknown nutrients are stored as null', () async {
      final id = await insertEntry();
      final row = await (database.select(database.foodEntries)
            ..where((table) => table.id.equals(id)))
          .getSingle();
      expect(row.caloriesTotal, isNull);
      expect(row.proteinTotal, isNull);
      expect(row.calories, isNull);
    });

    test('aggregates ignore unknown values and report how many were known', () async {
      await insertEntry(caloriesTotal: 300);
      await insertEntry(caloriesTotal: 0);
      await insertEntry();
      final row = await database
          .customSelect(
            'SELECT SUM(calories_total) AS total, COUNT(calories_total) AS known, COUNT(*) AS entries '
            'FROM food_entries WHERE day_key = 20260115',
          )
          .getSingle();
      expect(row.read<double>('total'), 300);
      expect(row.read<int>('known'), 2);
      expect(row.read<int>('entries'), 3);
    });
  });

  group('deletion behavior', () {
    test('deleting a category keeps its food entries and clears the reference', () async {
      final categoryId = await insertCategory();
      final entryId = await insertEntry(categoryId: categoryId);
      final templateId = await insertTemplate(categoryId: categoryId);

      await (database.delete(database.categories)..where((table) => table.id.equals(categoryId))).go();

      final entry = await (database.select(database.foodEntries)
            ..where((table) => table.id.equals(entryId)))
          .getSingle();
      final template = await (database.select(database.foodTemplates)
            ..where((table) => table.id.equals(templateId)))
          .getSingle();
      expect(entry.categoryId, isNull);
      expect(template.categoryId, isNull);
    });

    test('deleting a template removes its ingredients but keeps diary entries', () async {
      final templateId = await insertTemplate();
      await database.into(database.foodTemplateIngredients).insert(
            FoodTemplateIngredientsCompanion.insert(templateId: templateId, name: 'Milk'),
          );
      final entryId = await insertEntry(templateId: templateId);

      await (database.delete(database.foodTemplates)..where((table) => table.id.equals(templateId))).go();

      final ingredients = await database.select(database.foodTemplateIngredients).get();
      final entry = await (database.select(database.foodEntries)
            ..where((table) => table.id.equals(entryId)))
          .getSingle();
      expect(ingredients, isEmpty);
      expect(entry.templateId, isNull);
    });

    test('a food entry cannot reference a missing category', () async {
      expect(insertEntry(categoryId: 9999), throwsConstraintViolation);
    });

    test('deleting a meal plan removes its items', () async {
      final planId = await database
          .into(database.mealPlans)
          .insert(MealPlansCompanion.insert(dayKey: 20260120, createdAt: now, updatedAt: now));
      await database.into(database.mealPlanItems).insert(
            MealPlanItemsCompanion.insert(
              planId: planId,
              mealType: MealType.lunch,
              title: 'Salad',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await (database.delete(database.mealPlans)..where((table) => table.id.equals(planId))).go();
      expect(await database.select(database.mealPlanItems).get(), isEmpty);
    });
  });

  group('meal plan conversion guard', () {
    test('one food entry cannot be linked to two planned meals', () async {
      final planId = await database
          .into(database.mealPlans)
          .insert(MealPlansCompanion.insert(dayKey: 20260120, createdAt: now, updatedAt: now));
      final entryId = await insertEntry();
      MealPlanItemsCompanion item() => MealPlanItemsCompanion.insert(
            planId: planId,
            mealType: MealType.dinner,
            title: 'Soup',
            status: const Value(MealPlanItemStatus.consumed),
            consumedEntryId: Value(entryId),
            createdAt: now,
            updatedAt: now,
          );
      await database.into(database.mealPlanItems).insert(item());
      expect(database.into(database.mealPlanItems).insert(item()), throwsConstraintViolation);
    });

    test('new plan items default to planned', () async {
      final planId = await database
          .into(database.mealPlans)
          .insert(MealPlansCompanion.insert(dayKey: 20260121, createdAt: now, updatedAt: now));
      final id = await database.into(database.mealPlanItems).insert(
            MealPlanItemsCompanion.insert(
              planId: planId,
              mealType: MealType.breakfast,
              title: 'Eggs',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final row = await (database.select(database.mealPlanItems)
            ..where((table) => table.id.equals(id)))
          .getSingle();
      expect(row.status, MealPlanItemStatus.planned);
      expect(row.consumedEntryId, isNull);
    });
  });

  group('fasting sessions', () {
    test('only one active session can exist', () async {
      await insertFasting(start: 1000);
      expect(insertFasting(start: 2000), throwsConstraintViolation);
    });

    test('many completed sessions and one active session can coexist', () async {
      await insertFasting(start: 1000, end: 2000);
      await insertFasting(start: 3000, end: 4000);
      await insertFasting(start: 5000);
      expect(await database.select(database.fastingSessions).get(), hasLength(3));
    });

    test('end time must be after start time', () async {
      expect(insertFasting(start: 5000, end: 5000), throwsConstraintViolation);
      expect(insertFasting(start: 5000, end: 4000), throwsConstraintViolation);
    });
  });

  group('integrity constraints', () {
    test('water amount must be positive', () async {
      expect(
        database.into(database.waterLogs).insert(
              WaterLogsCompanion.insert(
                amountMl: 0,
                loggedAt: now,
                dayKey: 20260115,
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsConstraintViolation,
      );
    });

    test('weight must be positive', () async {
      expect(
        database.into(database.weightLogs).insert(
              WeightLogsCompanion.insert(
                weightKg: -1,
                loggedAt: now,
                dayKey: 20260115,
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsConstraintViolation,
      );
    });

    test('journal ratings must be between 1 and 5 and one entry per day', () async {
      HealthJournalEntriesCompanion journal({int? mood}) => HealthJournalEntriesCompanion.insert(
            dayKey: 20260115,
            mood: Value(mood),
            createdAt: now,
            updatedAt: now,
          );
      expect(database.into(database.healthJournalEntries).insert(journal(mood: 6)),
          throwsConstraintViolation);
      await database.into(database.healthJournalEntries).insert(journal(mood: 3));
      expect(database.into(database.healthJournalEntries).insert(journal(mood: 4)),
          throwsConstraintViolation);
    });

    test('custom measurements require a name', () async {
      BodyMeasurementsCompanion measurement({String? name}) => BodyMeasurementsCompanion.insert(
            measuredAt: now,
            dayKey: 20260115,
            typeKey: MeasurementType.custom,
            customName: Value(name),
            valueCm: 30,
            createdAt: now,
            updatedAt: now,
          );
      expect(database.into(database.bodyMeasurements).insert(measurement()),
          throwsConstraintViolation);
      expect(database.into(database.bodyMeasurements).insert(measurement(name: '  ')),
          throwsConstraintViolation);
      await database.into(database.bodyMeasurements).insert(measurement(name: 'Forearm'));
    });

    test('reminder time must be a valid clock time', () async {
      expect(
        database.into(database.reminders).insert(
              RemindersCompanion.insert(
                title: 'Water',
                hour: 24,
                minute: 0,
                repeat: ReminderRepeat.daily,
                kind: ReminderKind.water,
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsConstraintViolation,
      );
    });

    test('goals are unique per effective day', () async {
      DailyNutritionGoalsCompanion goal() => DailyNutritionGoalsCompanion.insert(
            effectiveFromDayKey: 20260101,
            calories: const Value(2000),
            createdAt: now,
            updatedAt: now,
          );
      await database.into(database.dailyNutritionGoals).insert(goal());
      expect(database.into(database.dailyNutritionGoals).insert(goal()), throwsConstraintViolation);
    });

    test('the nutrition profile is a single row', () async {
      await database
          .into(database.userNutritionProfile)
          .insert(UserNutritionProfileCompanion.insert(updatedAt: now));
      expect(
        database
            .into(database.userNutritionProfile)
            .insert(UserNutritionProfileCompanion.insert(id: const Value(2), updatedAt: now)),
        throwsConstraintViolation,
      );
    });
  });

  group('transactions', () {
    test('a failing transaction rolls back every write', () async {
      await expectLater(
        database.transaction(() async {
          await insertEntry();
          await insertFasting(start: 1, end: 0);
        }),
        throwsConstraintViolation,
      );
      expect(await database.select(database.foodEntries).get(), isEmpty);
    });
  });
}

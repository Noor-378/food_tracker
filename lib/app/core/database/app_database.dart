import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/app_enums.dart';
import '../constants/default_categories.dart';
import 'tables/food_tables.dart';
import 'tables/planning_tables.dart';
import 'tables/tracking_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    FoodTemplates,
    FoodTemplateIngredients,
    FoodEntries,
    DailyNutritionGoals,
    WaterLogs,
    DailySteps,
    StepEntries,
    WeightLogs,
    BodyMeasurements,
    UserNutritionProfile,
    Reminders,
    AppSettings,
    MealPlans,
    MealPlanItems,
    HealthJournalEntries,
    FastingSessions,
    ShoppingLists,
    ShoppingListItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static const String fileName = 'food_tracker';

  factory AppDatabase.openDefault() => AppDatabase(
        driftDatabase(
          name: fileName,
          native: const DriftNativeOptions(databaseDirectory: getApplicationDocumentsDirectory),
        ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
          await seedDefaultCategories();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) await migrator.createTable(dailySteps);
          if (from < 3) {
            await migrator.createTable(stepEntries);
            await customStatement('CREATE INDEX IF NOT EXISTS idx_step_entries_day ON step_entries (day_key)');
          }
          if (from < 4) {
            final existing = {
              for (final row in await customSelect('PRAGMA table_info(${reminders.actualTableName})').get())
                row.read<String>('name'),
            };
            for (final column in [reminders.soundUri, reminders.soundName]) {
              if (!existing.contains(column.name)) await migrator.addColumn(reminders, column);
            }
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> seedDefaultCategories() async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await batch((batch) {
      for (var index = 0; index < DefaultCategories.all.length; index++) {
        final category = DefaultCategories.all[index];
        batch.insert(
          categories,
          CategoriesCompanion.insert(
            nameEn: category.nameEn,
            nameAr: category.nameAr,
            iconKey: Value(category.iconKey),
            colorValue: Value(category.colorValue),
            sortOrder: Value(index),
            isDefault: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    });
  }
}

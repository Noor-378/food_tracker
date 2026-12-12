import 'package:drift/drift.dart';

import '../../constants/app_enums.dart';
import 'nutrition_columns.dart';

@DataClassName('CategoryRow')
@TableIndex(name: 'idx_categories_sort_order', columns: {#sortOrder})
class Categories extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nameEn => text().withLength(min: 1, max: 100)();
  TextColumn get nameAr => text().withLength(min: 1, max: 100)();
  TextColumn get iconKey => text().nullable()();
  IntColumn get colorValue => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

@DataClassName('FoodTemplateRow')
@TableIndex(name: 'idx_food_templates_title', columns: {#title})
@TableIndex(name: 'idx_food_templates_favorite', columns: {#isFavorite})
@TableIndex(name: 'idx_food_templates_category', columns: {#categoryId})
class FoodTemplates extends Table with ReferenceNutritionColumns, TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();
  TextColumn get mealType => textEnum<MealType>().nullable()();
  RealColumn get defaultQuantity => real().nullable()();
  TextColumn get defaultUnit => textEnum<NutritionUnit>().nullable()();
  TextColumn get portionDescription => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get useCount => integer().withDefault(const Constant(0))();
  IntColumn get lastUsedAt => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('FoodTemplateIngredientRow')
@TableIndex(name: 'idx_template_ingredients_template', columns: {#templateId})
class FoodTemplateIngredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId =>
      integer().references(FoodTemplates, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  RealColumn get quantity => real().nullable()();
  TextColumn get unit => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('FoodEntryRow')
@TableIndex(name: 'idx_food_entries_day_meal', columns: {#dayKey, #mealType})
@TableIndex(name: 'idx_food_entries_category', columns: {#categoryId})
@TableIndex(name: 'idx_food_entries_template', columns: {#templateId})
@TableIndex(name: 'idx_food_entries_title', columns: {#title})
class FoodEntries extends Table
    with ReferenceNutritionColumns, ConsumedNutritionColumns, TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get templateId =>
      integer().nullable().references(FoodTemplates, #id, onDelete: KeyAction.setNull)();
  TextColumn get mealType => textEnum<MealType>().nullable()();
  IntColumn get consumedAt => integer()();
  IntColumn get dayKey => integer()();
  RealColumn get consumedQuantity =>
      real().nullable().check(consumedQuantity.isBiggerThanValue(0))();
  TextColumn get consumedUnit => textEnum<NutritionUnit>().nullable()();
  TextColumn get portionDescription => text().nullable()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('DailyNutritionGoalRow')
class DailyNutritionGoals extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get effectiveFromDayKey => integer().unique()();
  RealColumn get calories => real().nullable().check(calories.isBiggerThanValue(0))();
  RealColumn get protein => real().nullable().check(protein.isBiggerThanValue(0))();
  RealColumn get carbs => real().nullable().check(carbs.isBiggerThanValue(0))();
  RealColumn get fat => real().nullable().check(fat.isBiggerThanValue(0))();
  RealColumn get fiber => real().nullable().check(fiber.isBiggerThanValue(0))();
}

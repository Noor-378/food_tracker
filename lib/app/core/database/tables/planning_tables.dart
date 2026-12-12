import 'package:drift/drift.dart';

import '../../constants/app_enums.dart';
import 'food_tables.dart';
import 'nutrition_columns.dart';

@DataClassName('MealPlanRow')
class MealPlans extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dayKey => integer().unique()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('MealPlanItemRow')
@TableIndex(name: 'idx_meal_plan_items_plan', columns: {#planId})
@TableIndex(name: 'idx_meal_plan_items_template', columns: {#templateId})
class MealPlanItems extends Table
    with ReferenceNutritionColumns, ConsumedNutritionColumns, TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get planId => integer().references(MealPlans, #id, onDelete: KeyAction.cascade)();
  IntColumn get templateId =>
      integer().nullable().references(FoodTemplates, #id, onDelete: KeyAction.setNull)();
  TextColumn get mealType => textEnum<MealType>()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  RealColumn get plannedQuantity =>
      real().nullable().check(plannedQuantity.isBiggerThanValue(0))();
  TextColumn get plannedUnit => textEnum<NutritionUnit>().nullable()();
  TextColumn get status =>
      textEnum<MealPlanItemStatus>().withDefault(Constant(MealPlanItemStatus.planned.name))();
  IntColumn get consumedEntryId => integer()
      .nullable()
      .unique()
      .references(FoodEntries, #id, onDelete: KeyAction.setNull)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('ShoppingListRow')
class ShoppingLists extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get sourceStartDayKey => integer().nullable()();
  IntColumn get sourceEndDayKey => integer().nullable()();
}

@DataClassName('ShoppingListItemRow')
@TableIndex(name: 'idx_shopping_items_list_purchased', columns: {#listId, #purchased})
class ShoppingListItems extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId =>
      integer().references(ShoppingLists, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  RealColumn get quantity => real().nullable().check(quantity.isBiggerThanValue(0))();
  TextColumn get unit => text().nullable()();
  TextColumn get categoryLabel => text().nullable()();
  BoolColumn get purchased => boolean().withDefault(const Constant(false))();
  IntColumn get sourceTemplateId =>
      integer().nullable().references(FoodTemplates, #id, onDelete: KeyAction.setNull)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

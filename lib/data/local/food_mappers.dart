import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../models/food_category.dart';
import '../models/food_entry.dart';
import '../models/food_template.dart';
import '../models/nutrients.dart';
import '../models/nutrition_reference.dart';

int toEpochMillis(DateTime value) => value.toUtc().millisecondsSinceEpoch;

DateTime fromEpochMillis(int value) =>
    DateTime.fromMillisecondsSinceEpoch(value, isUtc: true).toLocal();

DateTime? fromNullableEpochMillis(int? value) => value == null ? null : fromEpochMillis(value);

String escapeLikePattern(String input) =>
    input.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

FoodCategory categoryFromRow(CategoryRow row) => FoodCategory(
      id: row.id,
      nameEn: row.nameEn,
      nameAr: row.nameAr,
      iconKey: row.iconKey,
      colorValue: row.colorValue,
      sortOrder: row.sortOrder,
      isDefault: row.isDefault,
    );

FoodEntry entryFromRow(FoodEntryRow row) => FoodEntry(
      id: row.id,
      title: row.title,
      description: row.description,
      imagePath: row.imagePath,
      categoryId: row.categoryId,
      templateId: row.templateId,
      mealType: row.mealType,
      consumedAt: fromEpochMillis(row.consumedAt),
      dayKey: row.dayKey,
      reference: NutritionReference(
        amount: row.referenceAmount,
        unit: row.referenceUnit,
        servingSize: row.servingSizeGrams,
      ),
      perReference: Nutrients(
        calories: row.calories,
        protein: row.protein,
        carbs: row.carbs,
        fat: row.fat,
        fiber: row.fiber,
        sugar: row.sugar,
        sodium: row.sodium,
        cholesterol: row.cholesterol,
      ),
      consumedQuantity: row.consumedQuantity,
      consumedUnit: row.consumedUnit,
      portionDescription: row.portionDescription,
      totals: Nutrients(
        calories: row.caloriesTotal,
        protein: row.proteinTotal,
        carbs: row.carbsTotal,
        fat: row.fatTotal,
        fiber: row.fiberTotal,
        sugar: row.sugarTotal,
        sodium: row.sodiumTotal,
        cholesterol: row.cholesterolTotal,
      ),
      notes: row.notes,
      createdAt: fromEpochMillis(row.createdAt),
      updatedAt: fromEpochMillis(row.updatedAt),
    );

FoodEntriesCompanion entryToCompanion(FoodEntry entry, {required int nowMillis, bool keepId = false}) {
  final createdAt = entry.createdAt;
  return FoodEntriesCompanion(
    id: keepId && entry.id != null ? Value(entry.id!) : const Value.absent(),
    title: Value(entry.title.trim()),
    description: Value(_cleanText(entry.description)),
    imagePath: Value(entry.imagePath),
    categoryId: Value(entry.categoryId),
    templateId: Value(entry.templateId),
    mealType: Value(entry.mealType),
    consumedAt: Value(toEpochMillis(entry.consumedAt)),
    dayKey: Value(entry.dayKey),
    referenceAmount: Value(entry.reference.amount),
    referenceUnit: Value(entry.reference.unit),
    servingSizeGrams: Value(entry.reference.servingSize),
    calories: Value(entry.perReference.calories),
    protein: Value(entry.perReference.protein),
    carbs: Value(entry.perReference.carbs),
    fat: Value(entry.perReference.fat),
    fiber: Value(entry.perReference.fiber),
    sugar: Value(entry.perReference.sugar),
    sodium: Value(entry.perReference.sodium),
    cholesterol: Value(entry.perReference.cholesterol),
    consumedQuantity: Value(entry.consumedQuantity),
    consumedUnit: Value(entry.consumedUnit),
    portionDescription: Value(_cleanText(entry.portionDescription)),
    caloriesTotal: Value(entry.totals.calories),
    proteinTotal: Value(entry.totals.protein),
    carbsTotal: Value(entry.totals.carbs),
    fatTotal: Value(entry.totals.fat),
    fiberTotal: Value(entry.totals.fiber),
    sugarTotal: Value(entry.totals.sugar),
    sodiumTotal: Value(entry.totals.sodium),
    cholesterolTotal: Value(entry.totals.cholesterol),
    notes: Value(_cleanText(entry.notes)),
    createdAt: Value(createdAt == null ? nowMillis : toEpochMillis(createdAt)),
    updatedAt: Value(nowMillis),
  );
}

FoodTemplate templateFromRow(FoodTemplateRow row, {List<TemplateIngredient> ingredients = const []}) =>
    FoodTemplate(
      id: row.id,
      title: row.title,
      description: row.description,
      imagePath: row.imagePath,
      categoryId: row.categoryId,
      mealType: row.mealType,
      reference: NutritionReference(
        amount: row.referenceAmount,
        unit: row.referenceUnit,
        servingSize: row.servingSizeGrams,
      ),
      perReference: Nutrients(
        calories: row.calories,
        protein: row.protein,
        carbs: row.carbs,
        fat: row.fat,
        fiber: row.fiber,
        sugar: row.sugar,
        sodium: row.sodium,
        cholesterol: row.cholesterol,
      ),
      defaultQuantity: row.defaultQuantity,
      defaultUnit: row.defaultUnit,
      portionDescription: row.portionDescription,
      isFavorite: row.isFavorite,
      useCount: row.useCount,
      lastUsedAt: fromNullableEpochMillis(row.lastUsedAt),
      notes: row.notes,
      ingredients: ingredients,
    );

FoodTemplatesCompanion templateToCompanion(FoodTemplate template, {required int nowMillis}) =>
    FoodTemplatesCompanion(
      title: Value(template.title.trim()),
      description: Value(_cleanText(template.description)),
      imagePath: Value(template.imagePath),
      categoryId: Value(template.categoryId),
      mealType: Value(template.mealType),
      referenceAmount: Value(template.reference.amount),
      referenceUnit: Value(template.reference.unit),
      servingSizeGrams: Value(template.reference.servingSize),
      calories: Value(template.perReference.calories),
      protein: Value(template.perReference.protein),
      carbs: Value(template.perReference.carbs),
      fat: Value(template.perReference.fat),
      fiber: Value(template.perReference.fiber),
      sugar: Value(template.perReference.sugar),
      sodium: Value(template.perReference.sodium),
      cholesterol: Value(template.perReference.cholesterol),
      defaultQuantity: Value(template.defaultQuantity),
      defaultUnit: Value(template.defaultUnit),
      portionDescription: Value(_cleanText(template.portionDescription)),
      isFavorite: Value(template.isFavorite),
      notes: Value(_cleanText(template.notes)),
      updatedAt: Value(nowMillis),
    );

FoodTemplate templateFromEntry(FoodEntry entry, {bool isFavorite = false}) => FoodTemplate(
      title: entry.title,
      description: entry.description,
      imagePath: entry.imagePath,
      categoryId: entry.categoryId,
      mealType: entry.mealType,
      reference: entry.reference,
      perReference: entry.perReference,
      defaultQuantity: entry.consumedQuantity,
      defaultUnit: entry.consumedUnit,
      portionDescription: entry.portionDescription,
      isFavorite: isFavorite,
      notes: entry.notes,
    );

String? _cleanText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

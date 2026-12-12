import '../../app/core/constants/app_enums.dart';
import 'nutrients.dart';
import 'nutrition_reference.dart';

class TemplateIngredient {
  const TemplateIngredient({this.id, required this.name, this.quantity, this.unit});

  final int? id;
  final String name;
  final double? quantity;
  final String? unit;

  @override
  bool operator ==(Object other) =>
      other is TemplateIngredient &&
      other.name == name &&
      other.quantity == quantity &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(name, quantity, unit);
}

class FoodTemplate {
  const FoodTemplate({
    this.id,
    required this.title,
    this.description,
    this.imagePath,
    this.categoryId,
    this.mealType,
    this.reference = NutritionReference.wholePortion,
    this.perReference = Nutrients.empty,
    this.defaultQuantity,
    this.defaultUnit,
    this.portionDescription,
    this.isFavorite = false,
    this.useCount = 0,
    this.lastUsedAt,
    this.notes,
    this.ingredients = const [],
  });

  final int? id;
  final String title;
  final String? description;
  final String? imagePath;
  final int? categoryId;
  final MealType? mealType;
  final NutritionReference reference;
  final Nutrients perReference;
  final double? defaultQuantity;
  final NutritionUnit? defaultUnit;
  final String? portionDescription;
  final bool isFavorite;
  final int useCount;
  final DateTime? lastUsedAt;
  final String? notes;
  final List<TemplateIngredient> ingredients;

  FoodTemplate copyWith({
    int? id,
    bool? isFavorite,
    List<TemplateIngredient>? ingredients,
  }) =>
      FoodTemplate(
        id: id ?? this.id,
        title: title,
        description: description,
        imagePath: imagePath,
        categoryId: categoryId,
        mealType: mealType,
        reference: reference,
        perReference: perReference,
        defaultQuantity: defaultQuantity,
        defaultUnit: defaultUnit,
        portionDescription: portionDescription,
        isFavorite: isFavorite ?? this.isFavorite,
        useCount: useCount,
        lastUsedAt: lastUsedAt,
        notes: notes,
        ingredients: ingredients ?? this.ingredients,
      );
}

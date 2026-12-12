import '../../app/core/constants/app_enums.dart';
import 'food_template.dart';

class ShoppingList {
  const ShoppingList({
    this.id,
    required this.name,
    this.startDayKey,
    this.endDayKey,
    this.itemCount = 0,
    this.purchasedCount = 0,
  });

  static const int maxNameLength = 100;

  final int? id;
  final String name;
  final int? startDayKey;
  final int? endDayKey;
  final int itemCount;
  final int purchasedCount;

  bool get isFromPlan => startDayKey != null && endDayKey != null;

  bool get isComplete => itemCount > 0 && purchasedCount == itemCount;

  int get remainingCount => itemCount - purchasedCount;
}

class ShoppingItem {
  const ShoppingItem({
    this.id,
    required this.listId,
    required this.name,
    this.quantity,
    this.unit,
    this.categoryLabel,
    this.purchased = false,
    this.sourceTemplateId,
    this.sortOrder = 0,
  });

  static const int maxNameLength = 200;

  final int? id;
  final int listId;
  final String name;
  final double? quantity;
  final String? unit;
  final String? categoryLabel;
  final bool purchased;
  final int? sourceTemplateId;
  final int sortOrder;

  ShoppingItem copyWith({bool? purchased, int? listId, int? sortOrder}) => ShoppingItem(
        id: id,
        listId: listId ?? this.listId,
        name: name,
        quantity: quantity,
        unit: unit,
        categoryLabel: categoryLabel,
        purchased: purchased ?? this.purchased,
        sourceTemplateId: sourceTemplateId,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  bool get isValid =>
      name.trim().isNotEmpty && name.trim().length <= maxNameLength && (quantity == null || quantity! > 0);
}

class ShoppingListSnapshot {
  const ShoppingListSnapshot({required this.list, required this.items});

  final ShoppingList list;
  final List<ShoppingItem> items;
}

class PlannedFoodSource {
  const PlannedFoodSource({
    required this.title,
    this.templateId,
    this.categoryLabel,
    this.plannedQuantity,
    this.plannedUnit,
    this.defaultQuantity,
    this.defaultUnit,
    this.ingredients = const [],
  });

  final String title;
  final int? templateId;
  final String? categoryLabel;
  final double? plannedQuantity;
  final NutritionUnit? plannedUnit;
  final double? defaultQuantity;
  final NutritionUnit? defaultUnit;
  final List<TemplateIngredient> ingredients;

  double get scale {
    final planned = plannedQuantity;
    final base = defaultQuantity;
    if (planned == null || base == null || base <= 0 || plannedUnit == null || plannedUnit != defaultUnit) return 1;
    return planned / base;
  }
}

class ShoppingDraft {
  const ShoppingDraft({required this.items, required this.skippedTitles, required this.sourceCount});

  final List<ShoppingItem> items;
  final List<String> skippedTitles;
  final int sourceCount;

  bool get isEmpty => items.isEmpty;
}

abstract final class ShoppingGenerator {
  static String _normalize(String? value) => (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static double _round(double value) => (value * 100).roundToDouble() / 100;

  static ShoppingDraft build(List<PlannedFoodSource> sources, {int listId = 0}) {
    final merged = <String, ShoppingItem>{};
    final skipped = <String>[];
    final skippedKeys = <String>{};
    for (final source in sources) {
      final ingredients = source.ingredients.where((ingredient) => ingredient.name.trim().isNotEmpty).toList();
      if (source.templateId == null || ingredients.isEmpty) {
        if (skippedKeys.add(_normalize(source.title))) skipped.add(source.title.trim());
        continue;
      }
      final scale = source.scale;
      for (final ingredient in ingredients) {
        final rawQuantity = ingredient.quantity;
        final quantity = rawQuantity == null || rawQuantity <= 0 ? null : rawQuantity * scale;
        final unit = ingredient.unit?.trim();
        final cleanUnit = unit == null || unit.isEmpty ? null : unit;
        final key = '${_normalize(ingredient.name)}|${_normalize(cleanUnit)}|${quantity == null ? 'n' : 'q'}';
        final existing = merged[key];
        if (existing == null) {
          merged[key] = ShoppingItem(
            listId: listId,
            name: ingredient.name.trim(),
            quantity: quantity == null ? null : _round(quantity),
            unit: cleanUnit,
            categoryLabel: source.categoryLabel,
            sourceTemplateId: source.templateId,
          );
        } else if (quantity != null) {
          merged[key] = ShoppingItem(
            listId: listId,
            name: existing.name,
            quantity: _round(existing.quantity! + quantity),
            unit: existing.unit,
            categoryLabel: existing.categoryLabel,
            sourceTemplateId: existing.sourceTemplateId,
          );
        }
      }
    }
    final items = merged.values.toList()
      ..sort((a, b) {
        final categoryA = a.categoryLabel;
        final categoryB = b.categoryLabel;
        if (categoryA != categoryB) {
          if (categoryA == null) return 1;
          if (categoryB == null) return -1;
          final byCategory = _normalize(categoryA).compareTo(_normalize(categoryB));
          if (byCategory != 0) return byCategory;
        }
        return _normalize(a.name).compareTo(_normalize(b.name));
      });
    return ShoppingDraft(
      items: [for (var index = 0; index < items.length; index++) items[index].copyWith(sortOrder: index)],
      skippedTitles: skipped,
      sourceCount: sources.length,
    );
  }
}

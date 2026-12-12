import 'package:drift/drift.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/food_template.dart';
import '../models/shopping.dart';

class ShoppingGenerationResult {
  const ShoppingGenerationResult({this.listId, required this.itemCount, required this.skippedTitles});

  final int? listId;
  final int itemCount;
  final List<String> skippedTitles;

  bool get created => listId != null;
}

class ShoppingRepository {
  ShoppingRepository(this._database, this._notifier, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  String _cleanName(String value, int maxLength) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > maxLength) throw ArgumentError.value(value, 'name', 'Invalid name');
    return trimmed;
  }

  String? _cleanOptional(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  ShoppingItem _itemFromRow(ShoppingListItemRow row) => ShoppingItem(
        id: row.id,
        listId: row.listId,
        name: row.name,
        quantity: row.quantity,
        unit: row.unit,
        categoryLabel: row.categoryLabel,
        purchased: row.purchased,
        sourceTemplateId: row.sourceTemplateId,
        sortOrder: row.sortOrder,
      );

  ShoppingListItemsCompanion _itemCompanion(ShoppingItem item, int now) {
    if (!item.isValid) throw ArgumentError('Invalid shopping item');
    return ShoppingListItemsCompanion(
      listId: Value(item.listId),
      name: Value(_cleanName(item.name, ShoppingItem.maxNameLength)),
      quantity: Value(item.quantity),
      unit: Value(_cleanOptional(item.unit)),
      categoryLabel: Value(_cleanOptional(item.categoryLabel)),
      purchased: Value(item.purchased),
      sourceTemplateId: Value(item.sourceTemplateId),
      sortOrder: Value(item.sortOrder),
      updatedAt: Value(now),
    );
  }

  Future<List<ShoppingList>> lists() async {
    final rows = await _database.customSelect(
      'SELECT l.id AS id, l.name AS name, l.source_start_day_key AS start_day, l.source_end_day_key AS end_day, '
      'COUNT(i.id) AS item_count, COALESCE(SUM(CASE WHEN i.purchased = 1 THEN 1 ELSE 0 END), 0) AS purchased_count '
      'FROM shopping_lists l LEFT JOIN shopping_list_items i ON i.list_id = l.id '
      'GROUP BY l.id ORDER BY l.created_at DESC, l.id DESC',
      readsFrom: {_database.shoppingLists, _database.shoppingListItems},
    ).get();
    return [
      for (final row in rows)
        ShoppingList(
          id: row.read<int>('id'),
          name: row.read<String>('name'),
          startDayKey: row.readNullable<int>('start_day'),
          endDayKey: row.readNullable<int>('end_day'),
          itemCount: row.read<int>('item_count'),
          purchasedCount: row.read<int>('purchased_count'),
        ),
    ];
  }

  Future<ShoppingList?> getList(int id) async {
    final row = await (_database.select(_database.shoppingLists)..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final items = await this.items(id);
    return ShoppingList(
      id: row.id,
      name: row.name,
      startDayKey: row.sourceStartDayKey,
      endDayKey: row.sourceEndDayKey,
      itemCount: items.length,
      purchasedCount: items.where((item) => item.purchased).length,
    );
  }

  Future<int> _insertList(String name, int? startDayKey, int? endDayKey, int now, {int? id}) {
    return _database.into(_database.shoppingLists).insert(
          ShoppingListsCompanion.insert(
            id: Value.absentIfNull(id),
            name: _cleanName(name, ShoppingList.maxNameLength),
            sourceStartDayKey: Value(startDayKey),
            sourceEndDayKey: Value(endDayKey),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<int> createList(String name) async {
    final id = await _insertList(name, null, null, _now);
    _notifier.notify(DataChange.shopping);
    return id;
  }

  Future<void> renameList(int id, String name) async {
    final updated = await (_database.update(_database.shoppingLists)..where((table) => table.id.equals(id))).write(
      ShoppingListsCompanion(name: Value(_cleanName(name, ShoppingList.maxNameLength)), updatedAt: Value(_now)),
    );
    if (updated == 0) throw StateError('Shopping list $id no longer exists');
    _notifier.notify(DataChange.shopping);
  }

  Future<ShoppingListSnapshot?> deleteList(int id) async {
    final snapshot = await _database.transaction(() async {
      final list = await getList(id);
      if (list == null) return null;
      final listItems = await items(id);
      await (_database.delete(_database.shoppingLists)..where((table) => table.id.equals(id))).go();
      return ShoppingListSnapshot(list: list, items: listItems);
    });
    if (snapshot != null) _notifier.notify(DataChange.shopping);
    return snapshot;
  }

  Future<void> restoreList(ShoppingListSnapshot snapshot) async {
    final list = snapshot.list;
    await _database.transaction(() async {
      final now = _now;
      final id = await _insertList(list.name, list.startDayKey, list.endDayKey, now, id: list.id);
      for (final item in snapshot.items) {
        await _database.into(_database.shoppingListItems).insert(
              _itemCompanion(item.copyWith(listId: id), now).copyWith(id: Value.absentIfNull(item.id), createdAt: Value(now)),
            );
      }
    });
    _notifier.notify(DataChange.shopping);
  }

  Future<List<ShoppingItem>> items(int listId) async {
    final rows = await (_database.select(_database.shoppingListItems)
          ..where((table) => table.listId.equals(listId))
          ..orderBy([
            (table) => OrderingTerm.asc(table.purchased),
            (table) => OrderingTerm.asc(table.sortOrder),
            (table) => OrderingTerm.asc(table.id),
          ]))
        .get();
    return rows.map(_itemFromRow).toList(growable: false);
  }

  Future<int> _nextSortOrder(int listId) async {
    final maxOrder = _database.shoppingListItems.sortOrder.max();
    final row = await (_database.selectOnly(_database.shoppingListItems)
          ..addColumns([maxOrder])
          ..where(_database.shoppingListItems.listId.equals(listId)))
        .getSingle();
    final value = row.read(maxOrder);
    return value == null ? 0 : value + 1;
  }

  Future<int> addItem(ShoppingItem item) async {
    final id = await _database.transaction(() async {
      final now = _now;
      final sortOrder = await _nextSortOrder(item.listId);
      return _database.into(_database.shoppingListItems).insert(
            _itemCompanion(item.copyWith(sortOrder: sortOrder), now).copyWith(createdAt: Value(now)),
          );
    });
    _notifier.notify(DataChange.shopping);
    return id;
  }

  Future<void> updateItem(ShoppingItem item) async {
    final id = item.id;
    if (id == null) throw ArgumentError('Shopping item id is required for update');
    final companion = _itemCompanion(item, _now);
    final updated = await (_database.update(_database.shoppingListItems)..where((table) => table.id.equals(id)))
        .write(companion.copyWith(listId: const Value.absent(), sortOrder: const Value.absent()));
    if (updated == 0) throw StateError('Shopping item $id no longer exists');
    _notifier.notify(DataChange.shopping);
  }

  Future<void> setPurchased(int id, bool purchased) async {
    await (_database.update(_database.shoppingListItems)..where((table) => table.id.equals(id)))
        .write(ShoppingListItemsCompanion(purchased: Value(purchased), updatedAt: Value(_now)));
    _notifier.notify(DataChange.shopping);
  }

  Future<void> setAllPurchased(int listId, bool purchased) async {
    await (_database.update(_database.shoppingListItems)..where((table) => table.listId.equals(listId)))
        .write(ShoppingListItemsCompanion(purchased: Value(purchased), updatedAt: Value(_now)));
    _notifier.notify(DataChange.shopping);
  }

  Future<ShoppingItem?> deleteItem(int id) async {
    final deleted = await _database.transaction(() async {
      final row = await (_database.select(_database.shoppingListItems)..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return null;
      await (_database.delete(_database.shoppingListItems)..where((table) => table.id.equals(id))).go();
      return _itemFromRow(row);
    });
    if (deleted != null) _notifier.notify(DataChange.shopping);
    return deleted;
  }

  Future<List<ShoppingItem>> clearPurchased(int listId) async {
    final removed = await _database.transaction(() async {
      final rows = await (_database.select(_database.shoppingListItems)
            ..where((table) => table.listId.equals(listId) & table.purchased.equals(true)))
          .get();
      await (_database.delete(_database.shoppingListItems)
            ..where((table) => table.listId.equals(listId) & table.purchased.equals(true)))
          .go();
      return rows.map(_itemFromRow).toList(growable: false);
    });
    if (removed.isNotEmpty) _notifier.notify(DataChange.shopping);
    return removed;
  }

  Future<void> restoreItems(List<ShoppingItem> items) async {
    if (items.isEmpty) return;
    await _database.transaction(() async {
      final now = _now;
      for (final item in items) {
        await _database.into(_database.shoppingListItems).insert(
              _itemCompanion(item, now).copyWith(id: Value.absentIfNull(item.id), createdAt: Value(now)),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    _notifier.notify(DataChange.shopping);
  }

  Future<List<PlannedFoodSource>> plannedSources(int startDayKey, int endDayKey, {bool arabicLabels = false}) async {
    final items = _database.mealPlanItems;
    final plans = _database.mealPlans;
    final rows = await (_database.select(items).join([innerJoin(plans, plans.id.equalsExp(items.planId))])
          ..where(plans.dayKey.isBetweenValues(startDayKey, endDayKey) & items.status.equalsValue(MealPlanItemStatus.planned))
          ..orderBy([OrderingTerm.asc(plans.dayKey), OrderingTerm.asc(items.sortOrder), OrderingTerm.asc(items.id)]))
        .get();
    final planItems = rows.map((row) => row.readTable(items)).toList();
    final templateIds = {for (final item in planItems) ?item.templateId};
    final templates = <int, FoodTemplateRow>{};
    final ingredients = <int, List<TemplateIngredient>>{};
    final categoryNames = <int, String>{};
    if (templateIds.isNotEmpty) {
      final templateRows = await (_database.select(_database.foodTemplates)
            ..where((table) => table.id.isIn(templateIds)))
          .get();
      for (final row in templateRows) {
        templates[row.id] = row;
      }
      final ingredientRows = await (_database.select(_database.foodTemplateIngredients)
            ..where((table) => table.templateId.isIn(templateIds))
            ..orderBy([(table) => OrderingTerm.asc(table.sortOrder), (table) => OrderingTerm.asc(table.id)]))
          .get();
      for (final row in ingredientRows) {
        ingredients.putIfAbsent(row.templateId, () => []).add(
              TemplateIngredient(id: row.id, name: row.name, quantity: row.quantity, unit: row.unit),
            );
      }
      final categoryIds = {for (final row in templateRows) ?row.categoryId};
      if (categoryIds.isNotEmpty) {
        final categoryRows = await (_database.select(_database.categories)
              ..where((table) => table.id.isIn(categoryIds)))
            .get();
        for (final row in categoryRows) {
          categoryNames[row.id] = arabicLabels ? row.nameAr : row.nameEn;
        }
      }
    }
    return [
      for (final item in planItems)
        () {
          final template = item.templateId == null ? null : templates[item.templateId];
          return PlannedFoodSource(
            title: item.title,
            templateId: template?.id,
            categoryLabel: template?.categoryId == null ? null : categoryNames[template!.categoryId],
            plannedQuantity: item.plannedQuantity,
            plannedUnit: item.plannedUnit,
            defaultQuantity: template?.defaultQuantity,
            defaultUnit: template?.defaultUnit ?? template?.referenceUnit,
            ingredients: template == null ? const [] : ingredients[template.id] ?? const [],
          );
        }(),
    ];
  }

  Future<ShoppingGenerationResult> generateFromPlan({
    required String name,
    required int startDayKey,
    required int endDayKey,
    bool arabicLabels = false,
  }) async {
    if (endDayKey < startDayKey) throw ArgumentError('End day is before start day');
    final cleanName = _cleanName(name, ShoppingList.maxNameLength);
    final result = await _database.transaction(() async {
      final sources = await plannedSources(startDayKey, endDayKey, arabicLabels: arabicLabels);
      final draft = ShoppingGenerator.build(sources);
      if (draft.isEmpty) {
        return ShoppingGenerationResult(itemCount: 0, skippedTitles: draft.skippedTitles);
      }
      final now = _now;
      final listId = await _insertList(cleanName, startDayKey, endDayKey, now);
      for (final item in draft.items) {
        await _database.into(_database.shoppingListItems).insert(
              _itemCompanion(item.copyWith(listId: listId), now).copyWith(createdAt: Value(now)),
            );
      }
      return ShoppingGenerationResult(listId: listId, itemCount: draft.items.length, skippedTitles: draft.skippedTitles);
    });
    if (result.created) _notifier.notify(DataChange.shopping);
    return result;
  }
}

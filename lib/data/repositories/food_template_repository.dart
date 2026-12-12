import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/food_entry.dart';
import '../models/food_template.dart';

class FoodTemplateRepository {
  FoodTemplateRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  Future<List<FoodTemplate>> getTemplates({
    String query = '',
    bool favoritesOnly = false,
    int limit = 100,
    int offset = 0,
  }) async {
    final trimmed = query.trim();
    final select = _database.select(_database.foodTemplates)
      ..orderBy([
        (table) => OrderingTerm.desc(table.isFavorite),
        (table) => OrderingTerm.desc(table.useCount),
        (table) => OrderingTerm.asc(table.title),
      ])
      ..limit(limit, offset: offset);
    if (favoritesOnly) select.where((table) => table.isFavorite.equals(true));
    if (trimmed.isNotEmpty) {
      select.where((table) => table.title.like('%${escapeLikePattern(trimmed)}%', escapeChar: r'\'));
    }
    final rows = await select.get();
    return rows.map((row) => templateFromRow(row)).toList(growable: false);
  }

  Future<FoodTemplate?> getById(int id) async {
    final row = await (_database.select(_database.foodTemplates)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final ingredientRows = await (_database.select(_database.foodTemplateIngredients)
          ..where((table) => table.templateId.equals(id))
          ..orderBy([(table) => OrderingTerm.asc(table.sortOrder)]))
        .get();
    return templateFromRow(
      row,
      ingredients: ingredientRows
          .map((ingredient) => TemplateIngredient(
                id: ingredient.id,
                name: ingredient.name,
                quantity: ingredient.quantity,
                unit: ingredient.unit,
              ))
          .toList(growable: false),
    );
  }

  Future<int> save(FoodTemplate template) async {
    final now = _now;
    final id = await _database.transaction(() async {
      final companion = templateToCompanion(template, nowMillis: now);
      final existingId = template.id;
      final int templateId;
      if (existingId == null) {
        templateId = await _database
            .into(_database.foodTemplates)
            .insert(companion.copyWith(createdAt: Value(now)));
      } else {
        final updated = await (_database.update(_database.foodTemplates)
              ..where((table) => table.id.equals(existingId)))
            .write(companion);
        if (updated == 0) throw StateError('Template $existingId no longer exists');
        templateId = existingId;
        await (_database.delete(_database.foodTemplateIngredients)
              ..where((table) => table.templateId.equals(templateId)))
            .go();
      }
      await _insertIngredients(templateId, template.ingredients);
      return templateId;
    });
    _notifier.notify(DataChange.templates);
    return id;
  }

  Future<void> _insertIngredients(int templateId, List<TemplateIngredient> ingredients) async {
    if (ingredients.isEmpty) return;
    await _database.batch((batch) {
      for (var index = 0; index < ingredients.length; index++) {
        final ingredient = ingredients[index];
        batch.insert(
          _database.foodTemplateIngredients,
          FoodTemplateIngredientsCompanion.insert(
            templateId: templateId,
            name: ingredient.name.trim(),
            quantity: Value(ingredient.quantity),
            unit: Value(ingredient.unit),
            sortOrder: Value(index),
          ),
        );
      }
    });
  }

  Future<void> delete(int id) async {
    await (_database.delete(_database.foodTemplates)..where((table) => table.id.equals(id))).go();
    _notifier.notify(DataChange.templates);
  }

  Future<void> setFavorite(int id, bool isFavorite) async {
    await (_database.update(_database.foodTemplates)..where((table) => table.id.equals(id))).write(
      FoodTemplatesCompanion(isFavorite: Value(isFavorite), updatedAt: Value(_now)),
    );
    _notifier.notify(DataChange.templates);
  }

  Future<int> toggleEntryFavorite(FoodEntry entry) async {
    final entryId = entry.id;
    if (entryId == null) throw ArgumentError('Entry must be saved before marking it favorite');
    final templateId = await _database.transaction(() async {
      final linkedId = entry.templateId;
      if (linkedId != null) {
        final linked = await (_database.select(_database.foodTemplates)
              ..where((table) => table.id.equals(linkedId)))
            .getSingleOrNull();
        if (linked != null) {
          await (_database.update(_database.foodTemplates)
                ..where((table) => table.id.equals(linkedId)))
              .write(FoodTemplatesCompanion(
            isFavorite: Value(!linked.isFavorite),
            updatedAt: Value(_now),
          ));
          return linkedId;
        }
      }
      final now = _now;
      final newId = await _database.into(_database.foodTemplates).insert(
            templateToCompanion(templateFromEntry(entry, isFavorite: true), nowMillis: now)
                .copyWith(createdAt: Value(now), useCount: const Value(1), lastUsedAt: Value(now)),
          );
      await (_database.update(_database.foodEntries)..where((table) => table.id.equals(entryId)))
          .write(FoodEntriesCompanion(templateId: Value(newId)));
      return newId;
    });
    _notifier.notify(DataChange.templates);
    _notifier.notify(DataChange.entries);
    return templateId;
  }
}

import 'package:drift/drift.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../models/nutrients.dart';
import '../models/nutrition_summary.dart';
import '../models/statistics.dart';

class StatisticsRepository {
  StatisticsRepository(this._database);

  final AppDatabase _database;

  static const Map<NutrientKey, String> _columns = {
    NutrientKey.calories: 'calories_total',
    NutrientKey.protein: 'protein_total',
    NutrientKey.carbs: 'carbs_total',
    NutrientKey.fat: 'fat_total',
    NutrientKey.fiber: 'fiber_total',
  };

  static final String _aggregates = [
    for (final entry in _columns.entries)
      'COALESCE(SUM(${entry.value}), 0) AS ${entry.key.name}_sum, COUNT(${entry.value}) AS ${entry.key.name}_known',
  ].join(', ');

  static NutrientTotal _total(QueryRow row, NutrientKey key, int entryCount) => NutrientTotal(
        sum: (row.read<double>('${key.name}_sum') * 100).roundToDouble() / 100,
        knownCount: row.read<int>('${key.name}_known'),
        entryCount: entryCount,
      );

  Future<List<DayNutrition>> dailyNutrition(int startDayKey, int endDayKey) async {
    final rows = await _database.customSelect(
      'SELECT day_key, COUNT(*) AS entry_count, $_aggregates '
      'FROM food_entries WHERE day_key BETWEEN ? AND ? GROUP BY day_key ORDER BY day_key',
      variables: [Variable.withInt(startDayKey), Variable.withInt(endDayKey)],
      readsFrom: {_database.foodEntries},
    ).get();
    return [
      for (final row in rows)
        () {
          final count = row.read<int>('entry_count');
          return DayNutrition(
            dayKey: row.read<int>('day_key'),
            entryCount: count,
            totals: {for (final key in _columns.keys) key: _total(row, key, count)},
          );
        }(),
    ];
  }

  Future<MealBreakdownSummary> mealBreakdown(int startDayKey, int endDayKey) async {
    final rows = await _database.customSelect(
      'SELECT meal_type, COUNT(*) AS entry_count, COALESCE(SUM(calories_total), 0) AS calories_sum, '
      'COUNT(calories_total) AS calories_known FROM food_entries WHERE day_key BETWEEN ? AND ? GROUP BY meal_type',
      variables: [Variable.withInt(startDayKey), Variable.withInt(endDayKey)],
      readsFrom: {_database.foodEntries},
    ).get();
    final byType = <MealType?, MealBreakdown>{};
    for (final row in rows) {
      final name = row.readNullable<String>('meal_type');
      final type = name == null ? null : MealType.values.asNameMap()[name];
      final count = row.read<int>('entry_count');
      byType[type] = MealBreakdown(mealType: type, entryCount: count, calories: _total(row, NutrientKey.calories, count));
    }
    return MealBreakdownSummary([
      for (final type in [...MealType.values, null]) ?byType[type],
    ]);
  }

  Future<List<TopFood>> topFoods(int startDayKey, int endDayKey, {int limit = 5}) async {
    final rows = await _database.customSelect(
      'SELECT MAX(title) AS title, COUNT(*) AS entry_count, COALESCE(SUM(calories_total), 0) AS calories_sum, '
      'COUNT(calories_total) AS calories_known FROM food_entries WHERE day_key BETWEEN ? AND ? '
      'GROUP BY lower(trim(title)) ORDER BY entry_count DESC, MAX(consumed_at) DESC LIMIT ?',
      variables: [Variable.withInt(startDayKey), Variable.withInt(endDayKey), Variable.withInt(limit)],
      readsFrom: {_database.foodEntries},
    ).get();
    return [
      for (final row in rows)
        TopFood(
          title: row.read<String>('title'),
          count: row.read<int>('entry_count'),
          calories: _total(row, NutrientKey.calories, row.read<int>('entry_count')),
        ),
    ];
  }

  Future<List<int>> trackedDays({required int upTo}) async {
    final rows = await _database.customSelect(
      'SELECT DISTINCT day_key FROM food_entries WHERE day_key <= ? ORDER BY day_key',
      variables: [Variable.withInt(upTo)],
      readsFrom: {_database.foodEntries},
    ).get();
    return rows.map((row) => row.read<int>('day_key')).toList(growable: false);
  }
}

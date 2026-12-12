import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/nutrition_goal.dart';

class GoalRepository {
  GoalRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  NutritionGoal _fromRow(DailyNutritionGoalRow row) => NutritionGoal(
        effectiveFromDayKey: row.effectiveFromDayKey,
        calories: row.calories,
        protein: row.protein,
        carbs: row.carbs,
        fat: row.fat,
        fiber: row.fiber,
      );

  Future<NutritionGoal?> goalFor(int dayKey) async {
    final row = await (_database.select(_database.dailyNutritionGoals)
          ..where((table) => table.effectiveFromDayKey.isSmallerOrEqualValue(dayKey))
          ..orderBy([(table) => OrderingTerm.desc(table.effectiveFromDayKey)])
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<List<NutritionGoal>> history() async {
    final rows = await (_database.select(_database.dailyNutritionGoals)
          ..orderBy([(table) => OrderingTerm.asc(table.effectiveFromDayKey)]))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<void> saveFrom(NutritionGoal goal) async {
    final now = toEpochMillis(_clock());
    await _database.into(_database.dailyNutritionGoals).insert(
          DailyNutritionGoalsCompanion.insert(
            effectiveFromDayKey: goal.effectiveFromDayKey,
            calories: Value(goal.calories),
            protein: Value(goal.protein),
            carbs: Value(goal.carbs),
            fat: Value(goal.fat),
            fiber: Value(goal.fiber),
            createdAt: now,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => DailyNutritionGoalsCompanion(
              calories: Value(goal.calories),
              protein: Value(goal.protein),
              carbs: Value(goal.carbs),
              fat: Value(goal.fat),
              fiber: Value(goal.fiber),
              updatedAt: Value(now),
            ),
            target: [_database.dailyNutritionGoals.effectiveFromDayKey],
          ),
        );
    _notifier.notify(DataChange.goals);
  }
}

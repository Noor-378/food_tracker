import 'nutrients.dart';

class NutritionGoal {
  const NutritionGoal({
    required this.effectiveFromDayKey,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
  });

  static const List<NutrientKey> trackedNutrients = [
    NutrientKey.calories,
    NutrientKey.protein,
    NutrientKey.carbs,
    NutrientKey.fat,
    NutrientKey.fiber,
  ];

  final int effectiveFromDayKey;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;

  double? operator [](NutrientKey key) => switch (key) {
        NutrientKey.calories => calories,
        NutrientKey.protein => protein,
        NutrientKey.carbs => carbs,
        NutrientKey.fat => fat,
        NutrientKey.fiber => fiber,
        _ => null,
      };

  bool get hasAnyTarget => trackedNutrients.any((key) => this[key] != null);

  @override
  bool operator ==(Object other) =>
      other is NutritionGoal &&
      other.effectiveFromDayKey == effectiveFromDayKey &&
      trackedNutrients.every((key) => this[key] == other[key]);

  @override
  int get hashCode => Object.hash(effectiveFromDayKey, calories, protein, carbs, fat, fiber);
}

abstract final class GoalTimeline {
  static NutritionGoal? goalFor(int dayKey, List<NutritionGoal> goalsSortedAscending) {
    NutritionGoal? match;
    for (final goal in goalsSortedAscending) {
      if (goal.effectiveFromDayKey > dayKey) break;
      match = goal;
    }
    return match;
  }
}

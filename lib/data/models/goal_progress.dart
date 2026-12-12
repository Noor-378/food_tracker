import '../../app/core/services/nutrition_calculator.dart';
import 'nutrients.dart';
import 'nutrition_goal.dart';
import 'nutrition_summary.dart';

enum GoalStatus { noTarget, notStarted, unknown, inProgress, reached }

class NutrientProgress {
  const NutrientProgress._({
    required this.nutrient,
    required this.status,
    required this.target,
    required this.consumed,
    required this.remaining,
    required this.percent,
    required this.isIncomplete,
  });

  factory NutrientProgress.calculate({
    required NutrientKey nutrient,
    required NutrientTotal total,
    required double? target,
  }) {
    final validTarget = target != null && target > 0 ? target : null;
    if (validTarget == null) {
      return NutrientProgress._(
        nutrient: nutrient,
        status: GoalStatus.noTarget,
        target: null,
        consumed: total.value,
        remaining: null,
        percent: null,
        isIncomplete: total.hasData && !total.isComplete,
      );
    }
    if (total.entryCount == 0) {
      return NutrientProgress._(
        nutrient: nutrient,
        status: GoalStatus.notStarted,
        target: validTarget,
        consumed: 0,
        remaining: validTarget,
        percent: 0,
        isIncomplete: false,
      );
    }
    if (!total.hasData) {
      return NutrientProgress._(
        nutrient: nutrient,
        status: GoalStatus.unknown,
        target: validTarget,
        consumed: null,
        remaining: null,
        percent: null,
        isIncomplete: true,
      );
    }
    final consumed = total.sum;
    final percent = NutritionCalculator.percentOf(consumed, validTarget)!;
    return NutrientProgress._(
      nutrient: nutrient,
      status: consumed >= validTarget ? GoalStatus.reached : GoalStatus.inProgress,
      target: validTarget,
      consumed: consumed,
      remaining: ((validTarget - consumed) * 100).roundToDouble() / 100,
      percent: percent,
      isIncomplete: !total.isComplete,
    );
  }

  final NutrientKey nutrient;
  final GoalStatus status;
  final double? target;
  final double? consumed;
  final double? remaining;
  final double? percent;
  final bool isIncomplete;

  double get progressFraction => ((percent ?? 0) / 100).clamp(0, 1).toDouble();

  bool get isOver => remaining != null && remaining! < 0;
}

class DailyGoalProgress {
  const DailyGoalProgress({required this.goal, required this.items});

  factory DailyGoalProgress.calculate(NutritionSummary summary, NutritionGoal? goal) => DailyGoalProgress(
        goal: goal,
        items: {
          for (final key in NutritionGoal.trackedNutrients)
            key: NutrientProgress.calculate(nutrient: key, total: summary[key], target: goal?[key]),
        },
      );

  final NutritionGoal? goal;
  final Map<NutrientKey, NutrientProgress> items;

  NutrientProgress operator [](NutrientKey key) => items[key]!;

  bool get hasGoal => goal?.hasAnyTarget ?? false;
}

class WaterProgress {
  const WaterProgress({required this.totalMl, required this.goalMl});

  final int totalMl;
  final int? goalMl;

  int? get remainingMl => goalMl == null ? null : goalMl! - totalMl;

  double? get percent => goalMl == null || goalMl! <= 0 ? null : totalMl / goalMl! * 100;

  double get progressFraction => ((percent ?? 0) / 100).clamp(0, 1).toDouble();

  bool get isReached => goalMl != null && totalMl >= goalMl!;
}

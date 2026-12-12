import '../../app/core/constants/app_enums.dart';

class PlanItemArgs {
  const PlanItemArgs.create({required int this.dayKey, required MealType this.mealType}) : itemId = null;

  const PlanItemArgs.edit(int this.itemId)
      : dayKey = null,
        mealType = null;

  final int? dayKey;
  final MealType? mealType;
  final int? itemId;

  bool get isEdit => itemId != null;
}

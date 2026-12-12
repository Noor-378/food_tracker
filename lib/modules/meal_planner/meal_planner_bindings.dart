import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/utils/day_key.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/food_template_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/meal_plan_repository.dart';
import 'meal_planner_controller.dart';
import 'plan_item_args.dart';
import 'plan_item_controller.dart';

class MealPlannerBinding extends Bindings {
  @override
  void dependencies() {
    final initialDay = Get.arguments;
    Get.lazyPut<MealPlannerController>(
      () => MealPlannerController(
        plans: Get.find<MealPlanRepository>(),
        goals: Get.find<GoalRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
        initialDayKey: initialDay is int ? initialDay : null,
      ),
    );
  }
}

class PlanItemBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<PlanItemController>(
      () => PlanItemController(
        args: arguments is PlanItemArgs
            ? arguments
            : PlanItemArgs.create(dayKey: DayKey.today(), mealType: MealType.breakfast),
        plans: Get.find<MealPlanRepository>(),
        templates: Get.find<FoodTemplateRepository>(),
      ),
    );
  }
}

import 'package:get/get.dart';

import '../../app/core/services/settings_service.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/achievement_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/health_repositories.dart';
import '../../data/repositories/meal_plan_repository.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/repositories/steps_repository.dart';
import '../../data/repositories/water_repository.dart';
import '../../data/repositories/weekly_report_repository.dart';
import '../../data/repositories/weight_repository.dart';
import '../body/units_controller.dart';
import '../dashboard/dashboard_controller.dart';
import '../food_diary/food_diary_controller.dart';
import '../settings/settings_controller.dart';
import '../statistics/achievements_summary_controller.dart';
import '../statistics/statistics_controller.dart';
import '../statistics/weekly_summary_controller.dart';
import '../steps/steps_bindings.dart';
import '../steps/steps_controller.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(HomeController.new);
    Get.lazyPut<SettingsController>(() => SettingsController(Get.find<SettingsService>()));
    Get.lazyPut<UnitsController>(() => UnitsController(Get.find<AppSettingsRepository>()));
    Get.lazyPut<DashboardController>(
      () => DashboardController(
        entries: Get.find<FoodEntryRepository>(),
        goals: Get.find<GoalRepository>(),
        water: Get.find<WaterRepository>(),
        settings: Get.find<AppSettingsRepository>(),
        plans: Get.find<MealPlanRepository>(),
        weight: Get.find<WeightRepository>(),
        fasting: Get.find<FastingRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
    Get.lazyPut<StatisticsController>(
      () => StatisticsController(
        statistics: Get.find<StatisticsRepository>(),
        goals: Get.find<GoalRepository>(),
        steps: Get.find<StepsRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
    Get.lazyPut<WeeklySummaryController>(
      () => WeeklySummaryController(
        reports: Get.find<WeeklyReportRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
    Get.lazyPut<AchievementsSummaryController>(
      () => AchievementsSummaryController(
        achievements: Get.find<AchievementRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
    Get.lazyPut<StepsController>(StepsBinding.createController);
    Get.lazyPut<FoodDiaryController>(
      () => FoodDiaryController(
        entries: Get.find<FoodEntryRepository>(),
        categories: Get.find<CategoryRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

import 'package:get/get.dart';

import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/goal_repository.dart';
import 'goals_controller.dart';

class GoalsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GoalsController>(
      () => GoalsController(Get.find<GoalRepository>(), Get.find<AppSettingsRepository>()),
    );
  }
}

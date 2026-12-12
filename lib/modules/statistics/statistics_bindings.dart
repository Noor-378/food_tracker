import 'package:get/get.dart';

import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/repositories/water_repository.dart';
import 'calendar_controller.dart';

class CalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CalendarController>(
      () => CalendarController(
        statistics: Get.find<StatisticsRepository>(),
        goals: Get.find<GoalRepository>(),
        water: Get.find<WaterRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

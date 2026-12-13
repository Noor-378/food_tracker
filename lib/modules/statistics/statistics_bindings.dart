import 'package:get/get.dart';

import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/achievement_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/repositories/water_repository.dart';
import '../../data/repositories/weekly_report_repository.dart';
import 'achievements_controller.dart';
import 'calendar_controller.dart';
import 'weekly_report_controller.dart';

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

class WeeklyReportBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<WeeklyReportController>(
      () => WeeklyReportController(
        reports: Get.find<WeeklyReportRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
        weekStartDayKey: arguments is int ? arguments : null,
      ),
    );
  }
}

class AchievementsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AchievementsController>(
      () => AchievementsController(
        achievements: Get.find<AchievementRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}
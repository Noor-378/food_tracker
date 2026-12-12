import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/routes/app_routes.dart';
import '../home/home_controller.dart';

abstract final class ReminderNavigation {
  static const int diaryTabIndex = 1;

  static String? routeFor(ReminderKind kind) => switch (kind) {
        ReminderKind.water => AppRoutes.water,
        ReminderKind.weight => AppRoutes.weight,
        ReminderKind.measurements => AppRoutes.measurements,
        ReminderKind.mealPrep => AppRoutes.planner,
        ReminderKind.meal || ReminderKind.custom => null,
      };

  static void open(ReminderKind kind) {
    Get.until((route) => route.settings.name == AppRoutes.home);
    if (kind == ReminderKind.meal && Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().selectTab(diaryTabIndex);
    }
    final route = routeFor(kind);
    if (route != null) Get.toNamed(route);
  }
}

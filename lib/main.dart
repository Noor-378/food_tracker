import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'app/core/services/app_initializer.dart';
import 'app/core/services/health_widget_service.dart';
import 'app/core/services/home_widget_service.dart';
import 'app/core/services/maintenance_service.dart';
import 'app/core/services/reminder_service.dart';
import 'app/core/services/steps_service.dart';
import 'app/core/services/streak_reminder_service.dart';
import 'app/core/services/water_widget_service.dart';
import 'app/food_tracker_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final initialBinding = await AppInitializer.initialize();
  runApp(FoodTrackerApp(initialBinding: initialBinding));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(Get.find<ReminderService>().start());
    unawaited(Get.find<StreakReminderService>().start());
    unawaited(Get.find<HomeWidgetService>().start());
    unawaited(Get.find<StepsService>().start());
    unawaited(Get.find<WaterWidgetService>().start());
    unawaited(Get.find<HealthWidgetService>().start());
    Timer(const Duration(seconds: 5), () {
      unawaited(Get.find<MaintenanceService>().removeOrphanedImages());
    });
  });
}

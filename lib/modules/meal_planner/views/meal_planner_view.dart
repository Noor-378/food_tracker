import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/day_key.dart';
import '../../../app/core/widgets/app_feedback.dart';
import '../meal_planner_controller.dart';
import 'widgets/day_plan.dart';
import 'widgets/week_strip.dart';

enum PlanItemAction { log, edit, revert, delete }

class MealPlannerView extends StatelessWidget {
  const MealPlannerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MealPlannerController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('planner_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('planner_today'),
            tooltip: 'diary_today'.tr,
            icon: const Icon(Icons.today_outlined),
            onPressed: controller.goToToday,
          ),
          IconButton(
            key: const ValueKey('planner_shopping'),
            tooltip: 'shopping_from_week'.tr,
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: controller.openShopping,
          ),
          IconButton(
            key: const ValueKey('planner_copy_day'),
            tooltip: 'planner_copy_day'.tr,
            icon: const Icon(Icons.copy_all_outlined),
            onPressed: () => _copyDay(context, controller),
          ),
        ],
      ),
      body: const Column(
        children: [
          WeekStrip(),
          Divider(height: 1),
          Expanded(child: DayPlan()),
        ],
      ),
    );
  }

  static Future<void> _copyDay(BuildContext context, MealPlannerController controller) async {
    if (controller.items.isEmpty) {
      AppFeedback.error('planner_copy_empty'.tr);
      return;
    }
    final source = DayKey.toDate(controller.selectedDayKey);
    final picked = await showDatePicker(
      context: context,
      initialDate: source.add(const Duration(days: 1)),
      firstDate: DateTime(source.year - 1),
      lastDate: DateTime(source.year + 2),
      helpText: 'planner_copy_to'.tr,
    );
    if (picked != null) await controller.copyDayTo(DayKey.fromDate(picked));
  }
}

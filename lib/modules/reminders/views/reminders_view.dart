import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/theme/app_spacing.dart';
import '../reminders_controller.dart';
import '../streak_reminder_controller.dart';
import 'widgets/permission_card.dart';
import 'widgets/reminder_list.dart';
import 'widgets/streak_reminder_card.dart';

class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  static IconData iconFor(ReminderKind kind) => switch (kind) {
        ReminderKind.water => Icons.water_drop_outlined,
        ReminderKind.meal => Icons.restaurant_outlined,
        ReminderKind.measurements => Icons.straighten,
        ReminderKind.weight => Icons.monitor_weight_outlined,
        ReminderKind.mealPrep => Icons.kitchen_outlined,
        ReminderKind.custom => Icons.notifications_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RemindersController>();
    Get.find<StreakReminderController>();
    return Scaffold(
      appBar: AppBar(title: Text('reminders_title'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('reminders_add'),
        onPressed: controller.openForm,
        icon: const Icon(Icons.add_alarm),
        label: Text('reminders_add'.tr),
      ),
      body: ListView(
        key: const ValueKey('reminders_list'),
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
        children: const [
          PermissionCard(),
          ReminderList(),
          SizedBox(height: AppSpacing.lg),
          Divider(height: 1),
          StreakReminderCard(),
        ],
      ),
    );
  }
}

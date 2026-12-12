import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/statistics.dart';
import '../calendar_controller.dart';
import 'statistics_view.dart';
import 'widgets/month_card.dart';
import 'widgets/selected_day_card.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key});

  static Color? statusColor(BuildContext context, DayGoalStatus status) {
    final colors = AppColors.of(context);
    return switch (status) {
      DayGoalStatus.achieved => colors.success,
      DayGoalStatus.missed => colors.warning,
      DayGoalStatus.incomplete => colors.incomplete,
      DayGoalStatus.noGoal => Theme.of(context).colorScheme.primary,
      DayGoalStatus.notTracked => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CalendarController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('calendar_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('cal_today'),
            tooltip: 'diary_today'.tr,
            icon: const Icon(Icons.today_outlined),
            onPressed: controller.goToToday,
          ),
        ],
      ),
      body: ListView(
        key: const ValueKey('cal_list'),
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          GetBuilder<CalendarController>(
            id: CalendarController.streakId,
            builder: (controller) => StreakPanel(streak: controller.streak),
          ),
          const SizedBox(height: AppSpacing.lg),
          const MonthCard(),
          const SizedBox(height: AppSpacing.lg),
          const SelectedDayCard(),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../statistics_controller.dart';
import '../statistics_view.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.streakId,
      builder: (controller) {
        if (controller.isLoading || controller.errorKey != null) return const SizedBox.shrink();
        return StreakPanel(
          streak: controller.streak,
          compact: true,
          trailing: TextButton(
            key: const ValueKey('stats_streak_calendar'),
            onPressed: controller.openCalendar,
            child: Text('calendar_title'.tr),
          ),
        );
      },
    );
  }
}
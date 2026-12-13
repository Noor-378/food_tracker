import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../steps_controller.dart';
import 'widgets/steps_history_card.dart';
import 'widgets/steps_manual_card.dart';
import 'widgets/steps_settings_card.dart';
import 'widgets/steps_today_card.dart';

class StepsView extends StatelessWidget {
  const StepsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StepsController>();
    return Scaffold(
      appBar: AppBar(title: Text('steps_title'.tr)),
      body: RefreshIndicator(
        onRefresh: controller.refreshFromDevice,
        child: ListView(
          key: const ValueKey('steps_list'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            StepsTodayCard(),
            SizedBox(height: AppSpacing.lg),
            StepsManualCard(),
            SizedBox(height: AppSpacing.lg),
            StepsHistoryCard(),
            SizedBox(height: AppSpacing.lg),
            StepsSettingsCard(),
          ],
        ),
      ),
    );
  }
}

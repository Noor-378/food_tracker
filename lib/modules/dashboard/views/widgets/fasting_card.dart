import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/health_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../dashboard_controller.dart';

class FastingCard extends StatelessWidget {
  const FastingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.fastingId,
      builder: (controller) {
        final session = controller.activeFast;
        if (session == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: SectionCard(
            key: const ValueKey('dashboard_fasting'),
            title: 'fasting_in_progress'.tr,
            trailing: TextButton(
              key: const ValueKey('dashboard_open_fasting'),
              onPressed: controller.openFasting,
              child: Text('dashboard_open'.tr),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'fasting_since'.trParams({
                    'time': AppFormatters.dateTime(session.start),
                  }),
                  key: const ValueKey('dashboard_fasting_start'),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'fasting_until'.trParams({
                    'time': AppFormatters.dateTime(session.targetEnd),
                    'target': HealthFormat.targetHours(session.targetMinutes),
                  }),
                  key: const ValueKey('dashboard_fasting_target'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

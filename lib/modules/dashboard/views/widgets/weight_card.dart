import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/body_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../dashboard_controller.dart';

class WeightCard extends StatelessWidget {
  const WeightCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.weightId,
      builder: (controller) {
        final theme = Theme.of(context);
        final summary = controller.weightSummary;
        final latest = summary.latest;
        return SectionCard(
          key: const ValueKey('dashboard_weight'),
          title: 'weight_title'.tr,
          trailing: TextButton(
            key: const ValueKey('dashboard_open_weight'),
            onPressed: controller.openWeight,
            child: Text(
              latest == null ? 'weight_add'.tr : 'dashboard_history'.tr,
            ),
          ),
          child: latest == null
              ? Text('weight_none'.tr, style: theme.textTheme.bodySmall)
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        BodyFormat.weight(
                          latest.weightKg,
                          controller.weightUnit,
                        ),
                        key: const ValueKey('dashboard_weight_latest'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (summary.changeFromPrevious != null)
                      Text(
                        BodyFormat.weightChange(
                          summary.changeFromPrevious,
                          controller.weightUnit,
                        ),
                        key: const ValueKey('dashboard_weight_change'),
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

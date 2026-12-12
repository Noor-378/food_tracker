import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/body_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../weight_controller.dart';
import 'weight_line.dart';

class WeightSummaryCard extends StatelessWidget {
  const WeightSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeightController>(
      id: WeightController.summaryId,
      builder: (controller) {
        final theme = Theme.of(context);
        final summary = controller.summary;
        final unit = controller.unit;
        final latest = summary.latest;
        final bmi = controller.bmi;
        return SectionCard(
          key: const ValueKey('weight_summary'),
          title: 'weight_current'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                latest == null ? 'weight_none'.tr : BodyFormat.weight(latest.weightKg, unit),
                key: const ValueKey('weight_latest'),
                style: theme.textTheme.headlineSmall,
              ),
              if (latest != null) Text(AppFormatters.dateTime(latest.loggedAt), style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              WeightLine(
                label: 'weight_change_previous'.tr,
                value: BodyFormat.weightChange(summary.changeFromPrevious, unit),
                valueKey: 'weight_change_previous',
              ),
              WeightLine(
                label: 'weight_change_first'.tr,
                value: BodyFormat.weightChange(summary.changeFromFirst, unit),
                valueKey: 'weight_change_first',
              ),
              WeightLine(
                label: 'weight_target'.tr,
                value: summary.targetWeightKg == null ? 'goals_not_set'.tr : BodyFormat.weight(summary.targetWeightKg, unit),
                valueKey: 'weight_target',
              ),
              if (summary.remainingToTarget != null)
                WeightLine(
                  label: 'weight_to_target'.tr,
                  value: BodyFormat.weightChange(summary.remainingToTarget, unit),
                  valueKey: 'weight_to_target',
                ),
              const Divider(height: AppSpacing.xl),
              if (bmi == null)
                Text(
                  controller.profile.heightCm == null ? 'bmi_needs_height'.tr : 'bmi_needs_weight'.tr,
                  key: const ValueKey('weight_bmi_missing'),
                  style: theme.textTheme.bodySmall,
                )
              else ...[
                WeightLine(
                  label: 'bmi_label'.tr,
                  value: '${AppFormatters.number(bmi.value)} · ${bmi.category.labelKey.tr}',
                  valueKey: 'weight_bmi',
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('bmi_disclaimer'.tr, style: theme.textTheme.labelSmall),
              ],
            ],
          ),
        );
      },
    );
  }
}

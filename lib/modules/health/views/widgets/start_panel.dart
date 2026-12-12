import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/health_format.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../fasting_controller.dart';
import '../fasting_view.dart';

class StartPanel extends StatelessWidget {
  const StartPanel({super.key, required this.controller});

  final FastingController controller;

  Future<void> _custom(BuildContext context) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => FastingTargetDialog(validate: controller.validateCustomHours),
    );
    if (value != null) controller.setCustomTarget(value);
  }

  Future<void> _startEarlier(BuildContext context) async {
    final start = await FastingView.pickStart(context, controller, controller.now);
    if (start != null) await controller.start(at: start);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('fasting_choose_target'.tr, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final hours in FastingController.presetHours)
              ChoiceChip(
                key: ValueKey('fasting_preset_$hours'),
                label: Text(HealthFormat.targetHours(hours * 60)),
                selected: controller.selectedTargetMinutes == hours * 60,
                showCheckmark: false,
                onSelected: (_) => controller.selectPreset(hours),
              ),
            ChoiceChip(
              key: const ValueKey('fasting_preset_custom'),
              label: Text(
                controller.isCustomTarget ? HealthFormat.targetHours(controller.selectedTargetMinutes) : 'fasting_custom'.tr,
              ),
              selected: controller.isCustomTarget,
              showCheckmark: false,
              onSelected: (_) => _custom(context),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          key: const ValueKey('fasting_start'),
          onPressed: controller.isBusy ? null : controller.start,
          icon: const Icon(Icons.play_arrow),
          label: Text('fasting_start'.tr),
        ),
        TextButton(
          key: const ValueKey('fasting_start_earlier'),
          onPressed: controller.isBusy ? null : () => _startEarlier(context),
          child: Text('fasting_start_earlier'.tr),
        ),
      ],
    );
  }
}

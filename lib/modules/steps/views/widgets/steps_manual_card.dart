import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/steps.dart';
import '../../steps_controller.dart';
import 'steps_manual_dialog.dart';

class StepsManualCard extends StatelessWidget {
  const StepsManualCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StepsController>(
      autoRemove: false,
      id: StepsController.manualId,
      builder: (controller) {
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final unit = 'steps_unit'.tr;
        return SectionCard(
          key: const ValueKey('steps_manual'),
          title: 'steps_manual_title'.tr,
          trailing: FilledButton.tonalIcon(
            key: const ValueKey('steps_manual_open'),
            onPressed: controller.isSavingManual ? null : () => _add(context, controller),
            icon: const Icon(Icons.add),
            label: Text('steps_manual_add'.tr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('steps_manual_hint'.tr, style: theme.textTheme.bodySmall),
              if (controller.manualEntries.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('steps_manual_empty'.tr, key: const ValueKey('steps_manual_empty'), style: theme.textTheme.bodyMedium),
                )
              else
                for (final entry in controller.manualEntries)
                  ListTile(
                    key: ValueKey('steps_manual_${entry.id}'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: Icon(Icons.edit_note, color: colors.steps),
                    title: Text('+${AppFormatters.number(entry.steps)} $unit'),
                    subtitle: Text(AppFormatters.date(DayKey.toDate(entry.dayKey))),
                    trailing: IconButton(
                      key: ValueKey('steps_manual_delete_${entry.id}'),
                      tooltip: 'action_delete'.tr,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => controller.deleteManual(entry),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _add(BuildContext context, StepsController controller) async {
    final entry = await showDialog<StepEntry>(
      context: context,
      builder: (_) => StepsManualDialog(today: DayKey.today()),
    );
    if (entry != null) await controller.addManual(dayKey: entry.dayKey, steps: entry.steps);
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../steps_controller.dart';
import 'steps_congrats_title_form.dart';
import 'steps_goal_dialog.dart';
import 'steps_notification_text_form.dart';

class StepsSettingsCard extends StatelessWidget {
  const StepsSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StepsController>(
      autoRemove: false,
      id: StepsController.settingsId,
      builder: (controller) {
        final theme = Theme.of(context);
        final settings = controller.settings;
        final busy = controller.isBusy;
        return SectionCard(
          key: const ValueKey('steps_settings'),
          title: 'steps_settings'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                key: const ValueKey('steps_enabled_switch'),
                contentPadding: EdgeInsets.zero,
                value: settings.enabled,
                onChanged: busy ? null : controller.setEnabled,
                title: Text('steps_enable'.tr),
                subtitle: Text('steps_enable_hint'.tr),
              ),
              SwitchListTile(
                key: const ValueKey('steps_notification_switch'),
                contentPadding: EdgeInsets.zero,
                value: settings.enabled && settings.notificationEnabled,
                onChanged: busy || !settings.enabled ? null : controller.setNotificationEnabled,
                title: Text('steps_notification'.tr),
                subtitle: Text('steps_notification_hint'.tr),
              ),
              ListTile(
                key: const ValueKey('steps_goal_tile'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.flag_outlined),
                title: Text('steps_goal'.tr),
                subtitle: Text('${AppFormatters.number(settings.goal)} ${'steps_unit'.tr}'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: busy ? null : () => _editGoal(context, controller),
              ),
              const Divider(),
              Text('steps_notification_text'.tr, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              StepsNotificationTextForm(
                title: settings.notificationTitle,
                body: settings.notificationBody,
                enabled: !busy,
                onSave: controller.saveNotificationText,
              ),
              const Divider(),
              Text('steps_congrats_section'.tr, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text('steps_congrats_hint'.tr, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              StepsCongratsTitleForm(
                title: settings.congratsTitle,
                enabled: !busy,
                onSave: controller.saveCongratsTitle,
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _editGoal(BuildContext context, StepsController controller) async {
    final goal = await showDialog<int>(
      context: context,
      builder: (_) => StepsGoalDialog(initial: controller.settings.goal),
    );
    if (goal != null) await controller.saveGoal(goal);
  }
}

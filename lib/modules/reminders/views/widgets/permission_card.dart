import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../reminders_controller.dart';

class PermissionCard extends StatelessWidget {
  const PermissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RemindersController>(
      id: RemindersController.permissionId,
      builder: (controller) {
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (controller.permissionGranted == false)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: SectionCard(
                  key: const ValueKey('reminders_permission'),
                  title: 'reminders_permission_title'.tr,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('reminders_permission_message'.tr, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton.icon(
                          key: const ValueKey('reminders_allow'),
                          onPressed: controller.requestPermission,
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: Text('reminders_allow'.tr),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (controller.skipped > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  'reminders_too_many'.trParams({'count': '${controller.skipped}'}),
                  key: const ValueKey('reminders_skipped'),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                ),
              ),
          ],
        );
      },
    );
  }
}

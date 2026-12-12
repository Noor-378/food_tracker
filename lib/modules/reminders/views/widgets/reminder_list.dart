import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../reminders_controller.dart';
import 'reminder_tile.dart';

class ReminderList extends StatelessWidget {
  const ReminderList({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RemindersController>(
      id: RemindersController.listId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox(height: 240, child: LoadingView());
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
        if (controller.items.isEmpty) {
          return EmptyStateView(
            key: const ValueKey('reminders_empty'),
            icon: Icons.notifications_none,
            title: 'reminders_empty_title'.tr,
            message: 'reminders_empty_message'.tr,
          );
        }
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final reminder in controller.items) ReminderTile(reminder: reminder, controller: controller),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('reminders_note'.tr, style: theme.textTheme.bodySmall),
          ],
        );
      },
    );
  }
}

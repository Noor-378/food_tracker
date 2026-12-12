import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/reminder.dart';
import '../reminders_controller.dart';

class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  static IconData iconFor(ReminderKind kind) => switch (kind) {
        ReminderKind.water => Icons.water_drop_outlined,
        ReminderKind.meal => Icons.restaurant_outlined,
        ReminderKind.measurements => Icons.straighten,
        ReminderKind.weight => Icons.monitor_weight_outlined,
        ReminderKind.mealPrep => Icons.kitchen_outlined,
        ReminderKind.custom => Icons.notifications_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RemindersController>();
    return Scaffold(
      appBar: AppBar(title: Text('reminders_title'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('reminders_add'),
        onPressed: controller.openForm,
        icon: const Icon(Icons.add_alarm),
        label: Text('reminders_add'.tr),
      ),
      body: ListView(
        key: const ValueKey('reminders_list'),
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
        children: const [
          _PermissionCard(),
          _ReminderList(),
        ],
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard();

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

class _ReminderList extends StatelessWidget {
  const _ReminderList();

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
                  for (final reminder in controller.items) _ReminderTile(reminder: reminder, controller: controller),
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

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder, required this.controller});

  final Reminder reminder;
  final RemindersController controller;

  @override
  Widget build(BuildContext context) {
    final id = reminder.id!;
    final theme = Theme.of(context);
    final active = reminder.enabled && !reminder.isExpired(controller.now);
    return ListTile(
      key: ValueKey('reminder_$id'),
      onTap: () => controller.openForm(id),
      leading: Icon(RemindersView.iconFor(reminder.kind), color: active ? theme.colorScheme.primary : null),
      title: Text(reminder.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${RemindersController.scheduleText(reminder)}\n${controller.statusText(reminder)}',
        key: ValueKey('reminder_status_$id'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            key: ValueKey('reminder_switch_$id'),
            value: reminder.enabled,
            onChanged: (value) => controller.toggle(reminder, value),
          ),
          PopupMenuButton<String>(
            key: ValueKey('reminder_menu_$id'),
            onSelected: (value) {
              if (value == 'edit') controller.openForm(id);
              if (value == 'delete') controller.delete(reminder);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', key: const ValueKey('reminder_edit'), child: Text('action_edit'.tr)),
              PopupMenuItem(value: 'delete', key: const ValueKey('reminder_delete'), child: Text('action_delete'.tr)),
            ],
          ),
        ],
      ),
    );
  }
}

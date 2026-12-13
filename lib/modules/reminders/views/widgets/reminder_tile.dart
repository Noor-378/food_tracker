import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/reminder.dart';
import '../../reminders_controller.dart';
import '../reminders_view.dart';

class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key, required this.reminder, required this.controller});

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
      title: Row(
        children: [
          Flexible(child: Text(reminder.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (reminder.sound != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Tooltip(
                message: reminder.sound!.name.isEmpty ? 'reminder_sound_custom'.tr : reminder.sound!.name,
                child: Icon(Icons.music_note, key: ValueKey('reminder_sound_icon_$id'), size: 16),
              ),
            ),
        ],
      ),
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

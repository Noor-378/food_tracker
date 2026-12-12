import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/body_format.dart';
import '../../../../data/models/body_tracking.dart';
import '../../weight_controller.dart';
import '../weight_view.dart';

class WeightTile extends StatelessWidget {
  const WeightTile({super.key, required this.log, required this.controller});

  final WeightLog log;
  final WeightController controller;

  @override
  Widget build(BuildContext context) {
    final notes = log.notes;
    return ListTile(
      key: ValueKey('weight_log_${log.id}'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.monitor_weight_outlined),
      title: Text(BodyFormat.weight(log.weightKg, controller.unit)),
      subtitle: Text(
        notes == null ? AppFormatters.dateTime(log.loggedAt) : '${AppFormatters.dateTime(log.loggedAt)} · $notes',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => WeightView.openEntry(context, controller, log: log),
      trailing: PopupMenuButton<WeightLogAction>(
        key: ValueKey('weight_log_menu_${log.id}'),
        tooltip: 'action_more'.tr,
        onSelected: (action) {
          switch (action) {
            case WeightLogAction.edit:
              WeightView.openEntry(context, controller, log: log);
            case WeightLogAction.delete:
              controller.deleteLog(log);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: WeightLogAction.edit, child: Text('action_edit'.tr)),
          PopupMenuItem(value: WeightLogAction.delete, child: Text('action_delete'.tr)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/health_format.dart';
import '../../../../app/core/widgets/confirm_dialog.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/health.dart';
import '../../fasting_controller.dart';

class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, required this.controller});

  final FastingSession session;
  final FastingController controller;

  Future<void> _delete() async {
    if (await ConfirmDialog.confirmDelete()) await controller.deleteSession(session);
  }

  @override
  Widget build(BuildContext context) {
    final end = session.end!;
    final reached = session.reachedTarget(end);
    final colors = AppColors.of(context);
    return ListTile(
      key: ValueKey('fasting_session_${session.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        reached ? Icons.check_circle_outline : Icons.timelapse,
        color: reached ? colors.success : colors.warning,
      ),
      title: Text(
        '${HealthFormat.duration(session.elapsed(end))} / ${HealthFormat.targetHours(session.targetMinutes)}',
      ),
      subtitle: Text('${AppFormatters.dateTime(session.start)} → ${AppFormatters.dateTime(end)}'),
      trailing: IconButton(
        key: ValueKey('fasting_session_delete_${session.id}'),
        tooltip: 'action_delete'.tr,
        icon: const Icon(Icons.delete_outline),
        onPressed: _delete,
      ),
    );
  }
}

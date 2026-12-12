import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/health_format.dart';
import '../../../../app/core/widgets/confirm_dialog.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/health.dart';
import '../../fasting_controller.dart';
import '../fasting_view.dart';
import 'timer_display.dart';

class RunningPanel extends StatelessWidget {
  const RunningPanel({super.key, required this.session, required this.controller});

  final FastingSession session;
  final FastingController controller;

  Future<void> _stop() async {
    final confirmed = await ConfirmDialog.show(
      title: 'fasting_stop_title'.tr,
      message: 'fasting_stop_message'.tr,
      confirmLabel: 'fasting_stop'.tr,
    );
    if (confirmed) await controller.stop();
  }

  Future<void> _discard() async {
    final confirmed = await ConfirmDialog.show(
      title: 'fasting_discard_title'.tr,
      message: 'fasting_discard_message'.tr,
      confirmLabel: 'fasting_discard'.tr,
      destructive: true,
    );
    if (confirmed) await controller.discardActive();
  }

  Future<void> _editStart(BuildContext context) async {
    final start = await FastingView.pickStart(context, controller, session.start);
    if (start != null) await controller.updateActive(start: start);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TimerDisplay(),
        const SizedBox(height: AppSpacing.md),
        ListTile(
          key: const ValueKey('fasting_edit_start'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule),
          title: Text('fasting_started_at'.tr, style: theme.textTheme.bodySmall),
          subtitle: Text(AppFormatters.dateTime(session.start), key: const ValueKey('fasting_start_value')),
          trailing: const Icon(Icons.edit_outlined),
          onTap: controller.isBusy ? null : () => _editStart(context),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.flag_outlined),
          title: Text('fasting_target_end'.tr, style: theme.textTheme.bodySmall),
          subtitle: Text(
            '${AppFormatters.dateTime(session.targetEnd)} · ${HealthFormat.targetHours(session.targetMinutes)}',
            key: const ValueKey('fasting_target_value'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          key: const ValueKey('fasting_stop'),
          onPressed: controller.isBusy ? null : _stop,
          icon: const Icon(Icons.stop),
          label: Text('fasting_stop'.tr),
        ),
        TextButton(
          key: const ValueKey('fasting_discard'),
          onPressed: controller.isBusy ? null : _discard,
          child: Text('fasting_discard'.tr),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/health_format.dart';
import '../../../app/core/widgets/confirm_dialog.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/core/widgets/trend_charts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/health.dart';
import '../../body/views/body_dialogs.dart';
import '../fasting_controller.dart';

class FastingView extends StatelessWidget {
  const FastingView({super.key});

  static Future<DateTime?> pickStart(BuildContext context, FastingController controller, DateTime initial) {
    return showDialog<DateTime>(
      context: context,
      builder: (_) => FastingStartDialog(initial: initial, validate: controller.validateStart, now: controller.now),
    );
  }

  @override
  Widget build(BuildContext context) {
    Get.find<FastingController>();
    return Scaffold(
      appBar: AppBar(title: Text('fasting_title'.tr)),
      body: GetBuilder<FastingController>(
        id: FastingController.historyId,
        builder: (controller) {
          final history = controller.history;
          return ListView.builder(
            key: const ValueKey('fasting_list'),
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
            itemCount: history.length + 4,
            itemBuilder: (context, index) {
              if (index == 0) return const _ActiveCard();
              if (index == 1) {
                return const Padding(padding: EdgeInsets.only(top: AppSpacing.lg), child: _SummaryCard());
              }
              if (index == 2) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
                  child: Text('fasting_history'.tr, style: Theme.of(context).textTheme.titleMedium),
                );
              }
              if (index == history.length + 3) {
                if (controller.historyLoading) return const LoadingView();
                if (history.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text('fasting_empty'.tr, key: const ValueKey('fasting_empty'), textAlign: TextAlign.center),
                  );
                }
                if (!controller.hasMore) return const SizedBox.shrink();
                return Center(
                  child: TextButton(
                    key: const ValueKey('fasting_load_more'),
                    onPressed: controller.isLoadingMore ? null : controller.loadMore,
                    child: Text('action_load_more'.tr),
                  ),
                );
              }
              return _SessionTile(session: history[index - 3], controller: controller);
            },
          );
        },
      ),
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FastingController>(
      id: FastingController.activeId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox(height: 200, child: LoadingView());
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.loadActive);
        final session = controller.active;
        return SectionCard(
          key: const ValueKey('fasting_active_card'),
          title: session == null ? 'fasting_new'.tr : 'fasting_in_progress'.tr,
          child: session == null ? _StartPanel(controller: controller) : _RunningPanel(session: session, controller: controller),
        );
      },
    );
  }
}

class _StartPanel extends StatelessWidget {
  const _StartPanel({required this.controller});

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

class _RunningPanel extends StatelessWidget {
  const _RunningPanel({required this.session, required this.controller});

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
        const _TimerDisplay(),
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

class _TimerDisplay extends StatelessWidget {
  const _TimerDisplay();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FastingController>(
      id: FastingController.timerId,
      builder: (controller) {
        final session = controller.active;
        if (session == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final now = controller.now;
        final reached = session.reachedTarget(now);
        return Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                HealthFormat.clock(session.elapsed(now)),
                key: const ValueKey('fasting_elapsed'),
                style: theme.textTheme.displaySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              key: const ValueKey('fasting_progress'),
              value: session.progress(now),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: reached ? colors.success : theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              reached
                  ? 'fasting_reached'.tr
                  : 'fasting_remaining'.trParams({'time': HealthFormat.duration(session.remaining(now))}),
              key: const ValueKey('fasting_remaining'),
              style: theme.textTheme.bodyMedium?.copyWith(color: reached ? colors.success : null),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FastingController>(
      id: FastingController.summaryId,
      builder: (controller) {
        final summary = controller.summary;
        return SectionCard(
          key: const ValueKey('fasting_summary'),
          title: 'fasting_summary'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Line(
                label: 'fasting_completed_count'.tr,
                value: AppFormatters.number(summary.count),
                valueKey: 'fasting_summary_count',
              ),
              _Line(
                label: 'fasting_reached_count'.tr,
                value: AppFormatters.number(summary.reachedCount),
                valueKey: 'fasting_summary_reached',
              ),
              _Line(
                label: 'fasting_average'.tr,
                value: HealthFormat.duration(summary.average),
                valueKey: 'fasting_summary_average',
              ),
              _Line(
                label: 'fasting_longest'.tr,
                value: HealthFormat.duration(summary.longest),
                valueKey: 'fasting_summary_longest',
              ),
              const SizedBox(height: AppSpacing.md),
              Text('fasting_hours_chart'.tr, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              DailyBarChart(
                key: const ValueKey('fasting_chart'),
                values: summary.dailyHours(),
                startDayKey: controller.summaryStart,
                endDayKey: controller.todayKey,
                color: AppColors.of(context).protein,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, required this.valueKey});

  final String label;
  final String value;
  final String valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              key: ValueKey(valueKey),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session, required this.controller});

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

class FastingTargetDialog extends StatefulWidget {
  const FastingTargetDialog({super.key, required this.validate});

  final String? Function(String? value) validate;

  @override
  State<FastingTargetDialog> createState() => _FastingTargetDialogState();
}

class _FastingTargetDialogState extends State<FastingTargetDialog> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('fasting_custom'.tr),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('fasting_custom_field'),
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]'))],
          decoration: InputDecoration(labelText: 'fasting_target_hours'.tr, suffixText: 'unit_hours'.tr),
          validator: (value) => widget.validate(value)?.tr,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('fasting_custom_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}

class FastingStartDialog extends StatefulWidget {
  const FastingStartDialog({super.key, required this.initial, required this.validate, required this.now});

  final DateTime initial;
  final String? Function(DateTime value) validate;
  final DateTime now;

  @override
  State<FastingStartDialog> createState() => _FastingStartDialogState();
}

class _FastingStartDialogState extends State<FastingStartDialog> {
  late DateTime _value = widget.initial;
  String? _error;

  void _submit() {
    final error = widget.validate(_value);
    if (error != null) {
      setState(() => _error = error.tr);
      return;
    }
    Navigator.of(context).pop(_value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('fasting_started_at'.tr),
      content: DateTimeTile(
        value: _value,
        lastDate: widget.now,
        errorText: _error,
        onChanged: (value) => setState(() {
          _value = value;
          _error = null;
        }),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('fasting_start_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}

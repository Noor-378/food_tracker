import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/services/unit_converter.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/body_format.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/core/widgets/trend_charts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/body_tracking.dart';
import '../weight_controller.dart';
import 'body_dialogs.dart';

enum WeightLogAction { edit, delete }

class WeightView extends StatelessWidget {
  const WeightView({super.key});

  static Future<void> openEntry(BuildContext context, WeightController controller, {WeightLog? log}) async {
    final input = await showDialog<WeightInput>(
      context: context,
      builder: (_) => WeightEntryDialog(
        unitLabel: controller.unit.labelKey.tr,
        validateWeight: controller.validateWeight,
        validateDate: controller.validateDate,
        now: controller.now,
        initial: log == null
            ? null
            : WeightInput(
                id: log.id,
                value: BodyFormat.editableNumber(controller.displayWeight(log.weightKg)),
                at: log.loggedAt,
                notes: log.notes,
              ),
      ),
    );
    if (input != null) await controller.saveLog(input);
  }

  static Future<void> openProfile(BuildContext context, WeightController controller) async {
    final result = await showDialog<ProfileResult>(
      context: context,
      builder: (_) => ProfileDialog(
        height: controller.editableHeight(),
        target: controller.editableTarget(),
        heightUnitLabel: controller.lengthUnit.labelKey.tr,
        weightUnitLabel: controller.unit.labelKey.tr,
        validateHeight: controller.validateHeight,
        validateTarget: controller.validateOptionalWeight,
      ),
    );
    if (result != null) await controller.saveProfile(height: result.height, target: result.target);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WeightController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('weight_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('weight_profile'),
            tooltip: 'profile_title'.tr,
            icon: const Icon(Icons.person_outline),
            onPressed: () => openProfile(context, controller),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('weight_add'),
        heroTag: 'weight_add',
        onPressed: () => openEntry(context, controller),
        icon: const Icon(Icons.add),
        label: Text('weight_add'.tr),
      ),
      body: const _WeightBody(),
    );
  }
}

class _WeightBody extends StatelessWidget {
  const _WeightBody();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeightController>(
      id: WeightController.listId,
      builder: (controller) {
        if (controller.isLoading) return const LoadingView();
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
        final logs = controller.logs;
        return ListView.builder(
          key: const ValueKey('weight_list'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
          itemCount: logs.length + 3,
          itemBuilder: (context, index) {
            if (index == 0) return const _SummaryCard();
            if (index == 1) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: AppSpacing.lg), child: _ChartCard());
            }
            if (index == logs.length + 2) {
              if (logs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text('weight_empty'.tr, textAlign: TextAlign.center),
                );
              }
              if (!controller.hasMore) return const SizedBox.shrink();
              return Center(
                child: TextButton(
                  key: const ValueKey('weight_load_more'),
                  onPressed: controller.isLoadingMore ? null : controller.loadMore,
                  child: Text('action_load_more'.tr),
                ),
              );
            }
            return _WeightTile(log: logs[index - 2], controller: controller);
          },
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeightController>(
      id: WeightController.summaryId,
      builder: (controller) {
        final theme = Theme.of(context);
        final summary = controller.summary;
        final unit = controller.unit;
        final latest = summary.latest;
        final bmi = controller.bmi;
        return SectionCard(
          key: const ValueKey('weight_summary'),
          title: 'weight_current'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                latest == null ? 'weight_none'.tr : BodyFormat.weight(latest.weightKg, unit),
                key: const ValueKey('weight_latest'),
                style: theme.textTheme.headlineSmall,
              ),
              if (latest != null) Text(AppFormatters.dateTime(latest.loggedAt), style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              _Line(
                label: 'weight_change_previous'.tr,
                value: BodyFormat.weightChange(summary.changeFromPrevious, unit),
                valueKey: 'weight_change_previous',
              ),
              _Line(
                label: 'weight_change_first'.tr,
                value: BodyFormat.weightChange(summary.changeFromFirst, unit),
                valueKey: 'weight_change_first',
              ),
              _Line(
                label: 'weight_target'.tr,
                value: summary.targetWeightKg == null ? 'goals_not_set'.tr : BodyFormat.weight(summary.targetWeightKg, unit),
                valueKey: 'weight_target',
              ),
              if (summary.remainingToTarget != null)
                _Line(
                  label: 'weight_to_target'.tr,
                  value: BodyFormat.weightChange(summary.remainingToTarget, unit),
                  valueKey: 'weight_to_target',
                ),
              const Divider(height: AppSpacing.xl),
              if (bmi == null)
                Text(
                  controller.profile.heightCm == null ? 'bmi_needs_height'.tr : 'bmi_needs_weight'.tr,
                  key: const ValueKey('weight_bmi_missing'),
                  style: theme.textTheme.bodySmall,
                )
              else ...[
                _Line(
                  label: 'bmi_label'.tr,
                  value: '${AppFormatters.number(bmi.value)} · ${bmi.category.labelKey.tr}',
                  valueKey: 'weight_bmi',
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('bmi_disclaimer'.tr, style: theme.textTheme.labelSmall),
              ],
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

class _ChartCard extends StatelessWidget {
  const _ChartCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeightController>(
      id: WeightController.chartId,
      builder: (controller) {
        final unit = controller.unit;
        return SectionCard(
          key: const ValueKey('weight_chart_card'),
          title: 'weight_trend'.tr,
          child: Column(
            children: [
              RangeSelector(ranges: WeightController.ranges, selected: controller.range, onSelected: controller.setRange),
              const SizedBox(height: AppSpacing.md),
              TrendLineChart(
                key: const ValueKey('weight_chart'),
                points: controller.chartPoints,
                startDayKey: controller.rangeStart,
                endDayKey: controller.todayKey,
                color: AppColors.of(context).protein,
                target: controller.profile.targetWeightKg,
                transform: (kilograms) => UnitConverter.round(UnitConverter.kilogramsTo(kilograms, unit)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeightTile extends StatelessWidget {
  const _WeightTile({required this.log, required this.controller});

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

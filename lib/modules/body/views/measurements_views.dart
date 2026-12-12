import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/services/unit_converter.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/body_format.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/core/widgets/trend_charts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/body_tracking.dart';
import '../measurements_controller.dart';
import 'body_dialogs.dart';

String measurementSeriesLabel(MeasurementSeries series) =>
    series.type == MeasurementType.custom ? (series.customName ?? '') : series.type.labelKey.tr;

Future<void> openMeasurementEntry(
  BuildContext context,
  MeasurementEditing controller, {
  BodyMeasurement? measurement,
  MeasurementSeries? series,
  List<String> customNames = const [],
}) async {
  final fixedSeries = measurement?.series ?? series;
  final input = await showDialog<MeasurementInput>(
    context: context,
    builder: (_) => MeasurementEntryDialog(
      unitLabel: controller.lengthUnit.labelKey.tr,
      validateValue: controller.validateValue,
      validateCustomName: controller.validateCustomName,
      validateDate: controller.validateDate,
      now: controller.clock(),
      customNames: customNames,
      lockType: fixedSeries != null,
      initial: measurement != null
          ? MeasurementInput(
              id: measurement.id,
              type: measurement.type,
              customName: measurement.customName,
              value: BodyFormat.editableNumber(UnitConverter.centimetersTo(measurement.valueCm, controller.lengthUnit)),
              at: measurement.measuredAt,
              notes: measurement.notes,
            )
          : fixedSeries != null
              ? MeasurementInput(
                  type: fixedSeries.type,
                  customName: fixedSeries.customName,
                  value: '',
                  at: controller.clock(),
                )
              : null,
    ),
  );
  if (input != null) await controller.saveMeasurement(input);
}

class MeasurementsView extends StatelessWidget {
  const MeasurementsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MeasurementsController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('measurements_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('measurements_compare'),
            tooltip: 'measurements_compare'.tr,
            icon: const Icon(Icons.compare_arrows),
            onPressed: controller.openCompare,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('measurements_add'),
        heroTag: 'measurements_add',
        onPressed: () => openMeasurementEntry(context, controller, customNames: controller.customNames),
        icon: const Icon(Icons.add),
        label: Text('measurement_add'.tr),
      ),
      body: GetBuilder<MeasurementsController>(
        id: MeasurementsController.listId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          if (controller.latest.isEmpty) {
            return EmptyStateView(icon: Icons.straighten, message: 'measurements_empty'.tr);
          }
          final unit = controller.lengthUnit;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
            itemCount: controller.latest.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = controller.latest[index];
              final series = item.latest.series;
              final change = item.change;
              return ListTile(
                key: ValueKey('measurement_series_${series.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(measurementSeriesLabel(series)),
                subtitle: Text(AppFormatters.date(item.latest.measuredAt)),
                trailing: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        BodyFormat.length(item.latest.valueCm, unit),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (change != null)
                        Text(BodyFormat.lengthChange(change, unit), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                onTap: () => controller.openHistory(series),
              );
            },
          );
        },
      ),
    );
  }
}

enum MeasurementAction { edit, delete }

class MeasurementHistoryView extends StatelessWidget {
  const MeasurementHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MeasurementHistoryController>();
    return Scaffold(
      appBar: AppBar(title: Text(measurementSeriesLabel(controller.series))),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('measurement_history_add'),
        heroTag: 'measurement_history_add',
        tooltip: 'measurement_add'.tr,
        onPressed: () => openMeasurementEntry(context, controller, series: controller.series),
        child: const Icon(Icons.add),
      ),
      body: GetBuilder<MeasurementHistoryController>(
        id: MeasurementHistoryController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          final unit = controller.lengthUnit;
          final history = controller.history;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
            itemCount: history.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: SectionCard(
                    title: 'measurements_trend'.tr,
                    child: TrendLineChart(
                      key: const ValueKey('measurement_chart'),
                      points: controller.chartPoints,
                      startDayKey: controller.chartStart,
                      endDayKey: controller.chartEnd,
                      color: AppColors.of(context).carbs,
                      transform: (centimeters) => UnitConverter.round(UnitConverter.centimetersTo(centimeters, unit)),
                    ),
                  ),
                );
              }
              final measurement = history[index - 1];
              final notes = measurement.notes;
              return ListTile(
                key: ValueKey('measurement_${measurement.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(BodyFormat.length(measurement.valueCm, unit)),
                subtitle: Text(
                  notes == null
                      ? AppFormatters.dateTime(measurement.measuredAt)
                      : '${AppFormatters.dateTime(measurement.measuredAt)} · $notes',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => openMeasurementEntry(context, controller, measurement: measurement),
                trailing: PopupMenuButton<MeasurementAction>(
                  key: ValueKey('measurement_menu_${measurement.id}'),
                  tooltip: 'action_more'.tr,
                  onSelected: (action) {
                    switch (action) {
                      case MeasurementAction.edit:
                        openMeasurementEntry(context, controller, measurement: measurement);
                      case MeasurementAction.delete:
                        controller.deleteMeasurement(measurement);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: MeasurementAction.edit, child: Text('action_edit'.tr)),
                    PopupMenuItem(value: MeasurementAction.delete, child: Text('action_delete'.tr)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class MeasurementCompareView extends StatelessWidget {
  const MeasurementCompareView({super.key});

  static Future<void> _pick(BuildContext context, int current, ValueChanged<int> onPicked, int lastDayKey) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DayKey.toDate(current),
      firstDate: DateTime(2000),
      lastDate: DayKey.toDate(lastDayKey),
    );
    if (picked != null) onPicked(DayKey.fromDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('measurements_compare'.tr)),
      body: GetBuilder<MeasurementCompareController>(
        id: MeasurementCompareController.bodyId,
        builder: (controller) {
          final theme = Theme.of(context);
          final unit = controller.lengthUnit;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('compare_first_day'),
                      onPressed: () => _pick(context, controller.firstDayKey, controller.setFirstDay, controller.todayKey),
                      child: Text(AppFormatters.dayKey(controller.firstDayKey)),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('compare_swap'),
                    tooltip: 'measurements_swap'.tr,
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: controller.swap,
                  ),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('compare_second_day'),
                      onPressed: () =>
                          _pick(context, controller.secondDayKey, controller.setSecondDay, controller.todayKey),
                      child: Text(AppFormatters.dayKey(controller.secondDayKey)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('measurements_compare_hint'.tr, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              if (controller.isLoading)
                const SizedBox(height: 120, child: LoadingView())
              else if (controller.errorKey != null)
                ErrorStateView(message: controller.errorKey!.tr, onRetry: controller.load)
              else if (controller.rows.isEmpty)
                EmptyStateView(icon: Icons.straighten, message: 'measurements_empty'.tr)
              else
                SectionCard(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Column(
                    children: [
                      for (final row in controller.rows)
                        ListTile(
                          key: ValueKey('compare_${row.series.id}'),
                          title: Text(measurementSeriesLabel(row.series)),
                          subtitle: Text(
                            '${BodyFormat.length(row.first?.valueCm, unit)} → ${BodyFormat.length(row.second?.valueCm, unit)}',
                          ),
                          trailing: Text(
                            BodyFormat.lengthChange(row.difference, unit),
                            key: ValueKey('compare_difference_${row.series.id}'),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

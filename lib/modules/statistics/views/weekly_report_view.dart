import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/day_key.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../weekly_report_controller.dart';
import 'widgets/weekly_parts.dart';
import 'widgets/weekly_sections.dart';

class WeeklyReportView extends StatelessWidget {
  const WeeklyReportView({super.key});

  Future<void> _pickWeek(BuildContext context, WeeklyReportController controller) async {
    final today = DayKey.toDate(controller.todayKey);
    final picked = await showDatePicker(
      context: context,
      initialDate: DayKey.toDate(controller.week.startDayKey),
      firstDate: WeeklyReportController.firstDate,
      lastDate: today,
      helpText: 'weekly_pick_week'.tr,
    );
    if (picked != null) controller.pickDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WeeklyReportController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('weekly_title'.tr),
        actions: [
          GetBuilder<WeeklyReportController>(
            id: WeeklyReportController.weekId,
            builder: (controller) => controller.isCurrentWeek
                ? const SizedBox.shrink()
                : IconButton(
                    key: const ValueKey('weekly_today'),
                    tooltip: 'weekly_this_week'.tr,
                    icon: const Icon(Icons.today_outlined),
                    onPressed: controller.goToCurrentWeek,
                  ),
          ),
          IconButton(
            key: const ValueKey('weekly_pick'),
            tooltip: 'weekly_pick_week'.tr,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => _pickWeek(context, controller),
          ),
        ],
      ),
      body: Column(
        children: [
          const _WeekSwitcher(),
          const Divider(height: 1),
          Expanded(
            child: GetBuilder<WeeklyReportController>(
              id: WeeklyReportController.bodyId,
              builder: (controller) {
                if (controller.isLoading) return const LoadingView();
                final error = controller.errorKey;
                if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
                final report = controller.report;
                if (report == null) return const LoadingView();
                return RefreshIndicator(
                  onRefresh: () => controller.load(showLoading: false),
                  child: ListView(
                    key: const ValueKey('weekly_list'),
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
                    children: report.isEmpty
                        ? [
                            const SizedBox(height: AppSpacing.xl),
                            EmptyStateView(
                              key: const ValueKey('weekly_empty'),
                              icon: Icons.insights_outlined,
                              title: 'weekly_empty_title'.tr,
                              message: 'weekly_empty_message'.tr,
                            ),
                          ]
                        : WeeklySections.build(context, report),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekSwitcher extends StatelessWidget {
  const _WeekSwitcher();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GetBuilder<WeeklyReportController>(
      id: WeeklyReportController.weekId,
      builder: (controller) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('weekly_previous'),
              tooltip: 'weekly_previous_week'.tr,
              icon: const Icon(Icons.chevron_left),
              onPressed: controller.canGoPrevious ? controller.previousWeek : null,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    WeeklyFormat.range(controller.week),
                    key: const ValueKey('weekly_range'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    WeeklyFormat.relative(controller.weeksAgo),
                    key: const ValueKey('weekly_relative'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('weekly_next'),
              tooltip: 'weekly_next_week'.tr,
              icon: const Icon(Icons.chevron_right),
              onPressed: controller.canGoNext ? controller.nextWeek : null,
            ),
          ],
        ),
      ),
    );
  }
}

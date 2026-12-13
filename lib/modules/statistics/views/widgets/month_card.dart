import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../calendar_controller.dart';
import 'calendar_legend.dart';
import 'day_cell.dart';

class MonthCard extends StatelessWidget {
  const MonthCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
      id: CalendarController.monthId,
      builder: (controller) {
        final theme = Theme.of(context);
        final cells = controller.cells;
        final today = controller.todayKey;
        return SectionCard(
          key: const ValueKey('cal_month'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('cal_prev'),
                    tooltip: 'calendar_previous'.tr,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: controller.previousMonth,
                  ),
                  Expanded(
                    child: Text(
                      AppFormatters.monthYear(controller.month),
                      key: const ValueKey('cal_month_label'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('cal_next'),
                    tooltip: 'calendar_next'.tr,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: controller.canGoNext ? controller.nextMonth : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (final weekday in controller.weekdayOrder)
                    Expanded(
                      child: Text(
                        AppFormatters.weekdayShort(DateTime(2024, 1, weekday)),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (controller.isLoading)
                const SizedBox(height: 240, child: LoadingView())
              else if (controller.errorKey != null)
                ErrorStateView(message: controller.errorKey!.tr, onRetry: controller.load)
              else
                for (var row = 0; row < cells.length ~/ 7; row++)
                  Row(
                    children: [
                      for (final day in cells.sublist(row * 7, row * 7 + 7))
                        Expanded(
                          child: day == null
                              ? const SizedBox(height: 48)
                              : DayCell(
                                  dayKey: day,
                                  status: controller.statusFor(day),
                                  isToday: day == today,
                                  isFrozen: controller.streak.frozenDays.contains(day),
                                  isSelected: day == controller.selectedDay,
                                  onTap: () => controller.select(day),
                                ),
                        ),
                    ],
                  ),
              const SizedBox(height: AppSpacing.sm),
              const CalendarLegend(),
            ],
          ),
        );
      },
    );
  }
}

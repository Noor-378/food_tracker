import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/statistics.dart';
import '../calendar_view.dart';

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final status in [DayGoalStatus.achieved, DayGoalStatus.missed, DayGoalStatus.incomplete, DayGoalStatus.noGoal])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: CalendarView.statusColor(context, status), shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(child: Text(status.labelKey.tr, style: theme.textTheme.labelSmall)),
            ],
          ),
      ],
    );
  }
}

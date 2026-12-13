import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../data/models/statistics.dart';
import '../calendar_view.dart';
import 'achievement_parts.dart';

class DayCell extends StatelessWidget {
  const DayCell({super.key, 
    required this.dayKey,
    required this.status,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
    this.isFrozen = false,
  });

  final int dayKey;
  final DayGoalStatus status;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isFrozen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dot = CalendarView.statusColor(context, status);
    return Semantics(
      label: '${AppFormatters.dayKey(dayKey)}, ${status.labelKey.tr}${isFrozen ? ', ${'streak_frozen_day'.tr}' : ''}',
      selected: isSelected,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('cal_day_$dayKey'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primaryContainer : null,
            borderRadius: BorderRadius.circular(10),
            border: isToday ? Border.all(color: scheme.primary, width: 1.5) : null,
          ),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppFormatters.number(dayKey % 100),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isSelected ? scheme.onPrimaryContainer : null,
                    fontWeight: isToday ? FontWeight.w700 : null,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  key: ValueKey('cal_dot_${dayKey}_${status.name}'),
                  width: isFrozen ? 10 : 6,
                  height: isFrozen ? 10 : 6,
                  decoration: isFrozen ? null : BoxDecoration(color: dot, shape: BoxShape.circle),
                  child: isFrozen ? const Icon(Icons.ac_unit, size: 10, color: AchievementStyle.ice) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

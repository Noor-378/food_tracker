import 'package:flutter/material.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/meal_plan.dart';

class DayChip extends StatelessWidget {
  const DayChip({super.key, 
    required this.dayKey,
    required this.overview,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final int dayKey;
  final PlanDayOverview overview;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final date = DayKey.toDate(dayKey);
    final foreground = isSelected ? scheme.onPrimary : scheme.onSurface;
    final calories = overview.calories.value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: isSelected ? scheme.primary : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: isToday && !isSelected ? BorderSide(color: scheme.primary) : BorderSide.none,
        ),
        child: InkWell(
          key: ValueKey('planner_day_$dayKey'),
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                Text(
                  AppFormatters.weekdayShort(date),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                ),
                Text(
                  AppFormatters.number(date.day),
                  style: theme.textTheme.titleSmall?.copyWith(color: foreground, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  child: Text(
                    overview.isEmpty ? '·' : (calories == null ? '?' : AppFormatters.number(calories, maxDecimals: 0)),
                    style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

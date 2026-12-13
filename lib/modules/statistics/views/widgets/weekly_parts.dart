import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/date_range.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/theme/app_spacing.dart';

abstract final class WeeklyFormat {
  static String range(DayRange range) {
    final locale = AppFormatters.locale;
    final start = DayKey.toDate(range.startDayKey);
    final end = DayKey.toDate(range.endDayKey);
    final dayMonth = DateFormat.MMMd(locale);
    final from = start.year == end.year ? dayMonth.format(start) : DateFormat.yMMMd(locale).format(start);
    return '$from – ${DateFormat.yMMMd(locale).format(end)}';
  }

  static String shortRange(DayRange range) {
    final dayMonth = DateFormat.MMMd(AppFormatters.locale);
    return '${dayMonth.format(DayKey.toDate(range.startDayKey))} – ${dayMonth.format(DayKey.toDate(range.endDayKey))}';
  }

  static String day(int dayKey) {
    final date = DayKey.toDate(dayKey);
    return '${AppFormatters.weekdayShort(date)} ${DateFormat.d(AppFormatters.locale).format(date)}';
  }

  static String relative(int weeksAgo) => switch (weeksAgo) {
        0 => 'weekly_this_week'.tr,
        1 => 'weekly_last_week'.tr,
        _ => 'weekly_weeks_ago'.trParams({'count': AppFormatters.number(weeksAgo)}),
      };

  static String signed(num? value, {String unit = '', int maxDecimals = 1}) {
    if (value == null) return 'value_missing'.tr;
    final sign = value > 0 ? '+' : '';
    final text = '$sign${AppFormatters.number(value, maxDecimals: maxDecimals)}';
    return unit.isEmpty ? text : '$text $unit';
  }

  static String milliliters(num? value) =>
      value == null ? 'value_missing'.tr : '${AppFormatters.number(value, maxDecimals: 0)} ${'unit_milliliter'.tr}';

  static String steps(num? value) =>
      value == null ? 'value_missing'.tr : '${AppFormatters.number(value, maxDecimals: 0)} ${'steps_unit'.tr}';

  static String hours(double? value) =>
      value == null ? 'value_missing'.tr : 'weekly_hours'.trParams({'h': AppFormatters.number(value)});

  static String daysOf(int count, int total) =>
      'stats_days_of'.trParams({'count': AppFormatters.number(count), 'total': AppFormatters.number(total)});

  static String percent(double? fraction) =>
      fraction == null ? 'value_missing'.tr : '${AppFormatters.number(fraction * 100, maxDecimals: 0)}%';
}

class WeeklyTile extends StatelessWidget {
  const WeeklyTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.delta,
    this.color,
    this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? delta;
  final Color? color;
  final String? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = color ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: tint),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              key: valueKey == null ? null : ValueKey<String>(valueKey!),
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (delta != null)
            Text(
              delta!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

class WeeklyTileGrid extends StatelessWidget {
  const WeeklyTileGrid({super.key, required this.tiles, this.columns = 2});

  final List<Widget> tiles;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var index = 0; index < tiles.length; index += columns) {
      final slice = tiles.sublist(index, (index + columns).clamp(0, tiles.length));
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpacing.sm),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < columns; column++) ...[
                  if (column > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(child: column < slice.length ? slice[column] : const SizedBox.shrink()),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

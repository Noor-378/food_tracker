import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/body_tracking.dart';
import '../utils/app_formatters.dart';
import '../utils/body_format.dart';
import '../utils/day_key.dart';

class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.points,
    required this.color,
    required this.startDayKey,
    required this.endDayKey,
    this.transform = _identity,
    this.target,
    this.height = 180,
  });

  final List<DailyValue> points;
  final Color color;
  final int startDayKey;
  final int endDayKey;
  final double Function(double) transform;
  final double? target;
  final double height;

  static double _identity(double value) => value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(child: Text('chart_no_data'.tr, style: theme.textTheme.bodySmall)),
      );
    }
    final spots = [
      for (final point in points)
        FlSpot(DayKey.daysBetween(startDayKey, point.dayKey).toDouble(), transform(point.value)),
    ];
    final targetValue = target == null ? null : transform(target!);
    final values = [...spots.map((spot) => spot.y), ?targetValue];
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final padding = math.max((maxValue - minValue) * 0.15, 1.0);
    final lastX = DayKey.daysBetween(startDayKey, endDayKey).toDouble();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: height,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(lastX, 1),
            minY: minValue - padding,
            maxY: maxValue + padding,
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(color: theme.dividerColor.withValues(alpha: 0.3), strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: _titles(theme, lastX),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                getTooltipItems: (spots) => [
                  for (final spot in spots)
                    LineTooltipItem(
                      '${AppFormatters.number(spot.y)}\n${AppFormatters.date(DayKey.toDate(DayKey.addDays(startDayKey, spot.x.round())))}',
                      TextStyle(color: theme.colorScheme.onInverseSurface, fontSize: 12),
                    ),
                ],
              ),
            ),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                if (targetValue != null)
                  HorizontalLine(y: targetValue, color: color.withValues(alpha: 0.5), dashArray: [6, 4], strokeWidth: 1.5),
              ],
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                color: color,
                barWidth: 2.5,
                isCurved: false,
                dotData: FlDotData(show: spots.length <= 60),
                belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.12)),
              ),
            ],
          ),
          duration: Duration.zero,
        ),
      ),
    );
  }

  FlTitlesData _titles(ThemeData theme, double lastX) => FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text(AppFormatters.number(value, maxDecimals: 1), style: theme.textTheme.labelSmall),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: math.max(1, (lastX / 4).ceilToDouble()),
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text(
                _shortDate(DayKey.addDays(startDayKey, value.round())),
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
        ),
      );

  static String _shortDate(int dayKey) {
    final date = DayKey.toDate(dayKey);
    return '${AppFormatters.number(date.day)}/${AppFormatters.number(date.month)}';
  }
}

class DailyBarChart extends StatelessWidget {
  const DailyBarChart({
    super.key,
    required this.values,
    required this.startDayKey,
    required this.endDayKey,
    required this.color,
    this.goal,
    this.height = 180,
  });

  final List<DailyValue> values;
  final int startDayKey;
  final int endDayKey;
  final Color color;
  final double? goal;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byDay = {for (final value in values) value.dayKey: value.value};
    final dayCount = DayKey.daysBetween(startDayKey, endDayKey) + 1;
    final maxValue = [...byDay.values, goal ?? 0, 1.0].reduce(math.max);
    final barWidth = math.max(2.0, math.min(18.0, 220 / dayCount));
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: height,
        child: BarChart(
          BarChartData(
            maxY: maxValue * 1.15,
            minY: 0,
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(color: theme.dividerColor.withValues(alpha: 0.3), strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                if (goal != null) HorizontalLine(y: goal!, color: color.withValues(alpha: 0.6), dashArray: [6, 4]),
              ],
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                  '${AppFormatters.number(rod.toY)}\n${AppFormatters.date(DayKey.toDate(DayKey.addDays(startDayKey, group.x)))}',
                  TextStyle(color: theme.colorScheme.onInverseSurface, fontSize: 12),
                ),
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(AppFormatters.number(value, maxDecimals: 0), style: theme.textTheme.labelSmall),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    final step = math.max(1, (dayCount / 6).ceil());
                    if (index % step != 0) return const SizedBox.shrink();
                    final date = DayKey.toDate(DayKey.addDays(startDayKey, index));
                    final label = dayCount <= 7
                        ? AppFormatters.weekdayShort(date)
                        : '${AppFormatters.number(date.day)}/${AppFormatters.number(date.month)}';
                    return SideTitleWidget(meta: meta, child: Text(label, style: theme.textTheme.labelSmall));
                  },
                ),
              ),
            ),
            barGroups: [
              for (var index = 0; index < dayCount; index++)
                BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: byDay[DayKey.addDays(startDayKey, index)] ?? 0,
                      color: color,
                      width: barWidth,
                      borderRadius: BorderRadius.circular(barWidth / 3),
                    ),
                  ],
                ),
            ],
          ),
          duration: Duration.zero,
        ),
      ),
    );
  }
}

class RangeSelector extends StatelessWidget {
  const RangeSelector({super.key, required this.ranges, required this.selected, required this.onSelected});

  final List<ChartRange> ranges;
  final ChartRange selected;
  final ValueChanged<ChartRange> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ChartRange>(
        showSelectedIcon: false,
        segments: [
          for (final range in ranges)
            ButtonSegment(value: range, label: Text(range.labelKey.tr, key: ValueKey('range_${range.name}'))),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onSelected(selection.first),
      ),
    );
  }
}

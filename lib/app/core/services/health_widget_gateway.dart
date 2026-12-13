import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

enum WeightTrend { good, bad, neutral }

class FastingWidgetState {
  const FastingWidgetState({
    required this.startMillis,
    required this.targetMinutes,
    required this.rtl,
    required this.color,
    required this.labels,
  });

  final int? startMillis;
  final int targetMinutes;
  final bool rtl;
  final int color;
  final Map<String, String> labels;

  bool get active => startMillis != null;

  bool sameAs(FastingWidgetState? other) =>
      other != null &&
      other.startMillis == startMillis &&
      other.targetMinutes == targetMinutes &&
      other.rtl == rtl &&
      other.color == color &&
      sameLabels(other.labels, labels);

  Map<String, Object?> toMap() => {
        'active': active,
        'startMillis': startMillis,
        'targetMinutes': targetMinutes,
        'rtl': rtl,
        'color': color,
        'labels': labels,
      };
}

class WeightWidgetState {
  const WeightWidgetState({
    required this.value,
    required this.unit,
    required this.change,
    required this.trend,
    required this.progress,
    required this.status,
    required this.reached,
    required this.rtl,
    required this.color,
    required this.labels,
  });

  final String? value;
  final String unit;
  final String? change;
  final WeightTrend trend;
  final int? progress;
  final String status;
  final bool reached;
  final bool rtl;
  final int color;
  final Map<String, String> labels;

  bool get hasData => value != null;

  bool sameAs(WeightWidgetState? other) =>
      other != null &&
      other.value == value &&
      other.unit == unit &&
      other.change == change &&
      other.trend == trend &&
      other.progress == progress &&
      other.status == status &&
      other.reached == reached &&
      other.rtl == rtl &&
      other.color == color &&
      sameLabels(other.labels, labels);

  Map<String, Object?> toMap() => {
        'hasData': hasData,
        'value': value,
        'unit': unit,
        'change': change,
        'trend': trend.name,
        'progress': progress,
        'status': status,
        'reached': reached,
        'rtl': rtl,
        'color': color,
        'labels': labels,
      };
}

class StreakWidgetDay {
  const StreakWidgetDay({
    required this.current,
    required this.done,
    required this.atRisk,
    required this.dots,
    required this.weekdays,
    required this.status,
  });

  final int current;
  final bool done;
  final bool atRisk;
  final String dots;
  final List<String> weekdays;
  final String status;

  bool sameAs(StreakWidgetDay other) =>
      other.current == current &&
      other.done == done &&
      other.atRisk == atRisk &&
      other.dots == dots &&
      other.weekdays.join('|') == weekdays.join('|') &&
      other.status == status;

  Map<String, Object?> toMap() => {
        'current': current,
        'done': done,
        'atRisk': atRisk,
        'dots': dots,
        'weekdays': weekdays.join('|'),
        'status': status,
      };
}

class StreakWidgetState {
  const StreakWidgetState({
    required this.dayKey,
    required this.longest,
    required this.days,
    required this.rtl,
    required this.color,
    required this.labels,
  });

  final int dayKey;
  final int longest;
  final List<StreakWidgetDay> days;
  final bool rtl;
  final int color;
  final Map<String, String> labels;

  bool sameAs(StreakWidgetState? other) =>
      other != null &&
      other.dayKey == dayKey &&
      other.longest == longest &&
      other.days.length == days.length &&
      [for (var index = 0; index < days.length; index++) days[index].sameAs(other.days[index])].every((same) => same) &&
      other.rtl == rtl &&
      other.color == color &&
      sameLabels(other.labels, labels);

  Map<String, Object?> toMap() => {
        'dayKey': dayKey,
        'longest': longest,
        'days': jsonEncode([for (final day in days) day.toMap()]),
        'rtl': rtl,
        'color': color,
        'labels': labels,
      };
}

bool sameLabels(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((entry) => b[entry.key] == entry.value);

abstract class HealthWidgetGateway {
  bool get isSupported;

  Future<void> syncFasting(FastingWidgetState state);

  Future<void> syncWeight(WeightWidgetState state);

  Future<void> syncStreak(StreakWidgetState state);
}

class DeviceHealthWidgetGateway implements HealthWidgetGateway {
  static const MethodChannel _channel = MethodChannel('food_tracker/health_widgets');

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<void> syncFasting(FastingWidgetState state) => _channel.invokeMethod<void>('fasting', state.toMap());

  @override
  Future<void> syncWeight(WeightWidgetState state) => _channel.invokeMethod<void>('weight', state.toMap());

  @override
  Future<void> syncStreak(StreakWidgetState state) => _channel.invokeMethod<void>('streak', state.toMap());
}

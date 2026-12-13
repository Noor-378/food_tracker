import 'dart:io';

import 'package:flutter/services.dart';

class WaterWidgetEntry {
  const WaterWidgetEntry({required this.id, required this.at, required this.amountMl});

  factory WaterWidgetEntry.fromMap(Map<Object?, Object?> map) => WaterWidgetEntry(
        id: (map['id'] as num).toInt(),
        at: DateTime.fromMillisecondsSinceEpoch((map['at'] as num).toInt()),
        amountMl: (map['ml'] as num).toInt(),
      );

  final int id;
  final DateTime at;
  final int amountMl;
}

class WaterWidgetState {
  const WaterWidgetState({
    required this.dayKey,
    required this.totalMl,
    required this.goalMl,
    required this.amounts,
    required this.rtl,
    required this.color,
    required this.labels,
    this.consumed = const [],
  });

  final int dayKey;
  final int totalMl;
  final int goalMl;
  final List<int> amounts;
  final bool rtl;
  final int color;
  final Map<String, String> labels;
  final List<int> consumed;

  bool sameAs(WaterWidgetState? other) =>
      other != null &&
      other.dayKey == dayKey &&
      other.totalMl == totalMl &&
      other.goalMl == goalMl &&
      other.rtl == rtl &&
      other.color == color &&
      _listEquals(other.amounts, amounts) &&
      _mapEquals(other.labels, labels);

  static bool _listEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }

  static bool _mapEquals(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((entry) => b[entry.key] == entry.value);

  Map<String, Object> toMap() => {
        'dayKey': dayKey,
        'totalMl': totalMl,
        'goalMl': goalMl,
        'amounts': amounts,
        'rtl': rtl,
        'color': color,
        'labels': labels,
        'consumed': consumed,
      };
}

abstract class WaterWidgetGateway {
  bool get isSupported;

  Future<List<WaterWidgetEntry>> pending();

  Future<void> sync(WaterWidgetState state);
}

class DeviceWaterWidgetGateway implements WaterWidgetGateway {
  static const MethodChannel _channel = MethodChannel('food_tracker/water_widget');

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<List<WaterWidgetEntry>> pending() async {
    final raw = await _channel.invokeListMethod<Object?>('pending') ?? const [];
    return [
      for (final item in raw)
        if (item is Map) WaterWidgetEntry.fromMap(item.cast<Object?, Object?>()),
    ];
  }

  @override
  Future<void> sync(WaterWidgetState state) => _channel.invokeMethod<void>('sync', state.toMap());
}

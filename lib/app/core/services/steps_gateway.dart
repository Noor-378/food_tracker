import 'dart:io';

import 'package:flutter/services.dart';

import '../../../data/models/steps.dart';

abstract class StepsGateway {
  Future<StepsDeviceStatus> status();

  Future<StepsDeviceStatus> requestPermissions({required bool notifications});

  Future<StepsDeviceStatus> configure(StepsNativeConfig config);

  Future<Map<int, int>> read();

  Stream<int> live();
}

class DeviceStepsGateway implements StepsGateway {
  static const MethodChannel _methods = MethodChannel('food_tracker/steps');
  static const EventChannel _events = EventChannel('food_tracker/steps/live');

  bool get _isAndroid => Platform.isAndroid;

  @override
  Future<StepsDeviceStatus> status() => _status('status');

  @override
  Future<StepsDeviceStatus> requestPermissions({required bool notifications}) =>
      _status('requestPermissions', {'notifications': notifications});

  @override
  Future<StepsDeviceStatus> configure(StepsNativeConfig config) => _status('configure', config.toMap());

  Future<StepsDeviceStatus> _status(String method, [Object? arguments]) async {
    if (!_isAndroid) return StepsDeviceStatus.unsupported;
    final result = await _methods.invokeMapMethod<Object?, Object?>(method, arguments);
    return result == null ? StepsDeviceStatus.unsupported : StepsDeviceStatus.fromMap(result);
  }

  @override
  Future<Map<int, int>> read() async {
    if (!_isAndroid) return const {};
    final result = await _methods.invokeMapMethod<Object?, Object?>('read');
    final days = result?['days'];
    if (days is! Map) return const {};
    return {
      for (final entry in days.entries)
        if (int.tryParse('${entry.key}') case final day?)
          if (entry.value case final num steps) day: steps.toInt(),
    };
  }

  @override
  Stream<int> live() {
    if (!_isAndroid) return const Stream<int>.empty();
    return _events.receiveBroadcastStream().where((event) => event is num).map((event) => (event as num).toInt());
  }
}

import 'dart:async';

import 'package:food_tracker/app/core/services/steps_gateway.dart';
import 'package:food_tracker/data/models/steps.dart';

class FakeStepsGateway implements StepsGateway {
  FakeStepsGateway({
    this.supported = true,
    this.grantPermission = true,
    this.grantNotifications = true,
    this.permissionGranted = false,
    this.notificationPermissionGranted = false,
  });

  bool supported;
  bool grantPermission;
  bool grantNotifications;
  bool permissionGranted;
  bool notificationPermissionGranted;
  Map<int, int> days = {};
  bool failOnRead = false;
  final List<StepsNativeConfig> configs = [];
  final List<bool> permissionRequests = [];
  final StreamController<int> _live = StreamController<int>.broadcast();
  int liveListeners = 0;

  StepsNativeConfig? get lastConfig => configs.isEmpty ? null : configs.last;

  StepsDeviceStatus get _status => StepsDeviceStatus(
        supported: supported,
        permissionGranted: supported && permissionGranted,
        notificationPermissionGranted: supported && notificationPermissionGranted,
        serviceRunning: supported &&
            permissionGranted &&
            (lastConfig?.enabled ?? false) &&
            (lastConfig?.notificationEnabled ?? false),
      );

  void emitLive(int steps) => _live.add(steps);

  @override
  Future<StepsDeviceStatus> status() async => _status;

  @override
  Future<StepsDeviceStatus> requestPermissions({required bool notifications}) async {
    permissionRequests.add(notifications);
    if (supported && grantPermission) permissionGranted = true;
    if (supported && notifications && grantNotifications) notificationPermissionGranted = true;
    return _status;
  }

  @override
  Future<StepsDeviceStatus> configure(StepsNativeConfig config) async {
    configs.add(config);
    return _status;
  }

  @override
  Future<Map<int, int>> read() async {
    if (failOnRead) throw StateError('sensor unavailable');
    return Map.of(days);
  }

  @override
  Stream<int> live() {
    StreamSubscription<int>? source;
    late final StreamController<int> controller;
    controller = StreamController<int>(
      onListen: () {
        liveListeners++;
        source = _live.stream.listen(controller.add);
      },
      onCancel: () {
        liveListeners--;
        unawaited(source?.cancel());
      },
    );
    return controller.stream;
  }
}

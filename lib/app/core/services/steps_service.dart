import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/local/data_change_notifier.dart';
import '../../../data/models/steps.dart';
import '../../../data/repositories/steps_repository.dart';
import '../utils/app_formatters.dart';
import '../utils/day_key.dart';
import 'app_logger.dart';
import 'settings_service.dart';
import 'steps_gateway.dart';

enum StepsActionResult { done, unsupported, permissionDenied, notificationDenied, failed }

class StepsService extends GetxService with WidgetsBindingObserver {
  StepsService({
    required this._repository,
    required this._gateway,
    required this._settingsService,
    required this._notifier,
    DateTime Function()? clock,
    this.persistDelay = const Duration(seconds: 10),
  }) : _clock = clock ?? DateTime.now;

  final StepsRepository _repository;
  final StepsGateway _gateway;
  final SettingsService _settingsService;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final Duration persistDelay;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  StepsSettings settings = const StepsSettings();
  StepsDeviceStatus status = StepsDeviceStatus.unsupported;
  int? _liveSteps;
  int _manualDay = 0;
  int _manualSteps = 0;
  int _settingsVersion = 0;
  int? _liveDay;
  bool isBusy = false;

  Future<void>? _starting;
  bool _observing = false;
  StreamSubscription<int>? _live;
  StreamSubscription<DataChange>? _subscription;
  Timer? _persistTimer;

  Stream<void> get changes => _changes.stream;

  bool get isActive => settings.enabled && status.supported && status.permissionGranted;

  int? liveStepsFor(int dayKey) => _liveDay == dayKey ? _liveSteps : null;

  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    _subscription = _notifier.where({DataChange.steps, DataChange.settings}).listen((_) => unawaited(_reloadSettings()));
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    try {
      settings = await _repository.settings();
      status = await _gateway.status();
      if (settings.enabled) {
        status = await _apply();
        await sync();
        _listen();
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: 'start', error: error, stackTrace: stackTrace);
    } finally {
      _emit();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_resume());
    if (state == AppLifecycleState.paused) unawaited(_pause());
  }

  Future<void> _resume() async {
    try {
      status = await _gateway.status();
      if (settings.enabled) {
        status = await _apply();
        await sync();
        _listen();
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: 'resume', error: error, stackTrace: stackTrace);
    } finally {
      _emit();
    }
  }

  Future<void> _pause() async {
    _cancelLive();
    await _persistNow();
    if (!settings.enabled) return;
    try {
      await _apply();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: 'pause', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _reloadSettings() async {
    final version = _settingsVersion;
    try {
      final loaded = await _repository.settings();
      final day = DayKey.today(now: _clock());
      final manual = await _repository.manualStepsForDay(day);
      if (version != _settingsVersion || isBusy) return;
      if (loaded == settings && manual == _manualSteps && day == _manualDay) return;
      final wasEnabled = settings.enabled;
      settings = loaded;
      status = await _apply();
      if (settings.enabled && !wasEnabled) {
        await sync();
        _listen();
      } else if (!settings.enabled) {
        _stopLive();
      }
      _emit();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: 'reloadSettings', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> sync() async {
    if (!settings.enabled) return;
    try {
      if (!status.permissionGranted) return;
      final days = await _gateway.read();
      final today = DayKey.today(now: _clock());
      final todaySteps = days[today];
      if (todaySteps != null) _setLive(today, todaySteps);
      await _repository.merge(days);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: 'sync', error: error, stackTrace: stackTrace);
    }
  }

  Future<StepsActionResult> setEnabled(bool value) async {
    if (value == settings.enabled) return StepsActionResult.done;
    return _run('setEnabled', () async {
      if (value) {
        final granted = await _gateway.requestPermissions(notifications: true);
        status = granted;
        if (!granted.supported) return StepsActionResult.unsupported;
        if (!granted.permissionGranted) return StepsActionResult.permissionDenied;
      }
      await _save(settings.copyWith(enabled: value));
      if (value) {
        await sync();
        _listen();
      } else {
        _stopLive();
      }
      return StepsActionResult.done;
    });
  }

  Future<StepsActionResult> setNotificationEnabled(bool value) async {
    if (value == settings.notificationEnabled) return StepsActionResult.done;
    return _run('setNotificationEnabled', () async {
      if (value) {
        final granted = await _gateway.requestPermissions(notifications: true);
        status = granted;
        if (!granted.supported) return StepsActionResult.unsupported;
        if (!granted.permissionGranted) return StepsActionResult.permissionDenied;
        if (!granted.notificationPermissionGranted) return StepsActionResult.notificationDenied;
      }
      await _save(settings.copyWith(notificationEnabled: value));
      return StepsActionResult.done;
    });
  }

  Future<StepsActionResult> requestPermission() => _run('requestPermission', () async {
        status = await _gateway.requestPermissions(notifications: settings.notificationEnabled);
        if (!status.supported) return StepsActionResult.unsupported;
        if (!status.permissionGranted) return StepsActionResult.permissionDenied;
        status = await _apply();
        await sync();
        _listen();
        return StepsActionResult.done;
      });

  Future<StepsActionResult> saveNotificationText({required String title, required String body}) =>
      _run('saveNotificationText', () async {
        await _save(settings.copyWith(notificationTitle: title.trim(), notificationBody: body.trim()));
        return StepsActionResult.done;
      });

  Future<StepsActionResult> saveCongratsTitle(String title) => _run('saveCongratsTitle', () async {
        await _save(settings.copyWith(congratsTitle: title.trim()));
        return StepsActionResult.done;
      });

  Future<StepsActionResult> saveGoal(int goal) => _run('saveGoal', () async {
        if (!StepsSettings.isValidGoal(goal)) return StepsActionResult.failed;
        await _save(settings.copyWith(goal: goal));
        return StepsActionResult.done;
      });

  Future<StepsActionResult> _run(String function, Future<StepsActionResult> Function() action) async {
    if (isBusy) return StepsActionResult.failed;
    isBusy = true;
    _emit();
    try {
      return await action();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: function, error: error, stackTrace: stackTrace);
      return StepsActionResult.failed;
    } finally {
      isBusy = false;
      _emit();
    }
  }

  Future<void> _save(StepsSettings value) async {
    _settingsVersion++;
    settings = value;
    await _repository.saveSettings(value);
    status = await _apply();
  }

  Future<StepsDeviceStatus> _apply() async {
    final day = DayKey.today(now: _clock());
    _manualSteps = await _repository.manualStepsForDay(day);
    _manualDay = day;
    return _gateway.configure(nativeConfig());
  }

  StepsNativeConfig nativeConfig() {
    final title = settings.notificationTitle.trim();
    final body = settings.notificationBody.trim();
    final congrats = settings.congratsTitle.trim();
    return StepsNativeConfig(
      enabled: settings.enabled,
      notificationEnabled: settings.enabled && settings.notificationEnabled,
      notificationTitle: title.isEmpty ? 'steps_notification_default_title'.tr : title,
      notificationBody: body.isEmpty ? 'steps_notification_default_body'.tr : body,
      congratsTitle: congrats.isEmpty ? 'steps_congrats_default_title'.tr : congrats,
      congratsBody: 'steps_congrats_body'.trParams({'goal': AppFormatters.number(settings.goal)}),
      goal: settings.goal,
      manualDay: _manualDay,
      manualSteps: _manualSteps,
      rtl: _settingsService.language.isRtl,
      color: _settingsService.mainColor.toARGB32(),
      labels: {
        'title': 'steps_title'.tr,
        'unit': 'steps_unit'.tr,
        'goal': 'steps_goal_short'.tr,
        'off': 'steps_widget_off'.tr,
        'reached': 'steps_goal_reached'.tr,
      },
    );
  }

  void _listen() {
    if (_live != null || !isActive) return;
    _live = _gateway.live().listen(
      (steps) {
        _setLive(DayKey.today(now: _clock()), steps);
        _emit();
        _persistTimer ??= Timer(persistDelay, () => unawaited(_persistNow()));
      },
      onError: (Object error, StackTrace stackTrace) {
        AppLogger.error(source: 'StepsService', function: 'live', error: error, stackTrace: stackTrace);
      },
    );
  }

  void _setLive(int day, int steps) {
    _liveDay = day;
    _liveSteps = steps;
  }

  Future<void> _persistNow() async {
    _persistTimer?.cancel();
    _persistTimer = null;
    final day = _liveDay;
    final steps = _liveSteps;
    if (day == null || steps == null || !settings.enabled) return;
    try {
      await _repository.merge({day: steps});
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsService', function: 'persist', error: error, stackTrace: stackTrace);
    }
  }

  void _stopLive() {
    _cancelLive();
    _persistTimer?.cancel();
    _persistTimer = null;
    _liveDay = null;
    _liveSteps = null;
  }

  void _cancelLive() {
    final live = _live;
    _live = null;
    if (live != null) unawaited(live.cancel());
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  void onClose() {
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    _live?.cancel();
    _persistTimer?.cancel();
    _changes.close();
    super.onClose();
  }
}

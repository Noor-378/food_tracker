import 'dart:async';
import 'dart:math' as math;

import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/services/steps_service.dart';
import '../../app/core/utils/body_format.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/steps.dart';
import '../../data/repositories/steps_repository.dart';

class StepsController extends GetxController {
  StepsController({
    required this._service,
    required this._repository,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String todayId = 'steps_today';
  static const String historyId = 'steps_history';
  static const String settingsId = 'steps_settings';
  static const List<ChartRange> ranges = [ChartRange.week, ChartRange.month, ChartRange.quarter];

  final StepsService _service;
  final StepsRepository _repository;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  late int dayKey;
  bool isLoading = true;
  String? errorKey;
  int _storedToday = 0;
  ChartRange range = ChartRange.week;
  StepsStats stats = StepsStats.empty;
  StreamSubscription<void>? _serviceSubscription;
  StreamSubscription<DataChange>? _dataSubscription;
  int _todayGeneration = 0;
  int _historyGeneration = 0;

  StepsSettings get settings => _service.settings;

  StepsDeviceStatus get status => _service.status;

  bool get isBusy => _service.isBusy;

  bool get isEnabled => settings.enabled;

  bool get needsPermission => settings.enabled && status.supported && !status.permissionGranted;

  int get todaySteps => math.max(_storedToday, _service.liveStepsFor(dayKey) ?? 0);

  StepsProgress get progress => StepsProgress(steps: todaySteps, goal: settings.goal);

  int get rangeStart => DayKey.addDays(dayKey, -(range.days - 1));

  @override
  void onInit() {
    super.onInit();
    dayKey = DayKey.today(now: _clock());
    _serviceSubscription = _service.changes.listen((_) {
      final today = DayKey.today(now: _clock());
      if (today != dayKey) {
        unawaited(loadAll());
        return;
      }
      update([todayId, settingsId]);
    });
    _dataSubscription = _notifier.where({DataChange.steps}).listen((_) => unawaited(loadAll()));
    unawaited(_service.start());
    unawaited(loadAll());
  }

  Future<void> loadAll() async {
    dayKey = DayKey.today(now: _clock());
    await (loadToday(), loadHistory()).wait;
  }

  Future<void> refreshFromDevice() async {
    await _service.sync();
    await loadAll();
  }

  Future<void> loadToday() async {
    final generation = ++_todayGeneration;
    try {
      final steps = await _repository.stepsForDay(dayKey);
      if (generation != _todayGeneration) return;
      _storedToday = steps;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsController', function: 'loadToday', error: error, stackTrace: stackTrace);
      if (generation == _todayGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _todayGeneration) {
        isLoading = false;
        update([todayId, settingsId]);
      }
    }
  }

  Future<void> loadHistory() async {
    final generation = ++_historyGeneration;
    final selected = range;
    try {
      final totals = await _repository.dailyTotals(rangeStart, dayKey);
      if (generation != _historyGeneration) return;
      stats = StepsStats(totals: totals, rangeDays: selected.days, goal: settings.goal);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StepsController', function: 'loadHistory', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _historyGeneration) update([historyId]);
    }
  }

  void setRange(ChartRange value) {
    if (value == range || !ranges.contains(value)) return;
    range = value;
    update([historyId]);
    unawaited(loadHistory());
  }

  Future<bool> setEnabled(bool value) async {
    final result = await _service.setEnabled(value);
    _report(result, success: value ? 'steps_enabled_feedback' : 'steps_disabled_feedback');
    await loadAll();
    return result == StepsActionResult.done;
  }

  Future<bool> setNotificationEnabled(bool value) async {
    final result = await _service.setNotificationEnabled(value);
    _report(result);
    update([settingsId]);
    return result == StepsActionResult.done;
  }

  Future<bool> requestPermission() async {
    final result = await _service.requestPermission();
    _report(result);
    await loadAll();
    return result == StepsActionResult.done;
  }

  Future<bool> saveNotificationText({required String title, required String body}) async {
    final result = await _service.saveNotificationText(title: title, body: body);
    _report(result, success: 'feedback_saved');
    return result == StepsActionResult.done;
  }

  Future<bool> saveCongratsTitle(String title) async {
    final result = await _service.saveCongratsTitle(title);
    _report(result, success: 'feedback_saved');
    return result == StepsActionResult.done;
  }

  Future<bool> saveGoal(int goal) async {
    if (!StepsSettings.isValidGoal(goal)) {
      AppFeedback.error('validation_steps_goal'.tr);
      return false;
    }
    final result = await _service.saveGoal(goal);
    _report(result, success: 'feedback_saved');
    await loadHistory();
    update([todayId]);
    return result == StepsActionResult.done;
  }

  void _report(StepsActionResult result, {String? success}) {
    switch (result) {
      case StepsActionResult.done:
        if (success != null) AppFeedback.success(success.tr);
      case StepsActionResult.unsupported:
        AppFeedback.error('steps_unsupported'.tr);
      case StepsActionResult.permissionDenied:
        AppFeedback.error('steps_permission_denied'.tr);
      case StepsActionResult.notificationDenied:
        AppFeedback.error('steps_notification_denied'.tr);
      case StepsActionResult.failed:
        AppFeedback.error('error_settings_save'.tr);
    }
  }

  void openSteps() => Get.toNamed(AppRoutes.steps);

  @override
  void onClose() {
    _serviceSubscription?.cancel();
    _dataSubscription?.cancel();
    super.onClose();
  }
}

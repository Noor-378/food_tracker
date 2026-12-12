import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/body_format.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/body_tracking.dart';
import '../../data/models/goal_progress.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/water_repository.dart';

class WaterController extends GetxController {
  WaterController({
    required this._water,
    required this._settings,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String todayId = 'today';
  static const String historyId = 'history';
  static const List<ChartRange> ranges = [ChartRange.week, ChartRange.month, ChartRange.quarter];

  final WaterRepository _water;
  final AppSettingsRepository _settings;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  late int dayKey;
  bool isLoading = true;
  String? errorKey;
  List<WaterLog> logs = const [];
  WaterProgress progress = const WaterProgress(totalMl: 0, goalMl: null);
  ChartRange range = ChartRange.week;
  WaterStats stats = const WaterStats(totals: [], rangeDays: 7, goalMl: null);
  bool isAdding = false;
  StreamSubscription<DataChange>? _subscription;
  int _todayGeneration = 0;
  int _historyGeneration = 0;

  int get rangeStart => DayKey.addDays(dayKey, -(range.days - 1));

  @override
  void onInit() {
    super.onInit();
    dayKey = DayKey.today(now: _clock());
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.water || change == DataChange.settings) unawaited(loadAll());
    });
    loadAll();
  }

  Future<void> loadAll() async {
    dayKey = DayKey.today(now: _clock());
    await (loadToday(), loadHistory()).wait;
  }

  Future<void> loadToday() async {
    final generation = ++_todayGeneration;
    final day = dayKey;
    try {
      final (dayLogs, goal) = await (_water.logsForDay(day), _settings.waterGoalMl()).wait;
      if (generation != _todayGeneration) return;
      logs = dayLogs;
      progress = WaterProgress(totalMl: dayLogs.fold(0, (sum, log) => sum + log.amountMl), goalMl: goal);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WaterController', function: 'loadToday', error: error, stackTrace: stackTrace);
      if (generation == _todayGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _todayGeneration) {
        isLoading = false;
        update([todayId]);
      }
    }
  }

  Future<void> loadHistory() async {
    final generation = ++_historyGeneration;
    final selected = range;
    final start = rangeStart;
    try {
      final (totals, goal) = await (_water.dailyTotals(start, dayKey), _settings.waterGoalMl()).wait;
      if (generation != _historyGeneration) return;
      stats = WaterStats.fromTotals(totals, rangeDays: selected.days, goalMl: goal);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WaterController', function: 'loadHistory', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _historyGeneration) update([historyId]);
    }
  }

  void setRange(ChartRange value) {
    if (value == range) return;
    range = value;
    update([historyId]);
    unawaited(loadHistory());
  }

  Future<bool> addWater(int amountMl) async {
    if (isAdding) return false;
    if (amountMl <= 0 || amountMl > WaterRepository.maxSingleAmountMl) {
      AppFeedback.error('validation_water_amount'.tr);
      return false;
    }
    isAdding = true;
    update([todayId]);
    try {
      await _water.add(amountMl, at: _clock());
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WaterController', function: 'addWater', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isAdding = false;
      update([todayId]);
    }
  }

  Future<bool> deleteLog(WaterLog log) async {
    try {
      final removed = await _water.delete(log.id);
      if (removed) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => undoDelete(log),
        );
      }
      return removed;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WaterController', function: 'deleteLog', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<void> undoDelete(WaterLog log) async {
    try {
      await _water.restore(log);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WaterController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

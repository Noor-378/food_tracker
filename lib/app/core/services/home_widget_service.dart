import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/local/data_change_notifier.dart';
import '../../../data/models/goal_progress.dart';
import '../../../data/models/nutrition_summary.dart';
import '../../../data/repositories/food_entry_repository.dart';
import '../../../data/repositories/goal_repository.dart';
import '../utils/day_key.dart';
import 'app_logger.dart';
import 'home_widget_data.dart';
import 'home_widget_gateway.dart';
import 'settings_service.dart';

class HomeWidgetService extends GetxService with WidgetsBindingObserver {
  HomeWidgetService({
    required this._entries,
    required this._goals,
    required this._settings,
    required this._notifier,
    required this._gateway,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const int scheduledDays = 7;

  final FoodEntryRepository _entries;
  final GoalRepository _goals;
  final SettingsService _settings;
  final DataChangeNotifier _notifier;
  final HomeWidgetGateway _gateway;
  final DateTime Function() _clock;

  bool _started = false;
  Future<void>? _running;
  bool _refreshAgain = false;
  StreamSubscription<DataChange>? _subscription;
  Map<String, String>? lastData;
  int? _scheduledFor;

  Future<void> start() async {
    if (_started || !_gateway.isSupported) return;
    _started = true;
    _subscription = _notifier.where({DataChange.entries, DataChange.goals}).listen((_) => unawaited(refresh()));
    WidgetsBinding.instance.addObserver(this);
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.resumed) unawaited(refresh());
  }

  Future<void> refresh() {
    final running = _running;
    if (running != null) {
      _refreshAgain = true;
      return running;
    }
    return _running = _refresh().whenComplete(() {
      _running = null;
      if (_refreshAgain) {
        _refreshAgain = false;
        unawaited(refresh());
      }
    });
  }

  Future<void> _refresh() async {
    try {
      final now = _clock();
      final day = DayKey.today(now: now);
      final (dayEntries, goal) = await (_entries.entriesForDay(day), _goals.goalFor(day)).wait;
      final summary = NutritionSummary.fromNutrients(dayEntries.map((entry) => entry.totals));
      final data = HomeWidgetData.build(
        day: day,
        progress: DailyGoalProgress.calculate(summary, goal),
        appLanguage: _settings.language,
        color: _settings.mainColor,
      );
      final previous = lastData;
      final changed = {
        for (final entry in data.entries)
          if (previous == null || previous[entry.key] != entry.value) entry.key: entry.value,
      };
      if (changed.isNotEmpty) {
        await _gateway.save(changed);
        await _gateway.refresh();
      }
      lastData = data;
      if (_scheduledFor != day) {
        await _gateway.scheduleRefreshes(nextMidnights(now));
        _scheduledFor = day;
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'HomeWidgetService', function: 'refresh', error: error, stackTrace: stackTrace);
    }
  }

  static List<DateTime> nextMidnights(DateTime now) => [
        for (var day = 1; day <= scheduledDays; day++) DateTime(now.year, now.month, now.day + day, 0, 1),
      ];

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/body_format.dart';
import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/statistics.dart';
import '../../data/models/steps.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/repositories/steps_repository.dart';

class StatisticsController extends GetxController with WidgetsBindingObserver {
  StatisticsController({
    required this._statistics,
    required this._goals,
    required this._steps,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String rangeId = 'range';
  static const String summaryId = 'summary';
  static const String compareId = 'compare';
  static const String breakdownId = 'breakdown';
  static const String streakId = 'streak';
  static const String stepsId = 'steps';
  static const List<String> dataIds = [summaryId, compareId, breakdownId, streakId, stepsId];
  static const List<ChartRange> ranges = [ChartRange.week, ChartRange.month, ChartRange.quarter];
  static const int topFoodsLimit = 5;

  final StatisticsRepository _statistics;
  final GoalRepository _goals;
  final StepsRepository _steps;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  ChartRange range = ChartRange.week;
  bool isLoading = true;
  String? errorKey;
  PeriodStats? current;
  PeriodComparison? comparison;
  MealBreakdownSummary meals = const MealBreakdownSummary([]);
  List<TopFood> topFoods = const [];
  StreakSummary streak = StreakSummary.none;
  StepsStats steps = StepsStats.empty;
  int previousStepsTotal = 0;
  bool stepsEnabled = false;
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  int get todayKey => DayKey.today(now: _clock());

  DayRange get currentRange => DayRange.lastDays(range.days, now: _clock());

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.entries || change == DataChange.goals || change == DataChange.steps) {
        unawaited(load(showLoading: false));
      }
    });
    unawaited(load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(load(showLoading: false));
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update(dataIds);
    }
    final today = todayKey;
    final periodRange = currentRange;
    final previousRange = periodRange.previousEquivalent();
    try {
      final (days, goals, breakdown, top, tracked, stepDays, stepSettings) = await (
        _statistics.dailyNutrition(previousRange.startDayKey, periodRange.endDayKey),
        _goals.history(),
        _statistics.mealBreakdown(periodRange.startDayKey, periodRange.endDayKey),
        _statistics.topFoods(periodRange.startDayKey, periodRange.endDayKey, limit: topFoodsLimit),
        _statistics.trackedDays(upTo: today),
        _steps.dailyTotals(previousRange.startDayKey, periodRange.endDayKey),
        _steps.settings(),
      ).wait;
      if (generation != _generation) return;
      final currentStats = PeriodStats.calculate(range: periodRange, days: days, goals: goals);
      current = currentStats;
      comparison = PeriodComparison(
        current: currentStats,
        previous: PeriodStats.calculate(range: previousRange, days: days, goals: goals),
      );
      meals = breakdown;
      topFoods = top;
      streak = StreakCalculator.compute(tracked, today: today);
      stepsEnabled = stepSettings.enabled;
      steps = StepsStats(
        totals: [for (final day in stepDays) if (day.dayKey >= periodRange.startDayKey) day],
        rangeDays: range.days,
        goal: stepSettings.goal,
      );
      previousStepsTotal = StepsStats(
        totals: [for (final day in stepDays) if (day.dayKey < periodRange.startDayKey) day],
        rangeDays: range.days,
        goal: stepSettings.goal,
      ).total;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StatisticsController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update(dataIds);
      }
    }
  }

  void setRange(ChartRange value) {
    if (value == range || !ranges.contains(value)) return;
    range = value;
    update([rangeId]);
    unawaited(load(showLoading: false));
  }

  void openCalendar() => Get.toNamed(AppRoutes.calendar);

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

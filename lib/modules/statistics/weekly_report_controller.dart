import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/weekly_report.dart';
import '../../data/repositories/weekly_report_repository.dart';
import 'weekly_summary_controller.dart';

class WeeklyReportController extends GetxController with WidgetsBindingObserver {
  WeeklyReportController({
    required this._reports,
    required this._notifier,
    int? weekStartDayKey,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        _initialDayKey = weekStartDayKey;

  static const String weekId = 'weekly_week';
  static const String bodyId = 'weekly_body';
  static final DateTime firstDate = DateTime(2000);

  final WeeklyReportRepository _reports;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final int? _initialDayKey;

  late DayRange week;
  bool isLoading = true;
  String? errorKey;
  WeeklyReport? report;
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  int get todayKey => DayKey.today(now: _clock());

  DayRange get currentWeek => ReportWeek.containing(todayKey);

  bool get canGoNext => week.startDayKey < currentWeek.startDayKey;

  bool get canGoPrevious => DayKey.toDate(week.startDayKey).isAfter(firstDate);

  bool get isCurrentWeek => week == currentWeek;

  int get weeksAgo => DayKey.daysBetween(week.startDayKey, currentWeek.startDayKey) ~/ 7;

  @override
  void onInit() {
    super.onInit();
    final initial = _initialDayKey;
    final start = initial != null && DayKey.isValid(initial) ? initial : todayKey;
    week = ReportWeek.containing(start > todayKey ? todayKey : start);
    WidgetsBinding.instance.addObserver(this);
    _subscription = _notifier
        .where(WeeklySummaryController.watched)
        .listen((_) => unawaited(load(showLoading: false)));
    unawaited(load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(load(showLoading: false));
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    final target = week;
    if (showLoading) {
      isLoading = true;
      update([bodyId]);
    }
    try {
      final loaded = await _reports.forWeek(target, todayKey: todayKey);
      if (generation != _generation) return;
      report = loaded;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeeklyReportController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([bodyId]);
      }
    }
  }

  void _show(DayRange target) {
    if (target == week || target.startDayKey > currentWeek.startDayKey) return;
    week = target;
    update([weekId]);
    unawaited(load());
  }

  void previousWeek() {
    if (canGoPrevious) _show(ReportWeek.shift(week, -1));
  }

  void nextWeek() {
    if (canGoNext) _show(ReportWeek.shift(week, 1));
  }

  void goToCurrentWeek() => _show(currentWeek);

  void pickDate(DateTime date) => _show(ReportWeek.containing(DayKey.fromDate(date)));

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

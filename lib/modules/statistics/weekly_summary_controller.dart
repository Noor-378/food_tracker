import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/weekly_report.dart';
import '../../data/repositories/weekly_report_repository.dart';

class WeeklySummaryController extends GetxController with WidgetsBindingObserver {
  WeeklySummaryController({
    required this._reports,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String cardId = 'weekly_card';
  static const int recentCount = 4;
  static const Set<DataChange> watched = {
    DataChange.entries,
    DataChange.goals,
    DataChange.water,
    DataChange.steps,
    DataChange.weight,
    DataChange.measurements,
    DataChange.fasting,
    DataChange.journal,
    DataChange.mealPlans,
    DataChange.settings,
  };

  final WeeklyReportRepository _reports;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  WeeklyReport? report;
  List<WeekOverview> recent = const [];
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  int get todayKey => DayKey.today(now: _clock());

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _subscription = _notifier.where(watched).listen((_) => unawaited(load(showLoading: false)));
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
      update([cardId]);
    }
    final today = todayKey;
    try {
      final (current, weeks) = await (
        _reports.forWeek(ReportWeek.containing(today), todayKey: today),
        _reports.recentWeeks(todayKey: today, count: recentCount + 1),
      ).wait;
      if (generation != _generation) return;
      report = current;
      recent = weeks.skip(1).toList(growable: false);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeeklySummaryController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([cardId]);
      }
    }
  }

  void openWeek(int weekStartDayKey) => Get.toNamed(AppRoutes.weeklyReport, arguments: weekStartDayKey);

  void openCurrent() => openWeek(ReportWeek.containing(todayKey).startDayKey);

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

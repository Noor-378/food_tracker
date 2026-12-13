import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../data/local/data_change_notifier.dart';
import '../../../data/models/body_tracking.dart';
import '../../../data/models/statistics.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/health_repositories.dart';
import '../../../data/repositories/statistics_repository.dart';
import '../../../data/repositories/weight_repository.dart';
import '../constants/app_enums.dart';
import '../utils/app_formatters.dart';
import '../utils/body_format.dart';
import '../utils/day_key.dart';
import '../utils/health_format.dart';
import 'app_logger.dart';
import 'health_widget_gateway.dart';
import 'settings_service.dart';
import 'unit_converter.dart';

class HealthWidgetService extends GetxService with WidgetsBindingObserver {
  HealthWidgetService({
    required this._fasting,
    required this._weight,
    required this._profile,
    required this._appSettings,
    required this._settings,
    required this._notifier,
    required this._gateway,
    required this._statistics,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const int streakDaysAhead = 3;
  static const int streakDots = 7;

  static const double reachedToleranceKg = 0.05;

  final FastingRepository _fasting;
  final WeightRepository _weight;
  final ProfileRepository _profile;
  final AppSettingsRepository _appSettings;
  final SettingsService _settings;
  final DataChangeNotifier _notifier;
  final HealthWidgetGateway _gateway;
  final StatisticsRepository _statistics;
  final DateTime Function() _clock;

  bool _started = false;
  Future<void>? _running;
  bool _refreshAgain = false;
  StreamSubscription<DataChange>? _subscription;
  FastingWidgetState? lastFasting;
  WeightWidgetState? lastWeight;
  StreakWidgetState? lastStreak;

  Future<void> start() async {
    if (_started || !_gateway.isSupported) return;
    _started = true;
    _subscription = _notifier
        .where({DataChange.fasting, DataChange.weight, DataChange.settings, DataChange.entries})
        .listen((_) => unawaited(refresh()));
    WidgetsBinding.instance.addObserver(this);
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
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
    await (_refreshFasting(), _refreshWeight(), _refreshStreak()).wait;
  }

  Future<void> _refreshFasting() async {
    try {
      final (active, history) = await (_fasting.active(), _fasting.history(limit: 1)).wait;
      final last = history.isEmpty ? null : history.first;
      final labels = {
        'title': 'fasting_title'.tr,
        'idle': 'fasting_widget_idle'.tr,
        'reached': 'fasting_reached'.tr,
        'hint': last == null
            ? 'fasting_widget_start'.tr
            : 'fasting_widget_last'.trParams({'duration': HealthFormat.duration(last.elapsed(last.end!))}),
      };
      if (active != null) {
        labels['goal'] = 'fasting_widget_goal'.trParams({'target': HealthFormat.targetHours(active.targetMinutes)});
        labels['ends'] = 'fasting_widget_ends'.trParams({'time': AppFormatters.time(active.targetEnd)});
      }
      final state = FastingWidgetState(
        startMillis: active?.start.millisecondsSinceEpoch,
        targetMinutes: active?.targetMinutes ?? 0,
        rtl: _settings.language.isRtl,
        color: _settings.mainColor.toARGB32(),
        labels: labels,
      );
      if (state.sameAs(lastFasting)) return;
      await _gateway.syncFasting(state);
      lastFasting = state;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'HealthWidgetService', function: 'refreshFasting', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _refreshWeight() async {
    try {
      final (profile, unit) = await (_profile.get(), _appSettings.weightUnit()).wait;
      final summary = await _weight.summary(targetWeightKg: profile.targetWeightKg);
      final state = weightState(summary, unit);
      if (state.sameAs(lastWeight)) return;
      await _gateway.syncWeight(state);
      lastWeight = state;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'HealthWidgetService', function: 'refreshWeight', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _refreshStreak() async {
    try {
      final today = DayKey.today(now: _clock());
      final tracked = await _statistics.trackedDays(upTo: today);
      final state = streakState(tracked, today);
      if (state.sameAs(lastStreak)) return;
      await _gateway.syncStreak(state);
      lastStreak = state;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'HealthWidgetService', function: 'refreshStreak', error: error, stackTrace: stackTrace);
    }
  }

  StreakWidgetState streakState(List<int> tracked, int today) {
    final weekday = DateFormat.EEEEE(AppFormatters.locale);
    final days = <StreakWidgetDay>[];
    var longest = 0;
    for (var offset = 0; offset < streakDaysAhead; offset++) {
      final day = DayKey.addDays(today, offset);
      final streak = StreakCalculator.compute(tracked, today: day);
      if (offset == 0) longest = streak.longest;
      final shown = streak.lastDays(streakDots);
      days.add(
        StreakWidgetDay(
          current: streak.current,
          done: streak.doneToday,
          atRisk: streak.atRisk,
          dots: [
            for (final key in shown)
              switch (streak.stateOf(key)) {
                StreakDayState.done => 'd',
                StreakDayState.frozen => 'f',
                StreakDayState.pending => 'p',
                StreakDayState.missed => 'm',
              },
          ].join(),
          weekdays: [for (final key in shown) weekday.format(DayKey.toDate(key))],
          status: switch (streak) {
            _ when streak.current == 0 => '',
            _ when streak.doneToday => 'streak_widget_done'.tr,
            _ => 'streak_at_risk'.tr,
          },
        ),
      );
    }
    return StreakWidgetState(
      dayKey: today,
      longest: longest,
      days: days,
      rtl: _settings.language.isRtl,
      color: _settings.mainColor.toARGB32(),
      labels: {
        'title': 'streak_widget_title'.tr,
        'unit': 'streak_widget_days'.tr,
        'best': 'streak_best'.trParams({'count': AppFormatters.number(longest)}),
      },
    );
  }

  WeightWidgetState weightState(WeightSummary summary, WeightUnit unit) {
    final latest = summary.latest;
    final target = summary.targetWeightKg;
    final change = summary.changeFromPrevious;
    final labels = {'title': 'weight_title'.tr, 'empty': 'weight_widget_empty'.tr};
    final rtl = _settings.language.isRtl;
    final color = _settings.mainColor.toARGB32();
    if (latest == null) {
      return WeightWidgetState(
        value: null,
        unit: unit.labelKey.tr,
        change: null,
        trend: WeightTrend.neutral,
        progress: null,
        status: 'weight_widget_hint'.tr,
        reached: false,
        rtl: rtl,
        color: color,
        labels: labels,
      );
    }
    final start = summary.first?.weightKg ?? latest.weightKg;
    final reached = target != null && _reached(start, latest.weightKg, target);
    return WeightWidgetState(
      value: AppFormatters.number(UnitConverter.kilogramsTo(latest.weightKg, unit), maxDecimals: 1),
      unit: unit.labelKey.tr,
      change: change == null ? null : BodyFormat.weightChange(change, unit),
      trend: _trend(change, latest.weightKg - (change ?? 0), target),
      progress: target == null ? null : _progress(start, latest.weightKg, target),
      status: switch (target) {
        null => 'weight_widget_logged'.trParams({'date': AppFormatters.date(latest.loggedAt)}),
        _ when reached => 'weight_widget_reached'.tr,
        _ => 'weight_widget_to_target'.trParams({'amount': BodyFormat.weight((target - latest.weightKg).abs(), unit)}),
      },
      reached: reached,
      rtl: rtl,
      color: color,
      labels: labels,
    );
  }

  static bool _reached(double start, double latest, double target) {
    if ((target - latest).abs() < reachedToleranceKg) return true;
    final direction = target - start;
    if (direction.abs() < reachedToleranceKg) return false;
    return (target - latest) * direction <= 0;
  }

  static int _progress(double start, double latest, double target) {
    final distance = target - start;
    if (distance.abs() < reachedToleranceKg) return (target - latest).abs() < reachedToleranceKg ? 100 : 0;
    return ((latest - start) / distance * 100).clamp(0, 100).round();
  }

  static WeightTrend _trend(double? change, double previous, double? target) {
    if (change == null || change == 0 || target == null) return WeightTrend.neutral;
    final wanted = target - previous;
    if (wanted.abs() < reachedToleranceKg) return WeightTrend.neutral;
    return change * wanted > 0 ? WeightTrend.good : WeightTrend.bad;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

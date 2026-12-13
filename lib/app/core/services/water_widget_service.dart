import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/local/data_change_notifier.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/water_repository.dart';
import '../utils/day_key.dart';
import 'app_logger.dart';
import 'settings_service.dart';
import 'water_widget_gateway.dart';

class WaterWidgetService extends GetxService with WidgetsBindingObserver {
  WaterWidgetService({
    required this._water,
    required this._appSettings,
    required this._settings,
    required this._notifier,
    required this._gateway,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const List<int> quickAmounts = [250, 500];

  final WaterRepository _water;
  final AppSettingsRepository _appSettings;
  final SettingsService _settings;
  final DataChangeNotifier _notifier;
  final WaterWidgetGateway _gateway;
  final DateTime Function() _clock;

  bool _started = false;
  Future<void>? _running;
  bool _refreshAgain = false;
  StreamSubscription<DataChange>? _subscription;
  WaterWidgetState? lastState;
  int imported = 0;

  Future<void> start() async {
    if (_started || !_gateway.isSupported) return;
    _started = true;
    _subscription = _notifier.where({DataChange.water, DataChange.settings}).listen((_) => unawaited(refresh()));
    WidgetsBinding.instance.addObserver(this);
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) unawaited(refresh());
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
      final consumed = await _importPending();
      final now = _clock();
      final day = DayKey.today(now: now);
      final (total, goal) = await (_water.totalForDay(day), _appSettings.waterGoalMl()).wait;
      final state = WaterWidgetState(
        dayKey: day,
        totalMl: total,
        goalMl: goal,
        amounts: quickAmounts,
        rtl: _settings.language.isRtl,
        color: _settings.mainColor.toARGB32(),
        labels: {
          'title': 'dashboard_water'.tr,
          'unit': 'unit_milliliter'.tr,
          'remaining': 'water_widget_remaining'.trParams({'amount': '{amount}'}),
          'reached': 'water_widget_reached'.tr,
        },
        consumed: consumed,
      );
      if (consumed.isEmpty && state.sameAs(lastState)) return;
      await _gateway.sync(state);
      lastState = state;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WaterWidgetService', function: 'refresh', error: error, stackTrace: stackTrace);
    }
  }

  Future<List<int>> _importPending() async {
    final entries = await _gateway.pending();
    if (entries.isEmpty) return const [];
    final now = _clock();
    final valid = [
      for (final entry in entries)
        if (entry.amountMl > 0 && entry.amountMl <= WaterRepository.maxSingleAmountMl)
          (entry.amountMl, entry.at.isAfter(now) ? now : entry.at),
    ];
    imported += await _water.addAll(valid);
    return [for (final entry in entries) entry.id];
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/achievements.dart';
import '../../data/repositories/achievement_repository.dart';
class AchievementsSummaryController extends GetxController with WidgetsBindingObserver {
  AchievementsSummaryController({
    required this._achievements,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String cardId = 'achievements_card';
  static const Set<DataChange> watched = {
    DataChange.entries,
    DataChange.goals,
    DataChange.water,
    DataChange.steps,
    DataChange.weight,
    DataChange.fasting,
    DataChange.journal,
    DataChange.settings,
  };

  final AchievementRepository _achievements;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  AchievementsSnapshot? snapshot;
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
    try {
      final loaded = await _achievements.load(todayKey: todayKey);
      if (generation != _generation) return;
      snapshot = loaded;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'AchievementsSummaryController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([cardId]);
      }
    }
  }

  void openAchievements() => Get.toNamed(AppRoutes.achievements);

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}
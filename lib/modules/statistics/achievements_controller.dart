import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/achievements.dart';
import '../../data/repositories/achievement_repository.dart';
import 'achievements_summary_controller.dart';
class AchievementsController extends GetxController with WidgetsBindingObserver {
  AchievementsController({
    required this._achievements,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String bodyId = 'achievements_body';

  final AchievementRepository _achievements;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  AchievementsSnapshot? snapshot;
  Set<String> newIds = const {};
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  int get todayKey => DayKey.today(now: _clock());

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _subscription = _notifier
        .where(AchievementsSummaryController.watched)
        .listen((_) => unawaited(load(showLoading: false)));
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
      update([bodyId]);
    }
    try {
      final loaded = await _achievements.load(todayKey: todayKey);
      if (generation != _generation) return;
      snapshot = loaded;
      newIds = {...newIds, for (final badge in loaded.badges) if (badge.isNew) badge.definition.id};
      errorKey = null;
      final unseen = [for (final badge in loaded.badges) if (badge.isNew) badge.definition.id];
      if (unseen.isNotEmpty) await _achievements.markSeen(unseen);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'AchievementsController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([bodyId]);
      }
    }
  }

  bool isNew(BadgeProgress badge) => newIds.contains(badge.definition.id);

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}
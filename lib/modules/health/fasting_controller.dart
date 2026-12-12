import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/health.dart';
import '../../data/repositories/health_repositories.dart';

class FastingController extends GetxController with WidgetsBindingObserver {
  FastingController({
    required this._fasting,
    required this._notifier,
    DateTime Function()? clock,
    this.tickInterval = const Duration(seconds: 1),
    this.pageSize = 30,
  }) : _clock = clock ?? DateTime.now;

  static const String activeId = 'active';
  static const String timerId = 'timer';
  static const String summaryId = 'summary';
  static const String historyId = 'history';
  static const List<int> presetHours = [12, 14, 16, 18, 20];
  static const int defaultTargetMinutes = 16 * 60;
  static const int summaryDays = 30;

  final FastingRepository _fasting;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final Duration tickInterval;
  final int pageSize;

  bool isLoading = true;
  bool isBusy = false;
  String? errorKey;
  FastingSession? active;
  int selectedTargetMinutes = defaultTargetMinutes;
  late DateTime now;

  FastingSummary summary = const FastingSummary(sessions: []);
  bool historyLoading = true;
  List<FastingSession> history = const [];
  bool hasMore = false;
  bool isLoadingMore = false;

  Timer? _ticker;
  StreamSubscription<DataChange>? _subscription;
  int _activeGeneration = 0;
  int _summaryGeneration = 0;
  int _historyGeneration = 0;

  bool get isTicking => _ticker?.isActive ?? false;

  int get todayKey => DayKey.today(now: _clock());

  int get summaryStart => DayKey.addDays(todayKey, -(summaryDays - 1));

  bool get isCustomTarget => !presetHours.any((hours) => hours * 60 == selectedTargetMinutes);

  @override
  void onInit() {
    super.onInit();
    now = _clock();
    WidgetsBinding.instance.addObserver(this);
    _subscription = _notifier.changes.listen((change) {
      if (change != DataChange.fasting) return;
      unawaited(loadActive());
      unawaited(loadSummary());
      unawaited(loadHistory());
    });
    unawaited(loadActive());
    unawaited(loadSummary());
    unawaited(loadHistory());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(loadActive());
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        _stopTicker();
      default:
        break;
    }
  }

  void _syncTicker() {
    if (active == null) {
      _stopTicker();
      return;
    }
    if (isTicking) return;
    _ticker = Timer.periodic(tickInterval, (_) => tick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _setActive(FastingSession? session) {
    _activeGeneration++;
    active = session;
    if (session != null) selectedTargetMinutes = session.targetMinutes;
    now = _clock();
    _syncTicker();
  }

  void tick() {
    now = _clock();
    update([timerId]);
  }

  Future<void> loadActive() async {
    final generation = ++_activeGeneration;
    try {
      final session = await _fasting.active();
      if (generation != _activeGeneration) return;
      active = session;
      if (session != null) selectedTargetMinutes = session.targetMinutes;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'loadActive', error: error, stackTrace: stackTrace);
      if (generation == _activeGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _activeGeneration) {
        isLoading = false;
        now = _clock();
        if (!isClosed) _syncTicker();
        update([activeId, timerId]);
      }
    }
  }

  void selectPreset(int hours) {
    final minutes = hours * 60;
    if (minutes == selectedTargetMinutes) return;
    selectedTargetMinutes = minutes;
    update([activeId]);
  }

  String? validateCustomHours(String? value) {
    final error = Validators.requiredPositive(value, max: FastingRepository.maxTargetMinutes / 60);
    if (error != null) return error == Validators.tooLargeKey ? 'validation_fasting_target' : error;
    final minutes = (Validators.parseNumber(value)! * 60).round();
    if (minutes < FastingRepository.minTargetMinutes) return 'validation_fasting_target';
    return null;
  }

  bool setCustomTarget(String value) {
    if (validateCustomHours(value) != null) return false;
    selectedTargetMinutes = (Validators.parseNumber(value)! * 60).round();
    update([activeId]);
    return true;
  }

  String? validateStart(DateTime value) {
    final current = _clock();
    if (value.isAfter(current)) return 'validation_future_date';
    if (current.difference(value).inMinutes > FastingRepository.maxTargetMinutes) return 'validation_fasting_start';
    return null;
  }

  Future<bool> start({DateTime? at}) async {
    if (isBusy || active != null) return false;
    final startAt = at ?? _clock();
    if (validateStart(startAt) != null) return false;
    isBusy = true;
    update([activeId]);
    try {
      final id = await _fasting.start(targetMinutes: selectedTargetMinutes, at: startAt);
      _setActive(FastingSession(id: id, start: startAt, targetMinutes: selectedTargetMinutes));
      AppFeedback.success('fasting_started'.tr);
      return true;
    } on FastingAlreadyActiveException {
      await loadActive();
      AppFeedback.error('fasting_already_active'.tr);
      return false;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'start', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isBusy = false;
      update([activeId, timerId]);
    }
  }

  Future<FastingSession?> stop() async {
    final session = active;
    final id = session?.id;
    if (isBusy || session == null || id == null) return null;
    final endAt = _clock();
    if (!endAt.isAfter(session.start)) {
      AppFeedback.error('fasting_too_short'.tr);
      return null;
    }
    isBusy = true;
    update([activeId]);
    try {
      final finished = await _fasting.finish(id, at: endAt);
      _setActive(null);
      AppFeedback.success(finished.reachedTarget(endAt) ? 'fasting_completed'.tr : 'fasting_stopped'.tr);
      return finished;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'stop', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      await loadActive();
      return null;
    } finally {
      isBusy = false;
      update([activeId, timerId]);
    }
  }

  Future<FastingSession?> discardActive() async {
    final session = active;
    final id = session?.id;
    if (isBusy || session == null || id == null) return null;
    return deleteSession(session);
  }

  Future<bool> updateActive({DateTime? start, int? targetMinutes}) async {
    final session = active;
    if (isBusy || session == null) return false;
    final newStart = start ?? session.start;
    if (validateStart(newStart) != null) return false;
    final updated = FastingSession(
      id: session.id,
      start: newStart,
      targetMinutes: targetMinutes ?? session.targetMinutes,
      notes: session.notes,
    );
    try {
      await _fasting.update(updated);
      _setActive(updated);
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'updateActive', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      update([activeId, timerId]);
    }
  }

  Future<FastingSession?> deleteSession(FastingSession session) async {
    final id = session.id;
    if (id == null) return null;
    try {
      final deleted = await _fasting.delete(id);
      if (deleted == null) return null;
      if (deleted.isActive) {
        _setActive(null);
        update([activeId, timerId]);
      }
      AppFeedback.withAction(
        message: 'feedback_deleted'.tr,
        actionLabel: 'action_undo'.tr,
        onAction: () => undoDelete(deleted),
      );
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'deleteSession', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(FastingSession session) async {
    try {
      await _fasting.restore(session);
    } on FastingAlreadyActiveException {
      AppFeedback.error('fasting_already_active'.tr);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> loadSummary() async {
    final generation = ++_summaryGeneration;
    final today = todayKey;
    try {
      final sessions = await _fasting.completedBetween(
        DayKey.startOfDayLocal(DayKey.addDays(today, -(summaryDays - 1))),
        DayKey.endOfDayLocalExclusive(today),
      );
      if (generation != _summaryGeneration) return;
      summary = FastingSummary(sessions: sessions);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'loadSummary', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _summaryGeneration) update([summaryId]);
    }
  }

  Future<void> loadHistory() async {
    final generation = ++_historyGeneration;
    try {
      final page = await _fasting.history(limit: pageSize + 1);
      if (generation != _historyGeneration) return;
      history = page.take(pageSize).toList(growable: false);
      hasMore = page.length > pageSize;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'loadHistory', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _historyGeneration) {
        historyLoading = false;
        update([historyId]);
      }
    }
  }

  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore) return;
    isLoadingMore = true;
    update([historyId]);
    try {
      final page = await _fasting.history(limit: pageSize + 1, offset: history.length);
      history = [...history, ...page.take(pageSize)];
      hasMore = page.length > pageSize;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FastingController', function: 'loadMore', error: error, stackTrace: stackTrace);
    } finally {
      isLoadingMore = false;
      update([historyId]);
    }
  }

  @override
  void onClose() {
    _stopTicker();
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}

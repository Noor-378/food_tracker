import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/body_format.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/body_tracking.dart';
import '../../data/models/health.dart';
import '../../data/repositories/health_repositories.dart';

class JournalController extends GetxController {
  JournalController({
    required this._journal,
    required this._notifier,
    DateTime Function()? clock,
    this.pageSize = 30,
  }) : _clock = clock ?? DateTime.now;

  static const String dateId = 'date';
  static const String entryId = 'entry';
  static const String trendsId = 'trends';
  static const String historyId = 'history';
  static const List<ChartRange> ranges = [ChartRange.month, ChartRange.quarter];
  static const List<JournalMetric> ratingMetrics = [
    JournalMetric.hunger,
    JournalMetric.energy,
    JournalMetric.sleepQuality,
    JournalMetric.mood,
  ];
  static const int maxNotesLength = 1000;

  final JournalRepository _journal;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final int pageSize;

  final TextEditingController sleepController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  late int dayKey;
  bool isLoading = true;
  bool isSaving = false;
  String? errorKey;
  JournalEntry? saved;
  final Map<JournalMetric, int?> _ratings = {};

  ChartRange range = ChartRange.month;
  JournalMetric metric = JournalMetric.mood;
  JournalTrends trends = const JournalTrends(entries: [], rangeDays: 30);

  bool historyLoading = true;
  List<JournalEntry> history = const [];
  bool hasMore = false;
  bool isLoadingMore = false;

  StreamSubscription<DataChange>? _subscription;
  int _entryGeneration = 0;
  int _trendsGeneration = 0;
  int _historyGeneration = 0;

  int get todayKey => DayKey.today(now: _clock());

  bool get canGoNext => dayKey < todayKey;

  int get rangeStart => DayKey.addDays(todayKey, -(range.days - 1));

  List<DailyValue> get chartPoints => trends.points(metric);

  int? rating(JournalMetric value) => _ratings[value];

  @override
  void onInit() {
    super.onInit();
    dayKey = todayKey;
    _subscription = _notifier.changes.listen((change) {
      if (change != DataChange.journal) return;
      unawaited(loadTrends());
      unawaited(loadHistory());
    });
    unawaited(loadEntry());
    unawaited(loadTrends());
    unawaited(loadHistory());
  }

  Future<void> loadEntry() async {
    final generation = ++_entryGeneration;
    final day = dayKey;
    isLoading = true;
    update([entryId]);
    try {
      final entry = await _journal.forDay(day);
      if (generation != _entryGeneration) return;
      _applyDraft(entry);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'loadEntry', error: error, stackTrace: stackTrace);
      if (generation == _entryGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _entryGeneration) {
        isLoading = false;
        update([entryId]);
      }
    }
  }

  void _applyDraft(JournalEntry? entry) {
    saved = entry;
    for (final value in ratingMetrics) {
      _ratings[value] = entry == null ? null : entry[value]?.toInt();
    }
    final hours = entry?.sleepHours;
    sleepController.text = hours == null ? '' : BodyFormat.editableNumber(hours);
    notesController.text = entry?.notes ?? '';
  }

  void setDay(int value) {
    if (value > todayKey || value == dayKey) return;
    dayKey = value;
    update([dateId]);
    unawaited(loadEntry());
  }

  void previousDay() => setDay(DayKey.addDays(dayKey, -1));

  void nextDay() {
    if (canGoNext) setDay(DayKey.addDays(dayKey, 1));
  }

  void setRating(JournalMetric value, int score) {
    if (!value.isRating || score < JournalEntry.minRating || score > JournalEntry.maxRating) return;
    _ratings[value] = _ratings[value] == score ? null : score;
    update([entryId]);
  }

  String? validateSleep(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final error = Validators.optionalNonNegative(value, max: JournalEntry.maxSleepHours);
    return error == Validators.tooLargeKey ? 'validation_sleep_hours' : error;
  }

  String? validateNotes(String? value) => Validators.optionalText(value, maxLength: maxNotesLength);

  JournalEntry buildDraft() {
    final notes = notesController.text.trim();
    return JournalEntry(
      dayKey: dayKey,
      hunger: _ratings[JournalMetric.hunger],
      energy: _ratings[JournalMetric.energy],
      sleepQuality: _ratings[JournalMetric.sleepQuality],
      mood: _ratings[JournalMetric.mood],
      sleepHours: Validators.parseNumber(sleepController.text),
      notes: notes.isEmpty ? null : notes,
    );
  }

  Future<bool> save() async {
    if (isSaving) return false;
    if (validateSleep(sleepController.text) != null || validateNotes(notesController.text) != null) return false;
    if (dayKey > todayKey) return false;
    final draft = buildDraft();
    if (draft.isEmpty && saved == null) {
      AppFeedback.error('journal_empty_entry'.tr);
      return false;
    }
    isSaving = true;
    update([entryId]);
    try {
      await _journal.save(draft);
      saved = draft.isEmpty ? null : draft;
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'save', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isSaving = false;
      update([entryId]);
    }
  }

  Future<JournalEntry?> deleteDay(int day) async {
    try {
      final deleted = await _journal.delete(day);
      if (deleted == null) return null;
      if (day == dayKey) {
        _applyDraft(null);
        update([entryId]);
      }
      AppFeedback.withAction(
        message: 'feedback_deleted'.tr,
        actionLabel: 'action_undo'.tr,
        onAction: () => undoDelete(deleted),
      );
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'deleteDay', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(JournalEntry entry) async {
    try {
      await _journal.save(entry);
      if (entry.dayKey == dayKey) {
        _applyDraft(entry);
        update([entryId]);
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> loadTrends() async {
    final generation = ++_trendsGeneration;
    final days = range.days;
    final end = todayKey;
    try {
      final entries = await _journal.range(DayKey.addDays(end, -(days - 1)), end);
      if (generation != _trendsGeneration) return;
      trends = JournalTrends(entries: entries, rangeDays: days);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'loadTrends', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _trendsGeneration) update([trendsId]);
    }
  }

  void setRange(ChartRange value) {
    if (value == range) return;
    range = value;
    update([trendsId]);
    unawaited(loadTrends());
  }

  void setMetric(JournalMetric value) {
    if (value == metric) return;
    metric = value;
    update([trendsId]);
  }

  Future<void> loadHistory() async {
    final generation = ++_historyGeneration;
    try {
      final page = await _journal.history(limit: pageSize + 1);
      if (generation != _historyGeneration) return;
      history = page.take(pageSize).toList(growable: false);
      hasMore = page.length > pageSize;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'loadHistory', error: error, stackTrace: stackTrace);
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
      final page = await _journal.history(limit: pageSize + 1, offset: history.length);
      history = [...history, ...page.take(pageSize)];
      hasMore = page.length > pageSize;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'JournalController', function: 'loadMore', error: error, stackTrace: stackTrace);
    } finally {
      isLoadingMore = false;
      update([historyId]);
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    sleepController.dispose();
    notesController.dispose();
    super.onClose();
  }
}

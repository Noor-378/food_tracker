import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/services/unit_converter.dart';
import '../../app/core/utils/body_format.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/body_tracking.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/weight_repository.dart';

class WeightInput {
  const WeightInput({this.id, required this.value, required this.at, this.notes});

  final int? id;
  final String value;
  final DateTime at;
  final String? notes;
}

class WeightController extends GetxController {
  WeightController({
    required this._weight,
    required this._profile,
    required this._settings,
    required this._notifier,
    DateTime Function()? clock,
    this.pageSize = 50,
  }) : _clock = clock ?? DateTime.now;

  static const String summaryId = 'summary';
  static const String chartId = 'chart';
  static const String listId = 'list';
  static const List<ChartRange> ranges = [ChartRange.month, ChartRange.quarter, ChartRange.year];

  final WeightRepository _weight;
  final ProfileRepository _profile;
  final AppSettingsRepository _settings;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final int pageSize;

  bool isLoading = true;
  String? errorKey;
  WeightUnit unit = WeightUnit.kilogram;
  LengthUnit lengthUnit = LengthUnit.centimeter;
  UserProfile profile = UserProfile.empty;
  WeightSummary summary = const WeightSummary();
  ChartRange range = ChartRange.quarter;
  List<DailyValue> chartPoints = const [];
  List<WeightLog> logs = const [];
  bool hasMore = false;
  bool isLoadingMore = false;
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;
  int _chartGeneration = 0;

  int get todayKey => DayKey.today(now: _clock());

  int get rangeStart => DayKey.addDays(todayKey, -(range.days - 1));

  BmiResult? get bmi => BodyMetrics.bmi(weightKg: summary.latest?.weightKg, heightCm: profile.heightCm);

  DateTime get now => _clock();

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.weight || change == DataChange.settings) unawaited(load(showLoading: false));
    });
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([summaryId, listId]);
    }
    try {
      final (loadedUnit, loadedLengthUnit, loadedProfile) =
          await (_settings.weightUnit(), _settings.lengthUnit(), _profile.get()).wait;
      final (loadedSummary, page) =
          await (_weight.summary(targetWeightKg: loadedProfile.targetWeightKg), _weight.recent(limit: pageSize + 1)).wait;
      if (generation != _generation) return;
      unit = loadedUnit;
      lengthUnit = loadedLengthUnit;
      profile = loadedProfile;
      summary = loadedSummary;
      logs = page.take(pageSize).toList(growable: false);
      hasMore = page.length > pageSize;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([summaryId, listId]);
      }
    }
    await loadChart();
  }

  Future<void> loadChart() async {
    final generation = ++_chartGeneration;
    try {
      final points = await _weight.dailyLatest(rangeStart, todayKey);
      if (generation != _chartGeneration) return;
      chartPoints = points;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'loadChart', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _chartGeneration) update([chartId]);
    }
  }

  void setRange(ChartRange value) {
    if (value == range) return;
    range = value;
    update([chartId]);
    unawaited(loadChart());
  }

  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore) return;
    isLoadingMore = true;
    update([listId]);
    try {
      final page = await _weight.recent(limit: pageSize + 1, offset: logs.length);
      logs = [...logs, ...page.take(pageSize)];
      hasMore = page.length > pageSize;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'loadMore', error: error, stackTrace: stackTrace);
    } finally {
      isLoadingMore = false;
      update([listId]);
    }
  }

  double displayWeight(double kilograms) => UnitConverter.round(UnitConverter.kilogramsTo(kilograms, unit));

  String? validateWeight(String? value) {
    final error = Validators.requiredPositive(value, max: 10000);
    if (error != null) return error;
    final kilograms = UnitConverter.toKilograms(Validators.parseNumber(value)!, unit);
    if (kilograms < BodyMetrics.minWeightKg || kilograms > BodyMetrics.maxWeightKg) return 'validation_weight_range';
    return null;
  }

  String? validateOptionalWeight(String? value) =>
      (value == null || value.trim().isEmpty) ? null : validateWeight(value);

  String? validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final error = Validators.requiredPositive(value, max: 10000);
    if (error != null) return error;
    final centimeters = UnitConverter.toCentimeters(Validators.parseNumber(value)!, lengthUnit);
    if (centimeters < BodyMetrics.minHeightCm || centimeters > BodyMetrics.maxHeightCm) return 'validation_height_range';
    return null;
  }

  String? validateDate(DateTime value) => value.isAfter(_clock()) ? 'validation_future_date' : null;

  Future<bool> saveLog(WeightInput input) async {
    if (validateWeight(input.value) != null || validateDate(input.at) != null) return false;
    final log = WeightLog.at(
      id: input.id,
      weightKg: UnitConverter.toKilograms(Validators.parseNumber(input.value)!, unit),
      loggedAt: input.at,
      notes: input.notes,
    );
    try {
      if (input.id == null) {
        await _weight.add(log);
      } else {
        await _weight.update(log);
      }
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'saveLog', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<WeightLog?> deleteLog(WeightLog log) async {
    final id = log.id;
    if (id == null) return null;
    try {
      final deleted = await _weight.delete(id);
      if (deleted != null) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => undoDelete(deleted),
        );
      }
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'deleteLog', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(WeightLog log) async {
    try {
      await _weight.restore(log);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  String editableHeight() {
    final height = profile.heightCm;
    return height == null ? '' : BodyFormat.editableNumber(UnitConverter.centimetersTo(height, lengthUnit));
  }

  String editableTarget() {
    final target = profile.targetWeightKg;
    return target == null ? '' : BodyFormat.editableNumber(UnitConverter.kilogramsTo(target, unit));
  }

  Future<bool> saveProfile({required String height, required String target}) async {
    if (validateHeight(height) != null || validateOptionalWeight(target) != null) return false;
    final heightValue = Validators.parseNumber(height);
    final targetValue = Validators.parseNumber(target);
    try {
      await _profile.save(
        UserProfile(
          heightCm: heightValue == null ? null : UnitConverter.toCentimeters(heightValue, lengthUnit),
          targetWeightKg: targetValue == null ? null : UnitConverter.toKilograms(targetValue, unit),
        ),
      );
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'WeightController', function: 'saveProfile', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

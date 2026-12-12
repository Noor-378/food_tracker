import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/services/unit_converter.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/body_tracking.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/measurement_repository.dart';

class MeasurementInput {
  const MeasurementInput({
    this.id,
    required this.type,
    this.customName,
    required this.value,
    required this.at,
    this.notes,
  });

  final int? id;
  final MeasurementType type;
  final String? customName;
  final String value;
  final DateTime at;
  final String? notes;
}

mixin MeasurementEditing on GetxController {
  MeasurementRepository get measurementRepository;
  DateTime Function() get clock;
  LengthUnit get lengthUnit;
  String get logSource;

  String? validateValue(String? value) {
    final error = Validators.requiredPositive(value, max: 10000);
    if (error != null) return error;
    final centimeters = UnitConverter.toCentimeters(Validators.parseNumber(value)!, lengthUnit);
    if (centimeters > MeasurementRepository.maxValueCm) return Validators.tooLargeKey;
    return null;
  }

  String? validateCustomName(MeasurementType type, String? value) {
    if (type != MeasurementType.custom) return null;
    return Validators.requiredText(value, maxLength: MeasurementRepository.maxCustomNameLength);
  }

  String? validateDate(DateTime value) => value.isAfter(clock()) ? 'validation_future_date' : null;

  Future<bool> saveMeasurement(MeasurementInput input) async {
    if (validateValue(input.value) != null ||
        validateCustomName(input.type, input.customName) != null ||
        validateDate(input.at) != null) {
      return false;
    }
    final measurement = BodyMeasurement.at(
      id: input.id,
      type: input.type,
      customName: input.type == MeasurementType.custom ? input.customName?.trim() : null,
      valueCm: UnitConverter.toCentimeters(Validators.parseNumber(input.value)!, lengthUnit),
      measuredAt: input.at,
      notes: input.notes,
    );
    try {
      if (input.id == null) {
        await measurementRepository.add(measurement);
      } else {
        await measurementRepository.update(measurement);
      }
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: logSource, function: 'saveMeasurement', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<BodyMeasurement?> deleteMeasurement(BodyMeasurement measurement) async {
    final id = measurement.id;
    if (id == null) return null;
    try {
      final deleted = await measurementRepository.delete(id);
      if (deleted != null) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => undoDelete(deleted),
        );
      }
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: logSource, function: 'deleteMeasurement', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(BodyMeasurement measurement) async {
    try {
      await measurementRepository.restore(measurement);
    } catch (error, stackTrace) {
      AppLogger.error(source: logSource, function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }
}

class MeasurementsController extends GetxController with MeasurementEditing {
  MeasurementsController({
    required this._measurements,
    required this._settings,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String listId = 'list';

  final MeasurementRepository _measurements;
  final AppSettingsRepository _settings;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  @override
  LengthUnit lengthUnit = LengthUnit.centimeter;
  List<MeasurementLatest> latest = const [];
  List<String> customNames = const [];
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  @override
  MeasurementRepository get measurementRepository => _measurements;

  @override
  DateTime Function() get clock => _clock;

  @override
  String get logSource => 'MeasurementsController';

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.measurements || change == DataChange.settings) unawaited(load(showLoading: false));
    });
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([listId]);
    }
    try {
      final (unit, loadedLatest, names) =
          await (_settings.lengthUnit(), _measurements.latestPerSeries(), _measurements.customNames()).wait;
      if (generation != _generation) return;
      lengthUnit = unit;
      latest = loadedLatest;
      customNames = names;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MeasurementsController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([listId]);
      }
    }
  }

  void openHistory(MeasurementSeries series) => Get.toNamed(AppRoutes.measurementHistory, arguments: series);

  void openCompare() => Get.toNamed(AppRoutes.measurementCompare);

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

class MeasurementHistoryController extends GetxController with MeasurementEditing {
  MeasurementHistoryController({
    required this.series,
    required this._measurements,
    required this._settings,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String bodyId = 'body';

  final MeasurementSeries series;
  final MeasurementRepository _measurements;
  final AppSettingsRepository _settings;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  @override
  LengthUnit lengthUnit = LengthUnit.centimeter;
  List<BodyMeasurement> history = const [];
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  @override
  MeasurementRepository get measurementRepository => _measurements;

  @override
  DateTime Function() get clock => _clock;

  @override
  String get logSource => 'MeasurementHistoryController';

  List<DailyValue> get chartPoints {
    final byDay = <int, double>{};
    for (final measurement in history.reversed) {
      byDay[measurement.dayKey] = measurement.valueCm;
    }
    return [for (final entry in byDay.entries) DailyValue(entry.key, entry.value)];
  }

  int get chartStart => history.isEmpty ? DayKey.today(now: _clock()) : history.last.dayKey;

  int get chartEnd => history.isEmpty ? DayKey.today(now: _clock()) : history.first.dayKey;

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.measurements || change == DataChange.settings) unawaited(load(showLoading: false));
    });
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([bodyId]);
    }
    try {
      final (unit, items) = await (_settings.lengthUnit(), _measurements.history(series)).wait;
      if (generation != _generation) return;
      lengthUnit = unit;
      history = items;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MeasurementHistoryController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([bodyId]);
      }
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

class MeasurementCompareController extends GetxController {
  MeasurementCompareController({
    required this._measurements,
    required this._settings,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String bodyId = 'body';
  static const int defaultGapDays = 30;

  final MeasurementRepository _measurements;
  final AppSettingsRepository _settings;
  final DateTime Function() _clock;

  late int firstDayKey;
  late int secondDayKey;
  bool isLoading = true;
  String? errorKey;
  LengthUnit lengthUnit = LengthUnit.centimeter;
  List<MeasurementComparison> rows = const [];
  int _generation = 0;

  int get todayKey => DayKey.today(now: _clock());

  @override
  void onInit() {
    super.onInit();
    secondDayKey = todayKey;
    firstDayKey = DayKey.addDays(secondDayKey, -defaultGapDays);
    load();
  }

  Future<void> load() async {
    final generation = ++_generation;
    isLoading = true;
    update([bodyId]);
    try {
      final (unit, comparison) =
          await (_settings.lengthUnit(), _measurements.compare(firstDayKey, secondDayKey)).wait;
      if (generation != _generation) return;
      lengthUnit = unit;
      rows = comparison;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MeasurementCompareController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([bodyId]);
      }
    }
  }

  void setFirstDay(int dayKey) {
    if (dayKey == firstDayKey || dayKey > todayKey) return;
    firstDayKey = dayKey;
    unawaited(load());
  }

  void setSecondDay(int dayKey) {
    if (dayKey == secondDayKey || dayKey > todayKey) return;
    secondDayKey = dayKey;
    unawaited(load());
  }

  void swap() {
    final first = firstDayKey;
    firstDayKey = secondDayKey;
    secondDayKey = first;
    unawaited(load());
  }
}

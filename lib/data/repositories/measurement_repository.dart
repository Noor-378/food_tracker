import 'package:drift/drift.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../../app/core/services/unit_converter.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/body_tracking.dart';

class MeasurementRepository {
  MeasurementRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const double maxValueCm = 500;
  static const int maxCustomNameLength = 40;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  BodyMeasurement _fromRow(BodyMeasurementRow row) => BodyMeasurement(
        id: row.id,
        type: row.typeKey,
        customName: row.customName,
        valueCm: row.valueCm,
        measuredAt: fromEpochMillis(row.measuredAt),
        dayKey: row.dayKey,
        notes: row.notes,
      );

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  BodyMeasurementsCompanion _toCompanion(BodyMeasurement measurement, int now) {
    if (measurement.valueCm <= 0 || measurement.valueCm > maxValueCm || measurement.valueCm.isNaN) {
      throw ArgumentError.value(measurement.valueCm, 'valueCm', 'Out of range');
    }
    final customName = measurement.type == MeasurementType.custom ? _clean(measurement.customName) : null;
    if (measurement.type == MeasurementType.custom &&
        (customName == null || customName.length > maxCustomNameLength)) {
      throw ArgumentError.value(measurement.customName, 'customName', 'Custom measurements need a name');
    }
    return BodyMeasurementsCompanion(
      typeKey: Value(measurement.type),
      customName: Value(customName),
      valueCm: Value(UnitConverter.round(measurement.valueCm, decimals: 2)),
      measuredAt: Value(toEpochMillis(measurement.measuredAt)),
      dayKey: Value(measurement.dayKey),
      notes: Value(_clean(measurement.notes)),
      updatedAt: Value(now),
    );
  }

  Expression<bool> _seriesFilter($BodyMeasurementsTable table, MeasurementSeries series) {
    final typeMatches = table.typeKey.equalsValue(series.type);
    if (series.type != MeasurementType.custom) return typeMatches;
    return typeMatches & table.customName.equals(series.customName ?? '');
  }

  Future<int> add(BodyMeasurement measurement) async {
    final now = _now;
    final id = await _database
        .into(_database.bodyMeasurements)
        .insert(_toCompanion(measurement, now).copyWith(createdAt: Value(now)));
    _notifier.notify(DataChange.measurements);
    return id;
  }

  Future<void> update(BodyMeasurement measurement) async {
    final id = measurement.id;
    if (id == null) throw ArgumentError('Measurement id is required for update');
    final updated = await (_database.update(_database.bodyMeasurements)..where((table) => table.id.equals(id)))
        .write(_toCompanion(measurement, _now));
    if (updated == 0) throw StateError('Measurement $id no longer exists');
    _notifier.notify(DataChange.measurements);
  }

  Future<BodyMeasurement?> delete(int id) async {
    final deleted = await _database.transaction(() async {
      final row = await (_database.select(_database.bodyMeasurements)..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return null;
      await (_database.delete(_database.bodyMeasurements)..where((table) => table.id.equals(id))).go();
      return _fromRow(row);
    });
    if (deleted != null) _notifier.notify(DataChange.measurements);
    return deleted;
  }

  Future<void> restore(BodyMeasurement measurement) async {
    final now = _now;
    await _database.into(_database.bodyMeasurements).insert(
          _toCompanion(measurement, now).copyWith(id: Value.absentIfNull(measurement.id), createdAt: Value(now)),
          mode: InsertMode.insertOrIgnore,
        );
    _notifier.notify(DataChange.measurements);
  }

  Future<List<BodyMeasurement>> history(MeasurementSeries series, {int limit = 200}) async {
    final rows = await (_database.select(_database.bodyMeasurements)
          ..where((table) => _seriesFilter(table, series))
          ..orderBy([
            (table) => OrderingTerm.desc(table.measuredAt),
            (table) => OrderingTerm.desc(table.id),
          ])
          ..limit(limit))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<List<MeasurementLatest>> latestPerSeries() async {
    final rows = await _database.customSelect(
      'SELECT * FROM ('
      'SELECT m.*, ROW_NUMBER() OVER ('
      'PARTITION BY m.type_key, COALESCE(m.custom_name, \'\') '
      'ORDER BY m.measured_at DESC, m.id DESC) AS rank_in_series '
      'FROM body_measurements m) WHERE rank_in_series <= 2 '
      'ORDER BY type_key, custom_name, rank_in_series',
      readsFrom: {_database.bodyMeasurements},
    ).get();
    final bySeries = <MeasurementSeries, List<BodyMeasurement>>{};
    for (final row in rows) {
      final measurement = _fromRow(_database.bodyMeasurements.map(row.data));
      bySeries.putIfAbsent(measurement.series, () => []).add(measurement);
    }
    final result = [
      for (final values in bySeries.values)
        MeasurementLatest(latest: values.first, previous: values.length > 1 ? values[1] : null),
    ];
    result.sort((a, b) {
      final byType = a.latest.type.index.compareTo(b.latest.type.index);
      if (byType != 0) return byType;
      return (a.latest.customName ?? '').compareTo(b.latest.customName ?? '');
    });
    return result;
  }

  Future<List<String>> customNames() async {
    final name = _database.bodyMeasurements.customName;
    final rows = await (_database.selectOnly(_database.bodyMeasurements, distinct: true)
          ..addColumns([name])
          ..where(name.isNotNull())
          ..orderBy([OrderingTerm.asc(name)]))
        .get();
    return rows.map((row) => row.read(name)!).toList(growable: false);
  }

  Future<Map<MeasurementSeries, BodyMeasurement>> latestOnOrBefore(int dayKey) async {
    final rows = await _database.customSelect(
      'SELECT * FROM ('
      'SELECT m.*, ROW_NUMBER() OVER ('
      'PARTITION BY m.type_key, COALESCE(m.custom_name, \'\') '
      'ORDER BY m.measured_at DESC, m.id DESC) AS rank_in_series '
      'FROM body_measurements m WHERE m.day_key <= ?1) WHERE rank_in_series = 1',
      variables: [Variable.withInt(dayKey)],
      readsFrom: {_database.bodyMeasurements},
    ).get();
    return {
      for (final row in rows)
        _fromRow(_database.bodyMeasurements.map(row.data)).series: _fromRow(_database.bodyMeasurements.map(row.data)),
    };
  }

  Future<List<MeasurementComparison>> compare(int firstDayKey, int secondDayKey) async {
    final (first, second) = await (latestOnOrBefore(firstDayKey), latestOnOrBefore(secondDayKey)).wait;
    final series = {...first.keys, ...second.keys}.toList()
      ..sort((a, b) {
        final byType = a.type.index.compareTo(b.type.index);
        return byType != 0 ? byType : (a.customName ?? '').compareTo(b.customName ?? '');
      });
    return [
      for (final item in series) MeasurementComparison(series: item, first: first[item], second: second[item]),
    ];
  }
}

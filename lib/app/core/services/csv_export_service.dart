import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../../../data/local/food_mappers.dart';
import '../constants/app_enums.dart';
import '../database/app_database.dart';
import '../utils/day_key.dart';
import 'backup_service.dart';

enum ExportDataset {
  diary,
  water,
  weight,
  measurements;

  String get labelKey => 'export_dataset_$name';
}

enum ExportRange {
  last7(7),
  last30(30),
  last90(90),
  all(null);

  const ExportRange(this.days);

  final int? days;

  String get labelKey => 'export_range_$name';

  int? fromDayKey(int today) => days == null ? null : DayKey.addDays(today, -(days! - 1));
}

class CsvExport {
  const CsvExport({required this.file, required this.rowCount});

  final File file;
  final int rowCount;
}

class CsvExportService {
  CsvExportService(this._database, {DirectoryProvider? workDirectory})
      : _workDirectory = workDirectory ?? BackupService.defaultWorkDirectory;

  static const String mimeType = 'text/csv';
  static const String byteOrderMark = '﻿';
  static const String lineBreak = '\r\n';

  final AppDatabase _database;
  final DirectoryProvider _workDirectory;

  static String cell(Object? value) {
    if (value == null) return '';
    final text = switch (value) {
      final double number => formatNumber(number),
      _ => value.toString(),
    };
    final guarded = value is String && text.isNotEmpty && '=+-@\t\r'.contains(text[0]) ? "'$text" : text;
    final needsQuotes = guarded.contains(RegExp(r'[",\r\n]')) || guarded != guarded.trim();
    return needsQuotes ? '"${guarded.replaceAll('"', '""')}"' : guarded;
  }

  static String formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  static String encode(List<List<Object?>> rows) =>
      byteOrderMark + rows.map((row) => row.map(cell).join(',')).join(lineBreak) + lineBreak;

  static String date(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${_two(local.month)}-${_two(local.day)}';
  }

  static String time(DateTime value) {
    final local = value.toLocal();
    return '${_two(local.hour)}:${_two(local.minute)}';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String fileNameFor(ExportDataset dataset, int? fromDayKey, int toDayKey) =>
      'food_tracker_${dataset.name}_${fromDayKey ?? 'all'}_$toDayKey.csv';

  Future<List<List<Object?>>> rowsFor(ExportDataset dataset, {int? fromDayKey, required int toDayKey}) =>
      switch (dataset) {
        ExportDataset.diary => _diaryRows(fromDayKey, toDayKey),
        ExportDataset.water => _waterRows(fromDayKey, toDayKey),
        ExportDataset.weight => _weightRows(fromDayKey, toDayKey),
        ExportDataset.measurements => _measurementRows(fromDayKey, toDayKey),
      };

  Future<CsvExport?> export(ExportDataset dataset, {int? fromDayKey, required int toDayKey}) async {
    final rows = await rowsFor(dataset, fromDayKey: fromDayKey, toDayKey: toDayKey);
    if (rows.length <= 1) return null;
    final directory = await _workDirectory();
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, fileNameFor(dataset, fromDayKey, toDayKey)));
    await file.writeAsString(encode(rows), encoding: utf8, flush: true);
    return CsvExport(file: file, rowCount: rows.length - 1);
  }

  Expression<bool> _inRange(GeneratedColumn<int> dayKey, int? fromDayKey, int toDayKey) =>
      fromDayKey == null ? dayKey.isSmallerOrEqualValue(toDayKey) : dayKey.isBetweenValues(fromDayKey, toDayKey);

  Future<List<List<Object?>>> _diaryRows(int? fromDayKey, int toDayKey) async {
    final table = _database.foodEntries;
    final rows = await (_database.select(table)
          ..where((entry) => _inRange(entry.dayKey, fromDayKey, toDayKey))
          ..orderBy([(entry) => OrderingTerm.asc(entry.consumedAt), (entry) => OrderingTerm.asc(entry.id)]))
        .get();
    return [
      [
        'csv_date'.tr,
        'csv_time'.tr,
        'csv_meal'.tr,
        'csv_food'.tr,
        'csv_quantity'.tr,
        'csv_unit'.tr,
        'csv_portion'.tr,
        'csv_calories'.tr,
        'csv_protein'.tr,
        'csv_carbs'.tr,
        'csv_fat'.tr,
        'csv_fiber'.tr,
        'csv_sugar'.tr,
        'csv_sodium'.tr,
        'csv_cholesterol'.tr,
        'csv_notes'.tr,
      ],
      for (final row in rows)
        [
          date(fromEpochMillis(row.consumedAt)),
          time(fromEpochMillis(row.consumedAt)),
          row.mealType?.labelKey.tr,
          row.title,
          row.consumedQuantity,
          row.consumedUnit?.labelKey.tr,
          row.portionDescription,
          row.caloriesTotal,
          row.proteinTotal,
          row.carbsTotal,
          row.fatTotal,
          row.fiberTotal,
          row.sugarTotal,
          row.sodiumTotal,
          row.cholesterolTotal,
          row.notes,
        ],
    ];
  }

  Future<List<List<Object?>>> _waterRows(int? fromDayKey, int toDayKey) async {
    final table = _database.waterLogs;
    final rows = await (_database.select(table)
          ..where((log) => _inRange(log.dayKey, fromDayKey, toDayKey))
          ..orderBy([(log) => OrderingTerm.asc(log.loggedAt), (log) => OrderingTerm.asc(log.id)]))
        .get();
    return [
      ['csv_date'.tr, 'csv_time'.tr, 'csv_water_ml'.tr],
      for (final row in rows)
        [date(fromEpochMillis(row.loggedAt)), time(fromEpochMillis(row.loggedAt)), row.amountMl],
    ];
  }

  Future<List<List<Object?>>> _weightRows(int? fromDayKey, int toDayKey) async {
    final table = _database.weightLogs;
    final rows = await (_database.select(table)
          ..where((log) => _inRange(log.dayKey, fromDayKey, toDayKey))
          ..orderBy([(log) => OrderingTerm.asc(log.loggedAt), (log) => OrderingTerm.asc(log.id)]))
        .get();
    return [
      ['csv_date'.tr, 'csv_time'.tr, 'csv_weight_kg'.tr, 'csv_notes'.tr],
      for (final row in rows)
        [date(fromEpochMillis(row.loggedAt)), time(fromEpochMillis(row.loggedAt)), row.weightKg, row.notes],
    ];
  }

  Future<List<List<Object?>>> _measurementRows(int? fromDayKey, int toDayKey) async {
    final table = _database.bodyMeasurements;
    final rows = await (_database.select(table)
          ..where((measurement) => _inRange(measurement.dayKey, fromDayKey, toDayKey))
          ..orderBy([
            (measurement) => OrderingTerm.asc(measurement.measuredAt),
            (measurement) => OrderingTerm.asc(measurement.id),
          ]))
        .get();
    return [
      ['csv_date'.tr, 'csv_time'.tr, 'csv_measurement'.tr, 'csv_value_cm'.tr, 'csv_notes'.tr],
      for (final row in rows)
        [
          date(fromEpochMillis(row.measuredAt)),
          time(fromEpochMillis(row.measuredAt)),
          row.typeKey == MeasurementType.custom ? row.customName : row.typeKey.labelKey.tr,
          row.valueCm,
          row.notes,
        ],
    ];
  }
}

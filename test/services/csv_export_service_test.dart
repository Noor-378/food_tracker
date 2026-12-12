import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/csv_export_service.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
  });

  test('cells are quoted, protected against formulas and never turn missing values into 0', () {
    expect(CsvExportService.cell(null), '');
    expect(CsvExportService.cell('plain'), 'plain');
    expect(CsvExportService.cell('a,b'), '"a,b"');
    expect(CsvExportService.cell('say "hi"'), '"say ""hi"""');
    expect(CsvExportService.cell('line\nbreak'), '"line\nbreak"');
    expect(CsvExportService.cell(' padded'), '" padded"');
    expect(CsvExportService.cell('=SUM(A1)'), "'=SUM(A1)");
    expect(CsvExportService.cell('+1'), "'+1");
    expect(CsvExportService.cell('@x'), "'@x");
    expect(CsvExportService.cell(-2.5), '-2.5');
    expect(CsvExportService.cell(150.0), '150');
    expect(CsvExportService.cell(0.0), '0');
    expect(CsvExportService.cell(12.345), '12.35');
    expect(CsvExportService.cell(12.10), '12.1');
    expect(CsvExportService.cell(7), '7');
    expect(CsvExportService.cell('شوفان بالحليب'), 'شوفان بالحليب');
  });

  test('a file starts with a byte order mark and uses CRLF line endings', () {
    final text = CsvExportService.encode([
      ['A', 'B'],
      ['1', null],
    ]);
    expect(text, '﻿A,B\r\n1,\r\n');
    expect(utf8.encode(text).take(3), [0xEF, 0xBB, 0xBF]);
    expect(CsvExportService.date(DateTime(2026, 1, 5, 7, 3)), '2026-01-05');
    expect(CsvExportService.time(DateTime(2026, 1, 5, 7, 3)), '07:03');
    expect(CsvExportService.fileNameFor(ExportDataset.water, null, 20261211), 'food_tracker_water_all_20261211.csv');
    expect(ExportRange.last7.fromDayKey(20261211), 20261205);
    expect(ExportRange.last30.fromDayKey(20261211), 20261112);
    expect(ExportRange.all.fromDayKey(20261211), isNull);
  });

  test('the diary export lists entries in time order with empty cells for unknown nutrition', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry(title: 'Dinner, late', at: DateTime(2026, 12, 10, 20, 15), mealType: MealType.dinner));
    await environment.entries.add(sampleEntry(title: 'سلطة', at: DateTime(2026, 12, 10, 8), calories: null, protein: null, mealType: null));
    await environment.entries.add(sampleEntry(title: 'Too old', at: DateTime(2026, 11, 1, 8)));

    final rows = await environment.csvService.rowsFor(ExportDataset.diary, fromDayKey: 20261205, toDayKey: 20261211);
    expect(rows.first.take(4), ['Date', 'Time', 'Meal', 'Food']);
    expect(rows, hasLength(3));
    expect(rows[1].take(4), ['2026-12-10', '08:00', null, 'سلطة']);
    expect(rows[1][7], isNull);
    expect(rows[2].take(4), ['2026-12-10', '20:15', 'Dinner', 'Dinner, late']);
    expect(rows[2][7], 150);

    final export = (await environment.csvService.export(ExportDataset.diary, fromDayKey: 20261205, toDayKey: 20261211))!;
    expect(export.rowCount, 2);
    expect(p.basename(export.file.path), 'food_tracker_diary_20261205_20261211.csv');
    final bytes = export.file.readAsBytesSync();
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final lines = utf8.decode(bytes.skip(3).toList()).split('\r\n');
    expect(lines[1], startsWith('2026-12-10,08:00,,سلطة,'));
    expect(lines[1], contains(',,,,,,,,'));
    expect(lines[2], startsWith('2026-12-10,20:15,Dinner,"Dinner, late",'));
  });

  test('water, weight and measurement exports use metric units and respect the period', () async {
    final environment = await TestEnvironment.create();
    environment.waterClock = () => DateTime(2026, 12, 11, 9, 30);
    await environment.water.add(250);
    await environment.weight.add(WeightLog.at(weightKg: 80.25, loggedAt: DateTime(2026, 12, 11, 7), notes: 'morning'));
    await environment.measurements.add(
      BodyMeasurement.at(type: MeasurementType.waist, valueCm: 90, measuredAt: DateTime(2026, 12, 9, 7)),
    );
    await environment.measurements.add(
      BodyMeasurement.at(type: MeasurementType.custom, customName: 'Wrist', valueCm: 16.5, measuredAt: DateTime(2026, 12, 9, 7)),
    );

    final water = await environment.csvService.rowsFor(ExportDataset.water, toDayKey: 20261211);
    expect(water, [
      ['Date', 'Time', 'Water (ml)'],
      ['2026-12-11', '09:30', 250],
    ]);
    final weight = await environment.csvService.rowsFor(ExportDataset.weight, toDayKey: 20261211);
    expect(weight[1], ['2026-12-11', '07:00', 80.25, 'morning']);
    final measurements = await environment.csvService.rowsFor(ExportDataset.measurements, toDayKey: 20261211);
    expect(measurements.skip(1).map((row) => row[2]), unorderedEquals(['Waist', 'Wrist']));
    expect(await environment.csvService.rowsFor(ExportDataset.water, toDayKey: 20261210), hasLength(1));
    expect(await environment.csvService.export(ExportDataset.water, toDayKey: 20261210), isNull);
  });

  test('headers follow the app language', () async {
    Get.locale = const Locale('ar', 'SA');
    final environment = await TestEnvironment.create();
    final rows = await environment.csvService.rowsFor(ExportDataset.water, toDayKey: 20261211);
    expect(rows.single, ['التاريخ', 'الوقت', 'الماء (ml)']);
  });
}

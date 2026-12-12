import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';

void main() {
  group('DayKey', () {
    test('converts a local date to yyyymmdd', () {
      expect(DayKey.fromDate(DateTime(2026, 3, 7, 23, 59)), 20260307);
      expect(DayKey.fromDate(DateTime(2026, 12, 31)), 20261231);
    });

    test('converts UTC instants using the local calendar day', () {
      final utc = DateTime.utc(2026, 6, 1, 12);
      expect(DayKey.fromDate(utc), DayKey.fromDate(utc.toLocal()));
    });

    test('round trips through toDate', () {
      expect(DayKey.toDate(20240229), DateTime(2024, 2, 29));
      expect(DayKey.fromDate(DayKey.toDate(20261115)), 20261115);
    });

    test('validates real calendar days only', () {
      expect(DayKey.isValid(20240229), isTrue);
      expect(DayKey.isValid(20230229), isFalse);
      expect(DayKey.isValid(20261301), isFalse);
      expect(DayKey.isValid(20260100), isFalse);
      expect(DayKey.isValid(20260431), isFalse);
      expect(DayKey.isValid(0), isFalse);
    });

    test('toDate rejects invalid keys', () {
      expect(() => DayKey.toDate(20261332), throwsArgumentError);
    });

    test('addDays crosses month and year boundaries', () {
      expect(DayKey.addDays(20261231, 1), 20270101);
      expect(DayKey.addDays(20260301, -1), 20260228);
      expect(DayKey.addDays(20240301, -1), 20240229);
      expect(DayKey.addDays(20260115, 0), 20260115);
    });

    test('daysBetween counts calendar days in both directions', () {
      expect(DayKey.daysBetween(20260101, 20260131), 30);
      expect(DayKey.daysBetween(20260131, 20260101), -30);
      expect(DayKey.daysBetween(20260325, 20260330), 5);
    });

    test('today uses the provided clock', () {
      expect(DayKey.today(now: DateTime(2026, 8, 9, 1)), 20260809);
    });

    test('day boundaries span exactly one calendar day', () {
      expect(DayKey.startOfDayLocal(20260809), DateTime(2026, 8, 9));
      expect(DayKey.endOfDayLocalExclusive(20260809), DateTime(2026, 8, 10));
    });
  });
}

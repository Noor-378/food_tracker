import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/date_range.dart';

void main() {
  group('DayRange', () {
    test('rejects an end before the start and invalid keys', () {
      expect(() => DayRange(20260110, 20260109), throwsArgumentError);
      expect(() => DayRange(20260230, 20260301), throwsArgumentError);
    });

    test('today is a single day', () {
      final range = DayRange.today(now: DateTime(2026, 5, 20, 18));
      expect(range, DayRange(20260520, 20260520));
      expect(range.lengthInDays, 1);
    });

    test('thisWeek starts on Saturday by default', () {
      final range = DayRange.thisWeek(now: DateTime(2026, 12, 11));
      expect(range, DayRange(20261205, 20261211));
      expect(range.lengthInDays, 7);
    });

    test('thisWeek supports a Monday week start', () {
      final range = DayRange.thisWeek(now: DateTime(2026, 12, 13), firstWeekday: DateTime.monday);
      expect(range, DayRange(20261207, 20261213));
    });

    test('thisWeek on the first weekday starts the same day', () {
      final range = DayRange.thisWeek(now: DateTime(2026, 12, 12));
      expect(range.startDayKey, 20261212);
    });

    test('thisMonth covers the whole month including leap February', () {
      expect(DayRange.thisMonth(now: DateTime(2024, 2, 10)), DayRange(20240201, 20240229));
      expect(DayRange.thisMonth(now: DateTime(2026, 12, 31)).lengthInDays, 31);
    });

    test('lastDays ends today and has the requested length', () {
      final range = DayRange.lastDays(7, now: DateTime(2026, 1, 3));
      expect(range, DayRange(20251228, 20260103));
      expect(() => DayRange.lastDays(0), throwsArgumentError);
    });

    test('previousEquivalent has equal length and ends the day before', () {
      final week = DayRange(20261205, 20261211);
      expect(week.previousEquivalent(), DayRange(20261128, 20261204));

      final custom = DayRange(20260301, 20260310);
      final previous = custom.previousEquivalent();
      expect(previous, DayRange(20260219, 20260228));
      expect(previous.lengthInDays, custom.lengthInDays);
    });

    test('previousEquivalent of a month uses the same number of days', () {
      final march = DayRange(20260301, 20260331);
      expect(march.previousEquivalent(), DayRange(20260129, 20260228));
    });

    test('contains and days iterate inclusively', () {
      final range = DayRange(20261230, 20270102);
      expect(range.contains(20261230), isTrue);
      expect(range.contains(20270102), isTrue);
      expect(range.contains(20270103), isFalse);
      expect(range.days.toList(), [20261230, 20261231, 20270101, 20270102]);
    });
  });
}

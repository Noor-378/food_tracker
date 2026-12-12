import 'day_key.dart';

enum DateRangePreset { today, thisWeek, thisMonth, custom }

class DayRange {
  DayRange(this.startDayKey, this.endDayKey) {
    if (!DayKey.isValid(startDayKey) || !DayKey.isValid(endDayKey)) {
      throw ArgumentError('Invalid day keys: $startDayKey - $endDayKey');
    }
    if (endDayKey < startDayKey) {
      throw ArgumentError('End day $endDayKey is before start day $startDayKey');
    }
  }

  factory DayRange.single(int dayKey) => DayRange(dayKey, dayKey);

  factory DayRange.today({DateTime? now}) => DayRange.single(DayKey.today(now: now));

  factory DayRange.thisWeek({DateTime? now, int firstWeekday = DateTime.saturday}) {
    final current = now ?? DateTime.now();
    final offset = (current.weekday - firstWeekday + 7) % 7;
    final start = DateTime(current.year, current.month, current.day - offset);
    final end = DateTime(start.year, start.month, start.day + 6);
    return DayRange(DayKey.fromDate(start), DayKey.fromDate(end));
  }

  factory DayRange.thisMonth({DateTime? now}) {
    final current = now ?? DateTime.now();
    final start = DateTime(current.year, current.month, 1);
    final end = DateTime(current.year, current.month + 1, 0);
    return DayRange(DayKey.fromDate(start), DayKey.fromDate(end));
  }

  factory DayRange.lastDays(int days, {DateTime? now}) {
    if (days < 1) {
      throw ArgumentError.value(days, 'days', 'Must be at least 1');
    }
    final end = DayKey.today(now: now);
    return DayRange(DayKey.addDays(end, -(days - 1)), end);
  }

  final int startDayKey;
  final int endDayKey;

  int get lengthInDays => DayKey.daysBetween(startDayKey, endDayKey) + 1;

  DayRange previousEquivalent() {
    final previousEnd = DayKey.addDays(startDayKey, -1);
    final previousStart = DayKey.addDays(previousEnd, -(lengthInDays - 1));
    return DayRange(previousStart, previousEnd);
  }

  bool contains(int dayKey) => dayKey >= startDayKey && dayKey <= endDayKey;

  Iterable<int> get days sync* {
    var current = startDayKey;
    while (current <= endDayKey) {
      yield current;
      current = DayKey.addDays(current, 1);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is DayRange && other.startDayKey == startDayKey && other.endDayKey == endDayKey;

  @override
  int get hashCode => Object.hash(startDayKey, endDayKey);

  @override
  String toString() => 'DayRange($startDayKey - $endDayKey)';
}

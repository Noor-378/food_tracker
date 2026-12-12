abstract final class DayKey {
  static int fromDate(DateTime date) {
    final local = date.isUtc ? date.toLocal() : date;
    return local.year * 10000 + local.month * 100 + local.day;
  }

  static DateTime toDate(int dayKey) {
    if (!isValid(dayKey)) {
      throw ArgumentError.value(dayKey, 'dayKey', 'Invalid day key');
    }
    return DateTime(dayKey ~/ 10000, (dayKey ~/ 100) % 100, dayKey % 100);
  }

  static bool isValid(int dayKey) {
    final year = dayKey ~/ 10000;
    final month = (dayKey ~/ 100) % 100;
    final day = dayKey % 100;
    if (year < 1900 || year > 9999 || month < 1 || month > 12 || day < 1) {
      return false;
    }
    return day <= DateTime(year, month + 1, 0).day;
  }

  static int today({DateTime? now}) => fromDate(now ?? DateTime.now());

  static int addDays(int dayKey, int days) {
    final date = toDate(dayKey);
    return fromDate(DateTime(date.year, date.month, date.day + days));
  }

  static int daysBetween(int fromDayKey, int toDayKey) {
    final from = toDate(fromDayKey);
    final to = toDate(toDayKey);
    final fromUtc = DateTime.utc(from.year, from.month, from.day);
    final toUtc = DateTime.utc(to.year, to.month, to.day);
    return toUtc.difference(fromUtc).inDays;
  }

  static DateTime startOfDayLocal(int dayKey) => toDate(dayKey);

  static DateTime endOfDayLocalExclusive(int dayKey) => toDate(addDays(dayKey, 1));
}

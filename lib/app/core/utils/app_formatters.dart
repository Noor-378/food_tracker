import 'package:intl/intl.dart';

import '../utils/day_key.dart';

abstract final class AppFormatters {
  static String _locale = 'en';
  static final Map<String, NumberFormat> _numberFormats = {};

  static String get locale => _locale;

  static void setLocale(String languageCode) {
    if (_locale == languageCode) return;
    _locale = languageCode;
    _numberFormats.clear();
  }

  static String number(num? value, {int maxDecimals = 1, String missing = '—'}) {
    if (value == null) return missing;
    final format = _numberFormats.putIfAbsent(
      '$_locale-$maxDecimals',
      () => NumberFormat.decimalPatternDigits(locale: _locale, decimalDigits: 0)
        ..maximumFractionDigits = maxDecimals
        ..minimumFractionDigits = 0,
    );
    return format.format(value);
  }

  static String date(DateTime value) => DateFormat.yMMMd(_locale).format(value);

  static String dayKey(int dayKey) => date(DayKey.toDate(dayKey));

  static String weekdayShort(DateTime value) => DateFormat.E(_locale).format(value);

  static String monthYear(DateTime value) => DateFormat.yMMMM(_locale).format(value);

  static String time(DateTime value) => DateFormat.jm(_locale).format(value);

  static String dateTime(DateTime value) => '${date(value)} ${time(value)}';
}

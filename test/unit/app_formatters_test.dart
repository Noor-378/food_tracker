import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  tearDown(() => AppFormatters.setLocale('en'));

  test('missing numbers are shown as a placeholder instead of zero', () {
    expect(AppFormatters.number(null), '—');
    expect(AppFormatters.number(null, missing: 'n/a'), 'n/a');
    expect(AppFormatters.number(0), '0');
  });

  test('numbers respect the maximum decimals and grouping in English', () {
    AppFormatters.setLocale('en');
    expect(AppFormatters.number(1234.56), '1,234.6');
    expect(AppFormatters.number(1234.56, maxDecimals: 0), '1,235');
    expect(AppFormatters.number(12.0), '12');
  });

  test('changing locale changes the formatting output', () {
    AppFormatters.setLocale('en');
    final english = AppFormatters.dayKey(20261211);
    AppFormatters.setLocale('ar');
    final arabic = AppFormatters.dayKey(20261211);
    expect(AppFormatters.locale, 'ar');
    expect(arabic, isNot(english));
    expect(english, 'Dec 11, 2026');
  });
}

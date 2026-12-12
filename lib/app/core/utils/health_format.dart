import 'package:get/get.dart';

import 'app_formatters.dart';

abstract final class HealthFormat {
  static String _two(int value) => value.toString().padLeft(2, '0');

  static String clock(Duration value) {
    final safe = value.isNegative ? Duration.zero : value;
    return '${_two(safe.inHours)}:${_two(safe.inMinutes.remainder(60))}:${_two(safe.inSeconds.remainder(60))}';
  }

  static String duration(Duration? value) {
    if (value == null) return 'value_missing'.tr;
    final safe = value.isNegative ? Duration.zero : value;
    final hours = safe.inHours;
    final minutes = safe.inMinutes.remainder(60);
    if (hours == 0) return 'duration_minutes'.trParams({'m': AppFormatters.number(minutes)});
    if (minutes == 0) return 'duration_hours'.trParams({'h': AppFormatters.number(hours)});
    return 'duration_hours_minutes'.trParams({'h': AppFormatters.number(hours), 'm': AppFormatters.number(minutes)});
  }

  static String targetHours(int targetMinutes) => duration(Duration(minutes: targetMinutes));

  static String rating(double? value) => value == null ? 'value_missing'.tr : '${AppFormatters.number(value)} / 5';

  static String sleep(double? hours) =>
      hours == null ? 'value_missing'.tr : 'journal_hours_value'.trParams({'h': AppFormatters.number(hours)});
}

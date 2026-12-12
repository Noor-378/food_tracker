import '../../app/core/utils/day_key.dart';
import 'body_tracking.dart';

enum JournalMetric {
  hunger,
  energy,
  sleepQuality,
  mood,
  sleepHours;

  bool get isRating => this != JournalMetric.sleepHours;

  String get labelKey => 'journal_$name';
}

class JournalEntry {
  const JournalEntry({
    required this.dayKey,
    this.hunger,
    this.energy,
    this.sleepQuality,
    this.mood,
    this.sleepHours,
    this.notes,
  });

  static const int minRating = 1;
  static const int maxRating = 5;
  static const double maxSleepHours = 24;

  final int dayKey;
  final int? hunger;
  final int? energy;
  final int? sleepQuality;
  final int? mood;
  final double? sleepHours;
  final String? notes;

  double? operator [](JournalMetric metric) => switch (metric) {
        JournalMetric.hunger => hunger?.toDouble(),
        JournalMetric.energy => energy?.toDouble(),
        JournalMetric.sleepQuality => sleepQuality?.toDouble(),
        JournalMetric.mood => mood?.toDouble(),
        JournalMetric.sleepHours => sleepHours,
      };

  bool get isEmpty =>
      JournalMetric.values.every((metric) => this[metric] == null) && (notes == null || notes!.trim().isEmpty);

  bool get isValid {
    for (final rating in [hunger, energy, sleepQuality, mood]) {
      if (rating != null && (rating < minRating || rating > maxRating)) return false;
    }
    final hours = sleepHours;
    return hours == null || (hours >= 0 && hours <= maxSleepHours);
  }
}

class JournalMetricAverage {
  const JournalMetricAverage({required this.metric, required this.average, required this.dayCount});

  final JournalMetric metric;
  final double? average;
  final int dayCount;
}

class JournalTrends {
  const JournalTrends({required this.entries, required this.rangeDays});

  final List<JournalEntry> entries;
  final int rangeDays;

  int get loggedDays => entries.length;

  List<DailyValue> points(JournalMetric metric) => [
        for (final entry in entries)
          if (entry[metric] case final value?) DailyValue(entry.dayKey, value),
      ];

  JournalMetricAverage average(JournalMetric metric) {
    final values = [for (final entry in entries) ?entry[metric]];
    if (values.isEmpty) return JournalMetricAverage(metric: metric, average: null, dayCount: 0);
    final sum = values.fold<double>(0, (total, value) => total + value);
    return JournalMetricAverage(
      metric: metric,
      average: (sum / values.length * 10).roundToDouble() / 10,
      dayCount: values.length,
    );
  }
}

class FastingSession {
  const FastingSession({this.id, required this.start, this.end, required this.targetMinutes, this.notes});

  final int? id;
  final DateTime start;
  final DateTime? end;
  final int targetMinutes;
  final String? notes;

  bool get isActive => end == null;

  Duration get target => Duration(minutes: targetMinutes);

  DateTime get targetEnd => start.add(target);

  Duration elapsed(DateTime now) {
    final finish = end ?? now;
    final value = finish.difference(start);
    return value.isNegative ? Duration.zero : value;
  }

  Duration remaining(DateTime now) {
    final value = target - elapsed(now);
    return value.isNegative ? Duration.zero : value;
  }

  double progress(DateTime now) {
    if (targetMinutes <= 0) return 0;
    return (elapsed(now).inSeconds / target.inSeconds).clamp(0, 1).toDouble();
  }

  bool reachedTarget(DateTime now) => elapsed(now) >= target;

  int get endDayKey => DayKey.fromDate(end ?? start);
}

class FastingSummary {
  const FastingSummary({required this.sessions});

  final List<FastingSession> sessions;

  List<FastingSession> get _completed => sessions.where((session) => !session.isActive).toList();

  int get count => _completed.length;

  int get reachedCount => _completed.where((session) => session.reachedTarget(session.end!)).length;

  Duration? get average {
    final completed = _completed;
    if (completed.isEmpty) return null;
    final total = completed.fold<int>(0, (sum, session) => sum + session.elapsed(session.end!).inMinutes);
    return Duration(minutes: (total / completed.length).round());
  }

  Duration? get longest {
    final completed = _completed;
    if (completed.isEmpty) return null;
    return completed.map((session) => session.elapsed(session.end!)).reduce((a, b) => a > b ? a : b);
  }

  List<DailyValue> dailyHours() {
    final minutesByDay = <int, int>{};
    for (final session in _completed) {
      final key = session.endDayKey;
      minutesByDay[key] = (minutesByDay[key] ?? 0) + session.elapsed(session.end!).inMinutes;
    }
    final keys = minutesByDay.keys.toList()..sort();
    return [for (final key in keys) DailyValue(key, (minutesByDay[key]! / 60 * 10).roundToDouble() / 10)];
  }
}

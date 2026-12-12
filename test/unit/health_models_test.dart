import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/health_format.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:get/get.dart';

void main() {
  group('JournalEntry', () {
    test('reads each metric and treats a missing value as missing', () {
      const entry = JournalEntry(dayKey: 20261211, hunger: 2, mood: 5, sleepHours: 7.5);
      expect(entry[JournalMetric.hunger], 2);
      expect(entry[JournalMetric.mood], 5);
      expect(entry[JournalMetric.sleepHours], 7.5);
      expect(entry[JournalMetric.energy], isNull);
      expect(entry[JournalMetric.sleepQuality], isNull);
    });

    test('is empty only without values and without notes', () {
      expect(const JournalEntry(dayKey: 20261211).isEmpty, isTrue);
      expect(const JournalEntry(dayKey: 20261211, notes: '   ').isEmpty, isTrue);
      expect(const JournalEntry(dayKey: 20261211, notes: 'tired').isEmpty, isFalse);
      expect(const JournalEntry(dayKey: 20261211, sleepHours: 0).isEmpty, isFalse);
    });

    test('validates rating and sleep ranges', () {
      expect(const JournalEntry(dayKey: 20261211, hunger: 1, mood: 5, sleepHours: 24).isValid, isTrue);
      expect(const JournalEntry(dayKey: 20261211, hunger: 0).isValid, isFalse);
      expect(const JournalEntry(dayKey: 20261211, energy: 6).isValid, isFalse);
      expect(const JournalEntry(dayKey: 20261211, sleepHours: -1).isValid, isFalse);
      expect(const JournalEntry(dayKey: 20261211, sleepHours: 24.5).isValid, isFalse);
    });

    test('metric labels and rating flags', () {
      expect(JournalMetric.sleepQuality.labelKey, 'journal_sleepQuality');
      expect(JournalMetric.sleepHours.isRating, isFalse);
      expect(JournalMetric.mood.isRating, isTrue);
    });
  });

  group('JournalTrends', () {
    const entries = [
      JournalEntry(dayKey: 20261201, mood: 3, sleepHours: 6),
      JournalEntry(dayKey: 20261205, mood: 4),
      JournalEntry(dayKey: 20261210, mood: 4, energy: 2, sleepHours: 7.25),
    ];

    test('averages only the days that have a value', () {
      const trends = JournalTrends(entries: entries, rangeDays: 30);
      expect(trends.loggedDays, 3);
      final mood = trends.average(JournalMetric.mood);
      expect(mood.average, 3.7);
      expect(mood.dayCount, 3);
      final sleep = trends.average(JournalMetric.sleepHours);
      expect(sleep.average, 6.6);
      expect(sleep.dayCount, 2);
      expect(trends.average(JournalMetric.energy).average, 2);
    });

    test('a metric with no values has no average instead of zero', () {
      const trends = JournalTrends(entries: entries, rangeDays: 30);
      final hunger = trends.average(JournalMetric.hunger);
      expect(hunger.average, isNull);
      expect(hunger.dayCount, 0);
    });

    test('chart points skip missing days', () {
      const trends = JournalTrends(entries: entries, rangeDays: 30);
      expect(trends.points(JournalMetric.sleepHours), const [DailyValue(20261201, 6), DailyValue(20261210, 7.25)]);
      expect(trends.points(JournalMetric.hunger), isEmpty);
    });
  });

  group('FastingSession', () {
    final start = DateTime(2026, 12, 10, 20);

    test('tracks elapsed, remaining and progress while active', () {
      final session = FastingSession(start: start, targetMinutes: 16 * 60);
      final now = DateTime(2026, 12, 11, 4);
      expect(session.isActive, isTrue);
      expect(session.elapsed(now), const Duration(hours: 8));
      expect(session.remaining(now), const Duration(hours: 8));
      expect(session.progress(now), 0.5);
      expect(session.reachedTarget(now), isFalse);
      expect(session.targetEnd, DateTime(2026, 12, 11, 12));
    });

    test('clamps past the target and before the start', () {
      final session = FastingSession(start: start, targetMinutes: 60);
      expect(session.progress(DateTime(2026, 12, 11, 8)), 1);
      expect(session.remaining(DateTime(2026, 12, 11, 8)), Duration.zero);
      expect(session.reachedTarget(DateTime(2026, 12, 10, 21)), isTrue);
      expect(session.elapsed(DateTime(2026, 12, 10, 19)), Duration.zero);
    });

    test('a finished session stops counting at its end', () {
      final session = FastingSession(start: start, end: DateTime(2026, 12, 11, 10), targetMinutes: 16 * 60);
      expect(session.isActive, isFalse);
      expect(session.elapsed(DateTime(2026, 12, 12)), const Duration(hours: 14));
      expect(session.endDayKey, 20261211);
    });
  });

  group('FastingSummary', () {
    FastingSession done(DateTime start, Duration length, int targetHours) =>
        FastingSession(start: start, end: start.add(length), targetMinutes: targetHours * 60);

    test('summarises completed sessions only', () {
      final summary = FastingSummary(
        sessions: [
          done(DateTime(2026, 12, 1, 20), const Duration(hours: 16), 16),
          done(DateTime(2026, 12, 3, 20), const Duration(hours: 12), 16),
          done(DateTime(2026, 12, 4, 8), const Duration(hours: 2), 12),
          FastingSession(start: DateTime(2026, 12, 11, 8), targetMinutes: 60),
        ],
      );
      expect(summary.count, 3);
      expect(summary.reachedCount, 1);
      expect(summary.average, const Duration(minutes: 600));
      expect(summary.longest, const Duration(hours: 16));
      expect(summary.dailyHours(), const [DailyValue(20261202, 16), DailyValue(20261204, 14)]);
    });

    test('empty summary has no average or longest', () {
      const summary = FastingSummary(sessions: []);
      expect(summary.count, 0);
      expect(summary.average, isNull);
      expect(summary.longest, isNull);
      expect(summary.dailyHours(), isEmpty);
    });
  });

  group('HealthFormat', () {
    setUp(() {
      Get.addTranslations(AppTranslations().keys);
      Get.locale = const Locale('en', 'US');
    });

    test('clock pads hours, minutes and seconds', () {
      expect(HealthFormat.clock(const Duration(hours: 16, minutes: 5, seconds: 9)), '16:05:09');
      expect(HealthFormat.clock(const Duration(hours: 100)), '100:00:00');
      expect(HealthFormat.clock(const Duration(seconds: -5)), '00:00:00');
    });

    test('duration uses hours and minutes', () {
      expect(HealthFormat.duration(const Duration(minutes: 45)), '45 min');
      expect(HealthFormat.duration(const Duration(hours: 16)), '16 h');
      expect(HealthFormat.duration(const Duration(hours: 13, minutes: 30)), '13 h 30 min');
      expect(HealthFormat.duration(null), 'value_missing'.tr);
      expect(HealthFormat.targetHours(18 * 60), '18 h');
    });

    test('rating and sleep show missing values as missing', () {
      expect(HealthFormat.rating(3.5), '3.5 / 5');
      expect(HealthFormat.rating(null), 'value_missing'.tr);
      expect(HealthFormat.sleep(7.5), '7.5 h');
      expect(HealthFormat.sleep(null), 'value_missing'.tr);
    });
  });
}

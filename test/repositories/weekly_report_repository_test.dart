import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/date_range.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/data/models/steps.dart';
import 'package:food_tracker/data/models/weekly_report.dart';

import '../helpers/test_environment.dart';

void main() {
  test('weeks start on Saturday and shift by seven days', () {
    final week = ReportWeek.containing(testToday);
    expect(week.startDayKey, 20261205);
    expect(week.endDayKey, 20261211);
    expect(ReportWeek.containing(20261205), week);
    expect(ReportWeek.containing(20261212).startDayKey, 20261212);
    final previous = ReportWeek.shift(week, -1);
    expect(previous.startDayKey, 20261128);
    expect(previous.endDayKey, 20261204);
    expect(ReportWeek.shift(previous, 1), week);
  });

  test('weekly weight change uses the last weight before the week', () {
    const weight = WeeklyWeight(
      points: [DailyValue(20261206, 79.5), DailyValue(20261211, 79)],
      before: 80,
      targetKg: 75,
    );
    expect(weight.start, 80);
    expect(weight.end, 79);
    expect(weight.change, -1);
    expect(weight.lowest, 79);
    expect(weight.highest, 79.5);
    expect(weight.toTarget, -4);
    const single = WeeklyWeight(points: [DailyValue(20261206, 79.5)]);
    expect(single.change, isNull);
    expect(WeeklyWeight.empty.hasData, isFalse);
  });

  test('a report collects every tracker for the selected week', () async {
    final environment = await TestEnvironment.create();
    environment.healthClock = () => testNow;
    await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 10, 8), calories: 1800));
    await environment.entries.add(sampleEntry(title: 'Rice', at: DateTime(2026, 12, 11, 13), calories: 2200));
    await environment.entries.add(sampleEntry(title: 'Soup', at: DateTime(2026, 12, 11, 19), calories: null));
    await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 1, 8), calories: 1500));
    await environment.water.add(500, at: DateTime(2026, 12, 10, 9));
    await environment.water.add(750, at: DateTime(2026, 12, 11, 9));
    await environment.water.add(300, at: DateTime(2026, 12, 1, 9));
    await environment.steps.addManual(const StepEntry(dayKey: 20261209, steps: 4000));
    await environment.steps.addManual(const StepEntry(dayKey: 20261211, steps: 6000));
    await environment.steps.addManual(const StepEntry(dayKey: 20261130, steps: 2000));
    await environment.weight.add(WeightLog.at(weightKg: 80, loggedAt: DateTime(2026, 12, 1, 7)));
    await environment.weight.add(WeightLog.at(weightKg: 79.5, loggedAt: DateTime(2026, 12, 6, 7)));
    await environment.weight.add(WeightLog.at(weightKg: 79, loggedAt: DateTime(2026, 12, 11, 7)));
    final fast = await environment.fasting.start(targetMinutes: 960, at: DateTime(2026, 12, 9, 20));
    await environment.fasting.finish(fast, at: DateTime(2026, 12, 10, 12));
    await environment.journal.save(const JournalEntry(dayKey: 20261210, mood: 4));
    await environment.journal.save(const JournalEntry(dayKey: 20261201, mood: 2));

    final report = await environment.weeklyReports.forWeek(ReportWeek.containing(testToday), todayKey: testToday);

    expect(report.isCurrentWeek, isTrue);
    expect(report.isEmpty, isFalse);
    expect(report.current.trackedDays, 2);
    expect(report.previous.trackedDays, 1);
    expect(report.totalCalories, 4000);
    expect(report.bestCalorieDay?.dayKey, 20261211);
    expect(report.lowestCalorieDay?.dayKey, 20261210);
    expect(report.waterTotal, 1250);
    expect(report.previousWaterTotal, 300);
    expect(report.waterChange, 950);
    expect(report.steps.total, 10000);
    expect(report.previousStepsTotal, 2000);
    expect(report.stepsChange, 8000);
    expect(report.weight.start, 80);
    expect(report.weight.end, 79);
    expect(report.weight.change, -1);
    expect(report.fasting.count, 1);
    expect(report.fastingHours, 16);
    expect(report.previousFasting.count, 0);
    expect(report.journal.loggedDays, 1);
    expect(report.plan.hasData, isFalse);
    expect(report.topFoods, isNotEmpty);

    final rows = report.dayRows;
    expect(rows.map((row) => row.dayKey), DayRange(20261205, 20261211).days);
    final thursday = rows.firstWhere((row) => row.dayKey == 20261210);
    expect(thursday.calories, 1800);
    expect(thursday.waterMl, 500);
    final friday = rows.firstWhere((row) => row.dayKey == 20261211);
    expect(friday.steps, 6000);
    expect(friday.weightKg, 79);
    expect(friday.entryCount, 2);
    expect(rows.firstWhere((row) => row.dayKey == 20261205).isEmpty, isTrue);
  });

  test('an empty week reports no data and never invents zeros', () async {
    final environment = await TestEnvironment.create();
    final report = await environment.weeklyReports.forWeek(ReportWeek.containing(20261121), todayKey: testToday);
    expect(report.isCurrentWeek, isFalse);
    expect(report.isEmpty, isTrue);
    expect(report.totalCalories, isNull);
    expect(report.bestCalorieDay, isNull);
    expect(report.waterChange, isNull);
    expect(report.stepsChange, isNull);
    expect(report.weight.change, isNull);
  });

  test('recent weeks list the current week first', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 10, 8), calories: 1800));
    await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 1, 8), calories: 1500));
    final weeks = await environment.weeklyReports.recentWeeks(todayKey: testToday, count: 3);
    expect(weeks.map((week) => week.range.startDayKey), [20261205, 20261128, 20261121]);
    expect(weeks.map((week) => week.trackedDays), [1, 1, 0]);
    expect(weeks[0].averageCalories, 1800);
    expect(weeks[2].averageCalories, isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/steps.dart';

void main() {
  group('StepsProgress', () {
    test('reports fraction, percent and remaining steps', () {
      const progress = StepsProgress(steps: 2500, goal: 10000);
      expect(progress.fraction, 0.25);
      expect(progress.percent, 25);
      expect(progress.remaining, 7500);
      expect(progress.isReached, isFalse);
    });

    test('caps the fraction once the goal is passed', () {
      const progress = StepsProgress(steps: 12000, goal: 10000);
      expect(progress.fraction, 1);
      expect(progress.percent, 120);
      expect(progress.remaining, 0);
      expect(progress.isReached, isTrue);
    });
  });

  group('StepsStats', () {
    const stats = StepsStats(
      totals: [DailyValue(20261205, 0), DailyValue(20261206, 9000), DailyValue(20261207, 3000), DailyValue(20261208, 8000)],
      rangeDays: 7,
      goal: 8000,
    );

    test('ignores days without steps', () {
      expect(stats.trackedDays, 3);
      expect(stats.total, 20000);
      expect(stats.average, closeTo(6666.67, 0.01));
    });

    test('counts goal days and finds the best day', () {
      expect(stats.daysReached, 2);
      expect(stats.best, const DailyValue(20261206, 9000));
    });

    test('has no average without data', () {
      expect(StepsStats.empty.hasData, isFalse);
      expect(StepsStats.empty.average, isNull);
      expect(StepsStats.empty.best, isNull);
    });
  });

  test('goal validation uses the allowed range', () {
    expect(StepsSettings.isValidGoal(99), isFalse);
    expect(StepsSettings.isValidGoal(100), isTrue);
    expect(StepsSettings.isValidGoal(100000), isTrue);
    expect(StepsSettings.isValidGoal(100001), isFalse);
  });

  test('device status reads the native map', () {
    final status = StepsDeviceStatus.fromMap({'supported': true, 'permission': true, 'running': true});
    expect(status.supported, isTrue);
    expect(status.permissionGranted, isTrue);
    expect(status.notificationPermissionGranted, isFalse);
    expect(status.serviceRunning, isTrue);
  });
}

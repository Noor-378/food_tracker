import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';

void main() {
  late List<String> captured;
  late LogSink originalSink;

  setUp(() {
    captured = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = captured.add;
  });

  tearDown(() => AppLogger.sink = originalSink);

  test('error output follows the required format for controllers', () {
    final stackTrace = StackTrace.current;
    AppLogger.error(
      source: 'FoodController',
      function: 'addFood',
      error: StateError('boom'),
      stackTrace: stackTrace,
    );

    expect(captured, hasLength(1));
    final lines = captured.single.split('\n');
    expect(lines[0], '[ERROR]');
    expect(lines[1], 'Controller: FoodController');
    expect(lines[2], 'Function: addFood');
    expect(lines[3], 'Message: Bad state: boom');
    expect(lines[4], startsWith('StackTrace: '));
    expect(captured.single, contains(stackTrace.toString().split('\n').first));
  });

  test('services and repositories are labelled by their kind', () {
    expect(
      AppLogger.formatError(source: 'BackupService', function: 'f', error: 'e'),
      contains('Service: BackupService'),
    );
    expect(
      AppLogger.formatError(source: 'FoodRepository', function: 'f', error: 'e'),
      contains('Repository: FoodRepository'),
    );
  });

  test('a missing stack trace is still logged', () {
    final output = AppLogger.formatError(source: 'X', function: 'y', error: 'z');
    expect(output, contains('StackTrace: '));
  });
}

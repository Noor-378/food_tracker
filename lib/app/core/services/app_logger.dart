import 'package:flutter/foundation.dart';

typedef LogSink = void Function(String message);

abstract final class AppLogger {
  static LogSink sink = _defaultSink;

  static void _defaultSink(String message) => debugPrint(message, wrapWidth: 1024);

  static String formatError({
    required String source,
    required String function,
    required Object error,
    StackTrace? stackTrace,
  }) {
    final sourceLabel = switch (source) {
      final name when name.endsWith('Service') => 'Service',
      final name when name.endsWith('Repository') => 'Repository',
      _ => 'Controller',
    };
    return '[ERROR]\n'
        '$sourceLabel: $source\n'
        'Function: $function\n'
        'Message: $error\n'
        'StackTrace: ${stackTrace ?? StackTrace.empty}';
  }

  static void error({
    required String source,
    required String function,
    required Object error,
    StackTrace? stackTrace,
  }) {
    sink(formatError(source: source, function: function, error: error, stackTrace: stackTrace));
  }

  static void info(String source, String message) {
    if (kDebugMode) sink('[INFO] $source: $message');
  }
}

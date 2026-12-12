import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract final class AppFeedback {
  static void success(String message) => _show(message, isError: false);

  static void error(String message) => _show(message, isError: true);

  static void withAction({
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final messenger = _messenger();
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: actionLabel, onPressed: onAction),
          duration: const Duration(seconds: 5),
        ),
      );
  }

  static void _show(String message, {required bool isError}) {
    final messenger = _messenger();
    final context = Get.context;
    if (messenger == null || context == null) return;
    final scheme = Theme.of(context).colorScheme;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: isError ? scheme.onErrorContainer : null),
          ),
          backgroundColor: isError ? scheme.errorContainer : null,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  static ScaffoldMessengerState? _messenger() {
    final context = Get.context;
    if (context == null) return null;
    return ScaffoldMessenger.maybeOf(context);
  }
}

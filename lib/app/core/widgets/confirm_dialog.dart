import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.destructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool destructive;

  static Future<bool> show({
    required String title,
    required String message,
    String? confirmLabel,
    bool destructive = false,
  }) async {
    final result = await Get.dialog<bool>(
      ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel ?? 'action_confirm'.tr,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  static Future<bool> confirmDelete({String? title, String? message}) => show(
        title: title ?? 'confirm_delete_title'.tr,
        message: message ?? 'confirm_delete_message'.tr,
        confirmLabel: 'action_delete'.tr,
        destructive: true,
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Get.back<bool>(result: false),
          child: Text('action_cancel'.tr),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError)
              : null,
          onPressed: () => Get.back<bool>(result: true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

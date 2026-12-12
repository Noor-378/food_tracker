import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../body/views/body_dialogs.dart';
import '../fasting_controller.dart';
import 'widgets/active_card.dart';
import 'widgets/fasting_summary_card.dart';
import 'widgets/session_tile.dart';

class FastingView extends StatelessWidget {
  const FastingView({super.key});

  static Future<DateTime?> pickStart(BuildContext context, FastingController controller, DateTime initial) {
    return showDialog<DateTime>(
      context: context,
      builder: (_) => FastingStartDialog(initial: initial, validate: controller.validateStart, now: controller.now),
    );
  }

  @override
  Widget build(BuildContext context) {
    Get.find<FastingController>();
    return Scaffold(
      appBar: AppBar(title: Text('fasting_title'.tr)),
      body: GetBuilder<FastingController>(
        id: FastingController.historyId,
        builder: (controller) {
          final history = controller.history;
          return ListView.builder(
            key: const ValueKey('fasting_list'),
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
            itemCount: history.length + 4,
            itemBuilder: (context, index) {
              if (index == 0) return const ActiveCard();
              if (index == 1) {
                return const Padding(padding: EdgeInsets.only(top: AppSpacing.lg), child: FastingSummaryCard());
              }
              if (index == 2) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
                  child: Text('fasting_history'.tr, style: Theme.of(context).textTheme.titleMedium),
                );
              }
              if (index == history.length + 3) {
                if (controller.historyLoading) return const LoadingView();
                if (history.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text('fasting_empty'.tr, key: const ValueKey('fasting_empty'), textAlign: TextAlign.center),
                  );
                }
                if (!controller.hasMore) return const SizedBox.shrink();
                return Center(
                  child: TextButton(
                    key: const ValueKey('fasting_load_more'),
                    onPressed: controller.isLoadingMore ? null : controller.loadMore,
                    child: Text('action_load_more'.tr),
                  ),
                );
              }
              return SessionTile(session: history[index - 3], controller: controller);
            },
          );
        },
      ),
    );
  }
}

class FastingTargetDialog extends StatefulWidget {
  const FastingTargetDialog({super.key, required this.validate});

  final String? Function(String? value) validate;

  @override
  State<FastingTargetDialog> createState() => _FastingTargetDialogState();
}

class _FastingTargetDialogState extends State<FastingTargetDialog> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('fasting_custom'.tr),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('fasting_custom_field'),
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]'))],
          decoration: InputDecoration(labelText: 'fasting_target_hours'.tr, suffixText: 'unit_hours'.tr),
          validator: (value) => widget.validate(value)?.tr,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('fasting_custom_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}

class FastingStartDialog extends StatefulWidget {
  const FastingStartDialog({super.key, required this.initial, required this.validate, required this.now});

  final DateTime initial;
  final String? Function(DateTime value) validate;
  final DateTime now;

  @override
  State<FastingStartDialog> createState() => _FastingStartDialogState();
}

class _FastingStartDialogState extends State<FastingStartDialog> {
  late DateTime _value = widget.initial;
  String? _error;

  void _submit() {
    final error = widget.validate(_value);
    if (error != null) {
      setState(() => _error = error.tr);
      return;
    }
    Navigator.of(context).pop(_value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('fasting_started_at'.tr),
      content: DateTimeTile(
        value: _value,
        lastDate: widget.now,
        errorText: _error,
        onChanged: (value) => setState(() {
          _value = value;
          _error = null;
        }),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('fasting_start_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}

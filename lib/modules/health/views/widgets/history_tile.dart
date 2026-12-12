import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/confirm_dialog.dart';
import '../../../../data/models/health.dart';
import '../../journal_controller.dart';
import '../journal_view.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry, required this.controller});

  final JournalEntry entry;
  final JournalController controller;

  String _summary() {
    final parts = [
      for (final metric in JournalMetric.values)
        if (entry[metric] != null) '${metric.labelKey.tr}: ${JournalView.metricValue(entry, metric)}',
    ];
    final notes = entry.notes;
    if (notes != null) parts.add(notes);
    return parts.join(' · ');
  }

  Future<void> _delete() async {
    if (await ConfirmDialog.confirmDelete()) await controller.deleteDay(entry.dayKey);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('journal_day_${entry.dayKey}'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_note_outlined),
      title: Text(AppFormatters.dayKey(entry.dayKey)),
      subtitle: Text(_summary(), maxLines: 3, overflow: TextOverflow.ellipsis),
      onTap: () {
        controller.setDay(entry.dayKey);
        DefaultTabController.of(context).animateTo(0);
      },
      trailing: IconButton(
        key: ValueKey('journal_day_delete_${entry.dayKey}'),
        tooltip: 'action_delete'.tr,
        icon: const Icon(Icons.delete_outline),
        onPressed: _delete,
      ),
    );
  }
}

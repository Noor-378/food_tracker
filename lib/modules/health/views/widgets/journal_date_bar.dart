import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../journal_controller.dart';

class JournalDateBar extends StatelessWidget {
  const JournalDateBar({super.key});

  Future<void> _pickDate(BuildContext context, JournalController controller) async {
    final today = DayKey.toDate(controller.todayKey);
    final picked = await showDatePicker(
      context: context,
      initialDate: DayKey.toDate(controller.dayKey),
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked != null) controller.setDay(DayKey.fromDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.dateId,
      builder: (controller) {
        final isToday = controller.dayKey == controller.todayKey;
        return Row(
          children: [
            IconButton(
              key: const ValueKey('journal_prev_day'),
              tooltip: 'diary_previous_day'.tr,
              icon: const Icon(Icons.chevron_left),
              onPressed: controller.previousDay,
            ),
            Expanded(
              child: TextButton(
                key: const ValueKey('journal_pick_date'),
                onPressed: () => _pickDate(context, controller),
                child: Text(
                  isToday ? 'diary_today'.tr : AppFormatters.dayKey(controller.dayKey),
                  key: const ValueKey('journal_date_label'),
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('journal_next_day'),
              tooltip: 'diary_next_day'.tr,
              icon: const Icon(Icons.chevron_right),
              onPressed: controller.canGoNext ? controller.nextDay : null,
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../food_diary_controller.dart';

class FoodDiaryDateBar extends StatelessWidget {
  const FoodDiaryDateBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.dateId,
      builder: (controller) {
        final date = DayKey.toDate(controller.selectedDayKey);
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('diary_previous_day'),
                tooltip: 'diary_previous_day'.tr,
                onPressed: () => controller.changeDay(-1),
                icon: Icon(isRtl ? Icons.chevron_right : Icons.chevron_left),
              ),
              Expanded(
                child: TextButton(
                  key: const ValueKey('diary_date_label'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) controller.selectDate(picked);
                  },
                  child: Text(
                    controller.isToday ? 'diary_today'.tr : AppFormatters.date(date),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              if (!controller.isToday)
                TextButton(
                  key: const ValueKey('diary_go_today'),
                  onPressed: controller.goToToday,
                  child: Text('diary_today'.tr),
                ),
              IconButton(
                key: const ValueKey('diary_next_day'),
                tooltip: 'diary_next_day'.tr,
                onPressed: () => controller.changeDay(1),
                icon: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
              ),
            ],
          ),
        );
      },
    );
  }
}

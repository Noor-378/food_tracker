import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/services/image_storage_service.dart';
import '../../../../app/core/widgets/food_image.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';

class ImagePickerField extends StatelessWidget {
  const ImagePickerField({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.imageId,
      builder: (controller) {
        final path = controller.imagePath;
        return Row(
          children: [
            FoodImage(relativePath: path, width: 72, height: 72, borderRadius: AppSpacing.radius),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => controller.pickImage(ImagePickSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text('image_camera'.tr),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.pickImage(ImagePickSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text('image_gallery'.tr),
                  ),
                  if (path != null)
                    TextButton.icon(
                      onPressed: controller.removeImage,
                      icon: const Icon(Icons.delete_outline),
                      label: Text('image_remove'.tr),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/image_storage_service.dart';

class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.relativePath,
    this.width = 48,
    this.height = 48,
    this.borderRadius = 8,
  });

  final String? relativePath;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final path = relativePath;
    final placeholder = _Placeholder(width: width, height: height);
    if (path == null || !Get.isRegistered<ImageStorageService>()) {
      return ClipRRect(borderRadius: BorderRadius.circular(borderRadius), child: placeholder);
    }
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final logicalWidth = width.isFinite ? width : MediaQuery.sizeOf(context).width;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.file(
        Get.find<ImageStorageService>().resolve(path),
        width: width,
        height: height,
        fit: BoxFit.cover,
        cacheWidth: (logicalWidth * pixelRatio).round(),
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, color: scheme.onSurfaceVariant, size: height.isFinite ? height * 0.45 : 48),
    );
  }
}

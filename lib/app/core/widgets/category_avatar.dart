import 'package:flutter/material.dart';

import '../../../data/models/food_category.dart';
import '../constants/category_icons.dart';

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({super.key, required this.category, this.radius = 18});

  final FoodCategory category;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = category.colorValue == null ? scheme.primary : Color(category.colorValue!);
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.18),
      child: Icon(CategoryIcons.resolve(category.iconKey), color: color, size: radius),
    );
  }
}

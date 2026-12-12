import 'package:flutter/material.dart';

abstract final class CategoryIcons {
  static const Map<String, IconData> byKey = {
    'fast_food': Icons.fastfood_outlined,
    'homemade': Icons.home_outlined,
    'sweets': Icons.cake_outlined,
    'fruits': Icons.apple,
    'vegetables': Icons.eco_outlined,
    'drinks': Icons.local_cafe_outlined,
    'snacks': Icons.cookie_outlined,
    'other': Icons.category_outlined,
    'restaurant': Icons.restaurant_outlined,
    'breakfast': Icons.free_breakfast_outlined,
    'seafood': Icons.set_meal_outlined,
    'bakery': Icons.bakery_dining_outlined,
    'dairy': Icons.icecream_outlined,
    'meat': Icons.kebab_dining_outlined,
  };

  static const IconData fallback = Icons.category_outlined;

  static IconData resolve(String? key) => byKey[key] ?? fallback;
}

import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.water,
    required this.steps,
    required this.success,
    required this.warning,
    required this.incomplete,
  });

  static const AppColors light = AppColors(
    calories: Color(0xFFE65100),
    protein: Color(0xFFC62828),
    carbs: Color(0xFF1565C0),
    fat: Color(0xFFF9A825),
    fiber: Color(0xFF2E7D32),
    water: Color(0xFF0277BD),
    steps: Color(0xFF6A1B9A),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFEF6C00),
    incomplete: Color(0xFF757575),
  );

  static const AppColors dark = AppColors(
    calories: Color(0xFFFFB74D),
    protein: Color(0xFFEF9A9A),
    carbs: Color(0xFF90CAF9),
    fat: Color(0xFFFFE082),
    fiber: Color(0xFFA5D6A7),
    water: Color(0xFF81D4FA),
    steps: Color(0xFFCE93D8),
    success: Color(0xFFA5D6A7),
    warning: Color(0xFFFFCC80),
    incomplete: Color(0xFFBDBDBD),
  );

  final Color calories;
  final Color protein;
  final Color carbs;
  final Color fat;
  final Color fiber;
  final Color water;
  final Color steps;
  final Color success;
  final Color warning;
  final Color incomplete;

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? AppColors.light;

  @override
  AppColors copyWith({
    Color? calories,
    Color? protein,
    Color? carbs,
    Color? fat,
    Color? fiber,
    Color? water,
    Color? steps,
    Color? success,
    Color? warning,
    Color? incomplete,
  }) {
    return AppColors(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      water: water ?? this.water,
      steps: steps ?? this.steps,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      incomplete: incomplete ?? this.incomplete,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      calories: Color.lerp(calories, other.calories, t)!,
      protein: Color.lerp(protein, other.protein, t)!,
      carbs: Color.lerp(carbs, other.carbs, t)!,
      fat: Color.lerp(fat, other.fat, t)!,
      fiber: Color.lerp(fiber, other.fiber, t)!,
      water: Color.lerp(water, other.water, t)!,
      steps: Color.lerp(steps, other.steps, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      incomplete: Color.lerp(incomplete, other.incomplete, t)!,
    );
  }
}

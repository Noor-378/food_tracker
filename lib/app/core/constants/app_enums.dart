enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get labelKey => 'meal_type_$name';

  int get defaultHour => switch (this) {
        MealType.breakfast => 8,
        MealType.lunch => 13,
        MealType.snack => 16,
        MealType.dinner => 19,
      };
}

enum NutritionUnit {
  gram,
  milliliter,
  serving;

  String get labelKey => 'unit_$name';
}

enum MeasurementType {
  waist,
  chest,
  neck,
  shoulders,
  leftArm,
  rightArm,
  leftThigh,
  rightThigh,
  hips,
  calves,
  custom;

  String get labelKey => 'measurement_$name';
}

enum WeightUnit {
  kilogram,
  pound;

  String get labelKey => 'weight_unit_$name';
}

enum LengthUnit {
  centimeter,
  inch;

  String get labelKey => 'length_unit_$name';
}

enum BmiCategory {
  underweight,
  normal,
  overweight,
  obese;

  String get labelKey => 'bmi_$name';
}

enum MealPlanItemStatus { planned, consumed }

enum ReminderRepeat {
  once,
  daily,
  weekdays;

  String get labelKey => 'reminder_repeat_$name';
}

enum ReminderKind {
  water,
  meal,
  measurements,
  weight,
  mealPrep,
  custom;

  String get labelKey => 'reminder_kind_$name';
}

import '../../app/core/constants/app_enums.dart';

enum FoodFormTarget { entry, template }

enum FoodFormMode { create, edit }

class FoodFormArgs {
  const FoodFormArgs._({
    required this.target,
    required this.mode,
    this.entryId,
    this.templateId,
    this.sourceEntryId,
    this.dayKey,
    this.mealType,
  });

  const FoodFormArgs.newEntry({int? dayKey, MealType? mealType})
      : this._(target: FoodFormTarget.entry, mode: FoodFormMode.create, dayKey: dayKey, mealType: mealType);

  const FoodFormArgs.editEntry(int entryId)
      : this._(target: FoodFormTarget.entry, mode: FoodFormMode.edit, entryId: entryId);

  const FoodFormArgs.entryFromTemplate(int templateId, {int? dayKey, MealType? mealType})
      : this._(
          target: FoodFormTarget.entry,
          mode: FoodFormMode.create,
          templateId: templateId,
          dayKey: dayKey,
          mealType: mealType,
        );

  const FoodFormArgs.entryFromPrevious(int entryId, {int? dayKey, MealType? mealType})
      : this._(
          target: FoodFormTarget.entry,
          mode: FoodFormMode.create,
          sourceEntryId: entryId,
          dayKey: dayKey,
          mealType: mealType,
        );

  const FoodFormArgs.newTemplate() : this._(target: FoodFormTarget.template, mode: FoodFormMode.create);

  const FoodFormArgs.editTemplate(int templateId)
      : this._(target: FoodFormTarget.template, mode: FoodFormMode.edit, templateId: templateId);

  final FoodFormTarget target;
  final FoodFormMode mode;
  final int? entryId;
  final int? templateId;
  final int? sourceEntryId;
  final int? dayKey;
  final MealType? mealType;

  bool get isEntry => target == FoodFormTarget.entry;

  bool get isEdit => mode == FoodFormMode.edit;
}

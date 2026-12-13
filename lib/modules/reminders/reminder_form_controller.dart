import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/services/reminder_sound_gateway.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/models/reminder.dart';
import '../../data/repositories/reminder_repository.dart';

class ReminderFormController extends GetxController {
  ReminderFormController({
    required this._reminders,
    required this._sounds,
    this.reminderId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String formId = 'form';
  static const String soundId = 'sound';
  static const int defaultHour = 9;

  final ReminderRepository _reminders;
  final ReminderSoundGateway _sounds;
  final int? reminderId;
  final DateTime Function() _clock;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  bool isLoading = false;
  bool isSaving = false;
  String? loadErrorKey;
  String? errorKey;
  ReminderKind kind = ReminderKind.water;
  int hour = defaultHour;
  int minute = 0;
  ReminderRepeat repeat = ReminderRepeat.daily;
  Set<int> weekdays = {};
  int? onceDayKey;
  bool enabled = true;
  ReminderSound? sound;
  ReminderSound? _savedSound;
  bool soundSupported = false;
  bool isSoundBusy = false;

  bool get isEditing => reminderId != null;

  @override
  void onInit() {
    super.onInit();
    unawaited(_loadSoundSupport());
    final id = reminderId;
    if (id == null) {
      titleController.text = titleFor(kind);
    } else {
      unawaited(_load(id));
    }
  }

  static String titleFor(ReminderKind kind) => kind == ReminderKind.custom ? '' : 'reminder_default_${kind.name}'.tr;

  Future<void> _load(int id) async {
    isLoading = true;
    update([formId]);
    try {
      final reminder = await _reminders.getById(id);
      if (reminder == null) {
        loadErrorKey = 'reminder_not_found';
      } else {
        kind = reminder.kind;
        hour = reminder.hour;
        minute = reminder.minute;
        repeat = reminder.repeat;
        weekdays = {...reminder.weekdays};
        onceDayKey = reminder.onceDayKey;
        enabled = reminder.enabled;
        titleController.text = reminder.title;
        bodyController.text = reminder.body ?? '';
        sound = reminder.sound;
        _savedSound = reminder.sound;
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'load', error: error, stackTrace: stackTrace);
      loadErrorKey = 'error_database';
    } finally {
      isLoading = false;
      update([formId]);
    }
  }

  Future<void> _loadSoundSupport() async {
    try {
      soundSupported = await _sounds.isSupported();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'loadSoundSupport', error: error, stackTrace: stackTrace);
      soundSupported = false;
    } finally {
      update([soundId]);
    }
  }

  Future<bool> chooseSound() async {
    if (isSoundBusy || !soundSupported) return false;
    isSoundBusy = true;
    update([soundId]);
    try {
      await _sounds.stopPreview();
      final picked = await _sounds.pickAndImport();
      if (picked == null) return false;
      await _discardUnsaved(sound);
      sound = picked;
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'chooseSound', error: error, stackTrace: stackTrace);
      AppFeedback.error('reminder_sound_error'.tr);
      return false;
    } finally {
      isSoundBusy = false;
      update([soundId]);
    }
  }

  Future<void> resetSound() async {
    if (isSoundBusy || sound == null) return;
    final current = sound;
    sound = null;
    update([soundId]);
    await _stopPreviewQuietly();
    await _discardUnsaved(current);
  }

  Future<void> previewSound() async {
    try {
      await _sounds.preview(sound?.uri);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'previewSound', error: error, stackTrace: stackTrace);
      AppFeedback.error('reminder_sound_error'.tr);
    }
  }

  Future<void> _discardUnsaved(ReminderSound? candidate) async {
    if (candidate == null || candidate == _savedSound) return;
    await _deleteSound(candidate.uri);
  }

  Future<void> _deleteSound(String uri) async {
    try {
      await _sounds.delete(uri);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'deleteSound', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _stopPreviewQuietly() async {
    try {
      await _sounds.stopPreview();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'stopPreview', error: error, stackTrace: stackTrace);
    }
  }

  void setKind(ReminderKind value) {
    if (value == kind) return;
    final current = titleController.text.trim();
    if (current.isEmpty || current == titleFor(kind)) titleController.text = titleFor(value);
    kind = value;
    errorKey = null;
    update([formId]);
  }

  void setTime(int newHour, int newMinute) {
    hour = newHour;
    minute = newMinute;
    errorKey = null;
    update([formId]);
  }

  void setRepeat(ReminderRepeat value) {
    if (value == repeat) return;
    repeat = value;
    if (value == ReminderRepeat.weekdays && weekdays.isEmpty) weekdays = {..._defaultWeekdays()};
    if (value == ReminderRepeat.once && onceDayKey == null) onceDayKey = _nextDayFor(hour, minute);
    errorKey = null;
    update([formId]);
  }

  Set<int> _defaultWeekdays() => {_clock().weekday};

  int _nextDayFor(int forHour, int forMinute) {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day, forHour, forMinute);
    return DayKey.fromDate(today.isAfter(now) ? today : today.add(const Duration(days: 1)));
  }

  void toggleWeekday(int weekday) {
    weekdays = weekdays.contains(weekday) ? ({...weekdays}..remove(weekday)) : {...weekdays, weekday};
    errorKey = null;
    update([formId]);
  }

  void setOnceDate(DateTime date) {
    onceDayKey = DayKey.fromDate(date);
    errorKey = null;
    update([formId]);
  }

  DateTime get firstSelectableDate {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  Reminder build() => Reminder(
        id: reminderId,
        title: titleController.text.trim(),
        body: bodyController.text.trim().isEmpty ? null : bodyController.text.trim(),
        hour: hour,
        minute: minute,
        repeat: repeat,
        weekdays: repeat == ReminderRepeat.weekdays ? weekdays : const {},
        onceDayKey: repeat == ReminderRepeat.once ? onceDayKey : null,
        kind: kind,
        enabled: isEditing ? enabled || repeat == ReminderRepeat.once : true,
        sound: sound,
      );

  Future<bool> save() async {
    if (isSaving) return false;
    final reminder = build();
    final error = reminder.validationError(now: _clock());
    if (error != null) {
      errorKey = error;
      update([formId]);
      return false;
    }
    isSaving = true;
    errorKey = null;
    update([formId]);
    try {
      await _reminders.save(reminder);
      final replaced = _savedSound;
      _savedSound = sound;
      if (replaced != null && replaced != sound) unawaited(_deleteSound(replaced.uri));
      Get.back<dynamic>(result: true);
      AppFeedback.success('reminder_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderFormController', function: 'save', error: error, stackTrace: stackTrace);
      errorKey = 'error_database';
      return false;
    } finally {
      isSaving = false;
      update([formId]);
    }
  }

  @override
  void onClose() {
    unawaited(_stopPreviewQuietly());
    unawaited(_discardUnsaved(sound));
    titleController.dispose();
    bodyController.dispose();
    super.onClose();
  }
}

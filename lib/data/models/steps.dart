import 'body_tracking.dart';

class StepsSettings {
  const StepsSettings({
    this.enabled = false,
    this.notificationEnabled = false,
    this.notificationTitle = '',
    this.notificationBody = '',
    this.congratsTitle = '',
    this.goal = defaultGoal,
  });

  static const int defaultGoal = 8000;
  static const int minGoal = 100;
  static const int maxGoal = 100000;
  static const int maxTextLength = 60;

  final bool enabled;
  final bool notificationEnabled;
  final String notificationTitle;
  final String notificationBody;
  final String congratsTitle;
  final int goal;

  static bool isValidGoal(int value) => value >= minGoal && value <= maxGoal;

  StepsSettings copyWith({
    bool? enabled,
    bool? notificationEnabled,
    String? notificationTitle,
    String? notificationBody,
    String? congratsTitle,
    int? goal,
  }) =>
      StepsSettings(
        enabled: enabled ?? this.enabled,
        notificationEnabled: notificationEnabled ?? this.notificationEnabled,
        notificationTitle: notificationTitle ?? this.notificationTitle,
        notificationBody: notificationBody ?? this.notificationBody,
        congratsTitle: congratsTitle ?? this.congratsTitle,
        goal: goal ?? this.goal,
      );

  @override
  bool operator ==(Object other) =>
      other is StepsSettings &&
      other.enabled == enabled &&
      other.notificationEnabled == notificationEnabled &&
      other.notificationTitle == notificationTitle &&
      other.notificationBody == notificationBody &&
      other.congratsTitle == congratsTitle &&
      other.goal == goal;

  @override
  int get hashCode => Object.hash(enabled, notificationEnabled, notificationTitle, notificationBody, congratsTitle, goal);
}

class StepsDeviceStatus {
  const StepsDeviceStatus({
    required this.supported,
    required this.permissionGranted,
    required this.notificationPermissionGranted,
    required this.serviceRunning,
  });

  static const StepsDeviceStatus unsupported = StepsDeviceStatus(
    supported: false,
    permissionGranted: false,
    notificationPermissionGranted: false,
    serviceRunning: false,
  );

  factory StepsDeviceStatus.fromMap(Map<Object?, Object?> map) => StepsDeviceStatus(
        supported: map['supported'] == true,
        permissionGranted: map['permission'] == true,
        notificationPermissionGranted: map['notificationPermission'] == true,
        serviceRunning: map['running'] == true,
      );

  final bool supported;
  final bool permissionGranted;
  final bool notificationPermissionGranted;
  final bool serviceRunning;
}

class StepsNativeConfig {
  const StepsNativeConfig({
    required this.enabled,
    required this.notificationEnabled,
    required this.notificationTitle,
    required this.notificationBody,
    required this.congratsTitle,
    required this.congratsBody,
    required this.goal,
    required this.manualDay,
    required this.manualSteps,
    required this.rtl,
    required this.color,
    required this.labels,
  });

  final bool enabled;
  final bool notificationEnabled;
  final String notificationTitle;
  final String notificationBody;
  final String congratsTitle;
  final String congratsBody;
  final int goal;
  final int manualDay;
  final int manualSteps;
  final bool rtl;
  final int color;
  final Map<String, String> labels;

  Map<String, Object> toMap() => {
        'enabled': enabled,
        'notify': notificationEnabled,
        'title': notificationTitle,
        'body': notificationBody,
        'congratsTitle': congratsTitle,
        'congratsBody': congratsBody,
        'goal': goal,
        'manualDay': manualDay,
        'manualSteps': manualSteps,
        'rtl': rtl,
        'color': color,
        'labels': labels,
      };
}

class StepsProgress {
  const StepsProgress({required this.steps, required this.goal});

  final int steps;
  final int goal;

  double get fraction => goal <= 0 ? 0 : (steps / goal).clamp(0, 1).toDouble();

  int get percent => goal <= 0 ? 0 : (steps * 100 / goal).floor();

  int get remaining => steps >= goal ? 0 : goal - steps;

  bool get isReached => goal > 0 && steps >= goal;
}

class StepsStats {
  const StepsStats({required this.totals, required this.rangeDays, required this.goal});

  static const StepsStats empty = StepsStats(totals: [], rangeDays: 7, goal: StepsSettings.defaultGoal);

  final List<DailyValue> totals;
  final int rangeDays;
  final int goal;

  List<DailyValue> get _counted => totals.where((day) => day.value > 0).toList(growable: false);

  bool get hasData => _counted.isNotEmpty;

  int get total => _counted.fold<double>(0, (sum, day) => sum + day.value).round();

  int get trackedDays => _counted.length;

  double? get average => hasData ? total / trackedDays : null;

  int get daysReached => goal <= 0 ? 0 : _counted.where((day) => day.value >= goal).length;

  DailyValue? get best {
    DailyValue? top;
    for (final day in _counted) {
      if (top == null || day.value > top.value) top = day;
    }
    return top;
  }
}

class StepEntry {
  const StepEntry({this.id, required this.dayKey, required this.steps, this.createdAt});

  static const int maxSteps = 100000;

  final int? id;
  final int dayKey;
  final int steps;
  final DateTime? createdAt;

  static bool isValidSteps(int value) => value >= 1 && value <= maxSteps;
}

class BatteryModel {
  double batteryLevel;
  double stepValue;
  bool isAutoCharging;
  bool isManualMode;
  double targetTime;
  String timeUnit;

  BatteryModel({
    this.batteryLevel = 50.0,
    this.stepValue = 1.0,
    this.isAutoCharging = false,
    this.isManualMode = true,
    this.targetTime = 60.0,
    this.timeUnit = '秒',
  });

  BatteryModel copyWith({
    double? batteryLevel,
    double? stepValue,
    bool? isAutoCharging,
    bool? isManualMode,
    double? targetTime,
    String? timeUnit,
  }) {
    return BatteryModel(
      batteryLevel: batteryLevel ?? this.batteryLevel,
      stepValue: stepValue ?? this.stepValue,
      isAutoCharging: isAutoCharging ?? this.isAutoCharging,
      isManualMode: isManualMode ?? this.isManualMode,
      targetTime: targetTime ?? this.targetTime,
      timeUnit: timeUnit ?? this.timeUnit,
    );
  }
}
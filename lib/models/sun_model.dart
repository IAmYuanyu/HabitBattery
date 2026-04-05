class SunModel {
  double sunProgress; // 太阳播放进度 (0-100)
  double plantState;   // 植物状态 (0-100)
  DateTime lastUpdateTime; // 最后更新时间
  DateTime lastSaveTime;    // 最后保存时间

  SunModel({
    double? sunProgress,
    double? plantState,
    DateTime? lastUpdateTime,
    DateTime? lastSaveTime,
  })  : sunProgress = sunProgress ?? 100.0,
        plantState = plantState ?? 100.0,
        lastUpdateTime = lastUpdateTime ?? DateTime.now(),
        lastSaveTime = lastSaveTime ?? DateTime.now();

  SunModel copyWith({
    double? sunProgress,
    double? plantState,
    DateTime? lastUpdateTime,
    DateTime? lastSaveTime,
  }) {
    return SunModel(
      sunProgress: sunProgress ?? this.sunProgress,
      plantState: plantState ?? this.plantState,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      lastSaveTime: lastSaveTime ?? this.lastSaveTime,
    );
  }

  // 根据时间差计算太阳进度变化
  static double calculateSunProgressChange({
    required double batteryLevel,
    required Duration timeElapsed,
  }) {
    final minutesElapsed = timeElapsed.inMinutes;
    final hoursElapsed = minutesElapsed / 60.0;

    if (batteryLevel == 0) {
      // 电量为0时，太阳进度每小时倒退100/36 ≈ 2.7778%
      return -(100.0 / 36.0) * hoursElapsed;
    } else {
      // 电量不为0时，基础速度10%/小时 + 每1%电量增加1%速度
      final speedMultiplier = 1.0 + (batteryLevel / 100.0);
      return 10.0 * speedMultiplier * hoursElapsed;
    }
  }

  // 根据太阳进度计算植物状态变化
  static double calculatePlantStateChange({
    required double sunProgress,
    required Duration timeElapsed,
  }) {
    final minutesElapsed = timeElapsed.inMinutes;
    final hoursElapsed = minutesElapsed / 60.0;

    if (sunProgress >= 30) {
      // 太阳进度≥30%时，植物状态每小时恢复10%
      return 10.0 * hoursElapsed;
    } else if (sunProgress > 0) {
      // 太阳进度0-30%时，植物状态每小时下降3%
      return -3.0 * hoursElapsed;
    } else {
      // 太阳进度=0时，植物状态每小时下降6%
      return -6.0 * hoursElapsed;
    }
  }

  // 更新太阳和植物状态
  SunModel updateWithTimeElapsed({
    required double batteryLevel,
    required Duration timeElapsed,
  }) {
    // 计算太阳进度变化
    final sunProgressChange = calculateSunProgressChange(
      batteryLevel: batteryLevel,
      timeElapsed: timeElapsed,
    );

    // 更新太阳进度（限制在0-100范围内）
    final newSunProgress = (sunProgress + sunProgressChange).clamp(0.0, 100.0);

    // 根据新的太阳进度计算植物状态变化
    final plantStateChange = calculatePlantStateChange(
      sunProgress: newSunProgress,
      timeElapsed: timeElapsed,
    );

    // 更新植物状态（限制在0-100范围内）
    final newPlantState = (plantState + plantStateChange).clamp(0.0, 100.0);

    print('太阳进度变化: $sunProgressChange, 新进度: $newSunProgress');
    print('植物状态变化: $plantStateChange, 新状态: $newPlantState');
    print('电池电量: $batteryLevel, 时间差: ${timeElapsed.inMinutes}分钟');

    return copyWith(
      sunProgress: newSunProgress,
      plantState: newPlantState,
      lastUpdateTime: DateTime.now(),
    );
  }

  // 转换为可序列化的Map
  Map<String, dynamic> toMap() {
    return {
      'sunProgress': sunProgress,
      'plantState': plantState,
      'lastUpdateTime': lastUpdateTime.millisecondsSinceEpoch,
      'lastSaveTime': lastSaveTime.millisecondsSinceEpoch,
    };
  }

  // 从Map创建实例
  factory SunModel.fromMap(Map<String, dynamic> map) {
    return SunModel(
      sunProgress: map['sunProgress']?.toDouble() ?? 100.0,
      plantState: map['plantState']?.toDouble() ?? 100.0,
      lastUpdateTime: DateTime.fromMillisecondsSinceEpoch(
        map['lastUpdateTime'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      lastSaveTime: DateTime.fromMillisecondsSinceEpoch(
        map['lastSaveTime'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  // 检查是否需要每日重置电量
  bool shouldResetBattery(DateTime currentTime, DateTime lastUpdateTime) {
    final currentDay = DateTime(currentTime.year, currentTime.month, currentTime.day);
    final lastDay = DateTime(lastUpdateTime.year, lastUpdateTime.month, lastUpdateTime.day);
    return currentDay.isAfter(lastDay);
  }

  // 重置电量相关（不改动太阳进度）
  SunModel resetBattery() {
    return copyWith(
      sunProgress: sunProgress, // 保持太阳进度不变
      plantState: plantState, // 保持植物状态不变
      lastUpdateTime: DateTime.now(),
    );
  }

  // 计算需要重置的次数（处理跨多天的情况）
  int calculateResetCount(DateTime currentTime, DateTime lastUpdateTime) {
    final currentDay = DateTime(currentTime.year, currentTime.month, currentTime.day);
    final lastDay = DateTime(lastUpdateTime.year, lastUpdateTime.month, lastUpdateTime.day);
    return currentDay.difference(lastDay).inDays;
  }
}
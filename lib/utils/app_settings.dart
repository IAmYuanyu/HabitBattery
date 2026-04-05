import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import '../models/sun_model.dart';

class AppSettings {
  static Future<void> _plantHealthStatsQueue = Future.value();
  static const String _batteryLevelKey = 'batteryLevel';
  static const String _stepValueKey = 'stepValue';
  static const String _isAutoChargingKey = 'isAutoCharging';
  static const String _isManualModeKey = 'isManualMode';
  static const String _targetTimeKey = 'targetTime';
  static const String _timeUnitKey = 'timeUnit';
  static const String _baseColorKey = 'baseColor';
  static const String _customSavePathKey = 'customSavePath';
  static const String _increaseCountKey = 'increaseCount';
  static const String _totalChargeTimeKey = 'totalChargeTime';
  static const String _totalChargeAmountKey = 'totalChargeAmount';
  static const String _fullChargeCountKey = 'fullChargeCount';
  static const String _sunModelKey = 'sunModel';
  static const String _lastAppCloseTimeKey = 'lastAppCloseTime';
  static const String _plantHealthyDaysKey = 'plantHealthyDays';
  static const String _plantContinuousHealthyDaysKey = 'plantContinuousHealthyDays';
  static const String _lastPlantStateKey = 'lastPlantState';
  static const String _lastHealthStatDateKey = 'lastHealthStatDate';
  static const String _lastHealthyDateKey = 'lastHealthyDate';
  static const String _plantStatsResetDateKey = 'plantStatsResetDate';
  static const String _dailySnapshotsKey = 'dailySnapshots';
  static const String _dailyRetentionDaysKey = 'dailyRetentionDays';

  /// 获取自定义保存路径
  static Future<String?> getCustomSavePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_customSavePathKey);
  }

  /// 设置自定义保存路径
  static Future<void> setCustomSavePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_customSavePathKey, path);
  }

  /// 清除自定义保存路径（使用默认路径）
  static Future<void> clearCustomSavePath() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_customSavePathKey);
  }

  /// 获取实际保存路径（优先使用自定义路径）
  static Future<String> getActualSavePath() async {
    final customPath = await getCustomSavePath();
    if (customPath != null && customPath.isNotEmpty) {
      // 确保目录存在
      final dir = Directory(customPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return customPath;
    }

    // 使用默认路径 - 指定C盘路径
    final cDrivePath = 'C:\\Users\\${Platform.environment['USERNAME']}\\Documents\\habit_battery';
    final habitBatteryDir = Directory(cDrivePath);
    if (!await habitBatteryDir.exists()) {
      await habitBatteryDir.create(recursive: true);
    }
    return habitBatteryDir.path;
  }

  /// 保存应用设置
  static Future<void> saveSettings({
    required double batteryLevel,
    required double stepValue,
    required bool isAutoCharging,
    required bool isManualMode,
    required double targetTime,
    required String timeUnit,
    required Color baseColor,
    required SunModel sunModel,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(_batteryLevelKey, batteryLevel);
    await prefs.setDouble(_stepValueKey, stepValue);
    await prefs.setBool(_isAutoChargingKey, isAutoCharging);
    await prefs.setBool(_isManualModeKey, isManualMode);
    await prefs.setDouble(_targetTimeKey, targetTime);
    await prefs.setString(_timeUnitKey, timeUnit);
    await prefs.setInt(_baseColorKey, baseColor.toARGB32());
    await prefs.setString(_sunModelKey, jsonEncode(sunModel.toMap()));

    // 记录应用关闭时间
    await prefs.setInt(_lastAppCloseTimeKey, DateTime.now().millisecondsSinceEpoch);

    // 将设置同时保存到自定义路径的文件中（作为备份）
    await _saveSettingsToFile();
  }

  /// 将设置保存到文件（备份功能）
  static Future<void> _saveSettingsToFile() async {
    try {
      final settings = await loadSettings();
      final savePath = await getActualSavePath();
      final file = File('$savePath/settings_backup.json');

      final exportSettings = Map<String, dynamic>.from(settings);
      exportSettings['baseColor'] = settings['baseColor'].toARGB32();

      await file.writeAsString(jsonEncode(exportSettings));
    } catch (e) {
      // 文件保存失败不影响主要功能
    }
  }

  /// 加载应用设置
  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // 加载太阳模型
    SunModel sunModel;
    final sunModelJson = prefs.getString(_sunModelKey);
    if (sunModelJson != null) {
      try {
        final sunModelMap = jsonDecode(sunModelJson) as Map<String, dynamic>;
        sunModel = SunModel.fromMap(sunModelMap);
      } catch (e) {
        sunModel = SunModel();
      }
    } else {
      sunModel = SunModel();
    }

    return {
      'batteryLevel': prefs.getDouble(_batteryLevelKey) ?? 0.0,
      'stepValue': prefs.getDouble(_stepValueKey) ?? 1.0,
      'isAutoCharging': prefs.getBool(_isAutoChargingKey) ?? false,
      'isManualMode': prefs.getBool(_isManualModeKey) ?? true,
      'targetTime': prefs.getDouble(_targetTimeKey) ?? 60.0,
      'timeUnit': prefs.getString(_timeUnitKey) ?? '秒',
      'baseColor': Color(prefs.getInt(_baseColorKey) ?? Colors.blue.shade300.toARGB32()),
      'increaseCount': prefs.getInt(_increaseCountKey) ?? 0,
      'totalChargeTime': prefs.getDouble(_totalChargeTimeKey) ?? 0.0,
      'totalChargeAmount': prefs.getDouble(_totalChargeAmountKey) ?? 0.0,
      'sunModel': sunModel,
      'lastAppCloseTime': prefs.getInt(_lastAppCloseTimeKey),
      'plantHealthyDays': prefs.getInt(_plantHealthyDaysKey) ?? 0,
      'plantContinuousHealthyDays': prefs.getInt(_plantContinuousHealthyDaysKey) ?? 0,
      'lastPlantState': prefs.getDouble(_lastPlantStateKey) ?? 100.0,
    };
  }

  /// 导出设置到文件
  static Future<String> exportSettings(Map<String, dynamic> settings) async {
    // 让用户选择导出路径
    String? filePath = await FilePicker.platform.saveFile(
      dialogTitle: '导出设置',
      fileName: 'habit_battery_settings.json',
    );

    if (filePath != null) {
      final file = File(filePath);

      // 转换颜色值为可序列化的格式
      final exportSettings = Map<String, dynamic>.from(settings);
      exportSettings['baseColor'] = settings['baseColor'].toARGB32();

      await file.writeAsString(jsonEncode(exportSettings));
      return file.path;
    }

    throw Exception('用户取消了导出操作');
  }

  /// 从文件导入设置
  static Future<Map<String, dynamic>> importSettings() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final contents = await file.readAsString();
      final settings = jsonDecode(contents) as Map<String, dynamic>;

      // 转换颜色值
      settings['baseColor'] = Color(settings['baseColor'] as int);

      return settings;
    }

    throw Exception('文件选择失败');
  }

  /// 记录电量增加
  static Future<void> recordIncrease(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_increaseCountKey) ?? 0;
    final currentAmount = prefs.getDouble(_totalChargeAmountKey) ?? 0.0;

    await prefs.setInt(_increaseCountKey, currentCount + 1);
    await prefs.setDouble(_totalChargeAmountKey, currentAmount + amount);
  }

  /// 记录充满电次数
  static Future<void> recordFullCharge() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_fullChargeCountKey) ?? 0;
    await prefs.setInt(_fullChargeCountKey, currentCount + 1);
  }

  /// 记录充电时间
  static Future<void> recordChargeTime(double seconds) async {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = prefs.getDouble(_totalChargeTimeKey) ?? 0.0;

    await prefs.setDouble(_totalChargeTimeKey, currentTime + seconds);
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String _formatDateKey(DateTime date) {
    final normalized = _normalizeDate(date);
    final year = normalized.year.toString().padLeft(4, '0');
    final month = normalized.month.toString().padLeft(2, '0');
    final day = normalized.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      return DateTime.now();
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static String formatDateKey(DateTime date) => _formatDateKey(date);

  static DateTime parseDateKey(String key) => _parseDateKey(key);

  static Future<int> getDailyRetentionDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_dailyRetentionDaysKey) ?? 365;
  }

  static Future<void> setDailyRetentionDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedDays = days < 1 ? 1 : days;
    await prefs.setInt(_dailyRetentionDaysKey, normalizedDays);
    await cleanupDailySnapshots(retentionDays: normalizedDays);
  }

  static Future<Map<String, dynamic>> _loadDailySnapshots() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dailySnapshotsKey);
    if (raw == null || raw.isEmpty) {
      return {};
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return Map<String, dynamic>.from(decoded);
    }
    return {};
  }

  static Future<void> _saveDailySnapshots(Map<String, dynamic> snapshots) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dailySnapshotsKey, jsonEncode(snapshots));
  }

  static Map<String, dynamic> _cleanupDailySnapshotsMap(
    Map<String, dynamic> snapshots,
    int retentionDays,
  ) {
    if (snapshots.isEmpty) {
      return snapshots;
    }
    final cutoff = _normalizeDate(
      DateTime.now().subtract(Duration(days: retentionDays - 1)),
    );
    final cleaned = <String, dynamic>{};
    for (final entry in snapshots.entries) {
      final date = _parseDateKey(entry.key);
      if (!date.isBefore(cutoff)) {
        cleaned[entry.key] = entry.value;
      }
    }
    return cleaned;
  }

  static Future<void> cleanupDailySnapshots({required int retentionDays}) async {
    final snapshots = await _loadDailySnapshots();
    final cleaned = _cleanupDailySnapshotsMap(snapshots, retentionDays);
    if (cleaned.length != snapshots.length) {
      await _saveDailySnapshots(cleaned);
    }
  }

  static Future<Map<String, dynamic>> getAllDailySnapshots() async {
    final snapshots = await _loadDailySnapshots();
    final retentionDays = await getDailyRetentionDays();
    final cleaned = _cleanupDailySnapshotsMap(snapshots, retentionDays);
    if (cleaned.length != snapshots.length) {
      await _saveDailySnapshots(cleaned);
    }
    return cleaned;
  }

  static Map<String, dynamic>? _findPreviousSnapshot(
    Map<String, dynamic> snapshots,
    DateTime date,
  ) {
    DateTime? latestDate;
    Map<String, dynamic>? latestSnapshot;
    for (final entry in snapshots.entries) {
      final snapshotDate = _parseDateKey(entry.key);
      if (snapshotDate.isBefore(date)) {
        if (latestDate == null || snapshotDate.isAfter(latestDate)) {
          latestDate = snapshotDate;
          latestSnapshot = Map<String, dynamic>.from(entry.value as Map);
        }
      }
    }
    return latestSnapshot;
  }

  static Future<void> recordDailySnapshot({
    required DateTime date,
    required double batteryLevel,
    required double sunProgress,
    required double plantState,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final snapshots = await getAllDailySnapshots();
    final normalizedDate = _normalizeDate(date);
    final dateKey = _formatDateKey(normalizedDate);

    final increaseCount = prefs.getInt(_increaseCountKey) ?? 0;
    final totalChargeTime = prefs.getDouble(_totalChargeTimeKey) ?? 0.0;
    final totalChargeAmount = prefs.getDouble(_totalChargeAmountKey) ?? 0.0;
    final fullChargeCount = prefs.getInt(_fullChargeCountKey) ?? 0;
    final plantHealthyDays = prefs.getInt(_plantHealthyDaysKey) ?? 0;
    final plantContinuousHealthyDays =
        prefs.getInt(_plantContinuousHealthyDaysKey) ?? 0;

    final previousSnapshot = _findPreviousSnapshot(snapshots, normalizedDate);
    final previousIncreaseCount =
        (previousSnapshot?['increaseCountTotal'] as num?)?.toInt() ?? 0;
    final previousChargeTime =
        (previousSnapshot?['totalChargeTimeTotal'] as num?)?.toDouble() ?? 0.0;
    final previousChargeAmount =
        (previousSnapshot?['totalChargeAmountTotal'] as num?)?.toDouble() ?? 0.0;
    final previousFullChargeCount =
        (previousSnapshot?['fullChargeCountTotal'] as num?)?.toInt() ?? 0;

    final snapshot = {
      'date': dateKey,
      'batteryLevel': batteryLevel,
      'sunProgress': sunProgress,
      'plantState': plantState,
      'increaseCountTotal': increaseCount,
      'totalChargeTimeTotal': totalChargeTime,
      'totalChargeAmountTotal': totalChargeAmount,
      'fullChargeCountTotal': fullChargeCount,
      'plantHealthyDaysTotal': plantHealthyDays,
      'plantContinuousHealthyDaysTotal': plantContinuousHealthyDays,
      'dailyIncreaseCount': increaseCount - previousIncreaseCount,
      'dailyChargeTime': totalChargeTime - previousChargeTime,
      'dailyChargeAmount': totalChargeAmount - previousChargeAmount,
      'dailyFullChargeCount': fullChargeCount - previousFullChargeCount,
    };

    snapshots[dateKey] = snapshot;

    final retentionDays = await getDailyRetentionDays();
    final cleaned = _cleanupDailySnapshotsMap(snapshots, retentionDays);
    await _saveDailySnapshots(cleaned);
  }

  static Future<Map<String, dynamic>?> getDailySnapshot(DateTime date) async {
    final snapshots = await getAllDailySnapshots();
    final dateKey = _formatDateKey(date);
    final snapshot = snapshots[dateKey];
    if (snapshot is Map<String, dynamic>) {
      return Map<String, dynamic>.from(snapshot);
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> getDailySnapshotsInRange(
    DateTime start,
    DateTime end,
  ) async {
    final snapshots = await getAllDailySnapshots();
    final startDate = _normalizeDate(start);
    final endDate = _normalizeDate(end);
    final results = <Map<String, dynamic>>[];
    for (final entry in snapshots.entries) {
      final date = _parseDateKey(entry.key);
      if (!date.isBefore(startDate) && !date.isAfter(endDate)) {
        if (entry.value is Map<String, dynamic>) {
          results.add(Map<String, dynamic>.from(entry.value));
        } else if (entry.value is Map) {
          results.add(Map<String, dynamic>.from(entry.value as Map));
        }
      }
    }
    results.sort((a, b) {
      final dateA = _parseDateKey(a['date'] as String);
      final dateB = _parseDateKey(b['date'] as String);
      return dateA.compareTo(dateB);
    });
    return results;
  }

  static Future<Map<String, dynamic>> getDailyRangeStatistics(
    DateTime start,
    DateTime end,
  ) async {
    final startDate = _normalizeDate(start);
    final endDate = _normalizeDate(end);
    final snapshots = await getAllDailySnapshots();
    final snapshotMap = <String, Map<String, dynamic>>{};
    for (final entry in snapshots.entries) {
      if (entry.value is Map<String, dynamic>) {
        snapshotMap[entry.key] = Map<String, dynamic>.from(entry.value);
      } else if (entry.value is Map) {
        snapshotMap[entry.key] = Map<String, dynamic>.from(entry.value as Map);
      }
    }

    var totalIncreaseCount = 0;
    var totalFullChargeCount = 0;
    var totalChargeTime = 0.0;
    var totalChargeAmount = 0.0;
    var healthyDays = 0;
    var longestHealthyStreak = 0;
    var currentStreak = 0;

    var currentDate = startDate;
    while (!currentDate.isAfter(endDate)) {
      final dateKey = _formatDateKey(currentDate);
      final snapshot = snapshotMap[dateKey];
      final isHealthy = snapshot != null &&
          (snapshot['plantState'] as num?)?.toDouble() != null &&
          (snapshot['plantState'] as num).toDouble() >= 60;
      if (snapshot != null) {
        totalIncreaseCount +=
            (snapshot['dailyIncreaseCount'] as num?)?.toInt() ?? 0;
        totalFullChargeCount +=
            (snapshot['dailyFullChargeCount'] as num?)?.toInt() ?? 0;
        totalChargeTime +=
            (snapshot['dailyChargeTime'] as num?)?.toDouble() ?? 0.0;
        totalChargeAmount +=
            (snapshot['dailyChargeAmount'] as num?)?.toDouble() ?? 0.0;
      }

      if (isHealthy) {
        healthyDays += 1;
        currentStreak += 1;
        if (currentStreak > longestHealthyStreak) {
          longestHealthyStreak = currentStreak;
        }
      } else {
        currentStreak = 0;
      }

      currentDate = currentDate.add(const Duration(days: 1));
    }

    return {
      'totalIncreaseCount': totalIncreaseCount,
      'totalFullChargeCount': totalFullChargeCount,
      'totalChargeTime': totalChargeTime,
      'totalChargeAmount': totalChargeAmount,
      'healthyDays': healthyDays,
      'longestHealthyStreak': longestHealthyStreak,
    };
  }

  static Future<void> updatePlantHealthStats(
    double plantState, {
    DateTime? statDate,
  }) async {
    _plantHealthStatsQueue = _plantHealthStatsQueue
        .then((_) => _updatePlantHealthStatsInternal(plantState, statDate: statDate))
        .catchError((_) {});
    return _plantHealthStatsQueue;
  }

  static Future<void> _updatePlantHealthStatsInternal(
    double plantState, {
    DateTime? statDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final healthyDays = prefs.getInt(_plantHealthyDaysKey) ?? 0;
    final continuousHealthyDays = prefs.getInt(_plantContinuousHealthyDaysKey) ?? 0;

    final now = statDate ?? DateTime.now();
    final currentDate = _normalizeDate(now);
    final currentDateMs = currentDate.millisecondsSinceEpoch;
    final lastHealthStatDateMs = prefs.getInt(_lastHealthStatDateKey);
    final resetDateMs = prefs.getInt(_plantStatsResetDateKey);

    if (resetDateMs != null) {
      final resetDate = _normalizeDate(
        DateTime.fromMillisecondsSinceEpoch(resetDateMs),
      );
      final eligibleStartDate = resetDate.add(const Duration(days: 1));
      if (currentDate.isBefore(eligibleStartDate)) {
        return;
      }
    }

    if (lastHealthStatDateMs != null && lastHealthStatDateMs >= currentDateMs) {
      return;
    }

    final isHealthy = plantState >= 60;
    final lastHealthyDateMs = prefs.getInt(_lastHealthyDateKey);

    var gapDays = 1;
    var hasGap = false;
    if (lastHealthStatDateMs != null) {
      final lastDate = _normalizeDate(
        DateTime.fromMillisecondsSinceEpoch(lastHealthStatDateMs),
      );
      gapDays = currentDate.difference(lastDate).inDays;
      if (gapDays <= 0) {
        return;
      }
      hasGap = gapDays > 1;
    }

    final healthyIncrement = hasGap ? 1 : gapDays;

    if (isHealthy) {
      await prefs.setInt(_plantHealthyDaysKey, healthyDays + healthyIncrement);
      final wasHealthyOnLastStatDay =
          lastHealthyDateMs != null && lastHealthyDateMs == lastHealthStatDateMs;
      if (wasHealthyOnLastStatDay) {
        await prefs.setInt(
          _plantContinuousHealthyDaysKey,
          continuousHealthyDays + healthyIncrement,
        );
      } else {
        await prefs.setInt(_plantContinuousHealthyDaysKey, healthyIncrement);
      }
      await prefs.setInt(_lastHealthyDateKey, currentDateMs);
    } else {
      await prefs.setInt(_plantContinuousHealthyDaysKey, 0);
    }

    await prefs.setInt(_lastHealthStatDateKey, currentDateMs);
    await prefs.setDouble(_lastPlantStateKey, plantState);
  }

  /// 获取统计数据
  static Future<Map<String, dynamic>> getStatistics() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'increaseCount': prefs.getInt(_increaseCountKey) ?? 0,
      'totalChargeTime': prefs.getDouble(_totalChargeTimeKey) ?? 0.0,
      'totalChargeAmount': prefs.getDouble(_totalChargeAmountKey) ?? 0.0,
      'fullChargeCount': prefs.getInt(_fullChargeCountKey) ?? 0,
      'plantHealthyDays': prefs.getInt(_plantHealthyDaysKey) ?? 0,
      'plantContinuousHealthyDays': prefs.getInt(_plantContinuousHealthyDaysKey) ?? 0,
    };
  }

  /// 重置统计数据
  static Future<void> resetStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_increaseCountKey);
    await prefs.remove(_totalChargeTimeKey);
    await prefs.remove(_totalChargeAmountKey);
    await prefs.remove(_fullChargeCountKey);
    await prefs.remove(_plantHealthyDaysKey);
    await prefs.remove(_plantHealthyDaysKey);
    await prefs.remove(_plantContinuousHealthyDaysKey);
    await prefs.remove(_lastPlantStateKey);
    await prefs.remove(_lastHealthStatDateKey);
    await prefs.remove(_lastHealthyDateKey);
    await prefs.remove(_dailySnapshotsKey);
    await prefs.remove(_dailyRetentionDaysKey);
    await prefs.setInt(
      _plantStatsResetDateKey,
      _normalizeDate(DateTime.now()).millisecondsSinceEpoch,
    );
  }

  /// 重置所有设置（包括统计数据和基本设置）
  static Future<void> resetAllSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // 重置基本设置
    await prefs.remove(_batteryLevelKey);
    await prefs.remove(_stepValueKey);
    await prefs.remove(_isAutoChargingKey);
    await prefs.remove(_isManualModeKey);
    await prefs.remove(_targetTimeKey);
    await prefs.remove(_timeUnitKey);
    await prefs.remove(_baseColorKey);
    await prefs.remove(_customSavePathKey);
    await prefs.remove(_sunModelKey);
    await prefs.remove(_lastAppCloseTimeKey);

    await prefs.remove(_increaseCountKey);
    await prefs.remove(_totalChargeTimeKey);
    await prefs.remove(_totalChargeAmountKey);
    await prefs.remove(_fullChargeCountKey);
    await prefs.remove(_plantHealthyDaysKey);
    await prefs.remove(_plantContinuousHealthyDaysKey);
    await prefs.remove(_lastPlantStateKey);
    await prefs.remove(_lastHealthStatDateKey);
    await prefs.remove(_lastHealthyDateKey);
    await prefs.remove(_dailySnapshotsKey);
    await prefs.remove(_dailyRetentionDaysKey);
    await prefs.setInt(
      _plantStatsResetDateKey,
      _normalizeDate(DateTime.now()).millisecondsSinceEpoch,
    );
  }
}
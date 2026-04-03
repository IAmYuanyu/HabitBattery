import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class AppSettings {
  static const String _batteryLevelKey = 'batteryLevel';
  static const String _stepValueKey = 'stepValue';
  static const String _isAutoChargingKey = 'isAutoCharging';
  static const String _isManualModeKey = 'isManualMode';
  static const String _targetTimeKey = 'targetTime';
  static const String _timeUnitKey = 'timeUnit';
  static const String _baseColorKey = 'baseColor';
  static const String _customSavePathKey = 'customSavePath';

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

    // 使用默认路径
    final directory = await getApplicationDocumentsDirectory();
    final habitBatteryDir = Directory('${directory.path}/habit_battery');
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
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(_batteryLevelKey, batteryLevel);
    await prefs.setDouble(_stepValueKey, stepValue);
    await prefs.setBool(_isAutoChargingKey, isAutoCharging);
    await prefs.setBool(_isManualModeKey, isManualMode);
    await prefs.setDouble(_targetTimeKey, targetTime);
    await prefs.setString(_timeUnitKey, timeUnit);
    await prefs.setInt(_baseColorKey, baseColor.toARGB32());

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

    return {
      'batteryLevel': prefs.getDouble(_batteryLevelKey) ?? 50.0,
      'stepValue': prefs.getDouble(_stepValueKey) ?? 1.0,
      'isAutoCharging': prefs.getBool(_isAutoChargingKey) ?? false,
      'isManualMode': prefs.getBool(_isManualModeKey) ?? true,
      'targetTime': prefs.getDouble(_targetTimeKey) ?? 60.0,
      'timeUnit': prefs.getString(_timeUnitKey) ?? '秒',
      'baseColor': Color(prefs.getInt(_baseColorKey) ?? Colors.blue.shade300.toARGB32()),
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

  /// 重置所有设置
  static Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';

class AppSettings {
  static const String _batteryLevelKey = 'batteryLevel';
  static const String _stepValueKey = 'stepValue';
  static const String _isAutoChargingKey = 'isAutoCharging';
  static const String _isManualModeKey = 'isManualMode';
  static const String _targetTimeKey = 'targetTime';
  static const String _timeUnitKey = 'timeUnit';
  static const String _baseColorKey = 'baseColor';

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
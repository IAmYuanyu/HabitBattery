import 'package:flutter/services.dart';

class PlatformWindow {
  static const MethodChannel _channel = MethodChannel('floating_window');

  // 创建悬浮窗口
  static Future<void> createFloatingWindow({
    required int x,
    required int y,
    required int width,
    required int height,
    required bool alwaysOnTop,
  }) async {
    try {
      await _channel.invokeMethod('createFloatingWindow', {
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'alwaysOnTop': alwaysOnTop,
      });
    } catch (e) {
      // 创建窗口失败
    }
  }

  // 关闭悬浮窗口
  static Future<void> closeFloatingWindow() async {
    try {
      await _channel.invokeMethod('closeFloatingWindow');
    } catch (e) {
      // 关闭窗口失败
    }
  }

  // 设置窗口位置
  static Future<void> setWindowPosition(int x, int y) async {
    try {
      await _channel.invokeMethod('setWindowPosition', {
        'x': x,
        'y': y,
      });
    } catch (e) {
      // 设置位置失败
    }
  }

  // 设置窗口大小
  static Future<void> setWindowSize(int width, int height) async {
    try {
      await _channel.invokeMethod('setWindowSize', {
        'width': width,
        'height': height,
      });
    } catch (e) {
      // 设置大小失败
    }
  }

  // 设置窗口置顶
  static Future<void> setAlwaysOnTop(bool alwaysOnTop) async {
    try {
      await _channel.invokeMethod('setAlwaysOnTop', {
        'alwaysOnTop': alwaysOnTop,
      });
    } catch (e) {
      // 设置置顶失败
    }
  }

  // 获取窗口句柄（Windows平台）
  static Future<int?> getWindowHandle() async {
    try {
      final result = await _channel.invokeMethod('getWindowHandle');
      return result as int?;
    } catch (e) {
      return null;
    }
  }

  // 检查是否支持多窗口
  static Future<bool> isMultiWindowSupported() async {
    try {
      final result = await _channel.invokeMethod('isMultiWindowSupported');
      return result as bool;
    } catch (e) {
      return false;
    }
  }
}
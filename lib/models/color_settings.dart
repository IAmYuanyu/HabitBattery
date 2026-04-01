import 'package:flutter/material.dart';
import 'package:habit_battery/utils/color_utils.dart';

class ColorSettings {
  static Color _baseColor = Colors.blue.shade300; // 默认使用更淡雅的蓝色

  static Color get baseColor => _baseColor;

  static set baseColor(Color color) {
    _baseColor = color;
  }

  // 获取渐变背景颜色
  static List<Color> get gradientColors => ColorUtils.generateGradientColors(_baseColor);

  // 获取按钮颜色
  static Color get buttonColor => ColorUtils.generateButtonColor(_baseColor);

  // 获取文字颜色
  static Color get textColor => ColorUtils.generateTextColor(_baseColor);
}
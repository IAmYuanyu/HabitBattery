import 'package:flutter/material.dart';

class ColorUtils {
  // 根据基础颜色生成渐变背景 - 调整为更淡雅的色调
  static List<Color> generateGradientColors(Color baseColor) {
    final hsl = HSLColor.fromColor(baseColor);

    // 生成淡雅的渐变色调 - 提高亮度，降低饱和度
    return [
      hsl.withLightness(hsl.lightness * 0.7).withSaturation(hsl.saturation * 0.8).toColor(), // 浅色
      hsl.withLightness(hsl.lightness * 0.85).withSaturation(hsl.saturation * 0.6).toColor(), // 更浅色
      hsl.withLightness(hsl.lightness * 0.95).withSaturation(hsl.saturation * 0.4).toColor(), // 最浅色
    ];
  }

  // 根据基础颜色生成按钮颜色 - 调整为更柔和的色调
  static Color generateButtonColor(Color baseColor) {
    final hsl = HSLColor.fromColor(baseColor);
    return hsl.withLightness(hsl.lightness * 0.8).withSaturation(hsl.saturation * 0.7).toColor();
  }

  // 根据基础颜色生成文字颜色（确保对比度）
  static Color generateTextColor(Color baseColor) {
    final hsl = HSLColor.fromColor(baseColor);
    return hsl.lightness > 0.6 ? Colors.black87 : Colors.white;
  }
}
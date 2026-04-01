import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BatteryWidget extends StatelessWidget {
  final double level;

  const BatteryWidget({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 240,
      child: Stack(
        children: [
          // 简约电池外壳
          Container(
            width: 80,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400, width: 2),
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  // 电量填充 - 充满整个电池
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      width: double.infinity,
                      height: (level / 100) * 200, // 100%时充满整个电池
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: _getBatteryColors(level),
                        ),
                      ),
                    ),
                  ),

                  // 电量百分比显示在电池内部（完全居中）
                  Center(
                    child: Text(
                      '${level.round()}%',
                      style: GoogleFonts.notoSansSc(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getContrastTextColor(level),
                        shadows: [
                          const Shadow(
                            blurRadius: 3,
                            color: Colors.black54,
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 简约电池头（水平居中）
          Positioned(
            top: -4,
            left: 25,
            child: Container(
              width: 30,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getBatteryColors(double level) {
    if (level < 20) {
      return [Color(0xFFFF6B6B), Color(0xFFFF8E8E)]; // 红色渐变
    } else if (level < 50) {
      return [Color(0xFFFFA726), Color(0xFFFFCC80)]; // 橙色渐变
    } else {
      return [Color(0xFF4CAF50), Color(0xFF81C784)]; // 绿色渐变
    }
  }

  // 根据电量级别获取对比度合适的文字颜色
  Color _getContrastTextColor(double level) {
    if (level < 20) {
      return Colors.white; // 红色背景用白色文字
    } else if (level < 50) {
      return Colors.black87; // 橙色背景用深色文字
    } else {
      return Colors.white; // 绿色背景用白色文字
    }
  }
}
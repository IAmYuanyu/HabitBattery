import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BatteryWidget extends StatelessWidget {
  final double level;

  const BatteryWidget({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 60,
      child: Stack(
        children: [
          // 水平电池外壳
          Container(
            width: 100,
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Color.fromRGBO(255, 255, 255, 0.3), width: 3),
              borderRadius: BorderRadius.circular(12),
              color: Color.fromRGBO(255, 255, 255, 0.1),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Stack(
                children: [
                  // 电量填充 - 水平方向
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      width: (level / 100) * 94,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: _getBatteryColors(level),
                        ),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(9),
                          right: Radius.circular(level > 95 ? 9 : 0),
                        ),
                      ),
                    ),
                  ),

                  // 电量百分比显示
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(0, 0, 0, 0.4),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${level.round()}%',
                        style: GoogleFonts.notoSansSc(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _getContrastTextColor(level),
                          shadows: [
                            const Shadow(
                              blurRadius: 4,
                              color: Colors.black54,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 电池头 - 右侧
          Positioned(
            left: 100,  // 从左侧定位，刚好在电池主体右侧
            top: 12,
            child: Container(
              width: 6,
              height: 16,
              decoration: BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.3),
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getBatteryColors(double level) {
    if (level < 20) {
      return [Color(0xFFFF5252), Color(0xFFFF8A80)];
    } else if (level < 50) {
      return [Color(0xFFFF9800), Color(0xFFFFB74D)];
    } else {
      return [Color(0xFF4CAF50), Color(0xFF81C784)];
    }
  }

  Color _getContrastTextColor(double level) {
    if (level < 20) {
      return Colors.white;
    } else if (level < 50) {
      return Colors.black87;
    } else {
      return Colors.white;
    }
  }
}
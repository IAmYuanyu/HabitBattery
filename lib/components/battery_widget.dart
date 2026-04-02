import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BatteryWidget extends StatelessWidget {
  final double level;

  const BatteryWidget({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 300,
      child: Stack(
        children: [
          // 现代风格电池外壳
          Container(
            width: 120,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Color.fromRGBO(255, 255, 255, 0.3), width: 4),
              borderRadius: BorderRadius.circular(24),
              color: Color.fromRGBO(255, 255, 255, 0.1),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // 电量填充 - 现代渐变效果
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      width: double.infinity,
                      height: (level / 100) * 250,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: _getBatteryColors(level),
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(20),
                          top: Radius.circular(level > 95 ? 20 : 0),
                        ),
                      ),
                    ),
                  ),

                  // 电量百分比显示
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(0, 0, 0, 0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${level.round()}%',
                        style: GoogleFonts.notoSansSc(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _getContrastTextColor(level),
                          shadows: [
                            const Shadow(
                              blurRadius: 6,
                              color: Colors.black54,
                              offset: Offset(2, 2),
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

          // 电池头
          Positioned(
            top: -8,
            left: 45,
            child: Container(
              width: 30,
              height: 12,
              decoration: BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.3),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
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
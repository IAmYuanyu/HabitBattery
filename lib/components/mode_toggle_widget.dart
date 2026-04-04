import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_battery/models/color_settings.dart';

class ModeToggleWidget extends StatelessWidget {
  final bool isManualMode;
  final VoidCallback onToggleMode;
  final double batteryLevel;

  const ModeToggleWidget({
    super.key,
    required this.isManualMode,
    required this.onToggleMode,
    required this.batteryLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 模式切换
        SizedBox(
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: ElevatedButton(
                  onPressed: onToggleMode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isManualMode ? ColorSettings.buttonColor : Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('按次充能', style: GoogleFonts.notoSansSc()),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: ElevatedButton(
                  onPressed: onToggleMode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !isManualMode ? ColorSettings.buttonColor : Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('时间充能', style: GoogleFonts.notoSansSc()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 充电进度信息（仅在自动充电时显示）
        // if (!isManualMode)
        //   Column(
        //     children: [
        //       Text(
        //         '当前电量: ${batteryLevel.toStringAsFixed(1)}%',
        //         style: GoogleFonts.notoSansSc(fontSize: 14, color: ColorSettings.textColor),
        //       ),
        //     ],
        //   ),
      ],
    );
  }
}
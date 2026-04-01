import 'package:flutter/material.dart';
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // 改为min避免溢出
          children: [
            ElevatedButton(
              onPressed: onToggleMode,
              style: ElevatedButton.styleFrom(
                backgroundColor: isManualMode ? Colors.blue : Colors.grey,
                foregroundColor: Colors.white,
              ),
              child: const Text('手动模式'),
            ),
            const SizedBox(width: 20),
            ElevatedButton(
              onPressed: onToggleMode,
              style: ElevatedButton.styleFrom(
                backgroundColor: !isManualMode ? Colors.blue : Colors.grey,
                foregroundColor: Colors.white,
              ),
              child: const Text('自动模式'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 充电进度信息（仅在自动充电时显示）
        if (!isManualMode)
          Column(
            children: [
              Text(
                '当前电量: ${batteryLevel.toStringAsFixed(1)}%',
                style: TextStyle(fontSize: 14, color: ColorSettings.textColor),
              ),
            ],
          ),
      ],
    );
  }
}
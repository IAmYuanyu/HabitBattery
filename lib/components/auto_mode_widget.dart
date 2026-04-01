import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_battery/models/color_settings.dart';

class AutoModeWidget extends StatelessWidget {
  final bool isAutoCharging;
  final double targetTime;
  final String timeUnit;
  final TextEditingController timeController;
  final String timeRemaining;
  final VoidCallback onToggleAutoCharging;
  final ValueChanged<String> onTimeUnitChanged;
  final ValueChanged<String> onTargetTimeChanged;

  const AutoModeWidget({
    super.key,
    required this.isAutoCharging,
    required this.targetTime,
    required this.timeUnit,
    required this.timeController,
    required this.timeRemaining,
    required this.onToggleAutoCharging,
    required this.onTimeUnitChanged,
    required this.onTargetTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 目标时间设置
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Row(
            children: [
              Text('目标时间:', style: GoogleFonts.notoSansSc(fontSize: 16, color: ColorSettings.textColor)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: timeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: '输入目标时间',
                  ),
                  onChanged: onTargetTimeChanged,
                ),
              ),
              const SizedBox(width: 10),
              DropdownButton<String>(
                value: timeUnit,
                items: ['秒', '分钟', '小时'].map((String unit) {
                  return DropdownMenuItem<String>(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (value) => onTimeUnitChanged(value!),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 剩余时间显示
        if (isAutoCharging)
          Text(
            '剩余时间: $timeRemaining',
            style: GoogleFonts.notoSansSc(fontSize: 16, color: ColorSettings.textColor),
          ),
        const SizedBox(height: 20),

        // 开始/休息按钮
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: onToggleAutoCharging,
              style: ElevatedButton.styleFrom(
                backgroundColor: isAutoCharging ? Colors.orange : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              child: Text(isAutoCharging ? '休息' : '开始', style: GoogleFonts.notoSansSc(fontSize: 18, color: ColorSettings.textColor)),
            ),
          ],
        ),
      ],
    );
  }
}
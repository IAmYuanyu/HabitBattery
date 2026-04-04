import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/color_settings.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题
        // Text(
        //   '自动模式',
        //   style: GoogleFonts.notoSansSc(
        //     fontSize: 18,
        //     fontWeight: FontWeight.bold,
        //     color: Colors.white,
        //   ),
        // ),
        const SizedBox(height: 16),

        // 目标时间设置
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Color.fromRGBO(255, 255, 255, 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '目标时间',
                style: GoogleFonts.notoSansSc(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: timeController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.notoSansSc(color: Colors.white),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Color.fromRGBO(255, 255, 255, 0.3)),
                        ),
                        hintText: '输入目标时间',
                        hintStyle: GoogleFonts.notoSansSc(color: Colors.grey.shade500),
                      ),
                      onChanged: onTargetTimeChanged,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(255, 255, 255, 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: timeUnit,
                      style: GoogleFonts.notoSansSc(color: Colors.white),
                      dropdownColor: Color.fromRGBO(30, 30, 30, 0.9),
                      items: ['秒', '分钟', '小时'].map((String unit) {
                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(unit, style: GoogleFonts.notoSansSc(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (value) => onTimeUnitChanged(value!),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 剩余时间显示
        if (isAutoCharging)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color.fromRGBO(255, 255, 255, 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '剩余时间:',
                  style: GoogleFonts.notoSansSc(fontSize: 16, color: Colors.white70),
                ),
                Text(
                  timeRemaining,
                  style: GoogleFonts.notoSansSc(fontSize: 16, color: Colors.white),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),

        // 开始/休息按钮
        Container(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onToggleAutoCharging,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorSettings.buttonColor,
              foregroundColor: ColorSettings.textColor,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isAutoCharging ? '休息' : '开始充电',
              style: GoogleFonts.notoSansSc(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
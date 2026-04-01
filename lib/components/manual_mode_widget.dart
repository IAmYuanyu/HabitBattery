import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_battery/models/color_settings.dart';

class ManualModeWidget extends StatelessWidget {
  final double stepValue;
  final TextEditingController stepController;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final ValueChanged<String> onStepValueChanged;

  const ManualModeWidget({
    super.key,
    required this.stepValue,
    required this.stepController,
    required this.onIncrease,
    required this.onDecrease,
    required this.onStepValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 步长设置
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Row(
            children: [
              Text('每次增减电量:', style: GoogleFonts.notoSansSc(fontSize: 16, color: ColorSettings.textColor)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: stepController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: '输入增减步长',
                    suffixText: '%',
                  ),
                  onChanged: onStepValueChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 增减按钮
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: onDecrease,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              child: Text('- 减少电量', style: GoogleFonts.notoSansSc(fontSize: 18, color: ColorSettings.textColor)),
            ),
            const SizedBox(width: 20),
            ElevatedButton(
              onPressed: onIncrease,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              child: Text('+ 增加电量', style: GoogleFonts.notoSansSc(fontSize: 18, color: ColorSettings.textColor)),
            ),
          ],
        ),
      ],
    );
  }
}
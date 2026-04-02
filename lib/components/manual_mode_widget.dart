import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/color_settings.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题
        Text(
          '手动模式',
          style: GoogleFonts.notoSansSc(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),

        // 步长设置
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
                '每次增减电量',
                style: GoogleFonts.notoSansSc(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stepController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.notoSansSc(color: Colors.white),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color.fromRGBO(255, 255, 255, 0.3)),
                  ),
                  hintText: '输入增减步长',
                  hintStyle: GoogleFonts.notoSansSc(color: Colors.grey.shade500),
                  suffixText: '%',
                  suffixStyle: GoogleFonts.notoSansSc(color: Colors.white70),
                ),
                onChanged: onStepValueChanged,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 增减按钮
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: onDecrease,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.buttonColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('- 减少电量', style: GoogleFonts.notoSansSc(fontSize: 16)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: onIncrease,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.buttonColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('+ 增加电量', style: GoogleFonts.notoSansSc(fontSize: 16)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
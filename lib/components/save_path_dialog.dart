import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_battery/utils/app_settings.dart';
import 'package:file_picker/file_picker.dart';
import '../models/color_settings.dart';
import '../main.dart';

class SavePathDialog extends StatelessWidget {
  const SavePathDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return AlertDialog(
      title: Text(
        '自定义数据保存路径',
        style: GoogleFonts.notoSansSc(
          color: isDarkMode ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: isDarkMode ? Color.fromRGBO(30, 30, 30, 1) : Colors.white,
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '当前默认保存位置：',
              style: GoogleFonts.notoSansSc(
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            FutureBuilder<String>(
              future: AppSettings.getActualSavePath(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    snapshot.data!,
                    style: GoogleFonts.notoSansSc(
                      color: isDarkMode ? Colors.white : Colors.black87,
                      fontSize: 12,
                    ),
                  );
                }
                return const CircularProgressIndicator();
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  // 让用户选择文件夹
                  String? selectedPath = await FilePicker.platform.getDirectoryPath();
                  if (selectedPath != null) {
                    await AppSettings.setCustomSavePath(selectedPath);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('自定义保存路径已设置为: $selectedPath'),
                          duration: const Duration(seconds: 3),
                        ),
                      );
                      Navigator.of(context).pop();
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.baseColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '选择自定义保存路径',
                  style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await AppSettings.clearCustomSavePath();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('已恢复默认保存路径'),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                    Navigator.of(context).pop();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '恢复默认路径',
                  style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            '关闭',
            style: GoogleFonts.notoSansSc(
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}
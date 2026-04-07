import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_battery/utils/app_settings.dart';
import '../models/color_settings.dart';
import '../models/sun_model.dart';
import '../main.dart';
import 'save_path_dialog.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return AlertDialog(
      title: Text(
        '数据管理',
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
            // 导出设置按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    final settings = await AppSettings.loadSettings();
                    final filePath = await AppSettings.exportSettings(settings);

                    // 显示导出成功消息
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('设置已导出到: $filePath'),
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('导出失败: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.baseColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '导出设置',
                  style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 导入设置按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    final settings = await AppSettings.importSettings();

                    // 保存导入的设置
                    await AppSettings.saveSettings(
                      batteryLevel: settings['batteryLevel'],
                      stepValue: settings['stepValue'],
                      isAutoCharging: settings['isAutoCharging'],
                      isManualMode: settings['isManualMode'],
                      targetTime: settings['targetTime'],
                      timeUnit: settings['timeUnit'],
                      baseColor: settings['baseColor'],
                      sunModel: settings['sunModel'] ?? SunModel(),
                    );

                    // 显示确认对话框
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('确认导入', style: GoogleFonts.notoSansSc()),
                          content: Text('这将覆盖当前所有设置，确定要继续吗？',
                              style: GoogleFonts.notoSansSc()),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text('取消', style: GoogleFonts.notoSansSc()),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();

                                // 重新加载应用
                                if (context.mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const MyApp(),
                                    ),
                                  );
                                }
                              },
                              child: Text('确定', style: GoogleFonts.notoSansSc()),
                            ),
                          ],
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('导入失败: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.baseColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '导入设置',
                  style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 自定义保存路径按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const SavePathDialog(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.baseColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '数据备份路径',
                  style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 重置设置按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('重置所有数据', style: GoogleFonts.notoSansSc(color: Colors.white)),
                      content: Text('这将清除所有数据并恢复默认值（包含统计数据），确定要继续吗？',
                          style: GoogleFonts.notoSansSc(color: Colors.white)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('取消', style: GoogleFonts.notoSansSc()),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await AppSettings.resetAllSettings();
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();

                              // 重新加载应用
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MyApp(),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: Text('重置', style: GoogleFonts.notoSansSc()),
                        ),
                      ],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '重置所有数据',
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
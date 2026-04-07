import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_battery/utils/app_settings.dart';
import '../models/color_settings.dart';
import '../models/sun_model.dart';
import '../main.dart';
import 'save_path_dialog.dart';
import 'color_picker_dialog.dart';

class UnifiedSettingsDialog extends StatefulWidget {
  final VoidCallback onColorChanged;
  final ValueListenable<SunModel> sunModelListenable;

  const UnifiedSettingsDialog({
    super.key,
    required this.onColorChanged,
    required this.sunModelListenable,
  });

  @override
  State<UnifiedSettingsDialog> createState() => _UnifiedSettingsDialogState();
}

class _UnifiedSettingsDialogState extends State<UnifiedSettingsDialog> {
  int _selectedIndex = 0;
  late List<Map<String, dynamic>> _menuItems;

  @override
  void initState() {
    super.initState();
    _menuItems = [
      {
        'title': '数据管理',
        'icon': Icons.storage,
        'page': const DataManagementPage(),
      },
      {
        'title': '颜色主题',
        'icon': Icons.palette,
        'page': ColorThemePage(onColorChanged: widget.onColorChanged),
      },
      {
        'title': '数据统计',
        'icon': Icons.analytics,
        'page': const StatisticsPage(),
      },
      {
        'title': '状态查看',
        'icon': Icons.visibility,
        'page': StatusViewPage(sunModelListenable: widget.sunModelListenable),
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 300,
          minHeight: 300,
          maxWidth: MediaQuery.of(context).size.width * 0.95,
          maxHeight: MediaQuery.of(context).size.height * 0.95,
        ),
        child: Row(
          children: [
            // 左侧菜单栏
            Container(
              width: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '设置',
                      style: GoogleFonts.notoSansSc(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _menuItems.length,
                      itemBuilder: (context, index) {
                        final item = _menuItems[index];
                        return _MenuItem(
                          title: item['title'],
                          icon: item['icon'],
                          isSelected: index == _selectedIndex,
                          onTap: () {
                            setState(() {
                              _selectedIndex = index;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // 右侧内容区域
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _menuItems[_selectedIndex]['page'],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MenuItem({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade100 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue.shade600 : Colors.grey.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.notoSansSc(
                fontSize: 12,
                color: isSelected ? Colors.blue.shade600 : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DataManagementPage extends StatelessWidget {
  const DataManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '数据管理',
            style: GoogleFonts.notoSansSc(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '管理应用数据和设置',
            style: GoogleFonts.notoSansSc(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  final settings = await AppSettings.loadSettings();
                  final filePath = await AppSettings.exportSettings(settings);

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

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  final settings = await AppSettings.importSettings();

                  if (!context.mounted) return;

                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('确认导入', style: GoogleFonts.notoSansSc()),
                      content: Text(
                        '这将覆盖当前所有设置，确定要继续吗？',
                        style: GoogleFonts.notoSansSc(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('取消', style: GoogleFonts.notoSansSc()),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            if (!context.mounted) return;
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

                            Navigator.of(context).pop();
                            Navigator.of(context).pop();

                            if (!context.mounted) return;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MyApp(),
                              ),
                            );
                          },
                          child: Text('确定', style: GoogleFonts.notoSansSc()),
                        ),
                      ],
                    ),
                  );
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

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(
                      '重置所有数据',
                      style: GoogleFonts.notoSansSc(color: Colors.white),
                    ),
                    content: Text(
                      '这将清除所有数据并恢复默认值（包含统计数据），确定要继续吗？',
                      style: GoogleFonts.notoSansSc(color: Colors.white),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('取消', style: GoogleFonts.notoSansSc()),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: Text('重置', style: GoogleFonts.notoSansSc()),
                      ),
                    ],
                  ),
                );

                if (result == true) {
                  await AppSettings.resetAllSettings();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const MyApp()),
                    );
                  }
                }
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
    );
  }
}

class ColorThemePage extends StatelessWidget {
  final VoidCallback onColorChanged;

  const ColorThemePage({super.key, required this.onColorChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '颜色主题',
              style: GoogleFonts.notoSansSc(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '自定义应用的主题颜色',
              style: GoogleFonts.notoSansSc(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 32),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: ColorSettings.gradientColors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400, width: 2),
              ),
              child: Column(
                children: [
                  Text(
                    '当前主题预览',
                    style: GoogleFonts.notoSansSc(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ColorSettings.textColor,
                      shadows: [
                        Shadow(
                          blurRadius: 4,
                          color: Colors.black.withAlpha(128),
                          offset: const Offset(1, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '电池电量: 0%',
                    style: GoogleFonts.notoSansSc(
                      fontSize: 14,
                      color: ColorSettings.textColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => ColorPickerDialog(
                      initialColor: ColorSettings.baseColor,
                      onColorChanged: (color) {
                        ColorSettings.baseColor = color;
                        onColorChanged();
                        Navigator.of(context).pop();
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.baseColor,
                  foregroundColor: ColorSettings.textColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '选择颜色',
                  style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusViewPage extends StatefulWidget {
  final ValueListenable<SunModel> sunModelListenable;

  const StatusViewPage({
    super.key,
    required this.sunModelListenable,
  });

  @override
  State<StatusViewPage> createState() => _StatusViewPageState();
}

class _StatusViewPageState extends State<StatusViewPage> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SunModel>(
      valueListenable: widget.sunModelListenable,
      builder: (context, sunModel, child) {
        final sunProgress = sunModel.sunProgress;
        final plantState = sunModel.plantState;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '状态查看',
                style: GoogleFonts.notoSansSc(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '查看当前太阳和植物的状态',
                style: GoogleFonts.notoSansSc(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 32),

              // 太阳升起进度
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.wb_sunny,
                      size: 40,
                      color: Colors.orange.shade400,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '太阳升起进度',
                            style: GoogleFonts.notoSansSc(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${sunProgress.toStringAsFixed(1)}%',
                            style: GoogleFonts.notoSansSc(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: sunProgress / 100.0,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.orange.shade400,
                            ),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '太阳的升起进度影响植物的生长状态',
                            style: GoogleFonts.notoSansSc(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 植物状态
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.nature,
                      size: 40,
                      color: Colors.green.shade400,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '植物状态',
                            style: GoogleFonts.notoSansSc(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${plantState.toStringAsFixed(1)}%',
                            style: GoogleFonts.notoSansSc(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: plantState / 100.0,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.green.shade400,
                            ),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getPlantStatusDescription(plantState),
                            style: GoogleFonts.notoSansSc(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getPlantStatusDescription(double plantState) {
    if (plantState >= 80) {
      return '植物充满活力，生长旺盛';
    } else if (plantState >= 60) {
      return '植物状态良好，正常生长';
    } else if (plantState >= 40) {
      return '植物状态一般，需要关注';
    } else if (plantState >= 20) {
      return '植物状态较差，需要照顾';
    } else {
      return '植物状态危急，需要立即照顾';
    }
  }
}

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 280, minHeight: 280),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '数据统计',
                style: GoogleFonts.notoSansSc(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '查看应用的使用统计信息',
                style: GoogleFonts.notoSansSc(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 32),

              FutureBuilder<Map<String, dynamic>>(
                future: AppSettings.getStatistics(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final stats = snapshot.data!;
                    final increaseCount = stats['increaseCount'] ?? 0;
                    final totalChargeTime = stats['totalChargeTime'] ?? 0.0;
                    final fullChargeCount = stats['fullChargeCount'] ?? 0;

                    return Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_circle,
                                size: 40,
                                color: Colors.blue.shade400,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '累计增加次数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$increaseCount 次',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '手动增加电量的总次数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.battery_charging_full,
                                size: 40,
                                color: Colors.green.shade400,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '累计充满次数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$fullChargeCount 次',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '电池充满到100%的总次数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.timer,
                                size: 40,
                                color: Colors.blue.shade400,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '累计充电时间',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTime(totalChargeTime),
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '自动充电的总时长',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.nature,
                                size: 40,
                                color: Colors.green.shade400,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '植物健康天数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${stats['plantHealthyDays'] ?? 0} 天',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '植物状态≥60%的天数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.trending_up,
                                size: 40,
                                color: Colors.green.shade400,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '连续健康天数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${stats['plantContinuousHealthyDays'] ?? 0} 天',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '植物连续保持健康的最高天数',
                                      style: GoogleFonts.notoSansSc(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text(
                                    '重置统计数据',
                                    style: GoogleFonts.notoSansSc(
                                      color: Colors.white,
                                    ),
                                  ),
                                  content: Text(
                                    '这将清除所有统计数据，确定要继续吗？',
                                    style: GoogleFonts.notoSansSc(
                                      color: Colors.white,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: Text(
                                        '取消',
                                        style: GoogleFonts.notoSansSc(),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        await AppSettings.resetStatistics();
                                        if (context.mounted) {
                                          Navigator.of(context).pop();
                                          Navigator.of(context).pop();
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: Text(
                                        '重置',
                                        style: GoogleFonts.notoSansSc(),
                                      ),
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
                              '重置统计数据',
                              style: GoogleFonts.notoSansSc(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(double seconds) {
    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final remainingSeconds = (seconds % 60).floor();

    if (hours > 0) {
      return '$hours小时$minutes分钟$remainingSeconds秒';
    } else if (minutes > 0) {
      return '$minutes分钟$remainingSeconds秒';
    } else {
      return '$remainingSeconds秒';
    }
  }
}

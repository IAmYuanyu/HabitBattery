import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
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
        'title': '每日情况',
        'icon': Icons.calendar_month,
        'page': const DailyStatusPage(),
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

class DailyStatusPage extends StatefulWidget {
  const DailyStatusPage({super.key});

  @override
  State<DailyStatusPage> createState() => _DailyStatusPageState();
}

class _DailyStatusPageState extends State<DailyStatusPage> {
  final TextEditingController _retentionController = TextEditingController();
  Map<String, dynamic> _snapshots = {};
  Map<String, dynamic>? _selectedSnapshot;
  Map<String, dynamic>? _rangeStats;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  int _retentionDays = 365;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _selectedDay = today;
    _rangeEnd = today;
    _rangeStart = today.subtract(const Duration(days: 6));
    _loadData();
  }

  @override
  void dispose() {
    _retentionController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final retentionDays = await AppSettings.getDailyRetentionDays();
    final snapshots = await AppSettings.getAllDailySnapshots();
    if (!mounted) return;
    setState(() {
      _retentionDays = retentionDays;
      _retentionController.text = retentionDays.toString();
      _snapshots = snapshots;
      _loading = false;
    });
    await _loadSelectedSnapshot(_selectedDay ?? DateTime.now());
    await _loadRangeStats();
  }

  Future<void> _loadSelectedSnapshot(DateTime date) async {
    final snapshot = await AppSettings.getDailySnapshot(
      DateTime(date.year, date.month, date.day),
    );
    if (!mounted) return;
    setState(() {
      _selectedSnapshot = snapshot;
    });
  }

  Future<void> _loadRangeStats() async {
    if (_rangeStart == null || _rangeEnd == null) {
      if (!mounted) return;
      setState(() {
        _rangeStats = null;
      });
      return;
    }
    final start = _rangeStart!;
    final end = _rangeEnd!;
    final stats = await AppSettings.getDailyRangeStatistics(start, end);
    if (!mounted) return;
    setState(() {
      _rangeStats = stats;
    });
  }

  Map<String, dynamic>? _snapshotForDay(DateTime day) {
    final key = AppSettings.formatDateKey(DateTime(day.year, day.month, day.day));
    final raw = _snapshots[key];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  String _formatDate(DateTime date) {
    return AppSettings.formatDateKey(date);
  }

  String _detailTitle(DateTime selectedDate) {
    final today = DateTime.now();
    final isToday = selectedDate.year == today.year &&
        selectedDate.month == today.month &&
        selectedDate.day == today.day;
    final label = isToday ? '统计中' : _formatDate(selectedDate);
    return '当日详情（$label）';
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

  String _plantStatusTag(double plantState) {
    if (plantState >= 80) {
      return '旺盛';
    } else if (plantState >= 60) {
      return '健康';
    } else if (plantState >= 40) {
      return '一般';
    } else if (plantState >= 20) {
      return '较差';
    } else {
      return '危急';
    }
  }

  Widget _buildDayCell(DateTime day, Map<String, dynamic>? snapshot,
      {required bool isSelected, required bool isToday}) {
    final battery = (snapshot?['batteryLevel'] as num?)?.toDouble();
    final plantState = (snapshot?['plantState'] as num?)?.toDouble();
    final batteryText = battery != null ? '${battery.round()}%' : '';
    final plantText = plantState != null ? _plantStatusTag(plantState) : '';
    final borderColor = isSelected
        ? Colors.blue.shade400
        : isToday
            ? Colors.orange.shade300
            : Colors.transparent;

    return SizedBox.expand(
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: GoogleFonts.notoSansSc(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (batteryText.isNotEmpty)
              Flexible(
                child: Text(
                  batteryText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoSansSc(
                    fontSize: 9,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
              ),
            if (plantText.isNotEmpty)
              Flexible(
                child: Text(
                  plantText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoSansSc(
                    fontSize: 9,
                    color: Colors.green.shade600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickRangeStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _rangeStart ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    final normalized = DateTime(picked.year, picked.month, picked.day);
    setState(() {
      _rangeStart = normalized;
      if (_rangeEnd != null && _rangeEnd!.isBefore(normalized)) {
        _rangeEnd = normalized;
      }
    });
    await _loadRangeStats();
  }

  Future<void> _pickRangeEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _rangeEnd ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    final normalized = DateTime(picked.year, picked.month, picked.day);
    setState(() {
      _rangeEnd = normalized;
      if (_rangeStart != null && _rangeStart!.isAfter(normalized)) {
        _rangeStart = normalized;
      }
    });
    await _loadRangeStats();
  }

  Future<void> _saveRetentionDays() async {
    final parsed = int.tryParse(_retentionController.text.trim());
    final normalized = parsed == null || parsed < 1 ? 1 : parsed;
    await AppSettings.setDailyRetentionDays(normalized);
    await _loadData();
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required String description,
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: iconColor ?? Colors.blue.shade400),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.notoSansSc(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.notoSansSc(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final selectedDate = _selectedDay ?? DateTime.now();
    final snapshot = _selectedSnapshot;
    final battery = (snapshot?['batteryLevel'] as num?)?.toDouble();
    final sunProgress = (snapshot?['sunProgress'] as num?)?.toDouble();
    final plantState = (snapshot?['plantState'] as num?)?.toDouble();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '每日情况',
              style: GoogleFonts.notoSansSc(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '查看每日退出时的电量与植物状态',
              style: GoogleFonts.notoSansSc(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),
            TableCalendar(
              firstDay: DateTime.now().subtract(Duration(days: _retentionDays - 1)),
              lastDay: DateTime.now(),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              availableCalendarFormats: const {
                CalendarFormat.month: '月',
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                _loadSelectedSnapshot(selectedDay);
              },
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                todayDecoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.blue.shade200,
                  shape: BoxShape.circle,
                ),
                cellMargin: const EdgeInsets.all(2),
              ),
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  final snapshot = _snapshotForDay(day);
                  return _buildDayCell(
                    day,
                    snapshot,
                    isSelected: isSameDay(day, _selectedDay),
                    isToday: isSameDay(day, DateTime.now()),
                  );
                },
                todayBuilder: (context, day, focusedDay) {
                  final snapshot = _snapshotForDay(day);
                  return _buildDayCell(
                    day,
                    snapshot,
                    isSelected: isSameDay(day, _selectedDay),
                    isToday: true,
                  );
                },
                selectedBuilder: (context, day, focusedDay) {
                  final snapshot = _snapshotForDay(day);
                  return _buildDayCell(
                    day,
                    snapshot,
                    isSelected: true,
                    isToday: isSameDay(day, DateTime.now()),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _detailTitle(selectedDate),
              style: GoogleFonts.notoSansSc(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            if (snapshot == null)
              Text(
                '当天没有记录数据',
                style: GoogleFonts.notoSansSc(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              )
            else ...[
              _buildInfoCard(
                icon: Icons.battery_full,
                title: '电量',
                value: '${battery?.toStringAsFixed(1) ?? '0'}%',
                description: '当天最后一次退出时电量',
                iconColor: Colors.green.shade500,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.wb_sunny,
                title: '太阳进度',
                value: '${sunProgress?.toStringAsFixed(1) ?? '0'}%',
                description: '当天最后一刻的太阳进度',
                iconColor: Colors.orange.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.nature,
                title: '植物状态',
                value: '${plantState?.toStringAsFixed(1) ?? '0'}%',
                description: '当天最后一刻的植物状态',
                iconColor: Colors.green.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.add_circle,
                title: '手动增加次数',
                value: '${snapshot['dailyIncreaseCount'] ?? 0} 次',
                description: '当天手动增加电量的次数',
                iconColor: Colors.blue.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.battery_charging_full,
                title: '充满次数',
                value: '${snapshot['dailyFullChargeCount'] ?? 0} 次',
                description: '当天电量充满的次数',
                iconColor: Colors.green.shade500,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.timer,
                title: '充电时长',
                value: _formatTime(
                  (snapshot['dailyChargeTime'] as num?)?.toDouble() ?? 0.0,
                ),
                description: '当天自动充电累计时长',
                iconColor: Colors.blue.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.bolt,
                title: '充电量',
                value:
                    '${(snapshot['dailyChargeAmount'] as num?)?.toDouble().toStringAsFixed(1) ?? '0.0'}',
                description: '当天累计增加的电量',
                iconColor: Colors.orange.shade400,
              ),
            ],
            const SizedBox(height: 24),
            Text(
              '范围统计',
              style: GoogleFonts.notoSansSc(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _pickRangeStart,
                    child: Text(
                      _rangeStart == null ? '选择开始日期' : _formatDate(_rangeStart!),
                      style: GoogleFonts.notoSansSc(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _pickRangeEnd,
                    child: Text(
                      _rangeEnd == null ? '选择结束日期' : _formatDate(_rangeEnd!),
                      style: GoogleFonts.notoSansSc(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_rangeStats == null)
              Text(
                '请选择统计范围',
                style: GoogleFonts.notoSansSc(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              )
            else ...[
              _buildInfoCard(
                icon: Icons.add_circle,
                title: '累计增加次数',
                value: '${_rangeStats?['totalIncreaseCount'] ?? 0} 次',
                description: '范围内手动增加电量次数',
                iconColor: Colors.blue.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.battery_charging_full,
                title: '累计充满次数',
                value: '${_rangeStats?['totalFullChargeCount'] ?? 0} 次',
                description: '范围内电量充满次数',
                iconColor: Colors.green.shade500,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.timer,
                title: '累计充电时长',
                value: _formatTime(
                  (_rangeStats?['totalChargeTime'] as num?)?.toDouble() ?? 0.0,
                ),
                description: '范围内自动充电累计时长',
                iconColor: Colors.blue.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.bolt,
                title: '累计充电量',
                value:
                    '${(_rangeStats?['totalChargeAmount'] as num?)?.toDouble().toStringAsFixed(1) ?? '0.0'}',
                description: '范围内累计增加的电量',
                iconColor: Colors.orange.shade400,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.nature,
                title: '健康天数',
                value: '${_rangeStats?['healthyDays'] ?? 0} 天',
                description: '植物状态≥60%的天数',
                iconColor: Colors.green.shade500,
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.trending_up,
                title: '最长连续健康天数',
                value: '${_rangeStats?['longestHealthyStreak'] ?? 0} 天',
                description: '范围内最长连续健康天数',
                iconColor: Colors.green.shade400,
              ),
            ],
            const SizedBox(height: 24),
            Text(
              '数据保留时长',
              style: GoogleFonts.notoSansSc(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _retentionController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '保留天数',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    style: GoogleFonts.notoSansSc(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _saveRetentionDays,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorSettings.baseColor,
                    foregroundColor: ColorSettings.textColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  child: Text(
                    '保存',
                    style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '设置每日情况数据的保留天数，超过范围的旧数据会自动清理。',
              style: GoogleFonts.notoSansSc(fontSize: 12, color: Colors.black54),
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

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import 'components/battery_widget.dart';
import 'components/manual_mode_widget.dart';
import 'components/auto_mode_widget.dart';
import 'components/mode_toggle_widget.dart';
import 'components/color_picker_dialog.dart';
import 'components/plant_widget.dart';
import 'components/settings_dialog.dart';
import 'models/battery_model.dart';
import 'models/color_settings.dart';
import 'utils/time_utils.dart';
import 'utils/app_settings.dart';
import 'utils/sound_manager.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Battery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: ColorSettings.baseColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.notoSansScTextTheme(),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorSettings.buttonColor,
            foregroundColor: ColorSettings.textColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ),
      home: const BatteryPage(),
    );
  }
}

class BatteryPage extends StatefulWidget {
  const BatteryPage({super.key});

  @override
  State<BatteryPage> createState() => _BatteryPageState();
}

class _BatteryPageState extends State<BatteryPage> {
  BatteryModel _model = BatteryModel();
  final TextEditingController _stepController = TextEditingController(text: "1.0");
  final TextEditingController _timeController = TextEditingController(text: "60");
  Timer? _chargingTimer;
  DateTime? _chargingStartTime;
  double _initialBatteryLevel = 0.0;

  @override
  void initState() {
    super.initState();
    _stepController.text = _model.stepValue.toString();
    _timeController.text = _model.targetTime.toString();
    _loadSavedSettings();
  }

  // 加载保存的设置
  void _loadSavedSettings() async {
    try {
      final settings = await AppSettings.loadSettings();
      setState(() {
        _model = BatteryModel(
          batteryLevel: settings['batteryLevel'],
          stepValue: settings['stepValue'],
          isAutoCharging: settings['isAutoCharging'],
          isManualMode: settings['isManualMode'],
          targetTime: settings['targetTime'],
          timeUnit: settings['timeUnit'],
        );
      });

      // 更新控制器文本
      _stepController.text = _model.stepValue.toString();
      _timeController.text = _model.targetTime.toString();

      // 更新颜色设置
      ColorSettings.baseColor = settings['baseColor'];
    } catch (e) {
      // 如果加载失败，使用默认设置
    }
  }

  @override
  void dispose() {
    _stepController.dispose();
    _timeController.dispose();
    _chargingTimer?.cancel();
    SoundManager.dispose();
    super.dispose();
  }

  void _updateModel(BatteryModel newModel) {
    setState(() {
      _model = newModel;
    });

    // 保存设置
    _saveSettings();
  }

  // 保存设置
  void _saveSettings() async {
    try {
      await AppSettings.saveSettings(
        batteryLevel: _model.batteryLevel,
        stepValue: _model.stepValue,
        isAutoCharging: _model.isAutoCharging,
        isManualMode: _model.isManualMode,
        targetTime: _model.targetTime,
        timeUnit: _model.timeUnit,
        baseColor: ColorSettings.baseColor,
      );
    } catch (e) {
      // 保存失败处理
    }
  }

  void _increaseBattery() {
    final newLevel = (_model.batteryLevel + _model.stepValue).clamp(0.0, 100.0);
    _updateModel(_model.copyWith(
      batteryLevel: newLevel,
    ));

    // 检查是否充满电并播放音效
    if (newLevel >= 100.0) {
      SoundManager.playFullChargeSound();
    }
  }

  void _decreaseBattery() {
    _updateModel(_model.copyWith(
      batteryLevel: (_model.batteryLevel - _model.stepValue).clamp(0.0, 100.0),
    ));
  }

  void _updateStepValue(String value) {
    final stepValue = double.tryParse(value) ?? 1.0;
    _updateModel(_model.copyWith(
      stepValue: TimeUtils.clampValue(stepValue, 0.1, 100.0),
    ));
  }

  void _toggleMode() {
    final newMode = !_model.isManualMode;
    _updateModel(_model.copyWith(
      isManualMode: newMode,
    ));
    if (!newMode) {
      _stopAutoCharging();
    }
  }

  void _toggleAutoCharging() {
    if (_model.isAutoCharging) {
      _stopAutoCharging();
    } else {
      _startAutoCharging();
    }
  }

  void _startAutoCharging() {
    if (_model.batteryLevel >= 100.0) return;

    _updateModel(_model.copyWith(
      isAutoCharging: true,
    ));
    _chargingStartTime = DateTime.now();
    _initialBatteryLevel = _model.batteryLevel;

    final targetSeconds = TimeUtils.getTargetSeconds(_model.targetTime, _model.timeUnit);
    final chargePerSecond = 100.0 / targetSeconds;

    _chargingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_model.batteryLevel >= 100.0) {
        _stopAutoCharging();
        return;
      }

      _updateModel(_model.copyWith(
        batteryLevel: (_model.batteryLevel + chargePerSecond).clamp(0.0, 100.0),
      ));
    });
  }

  void _stopAutoCharging() {
    _chargingTimer?.cancel();
    _updateModel(_model.copyWith(
      isAutoCharging: false,
    ));
    _chargingStartTime = null;
    _initialBatteryLevel = 0.0;

    // 检查是否充满电并播放音效
    if (_model.batteryLevel >= 100.0) {
      SoundManager.playFullChargeSound();
    }
  }

  void _updateTargetTime(String value) {
    final targetTime = double.tryParse(value) ?? 60.0;
    _updateModel(_model.copyWith(
      targetTime: TimeUtils.clampValue(targetTime, 1.0, 100000.0),
    ));
  }

  void _changeTimeUnit(String unit) {
    _updateModel(_model.copyWith(
      timeUnit: unit,
    ));
  }

  String _getTimeRemaining() {
    if (!_model.isAutoCharging || _chargingStartTime == null) return '';

    final targetSeconds = TimeUtils.getTargetSeconds(_model.targetTime, _model.timeUnit);
    final elapsedSeconds = DateTime.now().difference(_chargingStartTime!).inSeconds;
    final totalTimeNeeded = targetSeconds * ((100.0 - _initialBatteryLevel) / 100.0);
    final remainingSeconds = totalTimeNeeded - elapsedSeconds;
    final clampedSeconds = remainingSeconds < 0 ? 0 : remainingSeconds;

    return TimeUtils.formatTimeRemaining(clampedSeconds.round());
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => ColorPickerDialog(
        initialColor: ColorSettings.baseColor,
        onColorChanged: (color) {
          ColorSettings.baseColor = color;
          setState(() {});
          _saveSettings(); // 保存颜色设置
        },
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null, // 移除顶部AppBar
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ColorSettings.gradientColors,
          ),
        ),
        child: Stack(
          children: [
            // 主内容区域
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // 电池显示区域 - 水平布局
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(255, 255, 255, 0.08),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '当前电量',
                                        style: GoogleFonts.notoSansSc(
                                          fontSize: 18,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${_model.batteryLevel.round()}%',
                                        style: GoogleFonts.notoSansSc(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                BatteryWidget(level: _model.batteryLevel),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 植物状态显示
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(255, 255, 255, 0.08),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '植物状态',
                                  style: GoogleFonts.notoSansSc(
                                    fontSize: 16,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: PlantWidget(batteryLevel: _model.batteryLevel),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 控制区域
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(255, 255, 255, 0.08),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: Column(
                              children: [
                                ModeToggleWidget(
                                  isManualMode: _model.isManualMode,
                                  onToggleMode: _toggleMode,
                                  batteryLevel: _model.batteryLevel,
                                ),
                                const SizedBox(height: 12),

                                // 模式相关设置
                                if (_model.isManualMode)
                                  ManualModeWidget(
                                    stepValue: _model.stepValue,
                                    stepController: _stepController,
                                    onIncrease: _increaseBattery,
                                    onDecrease: _decreaseBattery,
                                    onStepValueChanged: _updateStepValue,
                                  ),

                                if (!_model.isManualMode)
                                  AutoModeWidget(
                                    isAutoCharging: _model.isAutoCharging,
                                    targetTime: _model.targetTime,
                                    timeUnit: _model.timeUnit,
                                    timeController: _timeController,
                                    timeRemaining: _getTimeRemaining(),
                                    onToggleAutoCharging: _toggleAutoCharging,
                                    onTimeUnitChanged: _changeTimeUnit,
                                    onTargetTimeChanged: _updateTargetTime,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // 右下角按钮组
            Positioned(
              bottom: 16,
              right: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 数据管理按钮
                  FloatingActionButton(
                    onPressed: _showSettingsDialog,
                    backgroundColor: ColorSettings.baseColor,
                    foregroundColor: ColorSettings.textColor,
                    mini: true,
                    heroTag: 'settings_button',
                    child: const Icon(Icons.settings),
                  ),
                  const SizedBox(height: 8),
                  // 自定义颜色按钮
                  FloatingActionButton(
                    onPressed: _showColorPicker,
                    backgroundColor: ColorSettings.baseColor,
                    foregroundColor: ColorSettings.textColor,
                    heroTag: 'color_button',
                    child: const Icon(Icons.palette),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
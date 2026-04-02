import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import 'components/battery_widget.dart';
import 'components/manual_mode_widget.dart';
import 'components/auto_mode_widget.dart';
import 'components/mode_toggle_widget.dart';
import 'components/color_picker_dialog.dart';
import 'models/battery_model.dart';
import 'models/color_settings.dart';
import 'utils/time_utils.dart';
import 'window/floating_window_manager.dart';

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
  late FloatingWindowManager _windowManager;

  @override
  void initState() {
    super.initState();
    _stepController.text = _model.stepValue.toString();
    _timeController.text = _model.targetTime.toString();
    _windowManager = FloatingWindowManager();

    _windowManager.setBatteryModel(
      _model,
      _toggleAutoCharging,
      _openMainWindow,
    );
  }

  @override
  void dispose() {
    _stepController.dispose();
    _timeController.dispose();
    _chargingTimer?.cancel();
    _windowManager.closeFloatingWindow();
    super.dispose();
  }

  void _updateModel(BatteryModel newModel) {
    setState(() {
      _model = newModel;
    });
    _windowManager.setBatteryModel(
      _model,
      _toggleAutoCharging,
      _openMainWindow,
    );
    if (_windowManager.isFloatingWindowOpen) {
      _windowManager.updateFloatingWindow();
    }
  }

  void _increaseBattery() {
    _updateModel(_model.copyWith(
      batteryLevel: (_model.batteryLevel + _model.stepValue).clamp(0.0, 100.0),
    ));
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
        },
      ),
    );
  }

  void _openMainWindow() {
    // 打开主窗口逻辑
  }

  void _toggleFloatingWindow() {
    _windowManager.toggleFloatingWindow(context);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Habit Battery',
          style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
        ),
        backgroundColor: ColorSettings.baseColor,
        elevation: 2,
        foregroundColor: ColorSettings.textColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: _showColorPicker,
            tooltip: '自定义颜色',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ColorSettings.gradientColors,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // 电池显示区域 - 水平布局
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(255, 255, 255, 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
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
                      BatteryWidget(level: _model.batteryLevel),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 控制区域
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(255, 255, 255, 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      ModeToggleWidget(
                        isManualMode: _model.isManualMode,
                        onToggleMode: _toggleMode,
                        batteryLevel: _model.batteryLevel,
                      ),
                      const SizedBox(height: 20),

                      // 悬浮窗口控制
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(255, 255, 255, 0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '悬浮窗口',
                              style: GoogleFonts.notoSansSc(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                            Switch(
                              value: _windowManager.isFloatingWindowOpen,
                              onChanged: (value) => _toggleFloatingWindow(),
                              activeThumbColor: ColorSettings.buttonColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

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
    );
  }
}
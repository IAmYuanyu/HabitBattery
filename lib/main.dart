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
      debugShowCheckedModeBanner: false, // 移除debug标志
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.notoSansScTextTheme(), // 使用思源黑体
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
  double _initialBatteryLevel = 0.0; // 记录开始充电时的电量
  late FloatingWindowManager _windowManager;

  @override
  void initState() {
    super.initState();
    _stepController.text = _model.stepValue.toString();
    _timeController.text = _model.targetTime.toString();
    _windowManager = FloatingWindowManager();

    // 设置电池模型和相关回调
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
    _windowManager.closeFloatingWindow(); // 关闭悬浮窗口
    super.dispose();
  }

  void _updateModel(BatteryModel newModel) {
    setState(() {
      _model = newModel;
    });
    // 通知悬浮窗口管理器模型已更新
    _windowManager.setBatteryModel(
      _model,
      _toggleAutoCharging,
      _openMainWindow,
    );
    // 强制更新悬浮窗口显示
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
    _initialBatteryLevel = _model.batteryLevel; // 记录开始充电时的电量

    final targetSeconds = TimeUtils.getTargetSeconds(_model.targetTime, _model.timeUnit);

    // 计算每秒充电量（始终从0%到100%的充电速率）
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

    // 计算从开始充电到充满所需的总时间
    final totalTimeNeeded = targetSeconds * ((100.0 - _initialBatteryLevel) / 100.0);

    // 剩余时间 = 总需要时间 - 已过去时间
    final remainingSeconds = totalTimeNeeded - elapsedSeconds;

    // 确保剩余时间不小于0
    final clampedSeconds = remainingSeconds < 0 ? 0 : remainingSeconds;

    return TimeUtils.formatTimeRemaining(clampedSeconds.round());
  }

  // 显示颜色选择器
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

  // 打开主窗口
  void _openMainWindow() {
    // 这里可以添加打开主窗口的逻辑
    // 例如：将应用窗口带到前台
  }

  // 切换悬浮窗口
  void _toggleFloatingWindow() {
    _windowManager.toggleFloatingWindow(context);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Battery'),
        backgroundColor: Colors.transparent, // 透明背景
        elevation: 0, // 移除阴影
        foregroundColor: Colors.white, // 白色图标
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: _showColorPicker,
            tooltip: '自定义颜色',
          ),
        ],
      ),
      extendBodyBehindAppBar: true, // 让body内容延伸到AppBar后面
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ColorSettings.gradientColors,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 电池组件
              BatteryWidget(level: _model.batteryLevel),
              const SizedBox(height: 40),

              // 模式切换和状态显示
              ModeToggleWidget(
                isManualMode: _model.isManualMode,
                onToggleMode: _toggleMode,
                batteryLevel: _model.batteryLevel,
              ),
              const SizedBox(height: 20),

              // 悬浮窗口控制按钮
              ElevatedButton(
                onPressed: _toggleFloatingWindow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSettings.buttonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_windowManager.isFloatingWindowOpen ? Icons.visibility_off : Icons.visibility),
                    const SizedBox(width: 8),
                    Text(_windowManager.isFloatingWindowOpen ? '关闭悬浮窗' : '打开悬浮窗', style: GoogleFonts.notoSansSc(color: ColorSettings.textColor)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 手动模式界面
              if (_model.isManualMode)
                ManualModeWidget(
                  stepValue: _model.stepValue,
                  stepController: _stepController,
                  onIncrease: _increaseBattery,
                  onDecrease: _decreaseBattery,
                  onStepValueChanged: _updateStepValue,
                ),

              // 自动模式界面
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
      ),
    );
  }
}
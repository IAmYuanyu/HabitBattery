import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import 'components/battery_widget.dart';
import 'components/manual_mode_widget.dart';
import 'components/auto_mode_widget.dart';
import 'components/mode_toggle_widget.dart';
import 'components/plant_widget.dart';
import 'components/unified_settings_dialog.dart';
import 'models/battery_model.dart';
import 'models/sun_model.dart';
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

class _BatteryPageState extends State<BatteryPage> with WidgetsBindingObserver {
  BatteryModel _model = BatteryModel();
  SunModel _sunModel = SunModel();
  final ValueNotifier<SunModel> _sunModelNotifier = ValueNotifier(SunModel());
  final TextEditingController _stepController = TextEditingController(text: "1.0");
  final TextEditingController _timeController = TextEditingController(text: "60");
  Timer? _chargingTimer;
  Timer? _saveTimer;
  Timer? _sunUpdateTimer;
  DateTime? _lastSunUpdateTime;
  DateTime? _chargingStartTime;
  double _initialBatteryLevel = 0.0;
  DateTime? _lastSnapshotDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stepController.text = _model.stepValue.toString();
    _timeController.text = _model.targetTime.toString();
    _loadSavedSettings();
    _startSaveTimer();
    _startSunUpdateTimer();
  }

  // 加载保存的设置
  void _loadSavedSettings() async {
    try {
      final settings = await AppSettings.loadSettings();
      final wasAutoCharging = settings['isAutoCharging'] as bool? ?? false;
      final manualMode = settings['isManualMode'] as bool? ?? true;
      final autoCharging = false;
      setState(() {
        _model = BatteryModel(
          batteryLevel: settings['batteryLevel'],
          stepValue: settings['stepValue'],
          isAutoCharging: autoCharging,
          isManualMode: manualMode,
          targetTime: settings['targetTime'],
          timeUnit: settings['timeUnit'],
        );
        _sunModel = settings['sunModel'] ?? SunModel();
        _sunModelNotifier.value = _sunModel;
      });

      if (wasAutoCharging) {
        _chargingTimer?.cancel();
        _chargingStartTime = null;
        _initialBatteryLevel = 0.0;
        _saveSettings(recordSnapshot: false);
      }

      // 更新控制器文本
      _stepController.text = _model.stepValue.toString();
      _timeController.text = _model.targetTime.toString();

      // 更新颜色设置
      ColorSettings.baseColor = settings['baseColor'];

      // 检查是否有时间差，更新太阳和植物状态
      final lastAppCloseTime = settings['lastAppCloseTime'];
      var crossedDay = false;
      if (lastAppCloseTime != null) {
        final lastCloseTime = DateTime.fromMillisecondsSinceEpoch(lastAppCloseTime);
        final now = DateTime.now();
        final resetCount = _sunModel.calculateResetCount(now, lastCloseTime);

        if (resetCount <= 0) {
          final timeElapsed = now.difference(lastCloseTime);
          if (timeElapsed.inSeconds > 0) {
            _updateSunAndPlantState(timeElapsed);
          }
        } else {
          crossedDay = true;
          final firstMidnight = DateTime(lastCloseTime.year, lastCloseTime.month, lastCloseTime.day)
              .add(const Duration(days: 1));
          final preMidnightElapsed = firstMidnight.difference(lastCloseTime);
          if (preMidnightElapsed.inSeconds > 0) {
            _updateSunAndPlantState(preMidnightElapsed);
          }

          final preMidnightDate = DateTime(
            lastCloseTime.year,
            lastCloseTime.month,
            lastCloseTime.day,
          );
          await AppSettings.updatePlantHealthStats(
            _sunModel.plantState,
            statDate: preMidnightDate,
          );

          await AppSettings.recordDailySnapshot(
            date: preMidnightDate,
            batteryLevel: _model.batteryLevel,
            sunProgress: _sunModel.sunProgress,
            plantState: _sunModel.plantState,
          );

          setState(() {
            _model = _model.copyWith(batteryLevel: 0.0);
          });

          final postMidnightElapsed = now.difference(firstMidnight);
          if (postMidnightElapsed.inSeconds > 0) {
            _updateSunAndPlantState(postMidnightElapsed);
          }

          _saveSettings(recordSnapshot: false);
        }
      }

      // 检查是否需要每日重置电量（使用保存的关闭时间）
      if (!crossedDay) {
        _checkDailyReset(lastAppCloseTime);
      }
    } catch (e) {
      // 如果加载失败，使用默认设置
    }
  }

  // 更新太阳和植物状态
  void _updateSunAndPlantState(Duration timeElapsed) {
    setState(() {
      _sunModel = _sunModel.updateWithTimeElapsed(
        batteryLevel: _model.batteryLevel,
        timeElapsed: timeElapsed,
      );
      _sunModelNotifier.value = _sunModel;
    });

    // 更新植物健康统计
    AppSettings.updatePlantHealthStats(
      _sunModel.plantState,
      statDate: DateTime.now(),
    );
  }

  // 检查并执行每日重置
  void _checkDailyReset(int? lastAppCloseTimeMs) {
    final now = DateTime.now();
    DateTime lastUpdateTime;

    if (lastAppCloseTimeMs != null) {
      // 使用程序关闭时间作为上次更新时间
      lastUpdateTime = DateTime.fromMillisecondsSinceEpoch(lastAppCloseTimeMs);
    } else {
      // 使用当前模型的最后更新时间
      lastUpdateTime = _sunModel.lastUpdateTime;
    }

    final resetCount = _sunModel.calculateResetCount(now, lastUpdateTime);

    if (resetCount > 0) {
      setState(() {
        _model = _model.copyWith(batteryLevel: 0.0);
        _sunModel = _sunModel.resetBattery();
        _sunModelNotifier.value = _sunModel;
      });
      _saveSettings();
    }
  }

  // 启动定时保存
  void _startSaveTimer() {
    _saveTimer = Timer.periodic(const Duration(minutes: 10), (timer) {
      _saveSettings();
    });
  }

  // 启动太阳与植物状态定时更新
  void _startSunUpdateTimer() {
    _lastSunUpdateTime = DateTime.now();
    _sunUpdateTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      final now = DateTime.now();
      final lastUpdate = _lastSunUpdateTime;
      if (lastUpdate == null) {
        _lastSunUpdateTime = now;
        return;
      }
      final timeElapsed = now.difference(lastUpdate);
      if (timeElapsed.inSeconds <= 0) {
        _lastSunUpdateTime = now;
        return;
      }
      _updateSunAndPlantState(timeElapsed);
      _lastSunUpdateTime = now;
    });
  }

  Future<void> _recordSnapshotForDate(DateTime date) async {
    final normalized = DateTime(date.year, date.month, date.day);
    final lastSnapshotDate = _lastSnapshotDate;
    if (lastSnapshotDate != null &&
        lastSnapshotDate.year == normalized.year &&
        lastSnapshotDate.month == normalized.month &&
        lastSnapshotDate.day == normalized.day) {
      return;
    }
    _lastSnapshotDate = normalized;
    try {
      await AppSettings.recordDailySnapshot(
        date: normalized,
        batteryLevel: _model.batteryLevel,
        sunProgress: _sunModel.sunProgress,
        plantState: _sunModel.plantState,
      );
    } catch (e) {
      // ignore snapshot failures
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _saveSettings(recordSnapshot: false);
      _recordSnapshotForDate(DateTime.now());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stepController.dispose();
    _timeController.dispose();
    _sunModelNotifier.dispose();
    _chargingTimer?.cancel();
    if (_model.isAutoCharging) {
      _model = _model.copyWith(isAutoCharging: false);
      _chargingStartTime = null;
      _initialBatteryLevel = 0.0;
    }
    _saveTimer?.cancel();
    _sunUpdateTimer?.cancel();
    SoundManager.dispose();
    // 保存设置
    _saveSettings(recordSnapshot: false);
    _recordSnapshotForDate(DateTime.now());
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
  void _saveSettings({bool recordSnapshot = false}) async {
    try {
      if (recordSnapshot) {
        await _recordSnapshotForDate(DateTime.now());
      }
      await AppSettings.saveSettings(
        batteryLevel: _model.batteryLevel,
        stepValue: _model.stepValue,
        isAutoCharging: _model.isAutoCharging,
        isManualMode: _model.isManualMode,
        targetTime: _model.targetTime,
        timeUnit: _model.timeUnit,
        baseColor: ColorSettings.baseColor,
        sunModel: _sunModel,
      );
    } catch (e) {
      // 保存失败处理
    }
  }

  void _increaseBattery() {
    final newLevel = (_model.batteryLevel + _model.stepValue).clamp(0.0, 100.0);
    final increaseAmount = newLevel - _model.batteryLevel;

    _updateModel(_model.copyWith(
      batteryLevel: newLevel,
    ));

    // 记录电量增加
    AppSettings.recordIncrease(increaseAmount);

    // 检查是否充满电并记录统计
    if (newLevel >= 100.0) {
      AppSettings.recordFullCharge();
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

      // 记录充电时间
      AppSettings.recordChargeTime(1.0); // 每秒记录一次
    });
  }

  void _stopAutoCharging() {
    _chargingTimer?.cancel();
    _updateModel(_model.copyWith(
      isAutoCharging: false,
    ));
    _chargingStartTime = null;
    _initialBatteryLevel = 0.0;

    // 检查是否充满电并记录统计
    if (_model.batteryLevel >= 100.0) {
      AppSettings.recordFullCharge();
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


  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => UnifiedSettingsDialog(
        onColorChanged: () {
          setState(() {});
          _saveSettings(recordSnapshot: false);
        },
        sunModelListenable: _sunModelNotifier,
      ),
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
                          // 植物状态显示
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                                  child: PlantWidget(
                                    batteryLevel: _model.batteryLevel,
                                    sunProgress: _sunModel.sunProgress,
                                    plantState: _sunModel.plantState,
                                  ),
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
              child: FloatingActionButton(
                onPressed: _showSettingsDialog,
                backgroundColor: ColorSettings.baseColor,
                foregroundColor: ColorSettings.textColor,
                heroTag: 'settings_button',
                child: const Icon(Icons.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
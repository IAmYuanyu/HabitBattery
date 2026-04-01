import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Battery',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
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
  double _batteryLevel = 50.0; // 默认电量50%
  double _stepValue = 1.0; // 默认增减步长
  final TextEditingController _stepController = TextEditingController(text: "1.0");

  // 自动充电相关状态
  bool _isAutoCharging = false;
  bool _isManualMode = true; // true:手动模式, false:自动模式
  double _targetTime = 60.0; // 目标时间（秒）
  String _timeUnit = '秒'; // 时间单位
  final TextEditingController _timeController = TextEditingController(text: "60");
  Timer? _chargingTimer;
  DateTime? _chargingStartTime;

  @override
  void dispose() {
    _stepController.dispose();
    _timeController.dispose();
    _chargingTimer?.cancel();
    super.dispose();
  }

  void _increaseBattery() {
    setState(() {
      _batteryLevel = (_batteryLevel + _stepValue).clamp(0.0, 100.0);
    });
  }

  void _decreaseBattery() {
    setState(() {
      _batteryLevel = (_batteryLevel - _stepValue).clamp(0.0, 100.0);
    });
  }

  void _updateStepValue() {
    final value = double.tryParse(_stepController.text) ?? 1.0;
    setState(() {
      _stepValue = value.clamp(0.1, 100.0);
    });
  }

  void _toggleMode() {
    setState(() {
      _isManualMode = !_isManualMode;
      if (!_isManualMode) {
        _stopAutoCharging();
      }
    });
  }

  void _toggleAutoCharging() {
    if (_isAutoCharging) {
      _stopAutoCharging();
    } else {
      _startAutoCharging();
    }
  }

  void _startAutoCharging() {
    if (_batteryLevel >= 100.0) return;

    setState(() {
      _isAutoCharging = true;
      _chargingStartTime = DateTime.now();
    });

    _chargingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_batteryLevel >= 100.0) {
        _stopAutoCharging();
        return;
      }

      final targetSeconds = _getTargetSeconds();
      final chargePerSecond = 100.0 / targetSeconds;

      setState(() {
        _batteryLevel = (_batteryLevel + chargePerSecond).clamp(0.0, 100.0);
      });
    });
  }

  void _stopAutoCharging() {
    _chargingTimer?.cancel();
    setState(() {
      _isAutoCharging = false;
      _chargingStartTime = null;
    });
  }

  double _getTargetSeconds() {
    switch (_timeUnit) {
      case '秒':
        return _targetTime;
      case '分钟':
        return _targetTime * 60;
      case '小时':
        return _targetTime * 3600;
      default:
        return _targetTime;
    }
  }

  void _updateTargetTime() {
    final value = double.tryParse(_timeController.text) ?? 60.0;
    setState(() {
      _targetTime = value.clamp(1.0, 100000.0);
    });
  }

  void _changeTimeUnit(String unit) {
    setState(() {
      _timeUnit = unit;
    });
  }

  String _getTimeRemaining() {
    if (!_isAutoCharging || _chargingStartTime == null) return '';

    final elapsedSeconds = DateTime.now().difference(_chargingStartTime!).inSeconds;
    final targetSeconds = _getTargetSeconds();
    final remainingSeconds = targetSeconds - elapsedSeconds;

    if (remainingSeconds <= 0) return '已完成';

    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    final seconds = remainingSeconds % 60;

    if (hours > 0) {
      return '$hours时$minutes分$seconds秒';
    } else if (minutes > 0) {
      return '$minutes分$seconds秒';
    } else {
      return '$seconds秒';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Battery'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 电池组件
            BatteryWidget(level: _batteryLevel),
            const SizedBox(height: 40),

            // 模式切换
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _toggleMode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isManualMode ? Colors.blue : Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('手动模式'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: _toggleMode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_isManualMode ? Colors.blue : Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('自动模式'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 手动模式界面
            if (_isManualMode) ..._buildManualMode(),

            // 自动模式界面
            if (!_isManualMode) ..._buildAutoMode(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildManualMode() {
    return [
      // 步长设置
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Row(
          children: [
            const Text('每次增减电量:', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _stepController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '输入增减步长',
                  suffixText: '%',
                ),
                onChanged: (value) => _updateStepValue(),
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
            onPressed: _decreaseBattery,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
            child: const Text('- 减少电量', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 20),
          ElevatedButton(
            onPressed: _increaseBattery,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
            child: const Text('+ 增加电量', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildAutoMode() {
    return [
      // 目标时间设置
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Row(
          children: [
            const Text('目标时间:', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _timeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '输入目标时间',
                ),
                onChanged: (value) => _updateTargetTime(),
              ),
            ),
            const SizedBox(width: 10),
            DropdownButton<String>(
              value: _timeUnit,
              items: ['秒', '分钟', '小时'].map((String unit) {
                return DropdownMenuItem<String>(
                  value: unit,
                  child: Text(unit),
                );
              }).toList(),
              onChanged: (value) => _changeTimeUnit(value!),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),

      // 剩余时间显示
      if (_isAutoCharging)
        Text(
          '剩余时间: ${_getTimeRemaining()}',
          style: const TextStyle(fontSize: 16, color: Colors.blue),
        ),
      const SizedBox(height: 20),

      // 开始/休息按钮
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: _toggleAutoCharging,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isAutoCharging ? Colors.orange : Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
            child: Text(_isAutoCharging ? '休息' : '开始', style: const TextStyle(fontSize: 18)),
          ),
        ],
      ),

      // 充电进度信息
      if (_isAutoCharging)
        Column(
          children: [
            const SizedBox(height: 10),
            Text(
              '正在充电: ${_batteryLevel.toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 14, color: Colors.green),
            ),
            Text(
              '目标: ${_getTargetSeconds().round()}秒充满',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
    ];
  }
}

class BatteryWidget extends StatelessWidget {
  final double level;

  const BatteryWidget({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 240,
      child: Stack(
        children: [
          // 简约电池外壳
          Container(
            width: 80,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400, width: 2),
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  // 电量填充 - 充满整个电池
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      width: double.infinity,
                      height: (level / 100) * 200, // 100%时充满整个电池
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: _getBatteryColors(level),
                        ),
                      ),
                    ),
                  ),

                  // 电量百分比显示在电池内部（完全居中）
                  Center(
                    child: Text(
                      '${level.round()}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: level > 50 ? Colors.white : Colors.grey.shade700,
                        shadows: level > 50 ? [
                          const Shadow(
                            blurRadius: 2,
                            color: Colors.black54,
                            offset: Offset(1, 1),
                          ),
                        ] : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 简约电池头（水平居中）
          Positioned(
            top: -4,
            left: 25,
            child: Container(
              width: 30,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getBatteryColors(double level) {
    if (level < 20) {
      return [Color(0xFFFF6B6B), Color(0xFFFF8E8E)]; // 红色渐变
    } else if (level < 50) {
      return [Color(0xFFFFA726), Color(0xFFFFCC80)]; // 橙色渐变
    } else {
      return [Color(0xFF4CAF50), Color(0xFF81C784)]; // 绿色渐变
    }
  }
}
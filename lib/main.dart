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
            // 电池和电量显示
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 电池组件
                BatteryWidget(level: _batteryLevel),
                const SizedBox(width: 20),
                // 电量百分比显示
                Text(
                  '${_batteryLevel.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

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
          ],
        ),
      ),
    );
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
                ],
              ),
            ),
          ),

          // 简约电池头
          Positioned(
            top: -6,
            left: 25,
            right: 25,
            child: Container(
              width: 30,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // 电量百分比显示在电池内部（居中）
          Positioned.fill(
            child: Center(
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
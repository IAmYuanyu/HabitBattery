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
      width: 100,
      height: 200,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // 电池背景
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[200],
            ),
          ),

          // 电量填充
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: (level / 100) * 180, // 留出顶部空间给电池头
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _getBatteryColors(level),
                ),
              ),
            ),
          ),

          // 电池头
          Positioned(
            top: -8,
            left: 25,
            right: 25,
            child: Container(
              width: 50,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // 电量指示线
          ..._createLevelIndicators(),
        ],
      ),
    );
  }

  List<Color> _getBatteryColors(double level) {
    if (level < 20) {
      return [Colors.red[300]!, Colors.red[600]!];
    } else if (level < 50) {
      return [Colors.orange[300]!, Colors.orange[600]!];
    } else {
      return [Colors.green[300]!, Colors.green[600]!];
    }
  }

  List<Widget> _createLevelIndicators() {
    List<Widget> indicators = [];
    const double indicatorSpacing = 180 / 5; // 5条指示线

    for (int i = 1; i <= 4; i++) {
      final position = i * indicatorSpacing;
      indicators.add(
        Positioned(
          bottom: position,
          left: 0,
          right: 0,
          child: Container(
            height: 2,
            color: Color.fromRGBO(255, 255, 255, 0.3),
          ),
        ),
      );
    }
    return indicators;
  }
}
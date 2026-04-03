import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class PlantWidget extends StatefulWidget {
  final double batteryLevel;

  const PlantWidget({super.key, required this.batteryLevel});

  @override
  State<PlantWidget> createState() => _PlantWidgetState();
}

class _PlantWidgetState extends State<PlantWidget> with SingleTickerProviderStateMixin {
  bool _showCelebration = false;
  bool _hasReached100 = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    // 初始化时设置动画进度与当前电量同步
    _animationController.value = widget.batteryLevel / 100.0;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PlantWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 平滑过渡动画进度
    if (widget.batteryLevel != oldWidget.batteryLevel) {
      _animationController.animateTo(
        widget.batteryLevel / 100.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }

    // 检查是否刚达到100%电量
    if (widget.batteryLevel >= 100 && oldWidget.batteryLevel < 100 && !_hasReached100) {
      setState(() {
        _showCelebration = true;
        _hasReached100 = true;
      });

      // 3秒后隐藏庆祝动画
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showCelebration = false;
          });
        }
      });
    }

    // 如果电量降到100%以下，重置状态
    if (widget.batteryLevel < 100 && _hasReached100) {
      setState(() {
        _hasReached100 = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 主要植物动画
        SizedBox(
          width: 140,
          height: 140,
          child: Column(
            children: [
              // 植物动画 - 根据电量控制播放进度
              _buildPlantAnimation(),
              const SizedBox(height: 8),
              // 状态标签
              Text(
                _getStateLabel(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // 庆祝动画（透明背景，左右对称）
        if (_showCelebration) ...[
          // 左侧庆祝动画
          Positioned(
            left: 50,
            top: 0,
            child: SizedBox(
              width: 120,
              height: 120,
              child: Lottie.asset(
                'assets/animations/cheer/confetti on transparent background.json',
                fit: BoxFit.contain,
              ),
            ),
          ),
          // 右侧庆祝动画
          Positioned(
            right: 50,
            top: 0,
            child: SizedBox(
              width: 120,
              height: 120,
              child: Lottie.asset(
                'assets/animations/cheer/confetti on transparent background.json',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlantAnimation() {
    return SizedBox(
      width: 100,
      height: 100,
      child: Lottie.asset(
        'assets/animations/plants/EnergyShares plant5.json',
        fit: BoxFit.contain,
        controller: _animationController,
      ),
    );
  }

  String _getStateLabel() {
    if (widget.batteryLevel >= 100) return '完美状态 🎉';
    if (widget.batteryLevel >= 80) return '充满活力 🌟';
    if (widget.batteryLevel >= 60) return '健康成长 🌱';
    if (widget.batteryLevel >= 40) return '状态良好 🌿';
    if (widget.batteryLevel >= 20) return '需要充电 🍂';
    return '急需充电 🥀';
  }
}
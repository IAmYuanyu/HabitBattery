import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class PlantWidget extends StatefulWidget {
  final double batteryLevel;
  final double sunProgress;
  final double plantState;

  const PlantWidget({
    super.key,
    required this.batteryLevel,
    required this.sunProgress,
    required this.plantState,
  });

  @override
  State<PlantWidget> createState() => _PlantWidgetState();
}

class _PlantWidgetState extends State<PlantWidget> with TickerProviderStateMixin {
  bool _showCelebration = false;
  bool _hasReached100 = false;
  late AnimationController _animationController;
  late AnimationController _sunAnimationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _sunAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    // 初始化时设置动画进度
    _animationController.value = widget.plantState / 100.0;
    _sunAnimationController.value = widget.sunProgress / 100.0;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _sunAnimationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PlantWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 平滑过渡植物动画进度（跟随植物状态）
    if (widget.plantState != oldWidget.plantState) {
      _animationController.animateTo(
        widget.plantState / 100.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }

    // 更新太阳动画进度
    if (widget.sunProgress != oldWidget.sunProgress) {
      _sunAnimationController.animateTo(
        widget.sunProgress / 100.0,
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
          width: 200,
          height: 200,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 植物动画 - 根据植物状态控制播放进度
              SizedBox(
                width: 140,
                height: 140,
                child: Lottie.asset(
                  'assets/animations/plants/EnergyShares plant5.json',
                  fit: BoxFit.contain,
                  controller: _animationController,
                ),
              ),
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

        // 太阳动画 - 放置在右上方
        Positioned(
          right: 0,
          top: 0,
          child: SizedBox(
            width: 60,
            height: 60,
            child: Lottie.asset(
              'assets/animations/plants/Sun.json',
              fit: BoxFit.contain,
              frameRate: FrameRate.max,
              controller: _sunAnimationController,
            ),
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

  String _getStateLabel() {
    // 根据植物状态和太阳进度确定标签
    if (widget.plantState >= 80) return '充满活力 🌟';
    if (widget.plantState >= 60) return '健康成长 🌱';
    if (widget.plantState >= 40) return '状态良好 🌿';
    if (widget.plantState >= 20) return '需要阳光 🍂';
    if (widget.sunProgress <= 30) return '阳光不足 🌑';
    return '急需阳光 🥀';
  }
}
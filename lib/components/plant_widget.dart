import 'package:flutter/material.dart';

class PlantWidget extends StatelessWidget {
  final double batteryLevel;

  const PlantWidget({super.key, required this.batteryLevel});

  @override
  Widget build(BuildContext context) {
    // 根据电量决定植物的状态
    PlantState plantState = _getPlantState(batteryLevel);

    return SizedBox(
      width: 120,
      height: 120,
      child: Column(
        children: [
          // 植物动画
          _buildPlantAnimation(plantState),
          const SizedBox(height: 8),
          // 状态标签
          Text(
            _getStateLabel(plantState),
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantAnimation(PlantState state) {
    // 使用Flutter自带的图标来模拟植物状态
    // 电量越高，植物越挺拔，颜色越鲜艳
    double size = _getPlantSize(state);
    Color color = _getPlantColor(state);

    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 花盆
          Positioned(
            bottom: 0,
            child: Container(
              width: 50,
              height: 20,
              decoration: BoxDecoration(
                color: Color(0xFF8B4513),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(77),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
          // 植物主体
          Positioned(
            bottom: 20,
            child: Column(
              children: [
                // 茎
                Container(
                  width: 6,
                  height: _getStemHeight(state),
                  decoration: BoxDecoration(
                    color: Color(0xFF228B22),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // 叶子/花朵
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withAlpha(128),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.spa,
                    color: Colors.white,
                    size: size * 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PlantState _getPlantState(double level) {
    if (level >= 80) return PlantState.veryHealthy;
    if (level >= 60) return PlantState.healthy;
    if (level >= 40) return PlantState.normal;
    if (level >= 20) return PlantState.weak;
    return PlantState.wilting;
  }

  double _getPlantSize(PlantState state) {
    switch (state) {
      case PlantState.veryHealthy:
        return 40;
      case PlantState.healthy:
        return 35;
      case PlantState.normal:
        return 30;
      case PlantState.weak:
        return 25;
      case PlantState.wilting:
        return 20;
    }
  }

  double _getStemHeight(PlantState state) {
    switch (state) {
      case PlantState.veryHealthy:
        return 40;
      case PlantState.healthy:
        return 35;
      case PlantState.normal:
        return 30;
      case PlantState.weak:
        return 25;
      case PlantState.wilting:
        return 20;
    }
  }

  Color _getPlantColor(PlantState state) {
    switch (state) {
      case PlantState.veryHealthy:
        return Color(0xFF4CAF50); // 鲜绿色
      case PlantState.healthy:
        return Color(0xFF66BB6A); // 健康绿
      case PlantState.normal:
        return Color(0xFF81C784); // 正常绿
      case PlantState.weak:
        return Color(0xFFA5D6A7); // 淡绿
      case PlantState.wilting:
        return Color(0xFFC8E6C9); // 萎靡淡绿
    }
  }

  String _getStateLabel(PlantState state) {
    switch (state) {
      case PlantState.veryHealthy:
        return '充满活力';
      case PlantState.healthy:
        return '健康成长';
      case PlantState.normal:
        return '状态良好';
      case PlantState.weak:
        return '需要充电';
      case PlantState.wilting:
        return '急需充电';
    }
  }
}

enum PlantState {
  veryHealthy, // 80-100%: 非常健康
  healthy,     // 60-80%: 健康
  normal,      // 40-60%: 正常
  weak,        // 20-40%: 虚弱
  wilting,     // 0-20%: 萎靡
}
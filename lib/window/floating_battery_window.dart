import 'package:flutter/material.dart';
import '../components/battery_widget.dart';
import '../models/battery_model.dart';
import 'floating_window_manager.dart';

class FloatingBatteryWindow extends StatefulWidget {
  final BatteryModel model;
  final VoidCallback onToggleAutoCharging;
  final VoidCallback onOpenMainWindow;
  final VoidCallback onCloseFloatingWindow;

  const FloatingBatteryWindow({
    super.key,
    required this.model,
    required this.onToggleAutoCharging,
    required this.onOpenMainWindow,
    required this.onCloseFloatingWindow,
  });

  @override
  State<FloatingBatteryWindow> createState() => _FloatingBatteryWindowState();
}

class _FloatingBatteryWindowState extends State<FloatingBatteryWindow> {
  late FloatingWindowManager _windowManager;

  @override
  void initState() {
    super.initState();
    _windowManager = FloatingWindowManager();

    // 监听窗口状态变化
    _windowManager.addListener(_onWindowStateChanged);
  }

  @override
  void dispose() {
    _windowManager.removeListener(_onWindowStateChanged);
    super.dispose();
  }

  void _onWindowStateChanged() {
    setState(() {});
  }

  // 显示右键菜单
  void _showContextMenu(BuildContext context, Offset position) {
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect positionRect = RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      overlay.size.width - position.dx,
      overlay.size.height - position.dy,
    );

    showMenu<String>(
      context: context,
      position: positionRect,
      items: [
        PopupMenuItem<String>(
          value: 'open_main',
          child: Row(
            children: [
              Icon(Icons.open_in_new, size: 18),
              SizedBox(width: 8),
              Text('打开原窗口'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'toggle_charging',
          child: Row(
            children: [
              Icon(widget.model.isAutoCharging ? Icons.pause : Icons.play_arrow, size: 18),
              SizedBox(width: 8),
              Text(widget.model.isAutoCharging ? '休息' : '开始充电'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'toggle_time',
          child: Row(
            children: [
              Icon(_windowManager.showRemainingTime ? Icons.visibility_off : Icons.visibility, size: 18),
              SizedBox(width: 8),
              Text(_windowManager.showRemainingTime ? '隐藏剩余时间' : '显示剩余时间'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'toggle_top',
          child: Row(
            children: [
              Icon(_windowManager.alwaysOnTop ? Icons.layers : Icons.layers_clear, size: 18),
              SizedBox(width: 8),
              Text(_windowManager.alwaysOnTop ? '取消置顶' : '窗口置顶'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'close',
          child: Row(
            children: [
              Icon(Icons.close, size: 18),
              SizedBox(width: 8),
              Text('关闭悬浮窗'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value != null) {
        _handleMenuSelection(value);
      }
    });
  }

  // 处理菜单选择
  void _handleMenuSelection(String value) {
    switch (value) {
      case 'open_main':
        widget.onOpenMainWindow();
        break;
      case 'toggle_charging':
        widget.onToggleAutoCharging();
        break;
      case 'toggle_time':
        _windowManager.toggleRemainingTime();
        break;
      case 'toggle_top':
        _windowManager.toggleAlwaysOnTop();
        break;
      case 'close':
        widget.onCloseFloatingWindow();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onSecondaryTapDown: (details) {
          _showContextMenu(context, details.globalPosition);
        },
        child: Container(
          width: _windowManager.windowSize.width,
          height: _windowManager.windowSize.height,
          decoration: BoxDecoration(
            color: Color.fromRGBO(0, 0, 0, 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Color.fromRGBO(128, 128, 128, 128),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 电池显示
              BatteryWidget(level: widget.model.batteryLevel),
              const SizedBox(height: 10),

              // 电量百分比
              Text(
                '${widget.model.batteryLevel.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // 剩余时间显示（仅在自动充电模式且开启显示时）
              if (!widget.model.isManualMode &&
                  widget.model.isAutoCharging &&
                  _windowManager.showRemainingTime)
                Column(
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      _getTimeRemaining(),
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

              // 充电状态指示
              if (!widget.model.isManualMode)
                Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.model.isAutoCharging ? Colors.green : Colors.orange,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        widget.model.isAutoCharging ? '充电中' : '待机',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

              // 操作提示
              const SizedBox(height: 8),
              Text(
                '右键设置',
                style: TextStyle(
                  color: Color.fromRGBO(128, 128, 128, 179),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeRemaining() {
    // 这里需要实现剩余时间计算逻辑
    // 暂时返回空字符串
    return '';
  }
}
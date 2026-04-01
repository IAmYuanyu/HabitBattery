import 'package:flutter/material.dart';
import '../models/battery_model.dart';

class FloatingWindowManager {
  static final FloatingWindowManager _instance = FloatingWindowManager._internal();
  factory FloatingWindowManager() => _instance;

  FloatingWindowManager._internal();

  // 当前悬浮窗口状态
  bool _isFloatingWindowOpen = false;

  // 窗口位置和大小
  Offset _windowPosition = Offset(100, 100);
  Size _windowSize = Size(200, 300);

  // 窗口置顶状态
  bool _alwaysOnTop = true;

  // 显示剩余时间
  bool _showRemainingTime = true;

  // 监听器列表
  final List<VoidCallback> _listeners = [];

  // BatteryModel引用
  BatteryModel? _batteryModel;
  VoidCallback? _onToggleAutoCharging;
  VoidCallback? _onOpenMainWindow;

  // OverlayEntry引用
  OverlayEntry? _overlayEntry;

  // 获取当前窗口状态
  bool get isFloatingWindowOpen => _isFloatingWindowOpen;
  Offset get windowPosition => _windowPosition;
  Size get windowSize => _windowSize;
  bool get alwaysOnTop => _alwaysOnTop;
  bool get showRemainingTime => _showRemainingTime;

  // 设置电池模型和相关回调
  void setBatteryModel(BatteryModel model, VoidCallback onToggleAutoCharging, VoidCallback onOpenMainWindow) {
    _batteryModel = model;
    _onToggleAutoCharging = onToggleAutoCharging;
    _onOpenMainWindow = onOpenMainWindow;
  }

  // 添加状态监听器
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  // 移除状态监听器
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  // 通知所有监听器
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  // 打开悬浮窗口
  void openFloatingWindow(BuildContext context) {
    if (_isFloatingWindowOpen) return;

    // 检查是否有必要的参数
    if (_batteryModel == null || _onToggleAutoCharging == null || _onOpenMainWindow == null) {
      return;
    }

    // 创建悬浮窗口
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: _windowPosition.dx,
        top: _windowPosition.dy,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onSecondaryTapDown: (details) {
              _showContextMenu(context, details.globalPosition);
            },
            child: Container(
              width: _windowSize.width,
              height: _windowSize.height,
              decoration: BoxDecoration(
                color: Color.fromRGBO(0, 0, 0, 179),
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
                  _buildBatteryWidget(),
                  const SizedBox(height: 10),

                  // 电量百分比
                  Text(
                    '${_batteryModel!.batteryLevel.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // 剩余时间显示（仅在自动充电模式且开启显示时）
                  if (!_batteryModel!.isManualMode &&
                      _batteryModel!.isAutoCharging &&
                      _showRemainingTime)
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          '剩余时间',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                  // 充电状态指示
                  if (!_batteryModel!.isManualMode)
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: _batteryModel!.isAutoCharging ? Colors.green : Colors.orange,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _batteryModel!.isAutoCharging ? '充电中' : '待机',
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
        ),
      ),
    );

    // 添加到Overlay
    Overlay.of(context).insert(_overlayEntry!);

    _isFloatingWindowOpen = true;
    _notifyListeners();
  }

  // 关闭悬浮窗口
  void closeFloatingWindow() {
    if (!_isFloatingWindowOpen) return;

    _overlayEntry?.remove();
    _overlayEntry = null;
    _isFloatingWindowOpen = false;
    _notifyListeners();
  }

  // 切换悬浮窗口状态
  void toggleFloatingWindow(BuildContext context) {
    if (_isFloatingWindowOpen) {
      closeFloatingWindow();
    } else {
      openFloatingWindow(context);
    }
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
              Icon(_batteryModel!.isAutoCharging ? Icons.pause : Icons.play_arrow, size: 18),
              SizedBox(width: 8),
              Text(_batteryModel!.isAutoCharging ? '休息' : '开始充电'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'toggle_time',
          child: Row(
            children: [
              Icon(_showRemainingTime ? Icons.visibility_off : Icons.visibility, size: 18),
              SizedBox(width: 8),
              Text(_showRemainingTime ? '隐藏剩余时间' : '显示剩余时间'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'toggle_top',
          child: Row(
            children: [
              Icon(_alwaysOnTop ? Icons.layers : Icons.layers_clear, size: 18),
              SizedBox(width: 8),
              Text(_alwaysOnTop ? '取消置顶' : '窗口置顶'),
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
        _onOpenMainWindow?.call();
        break;
      case 'toggle_charging':
        _onToggleAutoCharging?.call();
        break;
      case 'toggle_time':
        toggleRemainingTime();
        break;
      case 'toggle_top':
        toggleAlwaysOnTop();
        break;
      case 'close':
        closeFloatingWindow();
        break;
    }
  }

  // 构建电池组件
  Widget _buildBatteryWidget() {
    final level = _batteryModel!.batteryLevel;
    final color = level < 20 ? Colors.red : level < 50 ? Colors.orange : Colors.green;

    return Container(
      width: 80,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          // 背景
          Container(
            decoration: BoxDecoration(
              color: Color.fromRGBO(0, 0, 0, 128),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // 电量填充
          Container(
            width: 76 * (level / 100),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // 电池顶部
          Positioned(
            top: -4,
            left: 30,
            child: Container(
              width: 20,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 设置窗口位置
  void setWindowPosition(Offset position) {
    _windowPosition = position;
    _notifyListeners();
  }

  // 设置窗口大小
  void setWindowSize(Size size) {
    _windowSize = size;
    _notifyListeners();
  }

  // 切换窗口置顶状态
  void toggleAlwaysOnTop() {
    _alwaysOnTop = !_alwaysOnTop;
    _notifyListeners();
  }

  // 切换剩余时间显示
  void toggleRemainingTime() {
    _showRemainingTime = !_showRemainingTime;
    _notifyListeners();
  }
}
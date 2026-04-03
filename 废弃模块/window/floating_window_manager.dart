// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../models/battery_model.dart';

// class FloatingWindowManager {
//   static final FloatingWindowManager _instance = FloatingWindowManager._internal();
//   factory FloatingWindowManager() => _instance;

//   FloatingWindowManager._internal();

//   // 当前悬浮窗口状态
//   bool _isFloatingWindowOpen = false;

//   // 窗口位置和大小
//   Offset _windowPosition = Offset(100, 100);
//   Size _windowSize = Size(100, 60);

//   // 窗口置顶状态
//   bool _alwaysOnTop = true;

//   // 监听器列表
//   final List<VoidCallback> _listeners = [];

//   // 防止重复打开菜单
//   bool _isMenuOpen = false;

//   // BatteryModel引用
//   BatteryModel? _batteryModel;
//   VoidCallback? _onToggleAutoCharging;
//   VoidCallback? _onOpenMainWindow;

//   // OverlayEntry引用
//   OverlayEntry? _overlayEntry;

//   // 获取当前窗口状态
//   bool get isFloatingWindowOpen => _isFloatingWindowOpen;
//   Offset get windowPosition => _windowPosition;
//   Size get windowSize => _windowSize;
//   bool get alwaysOnTop => _alwaysOnTop;

//   // 设置电池模型和相关回调
//   void setBatteryModel(BatteryModel model, VoidCallback onToggleAutoCharging, VoidCallback onOpenMainWindow) {
//     _batteryModel = model;
//     _onToggleAutoCharging = onToggleAutoCharging;
//     _onOpenMainWindow = onOpenMainWindow;
//   }

//   // 添加状态监听器
//   void addListener(VoidCallback listener) {
//     _listeners.add(listener);
//   }

//   // 移除状态监听器
//   void removeListener(VoidCallback listener) {
//     _listeners.remove(listener);
//   }

//   // 通知所有监听器
//   void _notifyListeners() {
//     for (final listener in _listeners) {
//       listener();
//     }
//   }

//   // 打开悬浮窗口
//   void openFloatingWindow(BuildContext context) {
//     if (_isFloatingWindowOpen) return;

//     // 检查是否有必要的参数
//     if (_batteryModel == null || _onToggleAutoCharging == null || _onOpenMainWindow == null) {
//       return;
//     }

//     // 创建悬浮窗口
//     _overlayEntry = OverlayEntry(
//       builder: (context) => Positioned(
//         left: _windowPosition.dx,
//         top: _windowPosition.dy,
//         child: Material(
//           color: Colors.transparent,
//           child: GestureDetector(
//             onPanStart: (details) {
//               // 开始拖拽
//               _windowPosition = Offset(
//                 _windowPosition.dx,
//                 _windowPosition.dy,
//               );
//               _overlayEntry?.markNeedsBuild();
//             },
//             onPanUpdate: (details) {
//               // 更新拖拽位置
//               _windowPosition = Offset(
//                 _windowPosition.dx + details.delta.dx,
//                 _windowPosition.dy + details.delta.dy,
//               );
//               _overlayEntry?.markNeedsBuild();
//             },
//             onSecondaryTapDown: (details) {
//               if (_isMenuOpen) return;
//               _isMenuOpen = true;
//               _showContextMenu(context, details.globalPosition);
//             },
//             child: Container(
//               width: _windowSize.width,
//               height: _windowSize.height,
//               decoration: BoxDecoration(
//                 color: Colors.transparent, // 完全透明背景
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: _buildBatteryWidget(),
//             ),
//           ),
//         ),
//       ),
//     );

//     // 添加到Overlay
//     Overlay.of(context).insert(_overlayEntry!);

//     _isFloatingWindowOpen = true;
//     _notifyListeners();
//   }

//   // 关闭悬浮窗口
//   void closeFloatingWindow() {
//     if (!_isFloatingWindowOpen) return;

//     _overlayEntry?.remove();
//     _overlayEntry = null;
//     _isFloatingWindowOpen = false;
//     _notifyListeners();
//   }

//   // 切换悬浮窗口状态
//   void toggleFloatingWindow(BuildContext context) {
//     if (_isFloatingWindowOpen) {
//       closeFloatingWindow();
//     } else {
//       openFloatingWindow(context);
//     }
//   }

//   // 显示右键菜单
//   void _showContextMenu(BuildContext context, Offset position) {
//     // 使用全局上下文来显示菜单，避免被悬浮窗遮挡
//     final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
//     final RelativeRect positionRect = RelativeRect.fromLTRB(
//       position.dx,
//       position.dy,
//       overlay.size.width - position.dx,
//       overlay.size.height - position.dy,
//     );

//     showMenu<String>(
//       context: context,
//       position: positionRect,
//       items: [
//         PopupMenuItem<String>(
//           value: 'open_main',
//           child: Row(
//             children: [
//               Icon(Icons.open_in_new, size: 18),
//               SizedBox(width: 8),
//               Text('打开原窗口'),
//             ],
//           ),
//         ),
//         PopupMenuItem<String>(
//           value: 'toggle_charging',
//           child: Row(
//             children: [
//               Icon(_batteryModel!.isAutoCharging ? Icons.pause : Icons.play_arrow, size: 18),
//               SizedBox(width: 8),
//               Text(_batteryModel!.isAutoCharging ? '休息' : '开始充电'),
//             ],
//           ),
//         ),
//         PopupMenuItem<String>(
//           value: 'toggle_top',
//           child: Row(
//             children: [
//               Icon(_alwaysOnTop ? Icons.layers : Icons.layers_clear, size: 18),
//               SizedBox(width: 8),
//               Text(_alwaysOnTop ? '取消置顶' : '窗口置顶'),
//             ],
//           ),
//         ),
//         PopupMenuItem<String>(
//           value: 'close',
//           child: Row(
//             children: [
//               Icon(Icons.close, size: 18),
//               SizedBox(width: 8),
//               Text('关闭悬浮窗'),
//             ],
//           ),
//         ),
//       ],
//     ).then((value) {
//       _isMenuOpen = false;
//       if (value != null) {
//         _handleMenuSelection(value);
//       }
//     });
//   }

//   // 更新剩余时间显示
//   void updateTimeRemaining(String timeRemaining) {
//     // 这里可以更新剩余时间显示
//     // 由于悬浮窗口是实时构建的，只需要标记需要重新构建即可
//     _overlayEntry?.markNeedsBuild();
//   }

//   // 处理菜单选择
//   void _handleMenuSelection(String value) {
//     switch (value) {
//       case 'open_main':
//         _onOpenMainWindow?.call();
//         break;
//       case 'toggle_charging':
//         _onToggleAutoCharging?.call();
//         break;
//       case 'toggle_time':
//         // 移除剩余时间显示功能
//         break;
//       case 'toggle_top':
//         toggleAlwaysOnTop();
//         break;
//       case 'close':
//         closeFloatingWindow();
//         break;
//     }
//   }

//   // 构建电池组件
//   Widget _buildBatteryWidget() {
//     final level = _batteryModel!.batteryLevel;
//     final color = level < 20 ? Color(0xFFFF5252) : level < 50 ? Color(0xFFFF9800) : Color(0xFF4CAF50);
//     final textColor = level < 50 ? Colors.white : Colors.black87;

//     return Container(
//       width: 100,
//       height: 50,
//       decoration: BoxDecoration(
//         border: Border.all(color: Color.fromRGBO(255, 255, 255, 0.8), width: 3),
//         borderRadius: BorderRadius.circular(8),
//         color: Color.fromRGBO(30, 27, 36, 0.9), // Material Design 3 Surface variant
//         boxShadow: [
//           BoxShadow(
//             color: Color.fromRGBO(0, 0, 0, 0.3),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Stack(
//         children: [
//           // 电量填充
//           Container(
//             width: 94 * (level / 100),
//             decoration: BoxDecoration(
//               color: color,
//               borderRadius: BorderRadius.circular(5),
//             ),
//           ),
//           // 电池顶部
//           Positioned(
//             top: -6,
//             left: 38,
//             child: Container(
//               width: 24,
//               height: 6,
//               decoration: BoxDecoration(
//                 color: Color.fromRGBO(255, 255, 255, 0.8),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(3),
//                   topRight: Radius.circular(3),
//                 ),
//               ),
//             ),
//           ),
//           // 电量百分比文字
//           Center(
//             child: Text(
//               '${level.round()}%',
//               style: GoogleFonts.notoSansSc(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: textColor,
//                 shadows: [
//                   const Shadow(
//                     blurRadius: 3,
//                     color: Colors.black54,
//                     offset: Offset(1, 1),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // 设置窗口位置
//   void setWindowPosition(Offset position) {
//     _windowPosition = position;
//     _notifyListeners();
//   }

//   // 设置窗口大小
//   void setWindowSize(Size size) {
//     _windowSize = size;
//     _notifyListeners();
//   }

//   // 切换窗口置顶状态
//   void toggleAlwaysOnTop() {
//     _alwaysOnTop = !_alwaysOnTop;
//     _notifyListeners();
//   }

//   // 更新悬浮窗口显示
//   void updateFloatingWindow() {
//     _overlayEntry?.markNeedsBuild();
//   }
// }
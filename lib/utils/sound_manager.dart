import 'package:flutter/services.dart';

class SoundManager {
  static bool _isPlaying = false;

  /// 播放充满电音效
  static Future<void> playFullChargeSound() async {
    if (_isPlaying) return;

    try {
      _isPlaying = true;

      // 使用系统默认音效
      SystemSound.play(SystemSoundType.click);

      // 延迟重置播放状态
      Future.delayed(const Duration(milliseconds: 500), () {
        _isPlaying = false;
      });

    } catch (e) {
      _isPlaying = false;
    }
  }

  /// 释放资源
  static Future<void> dispose() async {
    // 无需释放资源
  }
}
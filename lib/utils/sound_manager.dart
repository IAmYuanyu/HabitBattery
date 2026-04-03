import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';

class SoundManager {
  static final AudioPlayer _player = AudioPlayer();
  static bool _isPlaying = false;

  /// 播放充满电音效
  static Future<void> playFullChargeSound() async {
    if (_isPlaying) return;

    try {
      _isPlaying = true;

      // 使用just_audio播放OGG音效
      await _player.setAsset('assets/sounds/bo.ogg');
      await _player.play();

      // 监听播放完成事件
      _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          _isPlaying = false;
        }
      });

    } catch (e) {
      _isPlaying = false;
      // 如果自定义音效失败，使用系统默认音效
      SystemSound.play(SystemSoundType.click);
    }
  }

  /// 释放资源
  static Future<void> dispose() async {
    await _player.dispose();
  }
}
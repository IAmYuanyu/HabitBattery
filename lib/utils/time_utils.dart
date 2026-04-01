class TimeUtils {
  static double getTargetSeconds(double targetTime, String timeUnit) {
    switch (timeUnit) {
      case '秒':
        return targetTime;
      case '分钟':
        return targetTime * 60;
      case '小时':
        return targetTime * 3600;
      default:
        return targetTime;
    }
  }

  static String formatTimeRemaining(int remainingSeconds) {
    if (remainingSeconds <= 0) return '已完成';

    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    final seconds = remainingSeconds % 60;

    if (hours > 0) {
      return '$hours时$minutes分$seconds秒';
    } else if (minutes > 0) {
      return '$minutes分$seconds秒';
    } else {
      return '$seconds秒';
    }
  }

  static double clampValue(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}
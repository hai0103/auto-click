class ClickConfig {
  /// Position on screen to click
  double x;
  double y;

  /// Interval between each click (in milliseconds)
  int intervalMs;

  /// Total number of clicks (0 = unlimited)
  int totalClicks;

  /// Delay before starting (in milliseconds)
  int delayBeforeStartMs;

  /// Duration to auto-stop (in milliseconds, 0 = no auto stop)
  int autoStopAfterMs;

  /// Mouse button: 'left', 'right', 'middle'
  String mouseButton;

  /// Click type: 'single', 'double'
  String clickType;

  ClickConfig({
    this.x = 0,
    this.y = 0,
    this.intervalMs = 100,
    this.totalClicks = 0,
    this.delayBeforeStartMs = 0,
    this.autoStopAfterMs = 0,
    this.mouseButton = 'left',
    this.clickType = 'single',
  });

  ClickConfig copyWith({
    double? x,
    double? y,
    int? intervalMs,
    int? totalClicks,
    int? delayBeforeStartMs,
    int? autoStopAfterMs,
    String? mouseButton,
    String? clickType,
  }) {
    return ClickConfig(
      x: x ?? this.x,
      y: y ?? this.y,
      intervalMs: intervalMs ?? this.intervalMs,
      totalClicks: totalClicks ?? this.totalClicks,
      delayBeforeStartMs: delayBeforeStartMs ?? this.delayBeforeStartMs,
      autoStopAfterMs: autoStopAfterMs ?? this.autoStopAfterMs,
      mouseButton: mouseButton ?? this.mouseButton,
      clickType: clickType ?? this.clickType,
    );
  }
}

/// Helper class to break down milliseconds into hours, minutes, seconds, ms
class TimeParts {
  final int hours;
  final int minutes;
  final int seconds;
  final int milliseconds;

  const TimeParts({
    this.hours = 0,
    this.minutes = 0,
    this.seconds = 0,
    this.milliseconds = 0,
  });

  factory TimeParts.fromMs(int totalMs) {
    if (totalMs <= 0) return const TimeParts();
    final hours = totalMs ~/ 3600000;
    final minutes = (totalMs % 3600000) ~/ 60000;
    final seconds = (totalMs % 60000) ~/ 1000;
    final milliseconds = totalMs % 1000;
    return TimeParts(
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      milliseconds: milliseconds,
    );
  }

  int toMs() {
    return hours * 3600000 + minutes * 60000 + seconds * 1000 + milliseconds;
  }

  String toDisplayString() {
    final parts = <String>[];
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0) parts.add('${minutes}m');
    if (seconds > 0) parts.add('${seconds}s');
    if (milliseconds > 0) parts.add('${milliseconds}ms');
    return parts.isEmpty ? '0ms' : parts.join(' ');
  }
}

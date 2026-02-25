import 'dart:async';
import 'package:flutter/material.dart';
import '../models/click_config.dart';
import '../services/mouse_service.dart';

enum AutoClickState { idle, countdown, running, paused }

class AutoClickProvider extends ChangeNotifier {
  ClickConfig _config = ClickConfig();
  AutoClickState _state = AutoClickState.idle;
  Timer? _clickTimer;
  Timer? _autoStopTimer;
  Timer? _countdownTimer;
  int _clickCount = 0;
  int _countdownRemainingMs = 0;
  bool _isPickingPosition = false;
  Duration _elapsedTime = Duration.zero;
  Timer? _elapsedTimer;

  ClickConfig get config => _config;
  AutoClickState get state => _state;
  int get clickCount => _clickCount;
  int get countdownRemainingMs => _countdownRemainingMs;
  bool get isPickingPosition => _isPickingPosition;
  Duration get elapsedTime => _elapsedTime;

  bool get isRunning => _state == AutoClickState.running;
  bool get isIdle => _state == AutoClickState.idle;

  void updateConfig(ClickConfig newConfig) {
    _config = newConfig;
    notifyListeners();
  }

  void setPosition(double x, double y) {
    _config = _config.copyWith(x: x, y: y);
    notifyListeners();
  }

  void setInterval(int ms) {
    _config = _config.copyWith(intervalMs: ms);
    notifyListeners();
  }

  void setTotalClicks(int count) {
    _config = _config.copyWith(totalClicks: count);
    notifyListeners();
  }

  void setDelayBeforeStart(int ms) {
    _config = _config.copyWith(delayBeforeStartMs: ms);
    notifyListeners();
  }

  void setAutoStopAfter(int ms) {
    _config = _config.copyWith(autoStopAfterMs: ms);
    notifyListeners();
  }

  void setMouseButton(String button) {
    _config = _config.copyWith(mouseButton: button);
    notifyListeners();
  }

  void setClickType(String type) {
    _config = _config.copyWith(clickType: type);
    notifyListeners();
  }

  void togglePickingPosition() {
    _isPickingPosition = !_isPickingPosition;
    notifyListeners();
  }

  void pickCurrentPosition() {
    final (x, y) = MouseService.getCursorPosition();
    _config = _config.copyWith(x: x, y: y);
    _isPickingPosition = false;
    notifyListeners();
  }

  void start() {
    if (_state == AutoClickState.running) return;

    _clickCount = 0;
    _elapsedTime = Duration.zero;

    if (_config.delayBeforeStartMs > 0) {
      _state = AutoClickState.countdown;
      _countdownRemainingMs = _config.delayBeforeStartMs;
      notifyListeners();

      _countdownTimer = Timer.periodic(const Duration(milliseconds: 100), (
        timer,
      ) {
        _countdownRemainingMs -= 100;
        if (_countdownRemainingMs < 0) _countdownRemainingMs = 0;
        notifyListeners();
        if (_countdownRemainingMs <= 0) {
          timer.cancel();
          _startClicking();
        }
      });
    } else {
      _startClicking();
    }
  }

  void _startClicking() {
    _state = AutoClickState.running;
    notifyListeners();

    // Start elapsed timer
    _elapsedTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _elapsedTime += const Duration(milliseconds: 100);
      notifyListeners();
    });

    // Start clicking
    _clickTimer = Timer.periodic(Duration(milliseconds: _config.intervalMs), (
      timer,
    ) {
      if (_config.totalClicks > 0 && _clickCount >= _config.totalClicks) {
        stop();
        return;
      }

      MouseService.click(
        _config.x,
        _config.y,
        button: _config.mouseButton,
        clickType: _config.clickType,
      );

      _clickCount++;
      notifyListeners();
    });

    // Auto stop timer
    if (_config.autoStopAfterMs > 0) {
      _autoStopTimer = Timer(
        Duration(milliseconds: _config.autoStopAfterMs),
        () => stop(),
      );
    }
  }

  void stop() {
    _clickTimer?.cancel();
    _autoStopTimer?.cancel();
    _countdownTimer?.cancel();
    _elapsedTimer?.cancel();
    _clickTimer = null;
    _autoStopTimer = null;
    _countdownTimer = null;
    _elapsedTimer = null;
    _state = AutoClickState.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}

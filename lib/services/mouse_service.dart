import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Service to simulate mouse clicks using Win32 API
class MouseService {
  /// Move cursor to position and perform a click
  static void click(
    double x,
    double y, {
    String button = 'left',
    String clickType = 'single',
  }) {
    // Set cursor position
    SetCursorPos(x.toInt(), y.toInt());

    // Determine mouse event flags based on button type
    int downFlag;
    int upFlag;

    switch (button) {
      case 'right':
        downFlag = MOUSEEVENTF_RIGHTDOWN;
        upFlag = MOUSEEVENTF_RIGHTUP;
        break;
      case 'middle':
        downFlag = MOUSEEVENTF_MIDDLEDOWN;
        upFlag = MOUSEEVENTF_MIDDLEUP;
        break;
      default:
        downFlag = MOUSEEVENTF_LEFTDOWN;
        upFlag = MOUSEEVENTF_LEFTUP;
    }

    // Perform click
    _performClick(downFlag, upFlag);

    // Double click
    if (clickType == 'double') {
      _performClick(downFlag, upFlag);
    }
  }

  static void _performClick(int downFlag, int upFlag) {
    final inputs = calloc<INPUT>(2);

    inputs[0]
      ..type = INPUT_MOUSE
      ..mi.dwFlags = downFlag;

    inputs[1]
      ..type = INPUT_MOUSE
      ..mi.dwFlags = upFlag;

    SendInput(2, inputs, sizeOf<INPUT>());

    calloc.free(inputs);
  }

  /// Get current cursor position
  static (double, double) getCursorPosition() {
    final point = calloc<POINT>();
    GetCursorPos(point);
    final x = point.ref.x.toDouble();
    final y = point.ref.y.toDouble();
    calloc.free(point);
    return (x, y);
  }
}

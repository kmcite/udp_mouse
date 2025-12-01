import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

/// Abstract interface for mouse control operations
abstract class MouseService {
  /// Move mouse cursor by relative amounts
  void move(int dx, int dy);

  /// Press or release mouse buttons
  void setButtonState(int button, bool pressed);

  /// Dispose of any resources
  void dispose();
}

/// Windows implementation using SendInput API
class WindowsMouseService implements MouseService {
  static const int INPUT_MOUSE = 0;
  static const int MOUSEEVENTF_MOVE = 0x0001;
  static const int MOUSEEVENTF_LEFTDOWN = 0x0002;
  static const int MOUSEEVENTF_LEFTUP = 0x0004;
  static const int MOUSEEVENTF_RIGHTDOWN = 0x0008;
  static const int MOUSEEVENTF_RIGHTUP = 0x0010;
  static const int MOUSEEVENTF_MIDDLEDOWN = 0x0020;
  static const int MOUSEEVENTF_MIDDLEUP = 0x0040;

  DynamicLibrary? _user32;

  WindowsMouseService() {
    if (Platform.isWindows) {
      try {
        _user32 = DynamicLibrary.open('user32.dll');
      } catch (e) {
        print('Failed to load user32.dll: $e');
      }
    }
  }

  @override
  void move(int dx, int dy) {
    if (_user32 == null) return;

    try {
      // Define the INPUT structure for mouse input
      final inputSize = sizeOf<INPUT>();
      final inputPtr = calloc<INPUT>(1);

      inputPtr.ref.type = INPUT_MOUSE;
      inputPtr.ref.mi.dx = dx;
      inputPtr.ref.mi.dy = dy;
      inputPtr.ref.mi.mouseData = 0;
      inputPtr.ref.mi.dwFlags = MOUSEEVENTF_MOVE;
      inputPtr.ref.mi.time = 0;
      inputPtr.ref.mi.dwExtraInfo = nullptr;

      final sendInput = _user32!.lookupFunction<
          Uint32 Function(Uint32, Pointer<INPUT>, Uint32),
          int Function(int, Pointer<INPUT>, int)>('SendInput');

      sendInput(1, inputPtr, inputSize);

      calloc.free(inputPtr);
    } catch (e) {
      print('Error moving mouse: $e');
    }
  }

  @override
  void setButtonState(int button, bool pressed) {
    if (_user32 == null) return;

    try {
      final inputSize = sizeOf<INPUT>();
      final inputPtr = calloc<INPUT>(1);

      inputPtr.ref.type = INPUT_MOUSE;
      inputPtr.ref.mi.dx = 0;
      inputPtr.ref.mi.dy = 0;
      inputPtr.ref.mi.mouseData = 0;
      inputPtr.ref.mi.dwFlags = _getButtonFlag(button, pressed);
      inputPtr.ref.mi.time = 0;
      inputPtr.ref.mi.dwExtraInfo = nullptr;

      final sendInput = _user32!.lookupFunction<
          Uint32 Function(Uint32, Pointer<INPUT>, Uint32),
          int Function(int, Pointer<INPUT>, int)>('SendInput');

      sendInput(1, inputPtr, inputSize);

      calloc.free(inputPtr);
    } catch (e) {
      print('Error setting button state: $e');
    }
  }

  int _getButtonFlag(int button, bool pressed) {
    switch (button) {
      case 1: // Left button
        return pressed ? MOUSEEVENTF_LEFTDOWN : MOUSEEVENTF_LEFTUP;
      case 2: // Right button
        return pressed ? MOUSEEVENTF_RIGHTDOWN : MOUSEEVENTF_RIGHTUP;
      case 4: // Middle button
        return pressed ? MOUSEEVENTF_MIDDLEDOWN : MOUSEEVENTF_MIDDLEUP;
      default:
        return 0;
    }
  }

  @override
  void dispose() {
    // Nothing to dispose for Windows implementation
  }
}

/// Stub implementation for non-Windows platforms
class StubMouseService implements MouseService {
  @override
  void move(int dx, int dy) {
    print(
        'Mouse move: dx=$dx, dy=$dy (not implemented for ${Platform.operatingSystem})');
  }

  @override
  void setButtonState(int button, bool pressed) {
    print(
        'Mouse button $button ${pressed ? "pressed" : "released"} (not implemented for ${Platform.operatingSystem})');
  }

  @override
  void dispose() {
    // Nothing to dispose
  }
}

/// Factory function to create appropriate mouse service for current platform
MouseService createMouseService() {
  if (Platform.isWindows) {
    return WindowsMouseService();
  } else {
    return StubMouseService();
  }
}

// FFI structures and imports for Windows
final class MOUSEINPUT extends Struct {
  @Int32()
  external int dx;
  @Int32()
  external int dy;
  @Uint32()
  external int mouseData;
  @Uint32()
  external int dwFlags;
  @Uint32()
  external int time;
  external Pointer dwExtraInfo;
}

final class INPUT extends Struct {
  @Uint32()
  external int type;
  external MOUSEINPUT mi;
}

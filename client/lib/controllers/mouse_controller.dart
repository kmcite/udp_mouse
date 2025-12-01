import 'package:flutter/material.dart';

import '../models/control_packet.dart';
import '../services/udp_control_service.dart';

class MouseController {
  final UDPControlService controlService;

  double _lastX = 0;
  double _lastY = 0;
  bool _isDragging = false;
  bool _leftMouseDown = false;
  bool _rightMouseDown = false;

  MouseController(this.controlService);

  bool get isConnected => controlService.isConnected;
  bool get isDragging => _isDragging;
  bool get leftMouseDown => _leftMouseDown;
  bool get rightMouseDown => _rightMouseDown;

  void onPanStart(DragStartDetails details) {
    _isDragging = true;
    _lastX = details.localPosition.dx;
    _lastY = details.localPosition.dy;
  }

  void onPanUpdate(DragUpdateDetails details) {
    if (!isConnected) return;

    final dx = (details.localPosition.dx - _lastX).toInt();
    final dy = (details.localPosition.dy - _lastY).toInt();

    _lastX = details.localPosition.dx;
    _lastY = details.localPosition.dy;

    final packet = ControlPacket(
      dx: dx.clamp(-32768, 32767),
      dy: dy.clamp(-32768, 32767),
      buttons: (_leftMouseDown ? 1 : 0) | (_rightMouseDown ? 2 : 0),
      flags: 0,
    );

    controlService.sendControlPacket(packet);
  }

  void onPanEnd(DragEndDetails details) {
    _isDragging = false;
  }

  void toggleLeftMouse(bool pressed) {
    if (!isConnected) return;

    _leftMouseDown = pressed;
    _sendButtonState();
  }

  void toggleRightMouse(bool pressed) {
    if (!isConnected) return;

    _rightMouseDown = pressed;
    _sendButtonState();
  }

  void _sendButtonState() {
    final packet = ControlPacket(
      dx: 0,
      dy: 0,
      buttons: (_leftMouseDown ? 1 : 0) | (_rightMouseDown ? 2 : 0),
      flags: 0,
    );

    controlService.sendControlPacket(packet);
  }

  void dispose() {
    controlService.disconnect();
  }
}

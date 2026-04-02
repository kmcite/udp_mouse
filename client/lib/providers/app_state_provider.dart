import 'package:flutter/material.dart';
import '../models/discovery_packet.dart';
import '../services/udp_control_service.dart';
import '../models/control_packet.dart';

class AppStateProvider extends ChangeNotifier {
  // Discovery state
  final _discoveredServers = <DiscoveryPacket>[];
  List<DiscoveryPacket> get discoveredServers => _discoveredServers;

  // Connection state
  bool _isConnected = false;
  bool get isConnected => _isConnected;
  DiscoveryPacket? _connectedServer;
  DiscoveryPacket? get connectedServer => _connectedServer;

  // Mouse state
  bool _leftMouseDown = false;
  bool _rightMouseDown = false;
  bool _isDragging = false;
  bool get leftMouseDown => _leftMouseDown;
  bool get rightMouseDown => _rightMouseDown;
  bool get isDragging => _isDragging;

  // Touch state
  bool _isTapDragging = false;
  bool get isTapDragging => _isTapDragging;
  Offset? _tapStartPosition;
  Offset? _tapCurrentPosition;
  Offset? get tapStartPosition => _tapStartPosition;
  Offset? get tapCurrentPosition => _tapCurrentPosition;

  // Speed control
  double _mouseSpeed = 1.0;
  static const double _minSpeed = 0.2;
  static const double _maxSpeed = 3.0;
  static const double _speedStep = 0.2;

  double get mouseSpeed => _mouseSpeed;
  int get speedPercentage => (_mouseSpeed * 100).round();
  double get minSpeed => _minSpeed;
  double get maxSpeed => _maxSpeed;

  // Theme state
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Services
  late UDPControlService _controlService;
  UDPControlService get controlService => _controlService;

  AppStateProvider() {
    _controlService = UDPControlService();
  }

  // Discovery methods
  void onServerDiscovered(DiscoveryPacket packet) {
    final existingIndex = _discoveredServers.indexWhere(
      (server) =>
          server.serverId == packet.serverId &&
          server.ipAddress == packet.ipAddress,
    );

    if (existingIndex >= 0) {
      _discoveredServers[existingIndex] = packet;
    } else {
      _discoveredServers.add(packet);
    }
    notifyListeners();
  }

  // Connection methods
  Future<bool> connectToServer(DiscoveryPacket server) async {
    final success = await _controlService.connectToServer(
      server.ipAddress,
      server.controlPort,
    );

    if (success) {
      _isConnected = true;
      _connectedServer = server;
      notifyListeners();
    }

    return success;
  }

  void disconnect() {
    _isConnected = false;
    _connectedServer = null;
    _leftMouseDown = false;
    _rightMouseDown = false;
    _isDragging = false;
    _isTapDragging = false;
    _tapStartPosition = null;
    _tapCurrentPosition = null;
    _controlService.disconnect();
    notifyListeners();
  }

  // Mouse control methods
  void toggleLeftMouse(bool pressed) {
    if (!_isConnected) return;

    _leftMouseDown = pressed;
    _sendButtonState();
    notifyListeners();
  }

  void toggleRightMouse(bool pressed) {
    if (!_isConnected) return;

    _rightMouseDown = pressed;
    _sendButtonState();
    notifyListeners();
  }

  void startDragging() {
    _isDragging = true;
    notifyListeners();
  }

  void stopDragging() {
    _isDragging = false;
    notifyListeners();
  }

  // Touch and drag methods
  void startTapDrag(Offset position) {
    if (!_isConnected) return;

    _isTapDragging = true;
    _tapStartPosition = position;
    _tapCurrentPosition = position;
    notifyListeners();
  }

  void updateTapDrag(Offset position) {
    if (!_isConnected || !_isTapDragging) return;

    _tapCurrentPosition = position;
    _sendDragMovement();
    notifyListeners();
  }

  void stopTapDrag() {
    _isTapDragging = false;
    _tapStartPosition = null;
    _tapCurrentPosition = null;
    notifyListeners();
  }

  // Speed control methods
  void incrementSpeed() {
    if (_mouseSpeed < _maxSpeed) {
      _mouseSpeed = (_mouseSpeed + _speedStep).clamp(_minSpeed, _maxSpeed);
      notifyListeners();
    }
  }

  void decrementSpeed() {
    if (_mouseSpeed > _minSpeed) {
      _mouseSpeed = (_mouseSpeed - _speedStep).clamp(_minSpeed, _maxSpeed);
      notifyListeners();
    }
  }

  // Theme methods
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }

  // Private methods
  void _sendButtonState() {
    final packet = ControlPacket(
      dx: 0,
      dy: 0,
      buttons: (_leftMouseDown ? 1 : 0) | (_rightMouseDown ? 2 : 0),
      flags: 0,
    );
    _controlService.sendControlPacket(packet);
  }

  void _sendDragMovement() {
    if (_tapStartPosition == null || _tapCurrentPosition == null) return;

    final dx = ((_tapCurrentPosition!.dx - _tapStartPosition!.dx) * _mouseSpeed)
        .toInt();
    final dy = ((_tapCurrentPosition!.dy - _tapStartPosition!.dy) * _mouseSpeed)
        .toInt();

    final packet = ControlPacket(
      dx: dx.clamp(-32768, 32767),
      dy: dy.clamp(-32768, 32767),
      buttons: (_leftMouseDown ? 1 : 0) | (_rightMouseDown ? 2 : 0),
      flags: 0,
    );

    _controlService.sendControlPacket(packet);

    // Update start position for continuous movement
    _tapStartPosition = _tapCurrentPosition;
  }

  void sendPanMovement(Offset startPosition, Offset currentPosition) {
    if (!_isConnected) return;

    final dx = ((currentPosition.dx - startPosition.dx) * _mouseSpeed).toInt();
    final dy = ((currentPosition.dy - startPosition.dy) * _mouseSpeed).toInt();

    final packet = ControlPacket(
      dx: dx.clamp(-32768, 32767),
      dy: dy.clamp(-32768, 32767),
      buttons: (_leftMouseDown ? 1 : 0) | (_rightMouseDown ? 2 : 0),
      flags: 0,
    );

    _controlService.sendControlPacket(packet);
  }

  @override
  void dispose() {
    _controlService.disconnect();
    super.dispose();
  }
}

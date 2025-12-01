import 'dart:io';
import 'dart:async';
import '../models/handshake_packet.dart';
import '../models/control_packet.dart';
import 'mouse_service.dart';

class UDPControlService {
  static const int CONTROL_PORT = 8889;
  static const Duration SELECT_TIMEOUT = Duration(milliseconds: 1);

  RawDatagramSocket? _socket;
  MouseService? _mouseService;
  bool _isRunning = false;
  int _currentClientId = 0;
  bool _clientConnected = false;
  int _previousButtons = 0; // Track previous button state

  UDPControlService();

  Future<void> start(MouseService mouseService) async {
    if (_isRunning) return;

    _mouseService = mouseService;

    try {
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        CONTROL_PORT,
        reuseAddress: true,
      );

      _socket!.broadcastEnabled = true;
      _isRunning = true;

      // Listen for incoming packets
      _socket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          _handleIncomingPackets();
        }
      });

      print('UDP Control service started on port $CONTROL_PORT');
    } catch (e) {
      print('Error starting UDP control service: $e');
      rethrow;
    }
  }

  void _handleIncomingPackets() {
    if (_socket == null) return;

    // Process all available packets
    while (true) {
      try {
        final datagram = _socket!.receive();
        if (datagram == null) break;

        _processPacket(datagram);
      } catch (e) {
        print('Error receiving packet: $e');
        break;
      }
    }
  }

  void _processPacket(Datagram datagram) {
    final data = datagram.data;
    final address = datagram.address;
    final port = datagram.port;

    try {
      // Check packet size to determine type
      if (data.length == 5) {
        // Handshake packet (4 bytes clientId + 1 byte flag)
        final handshake = HandshakePacket.fromBytes(data);
        _handleHandshakePacket(handshake, address, port);
      } else if (data.length == 6) {
        // Control packet (2 bytes dx + 2 bytes dy + 1 byte buttons + 1 byte flags)
        final control = ControlPacket.fromBytes(data);
        _handleControlPacket(control, address, port);
      } else {
        print(
            'Received unknown packet of size: ${data.length} from $address:$port');
      }
    } catch (e) {
      print('Error parsing packet from $address:$port: $e');
    }
  }

  void _handleHandshakePacket(
      HandshakePacket handshake, InternetAddress address, int port) {
    print(
        'Received handshake from client ID: ${handshake.clientId} at $address:$port');

    // Accept the handshake and update current client
    _currentClientId = handshake.clientId;
    _clientConnected = true;
    _previousButtons = 0; // Reset button state for new client

    // Send acknowledgment back (same packet)
    try {
      final bytes = handshake.toBytes();
      final sent = _socket!.send(bytes, address, port);
      if (sent >= 0) {
        print('Sent handshake ACK to $address:$port');
      } else {
        print('Failed to send handshake ACK');
      }
    } catch (e) {
      print('Error sending handshake ACK: $e');
    }
  }

  void _handleControlPacket(
      ControlPacket packet, InternetAddress address, int port) {
    // Only process if connected
    if (!_clientConnected) {
      print('Ignored control packet from unconnected client at $address:$port');
      return;
    }

    // Process mouse movement
    if (packet.dx != 0 || packet.dy != 0) {
      _mouseService?.move(packet.dx, packet.dy);
    }

    // Process button states
    // Compare current button states with previous to detect changes
    _updateButtonStates(packet.buttons);
  }

  void _updateButtonStates(int buttons) {
    const int LEFT_BUTTON = 0x01;
    const int RIGHT_BUTTON = 0x02;
    const int MIDDLE_BUTTON = 0x04;

    // Check for button state changes
    final previousButtons = _previousButtons;

    // Left button
    if ((buttons & LEFT_BUTTON) != (previousButtons & LEFT_BUTTON)) {
      _mouseService?.setButtonState(LEFT_BUTTON, (buttons & LEFT_BUTTON) != 0);
    }

    // Right button
    if ((buttons & RIGHT_BUTTON) != (previousButtons & RIGHT_BUTTON)) {
      _mouseService?.setButtonState(
          RIGHT_BUTTON, (buttons & RIGHT_BUTTON) != 0);
    }

    // Middle button
    if ((buttons & MIDDLE_BUTTON) != (previousButtons & MIDDLE_BUTTON)) {
      _mouseService?.setButtonState(
          MIDDLE_BUTTON, (buttons & MIDDLE_BUTTON) != 0);
    }

    // Update previous button state
    _previousButtons = buttons;
  }

  Future<void> stop() async {
    _isRunning = false;
    _clientConnected = false;
    _currentClientId = 0;
    _previousButtons = 0; // Reset button state
    _socket?.close();
    _socket = null;
    _mouseService?.dispose();
    _mouseService = null;
    print('UDP Control service stopped');
  }

  bool get isRunning => _isRunning;
  bool get clientConnected => _clientConnected;
  int get currentClientId => _currentClientId;
}

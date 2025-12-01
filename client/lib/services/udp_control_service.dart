import 'dart:io';
import 'dart:async';
import '../models/handshake_packet.dart';
import '../models/control_packet.dart';

class UDPControlService {
  static const int CONTROL_PORT = 8889;

  RawDatagramSocket? _socket;
  InternetAddress? _serverIp;
  int? _serverPort;
  int _clientId = 0;
  bool _connected = false;
  Completer<bool>? _handshakeCompleter;

  UDPControlService() {
    // Generate a random client ID
    _clientId = DateTime.now().millisecondsSinceEpoch & 0xFFFFFFFF;
  }

  Future<bool> connectToServer(String serverIp, int serverPort) async {
    try {
      _serverIp = InternetAddress(serverIp);
      _serverPort = serverPort;
      _handshakeCompleter = Completer<bool>();

      // Create UDP socket
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _socket!.broadcastEnabled = true;

      // Listen for responses
      _socket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _socket!.receive();
          if (datagram != null) {
            if (datagram.data.length == 5) {
              // Handshake ack size
              // Verify client ID if needed, but for now assume it's the correct ack
              if (!_handshakeCompleter!.isCompleted) {
                _handshakeCompleter!.complete(true);
              }
            }
          }
        }
      });

      // Send handshake packet
      final handshake = HandshakePacket(clientId: _clientId, helloFlag: 1);
      final bytes = handshake.toBytes();

      _socket!.send(bytes, _serverIp!, _serverPort!);
      print('Sent handshake packet to $serverIp:$serverPort');

      // Wait for acknowledgment with timeout
      try {
        final success = await _handshakeCompleter!.future.timeout(
          const Duration(seconds: 2),
          onTimeout: () => false,
        );

        if (success) {
          _connected = true;
          print('Connected to server at $serverIp:$serverPort');
          return true;
        } else {
          print('Handshake acknowledgment timeout');
          return false;
        }
      } catch (e) {
        print('Error waiting for handshake: $e');
        return false;
      }
    } catch (e) {
      print('Error connecting to server: $e');
      return false;
    }
  }

  void sendControlPacket(ControlPacket packet) {
    if (!_connected ||
        _socket == null ||
        _serverIp == null ||
        _serverPort == null) {
      return;
    }

    try {
      final bytes = packet.toBytes();
      _socket!.send(bytes, _serverIp!, _serverPort!);
    } catch (e) {
      print('Error sending control packet: $e');
    }
  }

  Future<void> disconnect() async {
    _connected = false;
    _serverIp = null;
    _serverPort = null;
    _socket?.close();
    _socket = null;
    print('Disconnected from server');
  }

  bool get isConnected => _connected;
  int get clientId => _clientId;
}

import 'dart:io';
import 'dart:async';
import '../models/discovery_packet.dart';

class UDPDiscoveryService {
  static const int DISCOVERY_PORT = 8888;
  static const int CONTROL_PORT = 8889;
  static const Duration BROADCAST_INTERVAL = Duration(seconds: 1);

  RawDatagramSocket? _socket;
  Timer? _broadcastTimer;
  bool _isRunning = false;

  final int serverId;
  final String serverName;

  UDPDiscoveryService({
    required this.serverId,
    required this.serverName,
  });

  Future<void> start() async {
    if (_isRunning) return;

    try {
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        DISCOVERY_PORT,
        reuseAddress: true,
      );

      _socket!.broadcastEnabled = true;
      _isRunning = true;

      // Start broadcasting discovery packets
      _startBroadcasting();

      print('UDP Discovery service started on port $DISCOVERY_PORT');
      print('Server ID: $serverId, Name: $serverName');
    } catch (e) {
      print('Error starting UDP discovery service: $e');
      rethrow;
    }
  }

  void _startBroadcasting() {
    _broadcastTimer = Timer.periodic(BROADCAST_INTERVAL, (_) {
      _broadcastDiscoveryPacket();
    });
  }

  void _broadcastDiscoveryPacket() {
    if (_socket == null || !_isRunning) return;

    try {
      final packet = DiscoveryPacket(
        serverId: serverId,
        serverName: serverName,
        controlPort: CONTROL_PORT,
      );

      final bytes = packet.toBytes();
      final broadcastAddr = InternetAddress('255.255.255.255');

      final sent = _socket!.send(bytes, broadcastAddr, DISCOVERY_PORT);
      if (sent < 0) {
        print('Failed to broadcast discovery packet');
      }
    } catch (e) {
      print('Error broadcasting discovery packet: $e');
    }
  }

  Future<void> stop() async {
    _isRunning = false;
    _broadcastTimer?.cancel();
    _broadcastTimer = null;
    _socket?.close();
    _socket = null;
    print('UDP Discovery service stopped');
  }

  bool get isRunning => _isRunning;
}

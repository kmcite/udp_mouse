import 'dart:io';
import 'dart:typed_data';
import '../models/discovery_packet.dart';

class UDPDiscoveryService {
  static const int DISCOVERY_PORT = 8888;
  static const int CONTROL_PORT = 8889;

  RawDatagramSocket? _discoverySocket;
  bool _isListening = false;
  final Function(DiscoveryPacket) _onServerDiscovered;

  UDPDiscoveryService({required Function(DiscoveryPacket) onServerDiscovered})
    : _onServerDiscovered = onServerDiscovered;

  Future<void> startListening() async {
    if (_isListening) return;

    try {
      // Use RawDatagramSocket to listen for broadcast packets
      _discoverySocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        DISCOVERY_PORT,
      );
      
      _discoverySocket!.broadcastEnabled = true;
      _isListening = true;

      // Listen for broadcast packets
      _discoverySocket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _discoverySocket!.receive();
          if (datagram != null) {
            _handleDiscoveryPacket(datagram);
          }
        }
      });

      print('UDP Discovery service started on port $DISCOVERY_PORT');
    } catch (e) {
      print('Error starting UDP discovery service: $e');
    }
  }

  void _handleDiscoveryPacket(Datagram datagram) {
    try {
      final data = datagram.data;
      if (data.length < 70) return; // Minimum expected size

      // Parse the discovery packet
      final serverId = ByteData.view(data.buffer).getUint32(0, Endian.little);

      // Extract server name (64 bytes)
      final serverNameBytes = data.sublist(4, 68);
      final nullIndex = serverNameBytes.indexOf(0);
      final trimmedNameBytes = nullIndex == -1
          ? serverNameBytes
          : serverNameBytes.sublist(0, nullIndex);
      final serverName = String.fromCharCodes(trimmedNameBytes);

      final controlPort = ByteData.view(
        data.buffer,
      ).getUint16(68, Endian.little);

      final packet = DiscoveryPacket(
        serverId: serverId,
        serverName: serverName,
        controlPort: controlPort,
        ipAddress: datagram.address.address,
      );

      print(
        'Received discovery packet from ${packet.ipAddress}:${packet.controlPort}',
      );
      _onServerDiscovered(packet);
    } catch (e) {
      print('Error parsing discovery packet: $e');
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    _discoverySocket?.close();
    _discoverySocket = null;
    print('UDP Discovery service stopped');
  }
}

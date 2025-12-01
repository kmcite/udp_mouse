import 'dart:typed_data';

class DiscoveryPacket {
  final int serverId;
  final String serverName;
  final int controlPort;

  DiscoveryPacket({
    required this.serverId,
    required this.serverName,
    required this.controlPort,
  });

  // Convert to byte array for sending over UDP
  List<int> toBytes() {
    final buffer = BytesBuilder();

    // Add serverId (4 bytes, little endian)
    buffer.add(Uint32List.fromList([serverId]).buffer.asUint8List());

    // Add serverName (64 bytes, null-terminated)
    final nameBytes = serverName.codeUnits;
    final paddedName = List<int>.filled(64, 0);
    for (int i = 0; i < nameBytes.length && i < 63; i++) {
      paddedName[i] = nameBytes[i];
    }
    buffer.add(paddedName);

    // Add controlPort (2 bytes, little endian)
    buffer.add(Uint16List.fromList([controlPort]).buffer.asUint8List());

    return buffer.toBytes();
  }

  // Parse from byte array received over UDP
  static DiscoveryPacket fromBytes(List<int> bytes) {
    if (bytes.length < 70) {
      throw FormatException(
          'Discovery packet too small: ${bytes.length} bytes');
    }

    final data = Uint8List.fromList(bytes);

    // Parse serverId (4 bytes, little endian)
    final serverId = ByteData.view(data.buffer).getUint32(0, Endian.little);

    // Parse serverName (64 bytes, null-terminated)
    final serverNameBytes = data.sublist(4, 68);
    final nullIndex = serverNameBytes.indexOf(0);
    final trimmedNameBytes = nullIndex == -1
        ? serverNameBytes
        : serverNameBytes.sublist(0, nullIndex);
    final serverName = String.fromCharCodes(trimmedNameBytes);

    // Parse controlPort (2 bytes, little endian)
    final controlPort = ByteData.view(data.buffer).getUint16(68, Endian.little);

    return DiscoveryPacket(
      serverId: serverId,
      serverName: serverName,
      controlPort: controlPort,
    );
  }

  @override
  String toString() {
    return 'DiscoveryPacket(serverId: $serverId, serverName: $serverName, controlPort: $controlPort)';
  }
}

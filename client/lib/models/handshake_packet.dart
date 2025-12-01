class HandshakePacket {
  final int clientId;
  final int helloFlag;

  HandshakePacket({
    required this.clientId,
    required this.helloFlag,
  });

  // Convert to byte array for sending over UDP
  List<int> toBytes() {
    final bytes = <int>[];
    // Add clientId (4 bytes, little endian)
    bytes.addAll([
      clientId & 0xFF,
      (clientId >> 8) & 0xFF,
      (clientId >> 16) & 0xFF,
      (clientId >> 24) & 0xFF,
    ]);
    // Add helloFlag (1 byte)
    bytes.add(helloFlag & 0xFF);
    return bytes;
  }

  @override
  String toString() {
    return 'HandshakePacket(clientId: $clientId, helloFlag: $helloFlag)';
  }
}
import 'dart:typed_data';

class HandshakePacket {
  final int clientId;
  final int helloFlag;

  HandshakePacket({
    required this.clientId,
    required this.helloFlag,
  });

  // Convert to byte array for sending over UDP
  List<int> toBytes() {
    final buffer = BytesBuilder();

    // Add clientId (4 bytes, little endian)
    buffer.add(Uint32List.fromList([clientId]).buffer.asUint8List());

    // Add helloFlag (1 byte)
    buffer.add([helloFlag & 0xFF]);

    return buffer.toBytes();
  }

  // Parse from byte array received over UDP
  static HandshakePacket fromBytes(List<int> bytes) {
    if (bytes.length < 5) {
      throw FormatException(
          'Handshake packet too small: ${bytes.length} bytes');
    }

    final data = Uint8List.fromList(bytes);

    // Parse clientId (4 bytes, little endian)
    final clientId = ByteData.view(data.buffer).getUint32(0, Endian.little);

    // Parse helloFlag (1 byte)
    final helloFlag = data[4];

    return HandshakePacket(
      clientId: clientId,
      helloFlag: helloFlag,
    );
  }

  @override
  String toString() {
    return 'HandshakePacket(clientId: $clientId, helloFlag: $helloFlag)';
  }
}

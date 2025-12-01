import 'dart:typed_data';

class ControlPacket {
  final int dx;
  final int dy;
  final int buttons;
  final int flags;

  ControlPacket({
    required this.dx,
    required this.dy,
    required this.buttons,
    required this.flags,
  });

  // Convert to byte array for sending over UDP
  List<int> toBytes() {
    final buffer = BytesBuilder();

    // Add dx (2 bytes, little endian)
    buffer.add(Int16List.fromList([dx]).buffer.asUint8List());

    // Add dy (2 bytes, little endian)
    buffer.add(Int16List.fromList([dy]).buffer.asUint8List());

    // Add buttons (1 byte)
    buffer.add([buttons & 0xFF]);

    // Add flags (1 byte)
    buffer.add([flags & 0xFF]);

    return buffer.toBytes();
  }

  // Parse from byte array received over UDP
  static ControlPacket fromBytes(List<int> bytes) {
    if (bytes.length < 6) {
      throw FormatException('Control packet too small: ${bytes.length} bytes');
    }

    final data = Uint8List.fromList(bytes);

    // Parse dx (2 bytes, little endian)
    final dx = ByteData.view(data.buffer).getInt16(0, Endian.little);

    // Parse dy (2 bytes, little endian)
    final dy = ByteData.view(data.buffer).getInt16(2, Endian.little);

    // Parse buttons (1 byte)
    final buttons = data[4];

    // Parse flags (1 byte)
    final flags = data[5];

    return ControlPacket(
      dx: dx,
      dy: dy,
      buttons: buttons,
      flags: flags,
    );
  }

  @override
  String toString() {
    return 'ControlPacket(dx: $dx, dy: $dy, buttons: $buttons, flags: $flags)';
  }
}

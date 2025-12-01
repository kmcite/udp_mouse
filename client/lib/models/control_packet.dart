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
    final bytes = <int>[];
    // Add dx (2 bytes, little endian)
    bytes.addAll([dx & 0xFF, (dx >> 8) & 0xFF]);
    // Add dy (2 bytes, little endian)
    bytes.addAll([dy & 0xFF, (dy >> 8) & 0xFF]);
    // Add buttons (1 byte)
    bytes.add(buttons & 0xFF);
    // Add flags (1 byte)
    bytes.add(flags & 0xFF);
    return bytes;
  }

  @override
  String toString() {
    return 'ControlPacket(dx: $dx, dy: $dy, buttons: $buttons, flags: $flags)';
  }
}

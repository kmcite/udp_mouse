import 'package:test/test.dart';
import '../lib/models/discovery_packet.dart';
import '../lib/models/handshake_packet.dart';
import '../lib/models/control_packet.dart';

void main() {
  group('Packet Models', () {
    test('DiscoveryPacket serialization/deserialization', () {
      final packet = DiscoveryPacket(
        serverId: 12345,
        serverName: 'TestServer',
        controlPort: 8889,
      );

      final bytes = packet.toBytes();
      final restored = DiscoveryPacket.fromBytes(bytes);

      expect(restored.serverId, equals(packet.serverId));
      expect(restored.serverName, equals(packet.serverName));
      expect(restored.controlPort, equals(packet.controlPort));
    });

    test('HandshakePacket serialization/deserialization', () {
      final packet = HandshakePacket(
        clientId: 98765,
        helloFlag: 1,
      );

      final bytes = packet.toBytes();
      final restored = HandshakePacket.fromBytes(bytes);

      expect(restored.clientId, equals(packet.clientId));
      expect(restored.helloFlag, equals(packet.helloFlag));
    });

    test('ControlPacket serialization/deserialization', () {
      final packet = ControlPacket(
        dx: 100,
        dy: -50,
        buttons: 0x01, // Left button
        flags: 0,
      );

      final bytes = packet.toBytes();
      final restored = ControlPacket.fromBytes(bytes);

      expect(restored.dx, equals(packet.dx));
      expect(restored.dy, equals(packet.dy));
      expect(restored.buttons, equals(packet.buttons));
      expect(restored.flags, equals(packet.flags));
    });

    test('DiscoveryPacket handles long server names', () {
      final longName = 'A' * 70; // Much longer than 64 chars
      final packet = DiscoveryPacket(
        serverId: 12345,
        serverName: longName,
        controlPort: 8889,
      );

      final bytes = packet.toBytes();
      final restored = DiscoveryPacket.fromBytes(bytes);

      expect(
          restored.serverName.length, lessThanOrEqualTo(63)); // Null-terminated
      expect(restored.serverId, equals(packet.serverId));
      expect(restored.controlPort, equals(packet.controlPort));
    });
  });
}

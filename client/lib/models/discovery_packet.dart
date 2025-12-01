class DiscoveryPacket {
  final int serverId;
  final String serverName;
  final int controlPort;
  final String ipAddress;

  DiscoveryPacket({
    required this.serverId,
    required this.serverName,
    required this.controlPort,
    required this.ipAddress,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiscoveryPacket &&
        other.serverId == serverId &&
        other.ipAddress == ipAddress;
  }

  @override
  int get hashCode => Object.hash(serverId, ipAddress);

  @override
  String toString() {
    return 'DiscoveryPacket(serverId: $serverId, serverName: $serverName, controlPort: $controlPort, ipAddress: $ipAddress)';
  }
}

import 'dart:io';
import 'dart:async';
import 'services/udiscovery_service.dart';
import 'services/ucontrol_service.dart';
import 'services/mouse_service.dart';

class UDPServer {
  static const int DEFAULT_SERVER_ID = 12345;

  UDPDiscoveryService? _discoveryService;
  UDPControlService? _controlService;
  MouseService? _mouseService;
  bool _running = false;

  final int serverId;
  final String serverName;

  UDPServer({
    this.serverId = DEFAULT_SERVER_ID,
    String? serverName,
  }) : serverName = serverName ?? Platform.localHostname;

  Future<void> start() async {
    if (_running) return;

    try {
      _mouseService = createMouseService();

      _discoveryService = UDPDiscoveryService(
        serverId: serverId,
        serverName: serverName,
      );
      await _discoveryService!.start();

      _controlService = UDPControlService();
      await _controlService!.start(_mouseService!);

      _running = true;

      print('UDP Mouse Control Server started');
      print('Server: $serverName (ID: $serverId)');
      print('Discovery: ${UDPDiscoveryService.DISCOVERY_PORT}');
      print('Control: ${UDPControlService.CONTROL_PORT}');
    } catch (e) {
      print('Error starting server: $e');
      await stop();
      rethrow;
    }
  }

  Future<void> run() async {
    if (!_running) await start();

    while (_running) {
      await Future.delayed(Duration(milliseconds: 100));

      if (_discoveryService?.isRunning != true ||
          _controlService?.isRunning != true) {
        print('Service stopped unexpectedly');
        break;
      }
    }
  }

  Future<void> stop() async {
    _running = false;

    await _discoveryService?.stop();
    await _controlService?.stop();
    _mouseService?.dispose();

    _discoveryService = null;
    _controlService = null;
    _mouseService = null;

    print('UDP Mouse Control Server stopped');
  }

  bool get isRunning => _running;
  bool get clientConnected => _controlService?.clientConnected ?? false;
  int get currentClientId => _controlService?.currentClientId ?? 0;
}

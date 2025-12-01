import 'dart:io';
import 'dart:async';
import 'package:args/args.dart';
import '../lib/udpserver.dart';

void main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('server-id',
        abbr: 'i', defaultsTo: '12345', help: 'Server ID for discovery')
    ..addOption('server-name',
        abbr: 'n',
        help: 'Server name for discovery (defaults to device hostname)')
    ..addFlag('help',
        abbr: 'h', negatable: false, help: 'Show usage information');

  late ArgResults argResults;
  try {
    argResults = parser.parse(arguments);
  } catch (e) {
    print('Error parsing arguments: $e');
    print(parser.usage);
    exit(1);
  }

  if (argResults['help']) {
    print('UDP Mouse Control Server');
    print('');
    print('Usage: udp_mouse_server [options]');
    print('');
    print(parser.usage);
    return;
  }

  final serverId = int.tryParse(argResults['server-id'] as String) ?? 12345;
  final serverName = argResults['server-name'] as String?;

  print('Starting UDP Mouse Control Server...');
  print('Server ID: $serverId');
  print('Server Name: ${serverName ?? "auto-detected device name"}');

  UDPServer? server;

  // Handle graceful shutdown
  final shutdownCompleter = Completer<void>();

  void shutdown() {
    if (!shutdownCompleter.isCompleted) {
      print('\nShutting down server...');
      server?.stop().then((_) {
        shutdownCompleter.complete();
      });
    }
  }

  // Register signal handlers
  ProcessSignal.sigint.watch().listen((_) {
    shutdown();
  });

  // SIGTERM is not supported on Windows
  if (!Platform.isWindows) {
    ProcessSignal.sigterm.watch().listen((_) {
      shutdown();
    });
  }

  try {
    server = UDPServer(serverId: serverId, serverName: serverName);
    await server.run();
  } catch (e) {
    print('Error: $e');
    exit(1);
  } finally {
    await shutdownCompleter.future;
  }
}

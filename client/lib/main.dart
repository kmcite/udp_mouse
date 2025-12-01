// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/udp_discovery_service.dart';
import 'providers/app_state_provider.dart';
import 'widgets/server_list_widget.dart';
import 'widgets/touchpad_widget.dart';
import 'widgets/mouse_buttons_widget.dart';
import 'widgets/speed_control_widget.dart';
import 'widgets/theme_toggle_widget.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStateProvider(),
      child: const UDPMouseApp(),
    ),
  );
}

class UDPMouseApp extends StatelessWidget {
  const UDPMouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'UDP Mouse Control',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: provider.themeMode,
          home: const UDPMouseHomePage(),
        );
      },
    );
  }
}

class UDPMouseHomePage extends StatefulWidget {
  const UDPMouseHomePage({super.key});

  @override
  State<UDPMouseHomePage> createState() => _UDPMouseHomePageState();
}

class _UDPMouseHomePageState extends State<UDPMouseHomePage> {
  late UDPDiscoveryService _discoveryService;

  @override
  void initState() {
    super.initState();
    _discoveryService = UDPDiscoveryService(
      onServerDiscovered: (packet) {
        Provider.of<AppStateProvider>(
          context,
          listen: false,
        ).onServerDiscovered(packet);
      },
    );
    _startDiscovery();
  }

  Future<void> _startDiscovery() async {
    try {
      await _discoveryService.startListening();
      print('Discovery service started successfully');
    } catch (e) {
      print('Error starting discovery service: $e');
    }
  }

  @override
  void dispose() {
    _discoveryService.stopListening();
    Provider.of<AppStateProvider>(context, listen: false).dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Column(
              children: [
                // Speed control with padding for theme toggle
                Padding(
                  padding: const EdgeInsets.only(
                    right: 80,
                  ), // Leave space for theme toggle
                  child: const SpeedControlWidget(),
                ),

                // Server list
                Expanded(flex: 1, child: const ServerListWidget()),

                // Touchpad area
                Expanded(flex: 3, child: const TouchpadWidget()),

                // Mouse buttons
                const MouseButtonsWidget(),
              ],
            ),

            // Theme toggle button
            const Positioned(top: 16, right: 16, child: ThemeToggleWidget()),
          ],
        ),
      ),
    );
  }
}

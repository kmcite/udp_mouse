import 'package:flutter/material.dart';
import '../providers/app_state_provider.dart';
import 'package:provider/provider.dart';

class MouseButtonsWidget extends StatelessWidget {
  const MouseButtonsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildMouseButton(
                  context,
                  'Left Click',
                  Icons.mouse,
                  provider.leftMouseDown,
                  () => provider.toggleLeftMouse(true),
                  () => provider.toggleLeftMouse(false),
                  Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMouseButton(
                  context,
                  'Right Click',
                  Icons.mouse,
                  provider.rightMouseDown,
                  () => provider.toggleRightMouse(true),
                  () => provider.toggleRightMouse(false),
                  Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMouseButton(
    BuildContext context,
    String label,
    IconData icon,
    bool isPressed,
    VoidCallback onPressed,
    VoidCallback onReleased,
    Color color,
  ) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Listener(
          onPointerDown: (_) {
            if (provider.isConnected) onPressed();
          },
          onPointerUp: (_) {
            if (provider.isConnected) onReleased();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: provider.isConnected
                  ? (isPressed
                        ? color.withAlpha((0.8 * 255).round())
                        : color.withAlpha((0.1 * 255).round()))
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border.all(
                color: provider.isConnected
                    ? (isPressed ? color : color.withAlpha((0.3 * 255).round()))
                    : Theme.of(
                        context,
                      ).colorScheme.outline.withAlpha((0.2 * 255).round()),
                width: 2,
              ),
              boxShadow: [
                if (provider.isConnected && isPressed)
                  BoxShadow(
                    color: color.withAlpha((0.3 * 255).round()),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                else if (provider.isConnected)
                  BoxShadow(
                    color: Colors.black.withAlpha((0.08 * 255).round()),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: provider.isConnected
                    ? null
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please connect to a server first'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: EdgeInsets.all(isPressed ? 6 : 10),
                      decoration: BoxDecoration(
                        color: provider.isConnected
                            ? (isPressed
                                  ? color.withAlpha((0.2 * 255).round())
                                  : Colors.transparent)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        size: isPressed ? 22 : 26,
                        color: provider.isConnected
                            ? (isPressed
                                  ? color
                                  : color.withAlpha((0.8 * 255).round()))
                            : Theme.of(context).colorScheme.onSurface.withAlpha(
                                (0.5 * 255).round(),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: provider.isConnected
                            ? (isPressed
                                  ? color
                                  : Theme.of(context).colorScheme.onSurface)
                            : Theme.of(context).colorScheme.onSurface.withAlpha(
                                (0.6 * 255).round(),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

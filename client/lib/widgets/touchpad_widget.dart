import 'package:flutter/material.dart';
import '../providers/app_state_provider.dart';
import 'package:provider/provider.dart';

class TouchpadWidget extends StatefulWidget {
  const TouchpadWidget({super.key});

  @override
  State<TouchpadWidget> createState() => _TouchpadWidgetState();
}

class _TouchpadWidgetState extends State<TouchpadWidget> {
  Offset? _lastPanPosition;
  bool _isLongPress = false;
  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.surfaceContainerHighest,
                Theme.of(context).colorScheme.surfaceContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: provider.isConnected
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                  : Theme.of(context).colorScheme.outline.withOpacity(0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              // Single tap for left click
              onTap: () {
                if (provider.isConnected && !_isLongPress) {
                  provider.toggleLeftMouse(true);
                  Future.delayed(const Duration(milliseconds: 50), () {
                    provider.toggleLeftMouse(false);
                  });
                }
                _isLongPress = false;
              },
              // Long press start for tap-and-drag
              onLongPressStart: (details) {
                if (provider.isConnected) {
                  _isLongPress = true;
                  provider.startTapDrag(details.localPosition);
                }
              },
              // Long press move for tap-and-drag
              onLongPressMoveUpdate: (details) {
                if (provider.isConnected && provider.isTapDragging) {
                  provider.updateTapDrag(details.localPosition);
                }
              },
              // Long press end
              onLongPressEnd: (details) {
                if (provider.isConnected) {
                  provider.stopTapDrag();
                }
                _isLongPress = false;
              },
              // Regular pan gestures for drag movement
              onPanStart: (details) {
                if (provider.isConnected && !_isLongPress) {
                  provider.startDragging();
                  _lastPanPosition = details.localPosition;
                }
              },
              onPanUpdate: (details) {
                if (provider.isConnected &&
                    _lastPanPosition != null &&
                    !_isLongPress) {
                  provider.sendPanMovement(
                    _lastPanPosition!,
                    details.localPosition,
                  );
                  _lastPanPosition = details.localPosition;
                }
              },
              onPanEnd: (details) {
                if (!_isLongPress) {
                  provider.stopDragging();
                  _lastPanPosition = null;
                }
              },
              child: Container(
                width: double.infinity,
                height: double.infinity,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: provider.isConnected
                            ? (provider.isDragging || provider.isTapDragging
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.surface)
                            : Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          if (provider.isConnected)
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.2),
                              blurRadius:
                                  (provider.isDragging ||
                                      provider.isTapDragging)
                                  ? 16
                                  : 8,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: Icon(
                        provider.isConnected
                            ? (provider.isDragging || provider.isTapDragging
                                  ? Icons.pan_tool
                                  : Icons.touch_app)
                            : Icons.touch_app_outlined,
                        size: 48,
                        color: provider.isConnected
                            ? (provider.isDragging || provider.isTapDragging
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer
                                  : Theme.of(context).colorScheme.primary)
                            : Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      provider.isConnected
                          ? (provider.isDragging || provider.isTapDragging
                                ? 'Moving...'
                                : 'Touchpad Active')
                          : 'Select a server to begin',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: provider.isConnected
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.isConnected
                          ? 'Tap to click • Drag to move • Long press & drag'
                          : 'Discover servers above',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    if (provider.isConnected) ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildStatusIndicator(
                            context,
                            'Left',
                            provider.leftMouseDown,
                          ),
                          const SizedBox(width: 16),
                          _buildStatusIndicator(
                            context,
                            'Right',
                            provider.rightMouseDown,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusIndicator(
    BuildContext context,
    String button,
    bool pressed,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: pressed
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: pressed
              ? Theme.of(context).colorScheme.error.withOpacity(0.3)
              : Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Text(
        button,
        style: TextStyle(
          color: pressed
              ? Theme.of(context).colorScheme.onError
              : Theme.of(context).colorScheme.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

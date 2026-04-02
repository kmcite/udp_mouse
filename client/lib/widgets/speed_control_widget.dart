import 'package:flutter/material.dart';
import '../providers/app_state_provider.dart';
import 'package:provider/provider.dart';

class SpeedControlWidget extends StatelessWidget {
  const SpeedControlWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppStateProvider>();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.speed,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mouse Speed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${provider.speedPercentage}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decrease button
              SpeedButton(
                icon: Icons.remove,
                onPressed: provider.mouseSpeed > provider.minSpeed
                    ? () => provider.decrementSpeed()
                    : null,
              ),
              const SizedBox(width: 8),
              // Increase button
              SpeedButton(
                icon: Icons.add,
                onPressed: provider.mouseSpeed < provider.maxSpeed
                    ? () => provider.incrementSpeed()
                    : null,
              ),
              if (provider.isConnected) ...[
                const SizedBox(width: 8),
                // Reset connection button
                SpeedButton(
                  icon: Icons.refresh,
                  onPressed: () {
                    // Show confirmation dialog
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Reset Connection'),
                        content: const Text(
                          'Are you sure you want to reset the connection?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              // Disconnect and close dialog
                              provider.disconnect();
                              Navigator.pop(context);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.error,
                            ),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                  },
                  isWarning: true,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class SpeedButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isWarning;
  const SpeedButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: onPressed != null
                ? isWarning
                      ? Theme.of(context).colorScheme.errorContainer
                      : Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: onPressed != null
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                  : Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: onPressed != null
                ? isWarning
                      ? Theme.of(context).colorScheme.onErrorContainer
                      : Theme.of(context).colorScheme.onPrimaryContainer
                : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Reusable empty state view with icon, message, and reset filter action (DRY).
class EntityEmptyStateView extends StatelessWidget {
  final IconData icon;
  final String message;
  final bool showResetButton;
  final VoidCallback onReset;

  const EntityEmptyStateView({
    super.key,
    required this.icon,
    required this.message,
    required this.showResetButton,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          if (showResetButton)
            OutlinedButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reset Filters'),
            ),
        ],
      ),
    );
  }
}

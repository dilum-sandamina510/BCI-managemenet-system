import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Reusable header layout for Form and Detail dialogs (DRY).
class DialogHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accentColor;

  const DialogHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Reusable color swatch picker row for forms (DRY).
class ColorPickerRow extends StatelessWidget {
  final List<String> colorOptions;
  final String selectedColorHex;
  final ValueChanged<String> onSelectColor;

  const ColorPickerRow({
    super.key,
    required this.colorOptions,
    required this.selectedColorHex,
    required this.onSelectColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: colorOptions.map((hex) {
        final color = AppTheme.colorFromHex(hex);
        final isSelected = selectedColorHex == hex;
        return GestureDetector(
          onTap: () => onSelectColor(hex),
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: isDark ? Colors.white : Colors.black, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6)]
                  : null,
            ),
            child: isSelected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
          ),
        );
      }).toList(),
    );
  }
}

/// Reusable Cancel / Submit action buttons row for dialog forms (DRY).
class DialogActionButtons extends StatelessWidget {
  final String submitLabel;
  final Color submitColor;
  final VoidCallback onSubmit;

  const DialogActionButtons({
    super.key,
    required this.submitLabel,
    required this.submitColor,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: submitColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(submitLabel),
        ),
      ],
    );
  }
}

/// Helper function to show a standardized delete confirmation dialog (DRY).
Future<void> showConfirmDeleteDialog({
  required BuildContext context,
  required String title,
  required String content,
  required VoidCallback onConfirm,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentRose,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            onConfirm();
            Navigator.pop(ctx);
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

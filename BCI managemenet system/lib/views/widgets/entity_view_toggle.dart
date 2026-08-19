import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Reusable Grid/List mode toggle button container (DRY).
class EntityViewToggle extends StatelessWidget {
  final bool isGridView;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  const EntityViewToggle({
    super.key,
    required this.isGridView,
    required this.onChanged,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              Icons.grid_view_rounded,
              color: isGridView ? activeColor : Colors.grey,
            ),
            onPressed: () => onChanged(true),
            tooltip: 'Grid View',
          ),
          IconButton(
            icon: Icon(
              Icons.format_list_bulleted_rounded,
              color: !isGridView ? activeColor : Colors.grey,
            ),
            onPressed: () => onChanged(false),
            tooltip: 'List View',
          ),
        ],
      ),
    );
  }
}

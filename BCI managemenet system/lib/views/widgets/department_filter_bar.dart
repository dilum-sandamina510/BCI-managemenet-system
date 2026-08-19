import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Reusable horizontal department FilterChips bar (DRY).
class DepartmentFilterBar extends StatelessWidget {
  final List<String> departments;
  final String selectedDepartment;
  final Color activeColor;
  final Color activeLightColor;
  final ValueChanged<String> onSelected;

  const DepartmentFilterBar({
    super.key,
    required this.departments,
    required this.selectedDepartment,
    required this.onSelected,
    this.activeColor = AppColors.primary,
    this.activeLightColor = AppColors.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: departments.length,
        itemBuilder: (context, index) {
          final dept = departments[index];
          final isSelected = selectedDepartment == dept;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              selected: isSelected,
              label: Text(dept),
              selectedColor: activeColor.withValues(alpha: 0.25),
              checkmarkColor: activeLightColor,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? activeLightColor : null,
              ),
              onSelected: (selected) {
                onSelected(selected ? dept : 'All');
              },
            ),
          );
        },
      ),
    );
  }
}

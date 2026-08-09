import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import '../dialogs/student_form_dialog.dart';
import '../dialogs/student_detail_dialog.dart';

class StudentListView extends StatefulWidget {
  const StudentListView({super.key});

  @override
  State<StudentListView> createState() => _StudentListViewState();
}

class _StudentListViewState extends State<StudentListView> {
  bool _isGridView = true;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);
    final students = provider.filteredStudents;
    final departments = provider.availableDepartments;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Controls Bar: Search + Department Chips + View Switch
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) => provider.setSearchQuery(val),
                    decoration: InputDecoration(
                      hintText: 'Search by name, email, or student ID...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: provider.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () => provider.setSearchQuery(''),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.lightSurfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.grid_view_rounded,
                            color: _isGridView ? AppColors.primary : Colors.grey),
                        onPressed: () => setState(() => _isGridView = true),
                        tooltip: 'Grid View',
                      ),
                      IconButton(
                        icon: Icon(Icons.format_list_bulleted_rounded,
                            color: !_isGridView ? AppColors.primary : Colors.grey),
                        onPressed: () => setState(() => _isGridView = false),
                        tooltip: 'List View',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Department Filter Filter Chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: departments.length,
                itemBuilder: (context, index) {
                  final dept = departments[index];
                  final isSelected = provider.selectedDepartment == dept;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(dept),
                      selectedColor: AppColors.primary.withOpacity(0.25),
                      checkmarkColor: AppColors.primaryLight,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? AppColors.primaryLight : null,
                      ),
                      onSelected: (selected) {
                        provider.setDepartmentFilter(selected ? dept : 'All');
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Students Content
            Expanded(
              child: students.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search_rounded, size: 64, color: Colors.grey.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text(
                            provider.searchQuery.isNotEmpty || provider.selectedDepartment != 'All'
                                ? 'No student records match your filters.'
                                : 'No student records found.',
                            style: const TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 12),
                          if (provider.searchQuery.isNotEmpty || provider.selectedDepartment != 'All')
                            OutlinedButton.icon(
                              onPressed: () => provider.clearFilters(),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Reset Filters'),
                            ),
                        ],
                      ),
                    )
                  : _isGridView
                      ? LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount = constraints.maxWidth > 900
                                ? 3
                                : (constraints.maxWidth > 600 ? 2 : 1);
                            return GridView.builder(
                              itemCount: students.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 1.6,
                              ),
                              itemBuilder: (context, index) {
                                return _buildStudentCard(context, provider, students[index])
                                    .animate()
                                    .fadeIn(duration: 300.ms, delay: (index * 40).ms)
                                    .slideY(begin: 0.05, end: 0);
                              },
                            );
                          },
                        )
                      : ListView.builder(
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            return _buildStudentTile(context, provider, students[index])
                                .animate()
                                .fadeIn(duration: 300.ms, delay: (index * 30).ms);
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const StudentFormDialog(),
          );
        },
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('New Student'),
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, BciProvider provider, student) {
    final avatarColor = AppTheme.colorFromHex(student.avatarColorHex);
    final courseCount = provider.getEnrolmentCountForStudent(student.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => StudentDetailDialog(student: student),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: avatarColor,
                    radius: 22,
                    child: Text(
                      student.name[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          student.id,
                          style: const TextStyle(fontSize: 12, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'edit') {
                        showDialog(
                          context: context,
                          builder: (_) => StudentFormDialog(studentToEdit: student),
                        );
                      } else if (val == 'delete') {
                        provider.deleteStudent(student.id);
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 18), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.school_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      student.department,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: student.status == 'Active'
                          ? AppColors.accentEmerald.withOpacity(0.15)
                          : AppColors.accentAmber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      student.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: student.status == 'Active' ? AppColors.accentEmerald : AppColors.accentAmber,
                      ),
                    ),
                  ),
                  Text(
                    '$courseCount Courses Enrolled',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryLight),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentTile(BuildContext context, BciProvider provider, student) {
    final avatarColor = AppTheme.colorFromHex(student.avatarColorHex);
    final courseCount = provider.getEnrolmentCountForStudent(student.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => StudentDetailDialog(student: student),
          );
        },
        leading: CircleAvatar(
          backgroundColor: avatarColor,
          child: Text(
            student.name[0].toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${student.id} • ${student.department} • ${student.email}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$courseCount Courses',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => StudentFormDialog(studentToEdit: student),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.accentRose, size: 20),
              onPressed: () => provider.deleteStudent(student.id),
            ),
          ],
        ),
      ),
    );
  }
}

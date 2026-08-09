import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/student.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import 'student_form_dialog.dart';

class StudentDetailDialog extends StatefulWidget {
  final Student student;

  const StudentDetailDialog({super.key, required this.student});

  @override
  State<StudentDetailDialog> createState() => _StudentDetailDialogState();
}

class _StudentDetailDialogState extends State<StudentDetailDialog> {
  String? _selectedCourseToEnrol;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);
    // Refresh student in case it was updated
    final currentStudent = provider.students.firstWhere(
      (s) => s.id == widget.student.id,
      orElse: () => widget.student,
    );

    final assignedCourses = provider.getCoursesForStudent(currentStudent.id);
    final availableCourses = provider.courses.where((c) {
      return !provider.isStudentEnrolled(currentStudent.id, c.id);
    }).toList();

    final avatarColor = AppTheme.colorFromHex(currentStudent.avatarColorHex);
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 720),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Avatar, Name, Actions
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: avatarColor,
                  child: Text(
                    currentStudent.name.isNotEmpty ? currentStudent.name[0].toUpperCase() : 'S',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentStudent.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              currentStudent.id,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: currentStudent.status == 'Active'
                                  ? AppColors.accentEmerald.withValues(alpha: 0.15)
                                  : AppColors.accentAmber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              currentStudent.status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: currentStudent.status == 'Active' ? AppColors.accentEmerald : AppColors.accentAmber,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Edit Button
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit Student',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => StudentFormDialog(studentToEdit: currentStudent),
                    );
                  },
                ),
                // Delete Button
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.accentRose),
                  tooltip: 'Delete Student',
                  onPressed: () => _confirmDelete(context, provider, currentStudent),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Contact Info Row
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _infoTile(Icons.school_outlined, 'Department', currentStudent.department),
                _infoTile(Icons.email_outlined, 'Email', currentStudent.email),
                if (currentStudent.phone.isNotEmpty)
                  _infoTile(Icons.phone_outlined, 'Phone', currentStudent.phone),
                _infoTile(Icons.calendar_today_outlined, 'Enrolled Date', dateFormat.format(currentStudent.enrolledDate)),
              ],
            ),

            if (currentStudent.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 18, color: AppColors.primaryLight),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        currentStudent.notes,
                        style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Enrolled Courses (${assignedCourses.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Icon(Icons.book_rounded, size: 20, color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: 10),

            // Assigned Courses List
            Expanded(
              child: assignedCourses.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.layers_clear_outlined, size: 36, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No courses assigned yet.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: assignedCourses.length,
                      itemBuilder: (context, index) {
                        final course = assignedCourses[index];
                        final courseColor = AppTheme.colorFromHex(course.colorHex);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.lightSurfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: courseColor.withValues(alpha: 0.4)),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: courseColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                course.code,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: courseColor,
                                ),
                              ),
                            ),
                            title: Text(course.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${course.instructor} • ${course.schedule}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: AppColors.accentRose, size: 20),
                              tooltip: 'Unenrol from course',
                              onPressed: () {
                                provider.unenrollStudent(studentId: currentStudent.id, courseId: course.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Unenrolled ${currentStudent.name} from ${course.code}'),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),

            // Quick Enrol Section
            if (availableCourses.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCourseToEnrol,
                      hint: const Text('Select course to enrol...'),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: availableCourses.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.code}: ${c.title}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCourseToEnrol = val),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _selectedCourseToEnrol == null
                        ? null
                        : () async {
                            final success = await provider.enrolStudent(
                              studentId: currentStudent.id,
                              courseId: _selectedCourseToEnrol!,
                            );
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Successfully enrolled in course!')),
                              );
                              setState(() => _selectedCourseToEnrol = null);
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Could not enrol (Course may be full)')),
                              );
                            }
                          },
                    icon: const Icon(Icons.add_link_rounded, size: 18),
                    label: const Text('Enrol'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.primaryLight),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, BciProvider provider, Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student Record?'),
        content: Text('Are you sure you want to delete "${student.name}"? All course enrolments for this student will also be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRose, foregroundColor: Colors.white),
            onPressed: () {
              provider.deleteStudent(student.id);
              Navigator.pop(ctx); // Close alert
              Navigator.pop(context); // Close student detail modal
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

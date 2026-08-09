import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import 'course_form_dialog.dart';

class CourseDetailDialog extends StatefulWidget {
  final Course course;

  const CourseDetailDialog({super.key, required this.course});

  @override
  State<CourseDetailDialog> createState() => _CourseDetailDialogState();
}

class _CourseDetailDialogState extends State<CourseDetailDialog> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);

    // Refresh course in case updated
    final currentCourse = provider.courses.firstWhere(
      (c) => c.id == widget.course.id,
      orElse: () => widget.course,
    );

    final enrolledStudents = provider.getStudentsForCourse(currentCourse.id);
    final count = enrolledStudents.length;
    final capacity = currentCourse.maxCapacity;
    final progress = capacity > 0 ? (count / capacity).clamp(0.0, 1.0) : 0.0;
    final courseColor = AppTheme.colorFromHex(currentCourse.colorHex);

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 720),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Code Badge, Title, Actions
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: courseColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: courseColor),
                  ),
                  child: Text(
                    currentCourse.code,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: courseColor),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentCourse.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${currentCourse.department} • ${currentCourse.credits} Credits',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                // Edit Button
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit Course',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => CourseFormDialog(courseToEdit: currentCourse),
                    );
                  },
                ),
                // Delete Button
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.accentRose),
                  tooltip: 'Delete Course',
                  onPressed: () => _confirmDelete(context, provider, currentCourse),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Capacity Progress Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.people_outline, size: 18, color: AppColors.primaryLight),
                    const SizedBox(width: 6),
                    Text(
                      'Enrolment Capacity: $count / $capacity students',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
                Text(
                  '${(progress * 100).toInt()}% Full',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: progress >= 1.0 ? AppColors.accentRose : AppColors.accentEmerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: courseColor.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress >= 1.0 ? AppColors.accentRose : courseColor,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Instructor & Schedule Tile
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.lightSurfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.badge_outlined, color: AppColors.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Instructor: ${currentCourse.instructor}', style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('Schedule: ${currentCourse.schedule}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (currentCourse.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                currentCourse.description,
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ],

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Enrolled Students (${enrolledStudents.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.person_add_outlined, size: 20, color: AppColors.primary),
                  tooltip: 'Go to Enrolment Hub',
                  onPressed: () {
                    Navigator.pop(context);
                    provider.setTab(3); // Navigate to enrolment tab
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Enrolled Students List
            Expanded(
              child: enrolledStudents.isEmpty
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
                          Icon(Icons.people_outline, size: 36, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No students enrolled in this course yet.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: enrolledStudents.length,
                      itemBuilder: (context, index) {
                        final student = enrolledStudents[index];
                        final avatarColor = AppTheme.colorFromHex(student.avatarColorHex);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.lightSurfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: avatarColor,
                              radius: 18,
                              child: Text(
                                student.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${student.id} • ${student.department}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: AppColors.accentRose, size: 20),
                              tooltip: 'Remove student from course',
                              onPressed: () {
                                provider.unenrollStudent(studentId: student.id, courseId: currentCourse.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Removed ${student.name} from ${currentCourse.code}'),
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
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, BciProvider provider, Course course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Course Record?'),
        content: Text('Are you sure you want to delete course "${course.code}: ${course.title}"? Enrolled students will be un-enrolled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRose, foregroundColor: Colors.white),
            onPressed: () {
              provider.deleteCourse(course.id);
              Navigator.pop(ctx); // Close alert
              Navigator.pop(context); // Close course detail modal
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

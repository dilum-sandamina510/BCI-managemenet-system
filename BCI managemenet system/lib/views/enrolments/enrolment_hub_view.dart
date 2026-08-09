import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/student.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';

class EnrolmentHubView extends StatefulWidget {
  const EnrolmentHubView({super.key});

  @override
  State<EnrolmentHubView> createState() => _EnrolmentHubViewState();
}

class _EnrolmentHubViewState extends State<EnrolmentHubView> {
  String? _selectedStudentId;
  String _courseSearch = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);
    final students = provider.students;
    final courses = provider.courses;

    // Set default selected student if none selected
    if (_selectedStudentId == null && students.isNotEmpty) {
      _selectedStudentId = students.first.id;
    }

    final selectedStudent = students.firstWhere(
      (s) => s.id == _selectedStudentId,
      orElse: () => students.isNotEmpty
          ? students.first
          : Student(id: '', name: 'No Student', email: '', phone: '', department: '', enrolledDate: DateTime.now()),
    );

    final assignedCourses = provider.getCoursesForStudent(selectedStudent.id);

    final filteredCourses = courses.where((c) {
      return c.title.toLowerCase().contains(_courseSearch.toLowerCase()) ||
          c.code.toLowerCase().contains(_courseSearch.toLowerCase()) ||
          c.department.toLowerCase().contains(_courseSearch.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 850;

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Side: Student Selection Panel
                  SizedBox(
                    width: 320,
                    child: _buildStudentSelectorPanel(context, provider, students),
                  ),
                  const SizedBox(width: 20),
                  // Right Side: Course Enrolment Matrix Panel
                  Expanded(
                    child: _buildCourseAssignmentPanel(context, provider, selectedStudent, assignedCourses, filteredCourses),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  // Top Student Picker Dropdown Card
                  _buildStudentPickerCard(context, provider, students, selectedStudent),
                  const SizedBox(height: 16),
                  // Course Assignment List
                  Expanded(
                    child: _buildCourseAssignmentPanel(context, provider, selectedStudent, assignedCourses, filteredCourses),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  // Wide layout left panel
  Widget _buildStudentSelectorPanel(BuildContext context, BciProvider provider, List<Student> students) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Select Student', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: students.isEmpty
                  ? const Center(child: Text('No students found.'))
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];
                        final isSelected = student.id == _selectedStudentId;
                        final avatarColor = AppTheme.colorFromHex(student.avatarColorHex);
                        final courseCount = provider.getEnrolmentCountForStudent(student.id);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.18)
                                : Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.darkSurfaceVariant
                                    : AppColors.lightSurfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
                          ),
                          child: ListTile(
                            onTap: () => setState(() => _selectedStudentId = student.id),
                            leading: CircleAvatar(
                              backgroundColor: avatarColor,
                              radius: 18,
                              child: Text(
                                student.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              student.name,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text('${student.id} • ${student.department}', style: const TextStyle(fontSize: 11)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$courseCount',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : null,
                                ),
                              ),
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

  // Narrow layout top student selector
  Widget _buildStudentPickerCard(BuildContext context, BciProvider provider, List<Student> students, Student selectedStudent) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Student for Enrolment', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: students.any((s) => s.id == _selectedStudentId) ? _selectedStudentId : null,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_rounded, color: AppColors.primary),
              ),
              items: students.map((s) {
                final count = provider.getEnrolmentCountForStudent(s.id);
                return DropdownMenuItem(
                  value: s.id,
                  child: Text('${s.name} (${s.id} - ${s.department}) • $count Enrolled'),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedStudentId = val);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Main Course Assignment Matrix Panel
  Widget _buildCourseAssignmentPanel(
    BuildContext context,
    BciProvider provider,
    Student selectedStudent,
    List<dynamic> assignedCourses,
    List<dynamic> filteredCourses,
  ) {
    final avatarColor = AppTheme.colorFromHex(selectedStudent.avatarColorHex);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected Student Overview Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary.withOpacity(0.2), AppColors.secondary.withOpacity(0.15)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: avatarColor,
                    radius: 24,
                    child: Text(
                      selectedStudent.name.isNotEmpty ? selectedStudent.name[0].toUpperCase() : 'S',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedStudent.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        Text(
                          '${selectedStudent.id} • ${selectedStudent.department} • ${selectedStudent.email}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.accentEmerald.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accentEmerald),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${assignedCourses.length}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentEmerald),
                        ),
                        const Text('Assigned Courses', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentEmerald)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar for Courses
            TextField(
              onChanged: (val) => setState(() => _courseSearch = val),
              decoration: InputDecoration(
                hintText: 'Search courses to assign or drop...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _courseSearch.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () => setState(() => _courseSearch = ''))
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Available Course Catalog', style: Theme.of(context).textTheme.titleMedium),
                Text('${filteredCourses.length} Courses', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),

            // Courses Enrolment Matrix List
            Expanded(
              child: filteredCourses.isEmpty
                  ? const Center(child: Text('No courses found.'))
                  : ListView.builder(
                      itemCount: filteredCourses.length,
                      itemBuilder: (context, index) {
                        final course = filteredCourses[index];
                        final isEnrolled = provider.isStudentEnrolled(selectedStudent.id, course.id);
                        final currentEnrolled = provider.getEnrolmentCountForCourse(course.id);
                        final maxCap = course.maxCapacity;
                        final courseColor = AppTheme.colorFromHex(course.colorHex);
                        final isFull = currentEnrolled >= maxCap && !isEnrolled;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: isEnrolled
                                ? AppColors.accentEmerald.withOpacity(0.08)
                                : Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.darkSurfaceVariant
                                    : AppColors.lightSurfaceVariant,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isEnrolled ? AppColors.accentEmerald : Colors.grey.withOpacity(0.2),
                              width: isEnrolled ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: courseColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                course.code,
                                style: TextStyle(fontWeight: FontWeight.bold, color: courseColor, fontSize: 13),
                              ),
                            ),
                            title: Text(
                              course.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text('${course.instructor} • ${course.schedule}'),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.people_outline, size: 14, color: isFull ? AppColors.accentRose : Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$currentEnrolled / $maxCap Students',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isFull ? AppColors.accentRose : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${course.credits} Credits',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: courseColor),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: isEnrolled
                                ? ElevatedButton.icon(
                                    onPressed: () async {
                                      await provider.unenrollStudent(
                                        studentId: selectedStudent.id,
                                        courseId: course.id,
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Unenrolled ${selectedStudent.name} from ${course.code}'),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                                    label: const Text('Enrolled'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accentEmerald,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    ),
                                  )
                                : OutlinedButton.icon(
                                    onPressed: isFull
                                        ? null
                                        : () async {
                                            final success = await provider.enrolStudent(
                                              studentId: selectedStudent.id,
                                              courseId: course.id,
                                            );
                                            if (success && context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Enrolled ${selectedStudent.name} in ${course.code}!'),
                                                  backgroundColor: AppColors.accentEmerald,
                                                  duration: const Duration(seconds: 2),
                                                ),
                                              );
                                            } else if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Failed to enrol: Course is at full capacity!'),
                                                  backgroundColor: AppColors.accentRose,
                                                ),
                                              );
                                            }
                                          },
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: Text(isFull ? 'Full' : 'Enrol'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      side: BorderSide(color: isFull ? Colors.grey : AppColors.primary),
                                    ),
                                  ),
                          ),
                        ).animate().fadeIn(duration: 250.ms, delay: (index * 25).ms);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import '../dialogs/student_form_dialog.dart';
import '../dialogs/course_form_dialog.dart';
import '../dialogs/student_detail_dialog.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);
    final totalStudents = provider.students.length;
    final activeStudents = provider.totalActiveStudents;
    final totalCourses = provider.courses.length;
    final totalEnrolments = provider.totalEnrolmentsCount;
    final avgCourses = totalStudents > 0 ? (totalEnrolments / totalStudents).toStringAsFixed(1) : '0.0';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner / Welcome
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF0B172A), const Color(0xFF0F2C59), const Color(0xFF1E3A8A)]
                    : [AppColors.primary, const Color(0xFF1E3A8A), const Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.stars_rounded, color: Colors.amber, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'BCI Institute Portal',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Student & Course Management System',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Easily manage student enrolments, course schedules, and academic progress with real-time analytics.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Icon(
                  Icons.account_balance_rounded,
                  size: 72,
                  color: Colors.white.withOpacity(0.2),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: 24),

          // Quick Action Cards Header
          Text(
            'Quick System Actions',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _quickActionButton(
                  context,
                  icon: Icons.person_add_rounded,
                  label: 'Add Student',
                  color: AppColors.primary,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const StudentFormDialog(),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _quickActionButton(
                  context,
                  icon: Icons.note_add_rounded,
                  label: 'Add Course',
                  color: AppColors.secondary,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const CourseFormDialog(),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _quickActionButton(
                  context,
                  icon: Icons.how_to_reg_rounded,
                  label: 'Enrolment Hub',
                  color: AppColors.accentEmerald,
                  onTap: () => provider.setTab(3),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 150.ms, duration: 400.ms),

          const SizedBox(height: 24),

          // KPI Cards Grid
          Text(
            'System Statistics',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 700 ? 4 : 2;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: constraints.maxWidth > 700 ? 1.6 : 1.4,
                children: [
                  _statCard(
                    context,
                    title: 'Total Students',
                    value: '$totalStudents',
                    subtitle: '$activeStudents Active Enrolled',
                    icon: Icons.people_alt_rounded,
                    color: AppColors.primary,
                  ),
                  _statCard(
                    context,
                    title: 'Active Courses',
                    value: '$totalCourses',
                    subtitle: 'Across ${provider.availableDepartments.length - 1} Depts',
                    icon: Icons.menu_book_rounded,
                    color: AppColors.secondary,
                  ),
                  _statCard(
                    context,
                    title: 'Total Enrolments',
                    value: '$totalEnrolments',
                    subtitle: 'Course Assignments',
                    icon: Icons.assignment_turned_in_rounded,
                    color: AppColors.accentEmerald,
                  ),
                  _statCard(
                    context,
                    title: 'Avg Load / Student',
                    value: avgCourses,
                    subtitle: 'Courses per Student',
                    icon: Icons.analytics_rounded,
                    color: AppColors.accentAmber,
                  ),
                ],
              );
            },
          ).animate().fadeIn(delay: 250.ms, duration: 400.ms),

          const SizedBox(height: 28),

          // Course Capacities & Recent Students Split Section
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 800) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _courseCapacityCard(context, provider)),
                    const SizedBox(width: 20),
                    Expanded(child: _recentStudentsCard(context, provider)),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _courseCapacityCard(context, provider),
                    const SizedBox(height: 20),
                    _recentStudentsCard(context, provider),
                  ],
                );
              }
            },
          ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _quickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _courseCapacityCard(BuildContext context, BciProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Course Capacity Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => provider.setTab(2),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (provider.courses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Center(child: Text('No courses added yet.')),
              )
            else
              ...provider.courses.take(4).map((course) {
                final count = provider.getEnrolmentCountForCourse(course.id);
                final cap = course.maxCapacity;
                final ratio = cap > 0 ? (count / cap).clamp(0.0, 1.0) : 0.0;
                final courseColor = AppTheme.colorFromHex(course.colorHex);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${course.code}: ${course.title}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          Text(
                            '$count / $cap',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: ratio >= 1.0 ? AppColors.accentRose : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          backgroundColor: courseColor.withOpacity(0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            ratio >= 1.0 ? AppColors.accentRose : courseColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _recentStudentsCard(BuildContext context, BciProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Student Records',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => provider.setTab(1),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (provider.students.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Center(child: Text('No students added yet.')),
              )
            else
              ...provider.students.take(4).map((student) {
                final avatarColor = AppTheme.colorFromHex(student.avatarColorHex);
                final coursesCount = provider.getEnrolmentCountForStudent(student.id);

                return ListTile(
                  contentPadding: EdgeInsets.zero,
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
                  title: Text(
                    student.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text('${student.id} • ${student.department}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$coursesCount Courses',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

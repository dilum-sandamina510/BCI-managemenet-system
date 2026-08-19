import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import '../dialogs/course_form_dialog.dart';
import '../dialogs/course_detail_dialog.dart';
import '../widgets/entity_search_bar.dart';
import '../widgets/department_filter_bar.dart';
import '../widgets/entity_view_toggle.dart';
import '../widgets/entity_empty_state_view.dart';

class CourseListView extends StatefulWidget {
  const CourseListView({super.key});

  @override
  State<CourseListView> createState() => _CourseListViewState();
}

class _CourseListViewState extends State<CourseListView> {
  bool _isGridView = true;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);
    final courses = provider.filteredCourses;
    final departments = provider.availableDepartments;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Controls Bar: Search & View Toggle (DRY Widgets)
            Row(
              children: [
                Expanded(
                  child: EntitySearchBar(
                    query: provider.searchQuery,
                    hintText: 'Search by course code, title, or instructor...',
                    onChanged: (val) => provider.setSearchQuery(val),
                    onClear: () => provider.setSearchQuery(''),
                  ),
                ),
                const SizedBox(width: 12),
                EntityViewToggle(
                  isGridView: _isGridView,
                  onChanged: (val) => setState(() => _isGridView = val),
                  activeColor: AppColors.secondary,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Department Filter Chips Bar (DRY Widget)
            DepartmentFilterBar(
              departments: departments,
              selectedDepartment: provider.selectedDepartment,
              activeColor: AppColors.secondary,
              activeLightColor: AppColors.secondary,
              onSelected: (dept) => provider.setDepartmentFilter(dept),
            ),
            const SizedBox(height: 16),

            // Course Content Grid / List
            Expanded(
              child: courses.isEmpty
                  ? EntityEmptyStateView(
                      icon: Icons.menu_book_rounded,
                      message: provider.searchQuery.isNotEmpty || provider.selectedDepartment != 'All'
                          ? 'No courses match your active search filters.'
                          : 'No courses found.',
                      showResetButton: provider.searchQuery.isNotEmpty || provider.selectedDepartment != 'All',
                      onReset: () => provider.clearFilters(),
                    )
                  : _isGridView
                      ? LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount = constraints.maxWidth > 900
                                ? 3
                                : (constraints.maxWidth > 600 ? 2 : 1);
                            return GridView.builder(
                              itemCount: courses.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 1.45,
                              ),
                              itemBuilder: (context, index) {
                                return _buildCourseCard(context, provider, courses[index])
                                    .animate()
                                    .fadeIn(duration: 300.ms, delay: (index * 40).ms)
                                    .slideY(begin: 0.05, end: 0);
                              },
                            );
                          },
                        )
                      : ListView.builder(
                          itemCount: courses.length,
                          itemBuilder: (context, index) {
                            return _buildCourseTile(context, provider, courses[index])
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
            builder: (_) => const CourseFormDialog(),
          );
        },
        backgroundColor: AppColors.secondary,
        icon: const Icon(Icons.note_add_rounded),
        label: const Text('New Course'),
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, BciProvider provider, course) {
    final courseColor = AppTheme.colorFromHex(course.colorHex);
    final count = provider.getEnrolmentCountForCourse(course.id);
    final cap = course.maxCapacity;
    final ratio = cap > 0 ? (count / cap).clamp(0.0, 1.0) : 0.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => CourseDetailDialog(course: course),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: courseColor, width: 4)),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: courseColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      course.code,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: courseColor),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'edit') {
                        showDialog(
                          context: context,
                          builder: (_) => CourseFormDialog(courseToEdit: course),
                        );
                      } else if (val == 'delete') {
                        provider.deleteCourse(course.id);
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 18), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                course.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Instructor: ${course.instructor}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Capacity Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Enrolled: $count / $cap',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${course.credits} Credits',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: courseColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: courseColor.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ratio >= 1.0 ? AppColors.accentRose : courseColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseTile(BuildContext context, BciProvider provider, course) {
    final courseColor = AppTheme.colorFromHex(course.colorHex);
    final count = provider.getEnrolmentCountForCourse(course.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => CourseDetailDialog(course: course),
          );
        },
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: courseColor.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            course.code,
            style: TextStyle(fontWeight: FontWeight.bold, color: courseColor),
          ),
        ),
        title: Text(course.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${course.instructor} • ${course.department} • ${course.schedule}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: courseColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count / ${course.maxCapacity} Enrolled',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: courseColor),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => CourseFormDialog(courseToEdit: course),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.accentRose, size: 20),
              onPressed: () => provider.deleteCourse(course.id),
            ),
          ],
        ),
      ),
    );
  }
}

import '../core/interfaces/filter_strategy.dart';
import '../models/course.dart';

class CourseSearchFilterStrategy implements ISearchFilterStrategy<Course> {
  @override
  List<Course> filter(List<Course> items, String query, String departmentFilter) {
    final cleanQuery = query.toLowerCase().trim();
    return items.where((course) {
      final matchesQuery = cleanQuery.isEmpty ||
          course.title.toLowerCase().contains(cleanQuery) ||
          course.code.toLowerCase().contains(cleanQuery) ||
          course.instructor.toLowerCase().contains(cleanQuery) ||
          course.schedule.toLowerCase().contains(cleanQuery);
      final matchesDept = departmentFilter == 'All' || course.department == departmentFilter;
      return matchesQuery && matchesDept;
    }).toList();
  }
}

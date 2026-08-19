import '../models/course.dart';
import 'base_search_filter_strategy.dart';

class CourseSearchFilterStrategy extends BaseSearchFilterStrategy<Course> {
  @override
  String getDepartment(Course item) => item.department;

  @override
  bool matchesQuery(Course item, String cleanQuery) {
    return item.title.toLowerCase().contains(cleanQuery) ||
        item.code.toLowerCase().contains(cleanQuery) ||
        item.instructor.toLowerCase().contains(cleanQuery) ||
        item.schedule.toLowerCase().contains(cleanQuery);
  }
}

import '../models/student.dart';
import 'base_search_filter_strategy.dart';

class StudentSearchFilterStrategy extends BaseSearchFilterStrategy<Student> {
  @override
  String getDepartment(Student item) => item.department;

  @override
  bool matchesQuery(Student item, String cleanQuery) {
    return item.name.toLowerCase().contains(cleanQuery) ||
        item.email.toLowerCase().contains(cleanQuery) ||
        item.id.toLowerCase().contains(cleanQuery) ||
        item.status.toLowerCase().contains(cleanQuery);
  }
}

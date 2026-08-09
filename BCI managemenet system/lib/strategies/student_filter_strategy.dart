import '../core/interfaces/filter_strategy.dart';
import '../models/student.dart';

class StudentSearchFilterStrategy implements ISearchFilterStrategy<Student> {
  @override
  List<Student> filter(List<Student> items, String query, String departmentFilter) {
    final cleanQuery = query.toLowerCase().trim();
    return items.where((student) {
      final matchesQuery = cleanQuery.isEmpty ||
          student.name.toLowerCase().contains(cleanQuery) ||
          student.email.toLowerCase().contains(cleanQuery) ||
          student.id.toLowerCase().contains(cleanQuery) ||
          student.status.toLowerCase().contains(cleanQuery);
      final matchesDept = departmentFilter == 'All' || student.department == departmentFilter;
      return matchesQuery && matchesDept;
    }).toList();
  }
}

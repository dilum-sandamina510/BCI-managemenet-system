import '../core/interfaces/filter_strategy.dart';

/// Generic abstract strategy for searching and filtering domain entities (DRY).
abstract class BaseSearchFilterStrategy<T> implements ISearchFilterStrategy<T> {
  /// Extracts the department field for filtering.
  String getDepartment(T item);

  /// Evaluates whether an item matches the clean, lowercased query string.
  bool matchesQuery(T item, String cleanQuery);

  @override
  List<T> filter(List<T> items, String query, String departmentFilter) {
    final cleanQuery = query.toLowerCase().trim();
    return items.where((item) {
      final matchesDept = departmentFilter == 'All' || getDepartment(item) == departmentFilter;
      final matchesQ = cleanQuery.isEmpty || matchesQuery(item, cleanQuery);
      return matchesDept && matchesQ;
    }).toList();
  }
}

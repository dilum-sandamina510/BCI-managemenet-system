abstract class ISearchFilterStrategy<T> {
  List<T> filter(List<T> items, String query, String departmentFilter);
}

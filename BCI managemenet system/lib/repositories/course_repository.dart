import '../core/interfaces/repositories.dart';
import '../models/course.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';
import 'base_repository.dart';

class SharedPrefsCourseRepository extends BaseSharedPrefsRepository<Course> implements ICourseRepository {
  SharedPrefsCourseRepository({
    required super.storage,
    required super.seedDataProvider,
  }) : super(storageKey: 'bci_courses_data');

  @override
  Course fromJson(String jsonStr) => Course.fromJson(jsonStr);

  @override
  String toJson(Course item) => item.toJson();

  @override
  String getId(Course item) => item.id;

  @override
  List<Course> getInitialItems(ISeedDataProvider seedDataProvider) => seedDataProvider.getInitialCourses();

  @override
  Future<List<Course>> getAllCourses() => getAll();

  @override
  Future<Course?> getCourseById(String id) => getById(id);

  @override
  Future<void> addCourse(Course course) => add(course);

  @override
  Future<void> updateCourse(Course course) => update(course);

  @override
  Future<void> deleteCourse(String id) => delete(id);
}

class InMemoryCourseRepository extends BaseInMemoryRepository<Course> implements ICourseRepository {
  InMemoryCourseRepository([super.initial]);

  @override
  String getId(Course item) => item.id;

  @override
  Future<List<Course>> getAllCourses() => getAll();

  @override
  Future<Course?> getCourseById(String id) => getById(id);

  @override
  Future<void> addCourse(Course course) => add(course);

  @override
  Future<void> updateCourse(Course course) => update(course);

  @override
  Future<void> deleteCourse(String id) => delete(id);
}

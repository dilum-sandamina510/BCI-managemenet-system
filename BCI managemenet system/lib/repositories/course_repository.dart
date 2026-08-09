import '../core/interfaces/repositories.dart';
import '../models/course.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';

class SharedPrefsCourseRepository implements ICourseRepository {
  static const String _storageKey = 'bci_courses_data';
  final IKeyValueStorage storage;
  final ISeedDataProvider seedDataProvider;

  List<Course>? _cachedCourses;

  SharedPrefsCourseRepository({
    required this.storage,
    required this.seedDataProvider,
  });

  @override
  Future<List<Course>> getAllCourses() async {
    if (_cachedCourses != null) return _cachedCourses!;

    final rawList = await storage.getStringList(_storageKey);
    if (rawList == null || rawList.isEmpty) {
      final initial = seedDataProvider.getInitialCourses();
      await _saveToStorage(initial);
      _cachedCourses = List.from(initial);
      return _cachedCourses!;
    }

    try {
      _cachedCourses = rawList.map((item) => Course.fromJson(item)).toList();
      return _cachedCourses!;
    } catch (_) {
      final initial = seedDataProvider.getInitialCourses();
      await _saveToStorage(initial);
      _cachedCourses = List.from(initial);
      return _cachedCourses!;
    }
  }

  @override
  Future<Course?> getCourseById(String id) async {
    final courses = await getAllCourses();
    try {
      return courses.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addCourse(Course course) async {
    final courses = await getAllCourses();
    courses.insert(0, course);
    await _saveToStorage(courses);
  }

  @override
  Future<void> updateCourse(Course course) async {
    final courses = await getAllCourses();
    final index = courses.indexWhere((c) => c.id == course.id);
    if (index != -1) {
      courses[index] = course;
      await _saveToStorage(courses);
    }
  }

  @override
  Future<void> deleteCourse(String id) async {
    final courses = await getAllCourses();
    courses.removeWhere((c) => c.id == id);
    await _saveToStorage(courses);
  }

  Future<void> _saveToStorage(List<Course> courses) async {
    _cachedCourses = List.from(courses);
    final rawList = courses.map((c) => c.toJson()).toList();
    await storage.setStringList(_storageKey, rawList);
  }
}

class InMemoryCourseRepository implements ICourseRepository {
  final List<Course> _courses = [];

  InMemoryCourseRepository([List<Course>? initial]) {
    if (initial != null) _courses.addAll(initial);
  }

  @override
  Future<List<Course>> getAllCourses() async => List.unmodifiable(_courses);

  @override
  Future<Course?> getCourseById(String id) async {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addCourse(Course course) async {
    _courses.insert(0, course);
  }

  @override
  Future<void> updateCourse(Course course) async {
    final index = _courses.indexWhere((c) => c.id == course.id);
    if (index != -1) {
      _courses[index] = course;
    }
  }

  @override
  Future<void> deleteCourse(String id) async {
    _courses.removeWhere((c) => c.id == id);
  }
}

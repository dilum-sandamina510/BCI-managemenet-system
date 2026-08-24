import '../core/interfaces/repositories.dart';
import '../core/interfaces/validators.dart';
import '../core/interfaces/filter_strategy.dart';
import '../models/course.dart';

/// Controller handling business logic and coordination for the Course module in MVC.
class CourseController {
  final ICourseRepository courseRepository;
  final IEnrolmentRepository enrolmentRepository;
  final ICourseValidator courseValidator;
  final ISearchFilterStrategy<Course> courseFilterStrategy;

  CourseController({
    required this.courseRepository,
    required this.enrolmentRepository,
    required this.courseValidator,
    required this.courseFilterStrategy,
  });

  /// Fetches all course domain models from repository.
  Future<List<Course>> loadCourses() async {
    return await courseRepository.getAllCourses();
  }

  /// Filters courses according to search query and department filter.
  List<Course> filterCourses(List<Course> courses, String query, String department) {
    return courseFilterStrategy.filter(courses, query, department);
  }

  /// Validates course attributes.
  String? validateCourse(Course course) => courseValidator.validateCourse(course);
  String? validateTitle(String? title) => courseValidator.validateTitle(title);
  String? validateCode(String? code) => courseValidator.validateCode(code);
  String? validateCredits(String? credits) => courseValidator.validateCredits(credits);
  String? validateInstructor(String? instructor) => courseValidator.validateInstructor(instructor);

  /// Validates and adds a new course via the repository.
  Future<Course> addCourse(Course course) async {
    final error = courseValidator.validateCourse(course);
    if (error != null) {
      throw ArgumentError(error);
    }
    await courseRepository.addCourse(course);
    return course;
  }

  /// Validates and updates an existing course via the repository.
  Future<Course> updateCourse(Course course) async {
    final error = courseValidator.validateCourse(course);
    if (error != null) {
      throw ArgumentError(error);
    }
    await courseRepository.updateCourse(course);
    return course;
  }

  /// Deletes course and cascades enrolment deletions via enrolment repository.
  Future<void> deleteCourse(String courseId) async {
    await courseRepository.deleteCourse(courseId);
    await enrolmentRepository.deleteEnrolmentsByCourseId(courseId);
  }
}

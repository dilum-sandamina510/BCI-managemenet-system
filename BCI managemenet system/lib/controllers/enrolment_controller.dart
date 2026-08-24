import '../core/interfaces/repositories.dart';
import '../models/course.dart';
import '../models/enrolment.dart';
import '../models/student.dart';
import '../services/enrolment_service.dart';

/// Controller handling business logic and coordination for Enrolment operations in MVC.
class EnrolmentController {
  final IEnrolmentRepository enrolmentRepository;
  final EnrolmentService enrolmentService;

  EnrolmentController({
    required this.enrolmentRepository,
    required this.enrolmentService,
  });

  /// Fetches all enrolment domain models from repository.
  Future<List<Enrolment>> loadEnrolments() async {
    return await enrolmentRepository.getAllEnrolments();
  }

  /// Checks if a student is actively enrolled in a course.
  bool isStudentEnrolled(List<Enrolment> enrolments, String studentId, String courseId) {
    return enrolments.any(
      (e) => e.studentId == studentId && e.courseId == courseId && e.status == 'Active',
    );
  }

  /// Returns courses that a student is actively enrolled in.
  List<Course> getCoursesForStudent(List<Enrolment> enrolments, List<Course> allCourses, String studentId) {
    final activeEnrolments = enrolments.where((e) => e.studentId == studentId && e.status == 'Active');
    final courseIds = activeEnrolments.map((e) => e.courseId).toSet();
    return allCourses.where((c) => courseIds.contains(c.id)).toList();
  }

  /// Returns active students enrolled in a course.
  List<Student> getStudentsForCourse(List<Enrolment> enrolments, List<Student> allStudents, String courseId) {
    final activeEnrolments = enrolments.where((e) => e.courseId == courseId && e.status == 'Active');
    final studentIds = activeEnrolments.map((e) => e.studentId).toSet();
    return allStudents.where((s) => studentIds.contains(s.id)).toList();
  }

  /// Calculates total active enrolments for a course.
  int getEnrolmentCountForCourse(List<Enrolment> enrolments, String courseId) {
    return enrolments.where((e) => e.courseId == courseId && e.status == 'Active').length;
  }

  /// Calculates total active enrolments for a student.
  int getEnrolmentCountForStudent(List<Enrolment> enrolments, String studentId) {
    return enrolments.where((e) => e.studentId == studentId && e.status == 'Active').length;
  }

  /// Enrols a student into a course using the enrolment service.
  Future<bool> enrolStudent({required String studentId, required String courseId}) async {
    return await enrolmentService.enrolStudent(studentId: studentId, courseId: courseId);
  }

  /// Unenrolls a student from a course using the enrolment service.
  Future<void> unenrollStudent({required String studentId, required String courseId}) async {
    await enrolmentService.unenrollStudent(studentId: studentId, courseId: courseId);
  }

  /// Toggles enrolment state for a student in a course.
  Future<void> toggleEnrolment({required String studentId, required String courseId}) async {
    await enrolmentService.toggleEnrolment(studentId: studentId, courseId: courseId);
  }
}

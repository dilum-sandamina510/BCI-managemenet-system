import '../models/enrolment.dart';
import '../models/student.dart';
import '../models/course.dart';
import '../core/interfaces/repositories.dart';

class EnrolmentService {
  final IEnrolmentRepository enrolmentRepository;
  final ICourseRepository courseRepository;
  final IStudentRepository studentRepository;

  EnrolmentService({
    required this.enrolmentRepository,
    required this.courseRepository,
    required this.studentRepository,
  });

  Future<bool> isStudentEnrolled(String studentId, String courseId) async {
    final enrolments = await enrolmentRepository.getAllEnrolments();
    return enrolments.any(
      (e) => e.studentId == studentId && e.courseId == courseId && e.status == 'Active',
    );
  }

  Future<int> getEnrolmentCountForCourse(String courseId) async {
    final enrolments = await enrolmentRepository.getAllEnrolments();
    return enrolments.where((e) => e.courseId == courseId && e.status == 'Active').length;
  }

  Future<int> getEnrolmentCountForStudent(String studentId) async {
    final enrolments = await enrolmentRepository.getAllEnrolments();
    return enrolments.where((e) => e.studentId == studentId && e.status == 'Active').length;
  }

  Future<List<Course>> getCoursesForStudent(String studentId) async {
    final enrolments = await enrolmentRepository.getAllEnrolments();
    final activeEnrolments = enrolments.where((e) => e.studentId == studentId && e.status == 'Active');
    final courseIds = activeEnrolments.map((e) => e.courseId).toSet();
    final allCourses = await courseRepository.getAllCourses();
    return allCourses.where((c) => courseIds.contains(c.id)).toList();
  }

  Future<List<Student>> getStudentsForCourse(String courseId) async {
    final enrolments = await enrolmentRepository.getAllEnrolments();
    final activeEnrolments = enrolments.where((e) => e.courseId == courseId && e.status == 'Active');
    final studentIds = activeEnrolments.map((e) => e.studentId).toSet();
    final allStudents = await studentRepository.getAllStudents();
    return allStudents.where((s) => studentIds.contains(s.id)).toList();
  }

  Future<bool> enrolStudent({required String studentId, required String courseId}) async {
    if (await isStudentEnrolled(studentId, courseId)) {
      return false; // Already enrolled
    }

    final course = await courseRepository.getCourseById(courseId);
    if (course != null) {
      final currentEnrolled = await getEnrolmentCountForCourse(courseId);
      if (currentEnrolled >= course.maxCapacity) {
        return false; // Course capacity full
      }
    }

    final newEnrolment = Enrolment(
      id: 'ENR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      studentId: studentId,
      courseId: courseId,
      enrolledDate: DateTime.now(),
      status: 'Active',
    );

    await enrolmentRepository.addEnrolment(newEnrolment);
    return true;
  }

  Future<void> unenrollStudent({required String studentId, required String courseId}) async {
    final enrolments = await enrolmentRepository.getAllEnrolments();
    final matching = enrolments.where((e) => e.studentId == studentId && e.courseId == courseId).toList();
    for (var e in matching) {
      await enrolmentRepository.deleteEnrolment(e.id);
    }
  }

  Future<bool> toggleEnrolment({required String studentId, required String courseId}) async {
    if (await isStudentEnrolled(studentId, courseId)) {
      await unenrollStudent(studentId: studentId, courseId: courseId);
      return false;
    } else {
      return await enrolStudent(studentId: studentId, courseId: courseId);
    }
  }
}

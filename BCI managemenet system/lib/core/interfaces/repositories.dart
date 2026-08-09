import '../../models/student.dart';
import '../../models/course.dart';
import '../../models/enrolment.dart';

abstract class IStudentRepository {
  Future<List<Student>> getAllStudents();
  Future<Student?> getStudentById(String id);
  Future<void> addStudent(Student student);
  Future<void> updateStudent(Student student);
  Future<void> deleteStudent(String id);
}

abstract class ICourseRepository {
  Future<List<Course>> getAllCourses();
  Future<Course?> getCourseById(String id);
  Future<void> addCourse(Course course);
  Future<void> updateCourse(Course course);
  Future<void> deleteCourse(String id);
}

abstract class IEnrolmentRepository {
  Future<List<Enrolment>> getAllEnrolments();
  Future<void> addEnrolment(Enrolment enrolment);
  Future<void> deleteEnrolment(String id);
  Future<void> deleteEnrolmentsByStudentId(String studentId);
  Future<void> deleteEnrolmentsByCourseId(String courseId);
}

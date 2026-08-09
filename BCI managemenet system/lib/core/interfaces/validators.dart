import '../../models/student.dart';
import '../../models/course.dart';

abstract class IStudentValidator {
  String? validateId(String? value);
  String? validateName(String? value);
  String? validateEmail(String? value);
  String? validatePhone(String? value);
  String? validateDepartment(String? value);
  String? validateStudent(Student student);
}

abstract class ICourseValidator {
  String? validateCode(String? value);
  String? validateTitle(String? value);
  String? validateInstructor(String? value);
  String? validateCredits(String? value);
  String? validateCapacity(String? value);
  String? validateCourse(Course course);
}

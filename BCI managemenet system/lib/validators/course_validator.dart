import '../core/interfaces/validators.dart';
import '../core/utils/validation_utils.dart';
import '../models/course.dart';

class CourseValidator implements ICourseValidator {
  @override
  String? validateCode(String? value) => ValidationUtils.validateRequired(value, 'Course code', 3);

  @override
  String? validateTitle(String? value) => ValidationUtils.validateRequired(value, 'Course title', 3);

  @override
  String? validateInstructor(String? value) => ValidationUtils.validateRequired(value, 'Instructor name');

  @override
  String? validateCredits(String? value) => ValidationUtils.validateNumericRange(value, 'Credits', 1, 10);

  @override
  String? validateCapacity(String? value) => ValidationUtils.validateNumericRange(value, 'Capacity', 1, 500);

  @override
  String? validateCourse(Course course) {
    return validateCode(course.code) ??
        validateTitle(course.title) ??
        validateInstructor(course.instructor) ??
        validateCredits(course.credits.toString()) ??
        validateCapacity(course.maxCapacity.toString());
  }
}

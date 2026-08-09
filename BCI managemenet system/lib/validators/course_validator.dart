import '../core/interfaces/validators.dart';
import '../models/course.dart';

class CourseValidator implements ICourseValidator {
  @override
  String? validateCode(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) return 'Course code is required.';
    if (code.length < 3) return 'Course code must be at least 3 characters.';
    return null;
  }

  @override
  String? validateTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) return 'Course title is required.';
    if (title.length < 3) return 'Course title must be at least 3 characters.';
    return null;
  }

  @override
  String? validateInstructor(String? value) {
    final instructor = value?.trim() ?? '';
    if (instructor.isEmpty) return 'Instructor name is required.';
    return null;
  }

  @override
  String? validateCredits(String? value) {
    final credits = int.tryParse(value?.trim() ?? '');
    if (credits == null || credits <= 0 || credits > 10) {
      return 'Credits must be a number between 1 and 10.';
    }
    return null;
  }

  @override
  String? validateCapacity(String? value) {
    final capacity = int.tryParse(value?.trim() ?? '');
    if (capacity == null || capacity <= 0 || capacity > 500) {
      return 'Capacity must be a number between 1 and 500.';
    }
    return null;
  }

  @override
  String? validateCourse(Course course) {
    return validateCode(course.code) ??
        validateTitle(course.title) ??
        validateInstructor(course.instructor) ??
        validateCredits(course.credits.toString()) ??
        validateCapacity(course.maxCapacity.toString());
  }
}

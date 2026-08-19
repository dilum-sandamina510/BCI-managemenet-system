import '../core/interfaces/validators.dart';
import '../core/utils/validation_utils.dart';
import '../models/student.dart';

class StudentValidator implements IStudentValidator {
  @override
  String? validateId(String? value) => ValidationUtils.validateRequired(value, 'Student ID', 3);

  @override
  String? validateName(String? value) {
    final requiredError = ValidationUtils.validateRequired(value, 'Student name');
    if (requiredError != null) return requiredError;
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 3) return 'Enter at least 3 characters for student name.';
    return null;
  }

  @override
  String? validateEmail(String? value) => ValidationUtils.validateEmail(value);

  @override
  String? validatePhone(String? value) => ValidationUtils.validatePhone(value);

  @override
  String? validateDepartment(String? value) {
    final dept = value?.trim() ?? '';
    if (dept.isEmpty || dept == 'All') return 'Please select a valid department.';
    return null;
  }

  @override
  String? validateStudent(Student student) {
    return validateId(student.id) ??
        validateName(student.name) ??
        validateEmail(student.email) ??
        validatePhone(student.phone) ??
        validateDepartment(student.department);
  }
}

import '../core/interfaces/validators.dart';
import '../models/student.dart';

class StudentValidator implements IStudentValidator {
  @override
  String? validateId(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Student ID is required.';
    if (trimmed.length < 3) return 'Student ID must be at least 3 characters.';
    return null;
  }

  @override
  String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Student name is required.';
    if (trimmed.length < 3) return 'Enter at least 3 characters for student name.';
    return null;
  }

  @override
  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email address is required.';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email address (e.g. user@bci.edu).';
    }
    return null;
  }

  @override
  String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Phone number is required.';
    if (phone.length < 7) return 'Enter a valid phone number.';
    return null;
  }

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

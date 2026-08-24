import '../core/interfaces/repositories.dart';
import '../core/interfaces/validators.dart';
import '../core/interfaces/filter_strategy.dart';
import '../models/student.dart';

/// Controller handling business logic and coordination for the Student module in MVC.
class StudentController {
  final IStudentRepository studentRepository;
  final IEnrolmentRepository enrolmentRepository;
  final IStudentValidator studentValidator;
  final ISearchFilterStrategy<Student> studentFilterStrategy;

  StudentController({
    required this.studentRepository,
    required this.enrolmentRepository,
    required this.studentValidator,
    required this.studentFilterStrategy,
  });

  /// Fetches all student domain models from repository.
  Future<List<Student>> loadStudents() async {
    return await studentRepository.getAllStudents();
  }

  /// Filters students according to search query and department filter.
  List<Student> filterStudents(List<Student> students, String query, String department) {
    return studentFilterStrategy.filter(students, query, department);
  }

  /// Evaluates available departments across students.
  List<String> getAvailableDepartments(List<Student> students) {
    final deptSet = <String>{'All'};
    for (var s in students) {
      deptSet.add(s.department);
    }
    return deptSet.toList();
  }

  /// Validates student attributes.
  String? validateStudent(Student student) => studentValidator.validateStudent(student);
  String? validateName(String? name) => studentValidator.validateName(name);
  String? validateEmail(String? email) => studentValidator.validateEmail(email);
  String? validatePhone(String? phone) => studentValidator.validatePhone(phone);

  /// Validates and adds a new student via the repository.
  Future<Student> addStudent(Student student) async {
    final error = studentValidator.validateStudent(student);
    if (error != null) {
      throw ArgumentError(error);
    }
    await studentRepository.addStudent(student);
    return student;
  }

  /// Validates and updates an existing student via the repository.
  Future<Student> updateStudent(Student student) async {
    final error = studentValidator.validateStudent(student);
    if (error != null) {
      throw ArgumentError(error);
    }
    await studentRepository.updateStudent(student);
    return student;
  }

  /// Deletes student and cascades enrolment deletions via enrolment repository.
  Future<void> deleteStudent(String studentId) async {
    await studentRepository.deleteStudent(studentId);
    await enrolmentRepository.deleteEnrolmentsByStudentId(studentId);
  }
}

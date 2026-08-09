import 'package:flutter/material.dart';
import '../core/interfaces/repositories.dart';
import '../core/interfaces/validators.dart';
import '../core/interfaces/filter_strategy.dart';
import '../models/student.dart';
import '../models/course.dart';
import '../models/enrolment.dart';
import '../services/enrolment_service.dart';

/// Presentation state management controller that complies strictly with SOLID principles:
/// - SRP: Handles only UI state notifications, active tab index, query state, theme state.
/// - DIP: Receives repository, validator, service, and strategy abstractions via constructor injection.
class BciProvider extends ChangeNotifier {
  final IStudentRepository studentRepository;
  final ICourseRepository courseRepository;
  final IEnrolmentRepository enrolmentRepository;
  final IStudentValidator studentValidator;
  final ICourseValidator courseValidator;
  final ISearchFilterStrategy<Student> studentFilterStrategy;
  final ISearchFilterStrategy<Course> courseFilterStrategy;
  final EnrolmentService enrolmentService;

  BciProvider({
    required this.studentRepository,
    required this.courseRepository,
    required this.enrolmentRepository,
    required this.studentValidator,
    required this.courseValidator,
    required this.studentFilterStrategy,
    required this.courseFilterStrategy,
    required this.enrolmentService,
  });

  List<Student> _students = [];
  List<Course> _courses = [];
  List<Enrolment> _enrolments = [];

  bool _isLoading = true;
  bool _isDarkMode = false;
  int _currentTab = 0;

  String _searchQuery = '';
  String _selectedDepartment = 'All';

  // Getters
  List<Student> get students => _students;
  List<Course> get courses => _courses;
  List<Enrolment> get enrolments => _enrolments;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  int get currentTab => _currentTab;
  String get searchQuery => _searchQuery;
  String get selectedDepartment => _selectedDepartment;

  // List of all distinct departments
  List<String> get availableDepartments {
    final deptSet = <String>{'All'};
    for (var s in _students) {
      deptSet.add(s.department);
    }
    for (var c in _courses) {
      deptSet.add(c.department);
    }
    return deptSet.toList();
  }

  // Filtered Students using Strategy Pattern (OCP)
  List<Student> get filteredStudents {
    return studentFilterStrategy.filter(_students, _searchQuery, _selectedDepartment);
  }

  // Filtered Courses using Strategy Pattern (OCP)
  List<Course> get filteredCourses {
    return courseFilterStrategy.filter(_courses, _searchQuery, _selectedDepartment);
  }

  // Initialize and load data
  Future<void> initData() async {
    _isLoading = true;
    notifyListeners();

    _students = await studentRepository.getAllStudents();
    _courses = await courseRepository.getAllCourses();
    _enrolments = await enrolmentRepository.getAllEnrolments();

    _isLoading = false;
    notifyListeners();
  }

  // Tab & Filter state updaters
  void setTab(int index) {
    _currentTab = index;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setDepartmentFilter(String department) {
    _selectedDepartment = department;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedDepartment = 'All';
    notifyListeners();
  }

  // ==================== STUDENT CRUD ====================
  Future<void> addStudent(Student student) async {
    final error = studentValidator.validateStudent(student);
    if (error != null) {
      throw ArgumentError(error);
    }
    await studentRepository.addStudent(student);
    _students = await studentRepository.getAllStudents();
    notifyListeners();
  }

  Future<void> updateStudent(Student updatedStudent) async {
    final error = studentValidator.validateStudent(updatedStudent);
    if (error != null) {
      throw ArgumentError(error);
    }
    await studentRepository.updateStudent(updatedStudent);
    _students = await studentRepository.getAllStudents();
    notifyListeners();
  }

  Future<void> deleteStudent(String studentId) async {
    await studentRepository.deleteStudent(studentId);
    await enrolmentRepository.deleteEnrolmentsByStudentId(studentId);
    _students = await studentRepository.getAllStudents();
    _enrolments = await enrolmentRepository.getAllEnrolments();
    notifyListeners();
  }

  // ==================== COURSE CRUD ====================
  Future<void> addCourse(Course course) async {
    final error = courseValidator.validateCourse(course);
    if (error != null) {
      throw ArgumentError(error);
    }
    await courseRepository.addCourse(course);
    _courses = await courseRepository.getAllCourses();
    notifyListeners();
  }

  Future<void> updateCourse(Course updatedCourse) async {
    final error = courseValidator.validateCourse(updatedCourse);
    if (error != null) {
      throw ArgumentError(error);
    }
    await courseRepository.updateCourse(updatedCourse);
    _courses = await courseRepository.getAllCourses();
    notifyListeners();
  }

  Future<void> deleteCourse(String courseId) async {
    await courseRepository.deleteCourse(courseId);
    await enrolmentRepository.deleteEnrolmentsByCourseId(courseId);
    _courses = await courseRepository.getAllCourses();
    _enrolments = await enrolmentRepository.getAllEnrolments();
    notifyListeners();
  }

  // ==================== ENROLMENT DELEGATION ====================
  bool isStudentEnrolled(String studentId, String courseId) {
    return _enrolments.any(
      (e) => e.studentId == studentId && e.courseId == courseId && e.status == 'Active',
    );
  }

  List<Course> getCoursesForStudent(String studentId) {
    final activeEnrolments = _enrolments.where((e) => e.studentId == studentId && e.status == 'Active');
    final courseIds = activeEnrolments.map((e) => e.courseId).toSet();
    return _courses.where((c) => courseIds.contains(c.id)).toList();
  }

  List<Student> getStudentsForCourse(String courseId) {
    final activeEnrolments = _enrolments.where((e) => e.courseId == courseId && e.status == 'Active');
    final studentIds = activeEnrolments.map((e) => e.studentId).toSet();
    return _students.where((s) => studentIds.contains(s.id)).toList();
  }

  int getEnrolmentCountForCourse(String courseId) {
    return _enrolments.where((e) => e.courseId == courseId && e.status == 'Active').length;
  }

  int getEnrolmentCountForStudent(String studentId) {
    return _enrolments.where((e) => e.studentId == studentId && e.status == 'Active').length;
  }

  Future<bool> enrolStudent({required String studentId, required String courseId}) async {
    final success = await enrolmentService.enrolStudent(studentId: studentId, courseId: courseId);
    if (success) {
      _enrolments = await enrolmentRepository.getAllEnrolments();
      notifyListeners();
    }
    return success;
  }

  Future<void> unenrollStudent({required String studentId, required String courseId}) async {
    await enrolmentService.unenrollStudent(studentId: studentId, courseId: courseId);
    _enrolments = await enrolmentRepository.getAllEnrolments();
    notifyListeners();
  }

  Future<void> toggleEnrolment({required String studentId, required String courseId}) async {
    await enrolmentService.toggleEnrolment(studentId: studentId, courseId: courseId);
    _enrolments = await enrolmentRepository.getAllEnrolments();
    notifyListeners();
  }

  // Dashboard Stats
  int get totalActiveStudents => _students.where((s) => s.status == 'Active').length;
  int get totalEnrolmentsCount => _enrolments.where((e) => e.status == 'Active').length;
}

import 'package:flutter/material.dart';
import '../core/interfaces/repositories.dart';
import '../core/interfaces/validators.dart';
import '../core/interfaces/filter_strategy.dart';
import '../models/student.dart';
import '../models/course.dart';
import '../models/enrolment.dart';
import '../services/enrolment_service.dart';
import '../services/fee_calculator_service.dart';
import '../services/notification_service.dart';
import '../controllers/student_controller.dart';
import '../controllers/course_controller.dart';
import '../controllers/enrolment_controller.dart';
import '../controllers/fee_calculator_controller.dart';
import '../controllers/notification_controller.dart';

/// Presentation state management controller that complies strictly with MVC & SOLID principles:
/// - MVC: Coordinates views with StudentController, CourseController, EnrolmentController, FeeCalculatorController, NotificationController.
/// - DIP: Receives repository, validator, service, controller, and strategy abstractions via constructor injection.
class BciProvider extends ChangeNotifier {
  final IStudentRepository studentRepository;
  final ICourseRepository courseRepository;
  final IEnrolmentRepository enrolmentRepository;
  final IStudentValidator studentValidator;
  final ICourseValidator courseValidator;
  final ISearchFilterStrategy<Student> studentFilterStrategy;
  final ISearchFilterStrategy<Course> courseFilterStrategy;
  final EnrolmentService enrolmentService;

  // MVC Controllers
  final StudentController studentController;
  final CourseController courseController;
  final EnrolmentController enrolmentController;
  final FeeCalculatorController feeCalculatorController;
  final NotificationController notificationController;

  BciProvider({
    required this.studentRepository,
    required this.courseRepository,
    required this.enrolmentRepository,
    required this.studentValidator,
    required this.courseValidator,
    required this.studentFilterStrategy,
    required this.courseFilterStrategy,
    required this.enrolmentService,
    StudentController? studentController,
    CourseController? courseController,
    EnrolmentController? enrolmentController,
    FeeCalculatorController? feeCalculatorController,
    NotificationController? notificationController,
  })  : studentController = studentController ??
            StudentController(
              studentRepository: studentRepository,
              enrolmentRepository: enrolmentRepository,
              studentValidator: studentValidator,
              studentFilterStrategy: studentFilterStrategy,
            ),
        courseController = courseController ??
            CourseController(
              courseRepository: courseRepository,
              enrolmentRepository: enrolmentRepository,
              courseValidator: courseValidator,
              courseFilterStrategy: courseFilterStrategy,
            ),
        enrolmentController = enrolmentController ??
            EnrolmentController(
              enrolmentRepository: enrolmentRepository,
              enrolmentService: enrolmentService,
            ),
        feeCalculatorController = feeCalculatorController ??
            FeeCalculatorController(
              feeCalculatorService: FeeCalculatorService(),
            ),
        notificationController = notificationController ??
            NotificationController(
              notificationService: NotificationService(),
            );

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

  // List of all distinct departments delegated to StudentController
  List<String> get availableDepartments {
    final depts = studentController.getAvailableDepartments(_students);
    for (var c in _courses) {
      if (!depts.contains(c.department)) depts.add(c.department);
    }
    return depts;
  }

  // Filtered Students delegated to StudentController
  List<Student> get filteredStudents {
    return studentController.filterStudents(_students, _searchQuery, _selectedDepartment);
  }

  // Filtered Courses delegated to CourseController
  List<Course> get filteredCourses {
    return courseController.filterCourses(_courses, _searchQuery, _selectedDepartment);
  }

  // Initialize and load data using MVC Controllers
  Future<void> initData() async {
    _isLoading = true;
    notifyListeners();

    _students = await studentController.loadStudents();
    _courses = await courseController.loadCourses();
    _enrolments = await enrolmentController.loadEnrolments();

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

  // ==================== STUDENT CRUD (MVC Delegated) ====================
  Future<void> addStudent(Student student) async {
    await studentController.addStudent(student);
    _students = await studentController.loadStudents();
    notifyListeners();
  }

  Future<void> updateStudent(Student updatedStudent) async {
    await studentController.updateStudent(updatedStudent);
    _students = await studentController.loadStudents();
    notifyListeners();
  }

  Future<void> deleteStudent(String studentId) async {
    await studentController.deleteStudent(studentId);
    _students = await studentController.loadStudents();
    _enrolments = await enrolmentController.loadEnrolments();
    notifyListeners();
  }

  // ==================== COURSE CRUD (MVC Delegated) ====================
  Future<void> addCourse(Course course) async {
    await courseController.addCourse(course);
    _courses = await courseController.loadCourses();
    notifyListeners();
  }

  Future<void> updateCourse(Course updatedCourse) async {
    await courseController.updateCourse(updatedCourse);
    _courses = await courseController.loadCourses();
    notifyListeners();
  }

  Future<void> deleteCourse(String courseId) async {
    await courseController.deleteCourse(courseId);
    _courses = await courseController.loadCourses();
    _enrolments = await enrolmentController.loadEnrolments();
    notifyListeners();
  }

  // ==================== ENROLMENT DELEGATION (MVC Delegated) ====================
  bool isStudentEnrolled(String studentId, String courseId) {
    return enrolmentController.isStudentEnrolled(_enrolments, studentId, courseId);
  }

  List<Course> getCoursesForStudent(String studentId) {
    return enrolmentController.getCoursesForStudent(_enrolments, _courses, studentId);
  }

  List<Student> getStudentsForCourse(String courseId) {
    return enrolmentController.getStudentsForCourse(_enrolments, _students, courseId);
  }

  int getEnrolmentCountForCourse(String courseId) {
    return enrolmentController.getEnrolmentCountForCourse(_enrolments, courseId);
  }

  int getEnrolmentCountForStudent(String studentId) {
    return enrolmentController.getEnrolmentCountForStudent(_enrolments, studentId);
  }

  Future<bool> enrolStudent({required String studentId, required String courseId}) async {
    final success = await enrolmentController.enrolStudent(studentId: studentId, courseId: courseId);
    if (success) {
      _enrolments = await enrolmentController.loadEnrolments();
      notifyListeners();
    }
    return success;
  }

  Future<void> unenrollStudent({required String studentId, required String courseId}) async {
    await enrolmentController.unenrollStudent(studentId: studentId, courseId: courseId);
    _enrolments = await enrolmentController.loadEnrolments();
    notifyListeners();
  }

  Future<void> toggleEnrolment({required String studentId, required String courseId}) async {
    await enrolmentController.toggleEnrolment(studentId: studentId, courseId: courseId);
    _enrolments = await enrolmentController.loadEnrolments();
    notifyListeners();
  }

  // Dashboard Stats
  int get totalActiveStudents => _students.where((s) => s.status == 'Active').length;
  int get totalEnrolmentsCount => _enrolments.where((e) => e.status == 'Active').length;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:bci_management_system/models/student.dart';
import 'package:bci_management_system/models/course.dart';
import 'package:bci_management_system/repositories/student_repository.dart';
import 'package:bci_management_system/repositories/course_repository.dart';
import 'package:bci_management_system/repositories/enrolment_repository.dart';
import 'package:bci_management_system/validators/student_validator.dart';
import 'package:bci_management_system/validators/course_validator.dart';
import 'package:bci_management_system/strategies/student_filter_strategy.dart';
import 'package:bci_management_system/strategies/course_filter_strategy.dart';
import 'package:bci_management_system/services/enrolment_service.dart';
import 'package:bci_management_system/services/fee_calculator_service.dart';
import 'package:bci_management_system/services/notification_service.dart';
import 'package:bci_management_system/policies/merit_discount.dart';
import 'package:bci_management_system/policies/no_discount.dart';
import 'package:bci_management_system/channels/email_channel.dart';
import 'package:bci_management_system/controllers/student_controller.dart';
import 'package:bci_management_system/controllers/course_controller.dart';
import 'package:bci_management_system/controllers/enrolment_controller.dart';
import 'package:bci_management_system/controllers/fee_calculator_controller.dart';
import 'package:bci_management_system/controllers/notification_controller.dart';

void main() {
  late InMemoryStudentRepository studentRepo;
  late InMemoryCourseRepository courseRepo;
  late InMemoryEnrolmentRepository enrolmentRepo;
  late StudentValidator studentVal;
  late CourseValidator courseVal;
  late StudentSearchFilterStrategy studentStrat;
  late CourseSearchFilterStrategy courseStrat;
  late EnrolmentService enrolmentService;

  late StudentController studentController;
  late CourseController courseController;
  late EnrolmentController enrolmentController;
  late FeeCalculatorController feeCalculatorController;
  late NotificationController notificationController;

  setUp(() {
    studentRepo = InMemoryStudentRepository();
    courseRepo = InMemoryCourseRepository();
    enrolmentRepo = InMemoryEnrolmentRepository();
    studentVal = StudentValidator();
    courseVal = CourseValidator();
    studentStrat = StudentSearchFilterStrategy();
    courseStrat = CourseSearchFilterStrategy();

    enrolmentService = EnrolmentService(
      enrolmentRepository: enrolmentRepo,
      courseRepository: courseRepo,
      studentRepository: studentRepo,
    );

    studentController = StudentController(
      studentRepository: studentRepo,
      enrolmentRepository: enrolmentRepo,
      studentValidator: studentVal,
      studentFilterStrategy: studentStrat,
    );

    courseController = CourseController(
      courseRepository: courseRepo,
      enrolmentRepository: enrolmentRepo,
      courseValidator: courseVal,
      courseFilterStrategy: courseStrat,
    );

    enrolmentController = EnrolmentController(
      enrolmentRepository: enrolmentRepo,
      enrolmentService: enrolmentService,
    );

    feeCalculatorController = FeeCalculatorController(
      feeCalculatorService: FeeCalculatorService(),
    );

    notificationController = NotificationController(
      notificationService: NotificationService(),
    );
  });

  group('MVC Controllers Unit Tests', () {
    test('StudentController loads, adds, validates, and filters students', () async {
      final newStudent = Student(
        id: 'STU-9999',
        name: 'Test MVC Student',
        email: 'mvc.student@bci.edu',
        phone: '0771234567',
        department: 'Software Engineering',
        enrolledDate: DateTime.now(),
      );

      await studentController.addStudent(newStudent);

      final updatedStudents = await studentController.loadStudents();
      expect(updatedStudents.any((s) => s.id == 'STU-9999'), isTrue);

      final filtered = studentController.filterStudents(updatedStudents, 'MVC', 'Software Engineering');
      expect(filtered.length, equals(1));
      expect(filtered.first.name, equals('Test MVC Student'));

      await studentController.deleteStudent('STU-9999');
      final finalStudents = await studentController.loadStudents();
      expect(finalStudents.any((s) => s.id == 'STU-9999'), isFalse);
    });

    test('CourseController loads, adds, validates, and filters courses', () async {
      final newCourse = Course(
        id: 'CRS-9999',
        code: 'SE404',
        title: 'MVC Architecture in Flutter',
        department: 'Software Engineering',
        credits: 4,
        instructor: 'Dr. MVC',
        schedule: 'Mon 10:00 AM',
        maxCapacity: 30,
      );

      await courseController.addCourse(newCourse);

      final updatedCourses = await courseController.loadCourses();
      expect(updatedCourses.any((c) => c.id == 'CRS-9999'), isTrue);

      final filtered = courseController.filterCourses(updatedCourses, 'Architecture', 'Software Engineering');
      expect(filtered.length, equals(1));
      expect(filtered.first.code, equals('SE404'));

      await courseController.deleteCourse('CRS-9999');
      final finalCourses = await courseController.loadCourses();
      expect(finalCourses.any((c) => c.id == 'CRS-9999'), isFalse);
    });

    test('EnrolmentController handles enrolment operations', () async {
      final newStudent = Student(
        id: 'STU-1001',
        name: 'Enrolment Student',
        email: 'enrolment@bci.edu',
        phone: '0771112233',
        department: 'Computer Science',
        enrolledDate: DateTime.now(),
      );
      final newCourse = Course(
        id: 'CRS-1003',
        code: 'CS101',
        title: 'Intro to CS',
        department: 'Computer Science',
        instructor: 'Prof. CS',
        maxCapacity: 5,
      );

      await studentRepo.addStudent(newStudent);
      await courseRepo.addCourse(newCourse);

      final success = await enrolmentController.enrolStudent(studentId: 'STU-1001', courseId: 'CRS-1003');
      expect(success, isTrue);

      final reloadedEnrolments = await enrolmentController.loadEnrolments();
      final isEnrolled = enrolmentController.isStudentEnrolled(reloadedEnrolments, 'STU-1001', 'CRS-1003');
      expect(isEnrolled, isTrue);

      await enrolmentController.unenrollStudent(studentId: 'STU-1001', courseId: 'CRS-1003');
      final postUnenroll = await enrolmentController.loadEnrolments();
      expect(enrolmentController.isStudentEnrolled(postUnenroll, 'STU-1001', 'CRS-1003'), isFalse);
    });

    test('FeeCalculatorController performs accurate fee calculations per policy', () {
      final resultMerit = feeCalculatorController.calculateFee(
        baseFee: 100000,
        policy: MeritDiscount(),
      );
      expect(resultMerit.originalFee, equals(100000));
      expect(resultMerit.finalFee, lessThan(100000));
      expect(resultMerit.policyName, contains('Merit'));

      final resultStandard = feeCalculatorController.calculateFee(
        baseFee: 100000,
        policy: NoDiscount(),
      );
      expect(resultStandard.finalFee, equals(100000));
      expect(resultStandard.discount, equals(0));
    });

    test('NotificationController dispatches messages across channels', () {
      final sentEmail = notificationController.sendNotification(
        channel: EmailChannel(),
        recipient: 'student@bci.edu',
        message: 'Hello via MVC NotificationController',
      );
      expect(sentEmail.success, isTrue);
    });
  });
}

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
import 'package:bci_management_system/policies/no_discount.dart';
import 'package:bci_management_system/policies/merit_discount.dart';
import 'package:bci_management_system/policies/staff_child_discount.dart';
import 'package:bci_management_system/policies/early_payment_discount.dart';
import 'package:bci_management_system/policies/sibling_discount.dart';
import 'package:bci_management_system/channels/email_channel.dart';
import 'package:bci_management_system/channels/sms_channel.dart';
import 'package:bci_management_system/channels/in_app_channel.dart';
import 'package:bci_management_system/channels/whatsapp_channel.dart';
import 'package:bci_management_system/roles/student_role.dart';
import 'package:bci_management_system/roles/lecturer_role.dart';
import 'package:bci_management_system/roles/administrator_role.dart';
import 'package:bci_management_system/roles/parent_role.dart';
import 'package:bci_management_system/core/interfaces/role_capabilities.dart';
import 'package:bci_management_system/services/enrolment_service.dart';
import 'package:bci_management_system/services/notification_service.dart';
import 'package:bci_management_system/services/fee_calculator_service.dart';
import 'package:bci_management_system/providers/bci_provider.dart';

void main() {
  group('1. Single Responsibility Principle (SRP) Tests', () {
    test('StudentValidator validates student fields independently', () {
      final validator = StudentValidator();

      expect(validator.validateName(''), equals('Student name is required.'));
      expect(validator.validateName('Al'), equals('Enter at least 3 characters for student name.'));
      expect(validator.validateName('Alice Smith'), isNull);

      expect(validator.validateEmail('invalid'), equals('Enter a valid email address (e.g. user@bci.edu).'));
      expect(validator.validateEmail('alice@bci.edu'), isNull);

      expect(validator.validatePhone('123'), equals('Enter a valid phone number.'));
      expect(validator.validatePhone('+1555123456'), isNull);
    });

    test('CourseValidator validates course fields independently', () {
      final validator = CourseValidator();

      expect(validator.validateCode(''), equals('Course code is required.'));
      expect(validator.validateCode('CS-301'), isNull);

      expect(validator.validateCredits('0'), equals('Credits must be a number between 1 and 10.'));
      expect(validator.validateCredits('4'), isNull);

      expect(validator.validateCapacity('-5'), equals('Capacity must be a number between 1 and 500.'));
      expect(validator.validateCapacity('30'), isNull);
    });
  });

  group('2. Open/Closed Principle (OCP) Tests', () {
    test('FeeCalculatorService works with multiple interchangeable DiscountPolicy extensions', () {
      final service = FeeCalculatorService();
      const fee = 100000.0;

      final noDiscountResult = service.calculate(fee: fee, policy: NoDiscount());
      expect(noDiscountResult.discount, equals(0.0));
      expect(noDiscountResult.finalFee, equals(100000.0));

      final meritResult = service.calculate(fee: fee, policy: MeritDiscount());
      expect(meritResult.discount, equals(20000.0));
      expect(meritResult.finalFee, equals(80000.0));

      final staffChildResult = service.calculate(fee: fee, policy: StaffChildDiscount());
      expect(staffChildResult.discount, equals(15000.0));
      expect(staffChildResult.finalFee, equals(85000.0));

      final earlyResult = service.calculate(fee: fee, policy: EarlyPaymentDiscount());
      expect(earlyResult.discount, equals(10000.0));
      expect(earlyResult.finalFee, equals(90000.0));

      final siblingResult = service.calculate(fee: fee, policy: SiblingDiscount());
      expect(siblingResult.discount, equals(12000.0));
      expect(siblingResult.finalFee, equals(88000.0));
    });

    test('Student & Course SearchFilterStrategy filter items correctly without modifying domain models', () {
      final studentStrategy = StudentSearchFilterStrategy();
      final students = [
        Student(id: 'S1', name: 'John Doe', email: 'john@bci.edu', phone: '1234567', department: 'Computer Science', enrolledDate: DateTime.now()),
        Student(id: 'S2', name: 'Jane Smith', email: 'jane@bci.edu', phone: '7654321', department: 'Data Science', enrolledDate: DateTime.now()),
      ];

      final filteredByQuery = studentStrategy.filter(students, 'Jane', 'All');
      expect(filteredByQuery.length, equals(1));
      expect(filteredByQuery.first.name, equals('Jane Smith'));

      final filteredByDept = studentStrategy.filter(students, '', 'Computer Science');
      expect(filteredByDept.length, equals(1));
      expect(filteredByDept.first.name, equals('John Doe'));
    });
  });

  group('3. Liskov Substitution Principle (LSP) Tests', () {
    test('NotificationService handles all NotificationChannel subtypes seamlessly', () {
      final service = NotificationService();
      const recipient = 'sarah.j@bci.edu';
      const message = 'Exam scheduled for Monday.';

      final channels = [
        EmailChannel(),
        SmsChannel(),
        InAppChannel(),
        WhatsAppChannel(),
      ];

      for (var channel in channels) {
        final result = service.notify(channel, recipient, message);
        expect(result.success, isTrue);
        expect(result.message, contains(recipient));
      }
    });

    test('InMemory repositories substitute database repositories without breaking contracts', () async {
      final studentRepo = InMemoryStudentRepository();
      final courseRepo = InMemoryCourseRepository();

      await studentRepo.addStudent(
        Student(id: 'STU-99', name: 'Test Student', email: 'test@bci.edu', phone: '123', department: 'CS', enrolledDate: DateTime.now()),
      );
      await courseRepo.addCourse(
        Course(id: 'CRS-99', code: 'CS-101', title: 'Intro CS', department: 'CS', instructor: 'Dr. Test'),
      );

      final fetchedStudent = await studentRepo.getStudentById('STU-99');
      expect(fetchedStudent, isNotNull);
      expect(fetchedStudent!.name, equals('Test Student'));

      final fetchedCourse = await courseRepo.getCourseById('CRS-99');
      expect(fetchedCourse, isNotNull);
      expect(fetchedCourse!.title, equals('Intro CS'));
    });
  });

  group('4. Interface Segregation Principle (ISP) Tests', () {
    test('Roles implement only their segregating capability interfaces', () {
      final Object studentRole = StudentRole();
      expect(studentRole is StudentRecordViewer, isTrue);
      expect(studentRole is StudentRecordEditor, isFalse);
      expect(studentRole is AttendanceViewer, isTrue);
      expect(studentRole is AttendanceMarker, isFalse);
      expect(studentRole is AttendanceExporter, isFalse);

      final Object lecturerRole = LecturerRole();
      expect(lecturerRole is StudentRecordViewer, isTrue);
      expect(lecturerRole is StudentRecordEditor, isFalse);
      expect(lecturerRole is AttendanceViewer, isTrue);
      expect(lecturerRole is AttendanceMarker, isTrue);
      expect(lecturerRole is AttendanceExporter, isFalse);

      final Object adminRole = AdministratorRole();
      expect(adminRole is StudentRecordViewer, isTrue);
      expect(adminRole is StudentRecordEditor, isTrue);
      expect(adminRole is CourseRecordViewer, isTrue);
      expect(adminRole is CourseRecordEditor, isTrue);
      expect(adminRole is AttendanceViewer, isTrue);
      expect(adminRole is AttendanceMarker, isTrue);
      expect(adminRole is AttendanceExporter, isTrue);

      final Object parentRole = ParentRole();
      expect(parentRole is StudentRecordViewer, isTrue);
      expect(parentRole is StudentRecordEditor, isFalse);
      expect(parentRole is AttendanceViewer, isTrue);
      expect(parentRole is AttendanceMarker, isFalse);
    });
  });

  group('5. Dependency Inversion Principle (DIP) Tests', () {
    test('BciProvider operates correctly with injected in-memory repository abstractions', () async {
      final studentRepo = InMemoryStudentRepository();
      final courseRepo = InMemoryCourseRepository();
      final enrolmentRepo = InMemoryEnrolmentRepository();
      final studentVal = StudentValidator();
      final courseVal = CourseValidator();
      final studentStrat = StudentSearchFilterStrategy();
      final courseStrat = CourseSearchFilterStrategy();

      final enrolmentService = EnrolmentService(
        enrolmentRepository: enrolmentRepo,
        courseRepository: courseRepo,
        studentRepository: studentRepo,
      );

      final provider = BciProvider(
        studentRepository: studentRepo,
        courseRepository: courseRepo,
        enrolmentRepository: enrolmentRepo,
        studentValidator: studentVal,
        courseValidator: courseVal,
        studentFilterStrategy: studentStrat,
        courseFilterStrategy: courseStrat,
        enrolmentService: enrolmentService,
      );

      await provider.addStudent(
        Student(id: 'STU-100', name: 'DIP Student', email: 'dip@bci.edu', phone: '+12345678', department: 'Software Engineering', enrolledDate: DateTime.now()),
      );
      await provider.addCourse(
        Course(id: 'CRS-100', code: 'SE-100', title: 'DIP Architecture', department: 'Software Engineering', instructor: 'Prof. DIP', maxCapacity: 2),
      );

      expect(provider.students.length, equals(1));
      expect(provider.courses.length, equals(1));

      final enrolled = await provider.enrolStudent(studentId: 'STU-100', courseId: 'CRS-100');
      expect(enrolled, isTrue);
      expect(provider.isStudentEnrolled('STU-100', 'CRS-100'), isTrue);
    });
  });
}

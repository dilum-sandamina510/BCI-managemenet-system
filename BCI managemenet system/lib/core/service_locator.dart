import 'interfaces/repositories.dart';
import 'interfaces/validators.dart';
import 'interfaces/filter_strategy.dart';
import '../models/student.dart';
import '../models/course.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';
import '../services/enrolment_service.dart';
import '../services/notification_service.dart';
import '../services/fee_calculator_service.dart';
import '../repositories/student_repository.dart';
import '../repositories/course_repository.dart';
import '../repositories/enrolment_repository.dart';
import '../validators/student_validator.dart';
import '../validators/course_validator.dart';
import '../strategies/student_filter_strategy.dart';
import '../strategies/course_filter_strategy.dart';

class ServiceLocator {
  static final ServiceLocator instance = ServiceLocator._internal();
  ServiceLocator._internal();

  late final IKeyValueStorage storage;
  late final ISeedDataProvider seedDataProvider;

  late final IStudentRepository studentRepository;
  late final ICourseRepository courseRepository;
  late final IEnrolmentRepository enrolmentRepository;

  late final IStudentValidator studentValidator;
  late final ICourseValidator courseValidator;

  late final ISearchFilterStrategy<Student> studentFilterStrategy;
  late final ISearchFilterStrategy<Course> courseFilterStrategy;

  late final EnrolmentService enrolmentService;
  late final NotificationService notificationService;
  late final FeeCalculatorService feeCalculatorService;

  void initialize() {
    storage = SharedPrefsStorage();
    seedDataProvider = DefaultSeedDataProvider();

    studentRepository = SharedPrefsStudentRepository(
      storage: storage,
      seedDataProvider: seedDataProvider,
    );

    courseRepository = SharedPrefsCourseRepository(
      storage: storage,
      seedDataProvider: seedDataProvider,
    );

    enrolmentRepository = SharedPrefsEnrolmentRepository(
      storage: storage,
      seedDataProvider: seedDataProvider,
    );

    studentValidator = StudentValidator();
    courseValidator = CourseValidator();

    studentFilterStrategy = StudentSearchFilterStrategy();
    courseFilterStrategy = CourseSearchFilterStrategy();

    enrolmentService = EnrolmentService(
      enrolmentRepository: enrolmentRepository,
      courseRepository: courseRepository,
      studentRepository: studentRepository,
    );

    notificationService = NotificationService();
    feeCalculatorService = FeeCalculatorService();
  }
}

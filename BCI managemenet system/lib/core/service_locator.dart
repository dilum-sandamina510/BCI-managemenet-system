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
import '../controllers/student_controller.dart';
import '../controllers/course_controller.dart';
import '../controllers/enrolment_controller.dart';
import '../controllers/fee_calculator_controller.dart';
import '../controllers/notification_controller.dart';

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

  // MVC Controllers
  late final StudentController studentController;
  late final CourseController courseController;
  late final EnrolmentController enrolmentController;
  late final FeeCalculatorController feeCalculatorController;
  late final NotificationController notificationController;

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

    // Initialize MVC Controllers
    studentController = StudentController(
      studentRepository: studentRepository,
      enrolmentRepository: enrolmentRepository,
      studentValidator: studentValidator,
      studentFilterStrategy: studentFilterStrategy,
    );

    courseController = CourseController(
      courseRepository: courseRepository,
      enrolmentRepository: enrolmentRepository,
      courseValidator: courseValidator,
      courseFilterStrategy: courseFilterStrategy,
    );

    enrolmentController = EnrolmentController(
      enrolmentRepository: enrolmentRepository,
      enrolmentService: enrolmentService,
    );

    feeCalculatorController = FeeCalculatorController(
      feeCalculatorService: feeCalculatorService,
    );

    notificationController = NotificationController(
      notificationService: notificationService,
    );
  }
}

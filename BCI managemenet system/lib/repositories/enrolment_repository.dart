import '../core/interfaces/repositories.dart';
import '../models/enrolment.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';
import 'base_repository.dart';

class SharedPrefsEnrolmentRepository extends BaseSharedPrefsRepository<Enrolment> implements IEnrolmentRepository {
  SharedPrefsEnrolmentRepository({
    required super.storage,
    required super.seedDataProvider,
  }) : super(storageKey: 'bci_enrolments_data');

  @override
  Enrolment fromJson(String jsonStr) => Enrolment.fromJson(jsonStr);

  @override
  String toJson(Enrolment item) => item.toJson();

  @override
  String getId(Enrolment item) => item.id;

  @override
  List<Enrolment> getInitialItems(ISeedDataProvider seedDataProvider) => seedDataProvider.getInitialEnrolments();

  @override
  Future<List<Enrolment>> getAllEnrolments() => getAll();

  @override
  Future<void> addEnrolment(Enrolment enrolment) => add(enrolment);

  @override
  Future<void> deleteEnrolment(String id) => delete(id);

  @override
  Future<void> deleteEnrolmentsByStudentId(String studentId) async {
    final enrolments = await getAll();
    enrolments.removeWhere((e) => e.studentId == studentId);
    await saveToStorage(enrolments);
  }

  @override
  Future<void> deleteEnrolmentsByCourseId(String courseId) async {
    final enrolments = await getAll();
    enrolments.removeWhere((e) => e.courseId == courseId);
    await saveToStorage(enrolments);
  }
}

class InMemoryEnrolmentRepository extends BaseInMemoryRepository<Enrolment> implements IEnrolmentRepository {
  InMemoryEnrolmentRepository([super.initial]);

  @override
  String getId(Enrolment item) => item.id;

  @override
  Future<List<Enrolment>> getAllEnrolments() => getAll();

  @override
  Future<void> addEnrolment(Enrolment enrolment) => add(enrolment);

  @override
  Future<void> deleteEnrolment(String id) => delete(id);

  @override
  Future<void> deleteEnrolmentsByStudentId(String studentId) async {
    internalItems.removeWhere((e) => e.studentId == studentId);
  }

  @override
  Future<void> deleteEnrolmentsByCourseId(String courseId) async {
    internalItems.removeWhere((e) => e.courseId == courseId);
  }
}

import '../core/interfaces/repositories.dart';
import '../models/student.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';
import 'base_repository.dart';

class SharedPrefsStudentRepository extends BaseSharedPrefsRepository<Student> implements IStudentRepository {
  SharedPrefsStudentRepository({
    required super.storage,
    required super.seedDataProvider,
  }) : super(storageKey: 'bci_students_data');

  @override
  Student fromJson(String jsonStr) => Student.fromJson(jsonStr);

  @override
  String toJson(Student item) => item.toJson();

  @override
  String getId(Student item) => item.id;

  @override
  List<Student> getInitialItems(ISeedDataProvider seedDataProvider) => seedDataProvider.getInitialStudents();

  @override
  Future<List<Student>> getAllStudents() => getAll();

  @override
  Future<Student?> getStudentById(String id) => getById(id);

  @override
  Future<void> addStudent(Student student) => add(student);

  @override
  Future<void> updateStudent(Student student) => update(student);

  @override
  Future<void> deleteStudent(String id) => delete(id);
}

class InMemoryStudentRepository extends BaseInMemoryRepository<Student> implements IStudentRepository {
  InMemoryStudentRepository([super.initial]);

  @override
  String getId(Student item) => item.id;

  @override
  Future<List<Student>> getAllStudents() => getAll();

  @override
  Future<Student?> getStudentById(String id) => getById(id);

  @override
  Future<void> addStudent(Student student) => add(student);

  @override
  Future<void> updateStudent(Student student) => update(student);

  @override
  Future<void> deleteStudent(String id) => delete(id);
}

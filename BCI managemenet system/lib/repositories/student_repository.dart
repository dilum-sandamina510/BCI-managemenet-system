import '../core/interfaces/repositories.dart';
import '../models/student.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';

class SharedPrefsStudentRepository implements IStudentRepository {
  static const String _storageKey = 'bci_students_data';
  final IKeyValueStorage storage;
  final ISeedDataProvider seedDataProvider;

  List<Student>? _cachedStudents;

  SharedPrefsStudentRepository({
    required this.storage,
    required this.seedDataProvider,
  });

  @override
  Future<List<Student>> getAllStudents() async {
    if (_cachedStudents != null) return _cachedStudents!;

    final rawList = await storage.getStringList(_storageKey);
    if (rawList == null || rawList.isEmpty) {
      final initial = seedDataProvider.getInitialStudents();
      await _saveToStorage(initial);
      _cachedStudents = List.from(initial);
      return _cachedStudents!;
    }

    try {
      _cachedStudents = rawList.map((item) => Student.fromJson(item)).toList();
      return _cachedStudents!;
    } catch (_) {
      final initial = seedDataProvider.getInitialStudents();
      await _saveToStorage(initial);
      _cachedStudents = List.from(initial);
      return _cachedStudents!;
    }
  }

  @override
  Future<Student?> getStudentById(String id) async {
    final students = await getAllStudents();
    try {
      return students.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addStudent(Student student) async {
    final students = await getAllStudents();
    students.insert(0, student);
    await _saveToStorage(students);
  }

  @override
  Future<void> updateStudent(Student student) async {
    final students = await getAllStudents();
    final index = students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      students[index] = student;
      await _saveToStorage(students);
    }
  }

  @override
  Future<void> deleteStudent(String id) async {
    final students = await getAllStudents();
    students.removeWhere((s) => s.id == id);
    await _saveToStorage(students);
  }

  Future<void> _saveToStorage(List<Student> students) async {
    _cachedStudents = List.from(students);
    final rawList = students.map((s) => s.toJson()).toList();
    await storage.setStringList(_storageKey, rawList);
  }
}

class InMemoryStudentRepository implements IStudentRepository {
  final List<Student> _students = [];

  InMemoryStudentRepository([List<Student>? initial]) {
    if (initial != null) _students.addAll(initial);
  }

  @override
  Future<List<Student>> getAllStudents() async => List.unmodifiable(_students);

  @override
  Future<Student?> getStudentById(String id) async {
    try {
      return _students.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addStudent(Student student) async {
    _students.insert(0, student);
  }

  @override
  Future<void> updateStudent(Student student) async {
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      _students[index] = student;
    }
  }

  @override
  Future<void> deleteStudent(String id) async {
    _students.removeWhere((s) => s.id == id);
  }
}

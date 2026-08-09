import '../core/interfaces/repositories.dart';
import '../models/enrolment.dart';
import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';

class SharedPrefsEnrolmentRepository implements IEnrolmentRepository {
  static const String _storageKey = 'bci_enrolments_data';
  final IKeyValueStorage storage;
  final ISeedDataProvider seedDataProvider;

  List<Enrolment>? _cachedEnrolments;

  SharedPrefsEnrolmentRepository({
    required this.storage,
    required this.seedDataProvider,
  });

  @override
  Future<List<Enrolment>> getAllEnrolments() async {
    if (_cachedEnrolments != null) return _cachedEnrolments!;

    final rawList = await storage.getStringList(_storageKey);
    if (rawList == null || rawList.isEmpty) {
      final initial = seedDataProvider.getInitialEnrolments();
      await _saveToStorage(initial);
      _cachedEnrolments = List.from(initial);
      return _cachedEnrolments!;
    }

    try {
      _cachedEnrolments = rawList.map((item) => Enrolment.fromJson(item)).toList();
      return _cachedEnrolments!;
    } catch (_) {
      final initial = seedDataProvider.getInitialEnrolments();
      await _saveToStorage(initial);
      _cachedEnrolments = List.from(initial);
      return _cachedEnrolments!;
    }
  }

  @override
  Future<void> addEnrolment(Enrolment enrolment) async {
    final enrolments = await getAllEnrolments();
    enrolments.add(enrolment);
    await _saveToStorage(enrolments);
  }

  @override
  Future<void> deleteEnrolment(String id) async {
    final enrolments = await getAllEnrolments();
    enrolments.removeWhere((e) => e.id == id);
    await _saveToStorage(enrolments);
  }

  @override
  Future<void> deleteEnrolmentsByStudentId(String studentId) async {
    final enrolments = await getAllEnrolments();
    enrolments.removeWhere((e) => e.studentId == studentId);
    await _saveToStorage(enrolments);
  }

  @override
  Future<void> deleteEnrolmentsByCourseId(String courseId) async {
    final enrolments = await getAllEnrolments();
    enrolments.removeWhere((e) => e.courseId == courseId);
    await _saveToStorage(enrolments);
  }

  Future<void> _saveToStorage(List<Enrolment> enrolments) async {
    _cachedEnrolments = List.from(enrolments);
    final rawList = enrolments.map((e) => e.toJson()).toList();
    await storage.setStringList(_storageKey, rawList);
  }
}

class InMemoryEnrolmentRepository implements IEnrolmentRepository {
  final List<Enrolment> _enrolments = [];

  InMemoryEnrolmentRepository([List<Enrolment>? initial]) {
    if (initial != null) _enrolments.addAll(initial);
  }

  @override
  Future<List<Enrolment>> getAllEnrolments() async => List.unmodifiable(_enrolments);

  @override
  Future<void> addEnrolment(Enrolment enrolment) async {
    _enrolments.add(enrolment);
  }

  @override
  Future<void> deleteEnrolment(String id) async {
    _enrolments.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> deleteEnrolmentsByStudentId(String studentId) async {
    _enrolments.removeWhere((e) => e.studentId == studentId);
  }

  @override
  Future<void> deleteEnrolmentsByCourseId(String courseId) async {
    _enrolments.removeWhere((e) => e.courseId == courseId);
  }
}

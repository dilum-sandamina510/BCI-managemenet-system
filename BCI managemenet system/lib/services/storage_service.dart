import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';
import '../models/course.dart';
import '../models/enrolment.dart';

class StorageService {
  static const String _studentsKey = 'bci_students_data';
  static const String _coursesKey = 'bci_courses_data';
  static const String _enrolmentsKey = 'bci_enrolments_data';

  // Save Students
  static Future<void> saveStudents(List<Student> students) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = students.map((s) => s.toJson()).toList();
    await prefs.setStringList(_studentsKey, raw);
  }

  // Load Students (with seed data fallback)
  static Future<List<Student>> loadStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_studentsKey);
    if (raw == null || raw.isEmpty) {
      final initial = _getSeedStudents();
      await saveStudents(initial);
      return initial;
    }
    try {
      return raw.map((item) => Student.fromJson(item)).toList();
    } catch (_) {
      return _getSeedStudents();
    }
  }

  // Save Courses
  static Future<void> saveCourses(List<Course> courses) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = courses.map((c) => c.toJson()).toList();
    await prefs.setStringList(_coursesKey, raw);
  }

  // Load Courses
  static Future<List<Course>> loadCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_coursesKey);
    if (raw == null || raw.isEmpty) {
      final initial = _getSeedCourses();
      await saveCourses(initial);
      return initial;
    }
    try {
      return raw.map((item) => Course.fromJson(item)).toList();
    } catch (_) {
      return _getSeedCourses();
    }
  }

  // Save Enrolments
  static Future<void> saveEnrolments(List<Enrolment> enrolments) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = enrolments.map((e) => e.toJson()).toList();
    await prefs.setStringList(_enrolmentsKey, raw);
  }

  // Load Enrolments
  static Future<List<Enrolment>> loadEnrolments() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_enrolmentsKey);
    if (raw == null || raw.isEmpty) {
      final initial = _getSeedEnrolments();
      await saveEnrolments(initial);
      return initial;
    }
    try {
      return raw.map((item) => Enrolment.fromJson(item)).toList();
    } catch (_) {
      return _getSeedEnrolments();
    }
  }

  // Realistic seed data for Students
  static List<Student> _getSeedStudents() {
    return [
      Student(
        id: 'STU-1001',
        name: 'Sarah Jenkins',
        email: 'sarah.j@bci.edu',
        phone: '+1 (555) 234-5678',
        department: 'Computer Science',
        status: 'Active',
        enrolledDate: DateTime.now().subtract(const Duration(days: 120)),
        avatarColorHex: '4F46E5', // Indigo
        notes: 'Honors student in AI & Neural Systems.',
      ),
      Student(
        id: 'STU-1002',
        name: 'Alex Vance',
        email: 'alex.vance@bci.edu',
        phone: '+1 (555) 987-6543',
        department: 'Data Science',
        status: 'Active',
        enrolledDate: DateTime.now().subtract(const Duration(days: 90)),
        avatarColorHex: '06B6D4', // Cyan
        notes: 'Undergraduate researcher in Big Data analytics.',
      ),
      Student(
        id: 'STU-1003',
        name: 'Elena Rostova',
        email: 'elena.r@bci.edu',
        phone: '+1 (555) 456-7890',
        department: 'Information Technology',
        status: 'Active',
        enrolledDate: DateTime.now().subtract(const Duration(days: 200)),
        avatarColorHex: '10B981', // Emerald
        notes: 'Specializing in Cloud Architecture & Cyber Security.',
      ),
      Student(
        id: 'STU-1004',
        name: 'Marcus Chen',
        email: 'm.chen@bci.edu',
        phone: '+1 (555) 789-0123',
        department: 'Software Engineering',
        status: 'Active',
        enrolledDate: DateTime.now().subtract(const Duration(days: 60)),
        avatarColorHex: 'F59E0B', // Amber
        notes: 'Full-stack Flutter developer project lead.',
      ),
      Student(
        id: 'STU-1005',
        name: 'Olivia Martinez',
        email: 'o.martinez@bci.edu',
        phone: '+1 (555) 321-6547',
        department: 'Cyber Security',
        status: 'On Leave',
        enrolledDate: DateTime.now().subtract(const Duration(days: 310)),
        avatarColorHex: 'EC4899', // Pink
        notes: 'Participating in international exchange program.',
      ),
      Student(
        id: 'STU-1006',
        name: 'David Kim',
        email: 'david.k@bci.edu',
        phone: '+1 (555) 654-9870',
        department: 'Computer Science',
        status: 'Graduated',
        enrolledDate: DateTime.now().subtract(const Duration(days: 500)),
        avatarColorHex: '8B5CF6', // Purple
        notes: 'Graduated with Magna Cum Laude.',
      ),
    ];
  }

  // Seed data for Courses
  static List<Course> _getSeedCourses() {
    return [
      Course(
        id: 'CRS-101',
        code: 'CS-301',
        title: 'Advanced Machine Learning',
        department: 'Computer Science',
        instructor: 'Dr. Robert Thorne',
        credits: 4,
        maxCapacity: 25,
        description: 'Supervised and unsupervised learning, deep learning models, and neural network optimization.',
        colorHex: '4F46E5',
        schedule: 'Mon / Wed 09:00 AM',
      ),
      Course(
        id: 'CRS-102',
        code: 'SE-204',
        title: 'Mobile App Architecture (Flutter)',
        department: 'Software Engineering',
        instructor: 'Prof. Maya Lin',
        credits: 3,
        maxCapacity: 30,
        description: 'Cross-platform mobile engineering with Flutter, Provider, clean architecture, and UI dynamics.',
        colorHex: '06B6D4',
        schedule: 'Tue / Thu 11:30 AM',
      ),
      Course(
        id: 'CRS-103',
        code: 'DS-402',
        title: 'Big Data Processing & Spark',
        department: 'Data Science',
        instructor: 'Dr. Samuel Hayes',
        credits: 4,
        maxCapacity: 20,
        description: 'Distributed computing architectures, Apache Spark, Hadoop ecosystems, and stream processing.',
        colorHex: '10B981',
        schedule: 'Mon / Wed 02:00 PM',
      ),
      Course(
        id: 'CRS-104',
        code: 'SEC-310',
        title: 'Network Penetration Testing',
        department: 'Cyber Security',
        instructor: 'Prof. James Sterling',
        credits: 3,
        maxCapacity: 15,
        description: 'Ethical hacking methodologies, vulnerability assessments, and defense strategies.',
        colorHex: 'EC4899',
        schedule: 'Friday 10:00 AM - 01:00 PM',
      ),
      Course(
        id: 'CRS-105',
        code: 'IT-105',
        title: 'Cloud Infrastructure & DevOps',
        department: 'Information Technology',
        instructor: 'Eng. Sophia Patel',
        credits: 3,
        maxCapacity: 35,
        description: 'Containerization with Docker, Kubernetes orchestration, CI/CD pipelines, and AWS/Azure deployment.',
        colorHex: 'F59E0B',
        schedule: 'Tue / Thu 03:30 PM',
      ),
    ];
  }

  // Seed data for Enrolments
  static List<Enrolment> _getSeedEnrolments() {
    final now = DateTime.now();
    return [
      Enrolment(
        id: 'ENR-5001',
        studentId: 'STU-1001', // Sarah Jenkins
        courseId: 'CRS-101',   // Adv ML
        enrolledDate: now.subtract(const Duration(days: 30)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5002',
        studentId: 'STU-1001', // Sarah Jenkins
        courseId: 'CRS-102',   // Flutter
        enrolledDate: now.subtract(const Duration(days: 28)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5003',
        studentId: 'STU-1002', // Alex Vance
        courseId: 'CRS-103',   // Big Data
        enrolledDate: now.subtract(const Duration(days: 25)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5004',
        studentId: 'STU-1003', // Elena Rostova
        courseId: 'CRS-105',   // Cloud DevOps
        enrolledDate: now.subtract(const Duration(days: 20)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5005',
        studentId: 'STU-1004', // Marcus Chen
        courseId: 'CRS-102',   // Flutter
        enrolledDate: now.subtract(const Duration(days: 15)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5006',
        studentId: 'STU-1004', // Marcus Chen
        courseId: 'CRS-101',   // Adv ML
        enrolledDate: now.subtract(const Duration(days: 12)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5007',
        studentId: 'STU-1005', // Olivia Martinez
        courseId: 'CRS-104',   // Pen Testing
        enrolledDate: now.subtract(const Duration(days: 40)),
        status: 'Active',
      ),
    ];
  }
}

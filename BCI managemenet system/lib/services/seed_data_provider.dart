import '../models/student.dart';
import '../models/course.dart';
import '../models/enrolment.dart';

abstract class ISeedDataProvider {
  List<Student> getInitialStudents();
  List<Course> getInitialCourses();
  List<Enrolment> getInitialEnrolments();
}

class DefaultSeedDataProvider implements ISeedDataProvider {
  @override
  List<Student> getInitialStudents() {
    final now = DateTime.now();
    return [
      Student(
        id: 'STU-1001',
        name: 'Sarah Jenkins',
        email: 'sarah.j@bci.edu',
        phone: '+1 (555) 234-5678',
        department: 'Computer Science',
        status: 'Active',
        enrolledDate: now.subtract(const Duration(days: 120)),
        avatarColorHex: '4F46E5',
        notes: 'Honors student in AI & Neural Systems.',
      ),
      Student(
        id: 'STU-1002',
        name: 'Alex Vance',
        email: 'alex.vance@bci.edu',
        phone: '+1 (555) 987-6543',
        department: 'Data Science',
        status: 'Active',
        enrolledDate: now.subtract(const Duration(days: 90)),
        avatarColorHex: '06B6D4',
        notes: 'Undergraduate researcher in Big Data analytics.',
      ),
      Student(
        id: 'STU-1003',
        name: 'Elena Rostova',
        email: 'elena.r@bci.edu',
        phone: '+1 (555) 456-7890',
        department: 'Information Technology',
        status: 'Active',
        enrolledDate: now.subtract(const Duration(days: 200)),
        avatarColorHex: '10B981',
        notes: 'Specializing in Cloud Architecture & Cyber Security.',
      ),
      Student(
        id: 'STU-1004',
        name: 'Marcus Chen',
        email: 'm.chen@bci.edu',
        phone: '+1 (555) 789-0123',
        department: 'Software Engineering',
        status: 'Active',
        enrolledDate: now.subtract(const Duration(days: 60)),
        avatarColorHex: 'F59E0B',
        notes: 'Full-stack Flutter developer project lead.',
      ),
      Student(
        id: 'STU-1005',
        name: 'Olivia Martinez',
        email: 'o.martinez@bci.edu',
        phone: '+1 (555) 321-6547',
        department: 'Cyber Security',
        status: 'On Leave',
        enrolledDate: now.subtract(const Duration(days: 310)),
        avatarColorHex: 'EC4899',
        notes: 'Participating in international exchange program.',
      ),
      Student(
        id: 'STU-1006',
        name: 'David Kim',
        email: 'david.k@bci.edu',
        phone: '+1 (555) 654-9870',
        department: 'Computer Science',
        status: 'Graduated',
        enrolledDate: now.subtract(const Duration(days: 500)),
        avatarColorHex: '8B5CF6',
        notes: 'Graduated with Magna Cum Laude.',
      ),
    ];
  }

  @override
  List<Course> getInitialCourses() {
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

  @override
  List<Enrolment> getInitialEnrolments() {
    final now = DateTime.now();
    return [
      Enrolment(
        id: 'ENR-5001',
        studentId: 'STU-1001',
        courseId: 'CRS-101',
        enrolledDate: now.subtract(const Duration(days: 30)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5002',
        studentId: 'STU-1001',
        courseId: 'CRS-102',
        enrolledDate: now.subtract(const Duration(days: 28)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5003',
        studentId: 'STU-1002',
        courseId: 'CRS-103',
        enrolledDate: now.subtract(const Duration(days: 25)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5004',
        studentId: 'STU-1003',
        courseId: 'CRS-105',
        enrolledDate: now.subtract(const Duration(days: 20)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5005',
        studentId: 'STU-1004',
        courseId: 'CRS-102',
        enrolledDate: now.subtract(const Duration(days: 15)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5006',
        studentId: 'STU-1004',
        courseId: 'CRS-101',
        enrolledDate: now.subtract(const Duration(days: 12)),
        status: 'Active',
      ),
      Enrolment(
        id: 'ENR-5007',
        studentId: 'STU-1005',
        courseId: 'CRS-104',
        enrolledDate: now.subtract(const Duration(days: 40)),
        status: 'Active',
      ),
    ];
  }
}

import '../core/interfaces/role_capabilities.dart';

class StudentRole implements StudentRecordViewer, CourseRecordViewer, AttendanceViewer {
  @override
  String viewStudents() => 'Student: Viewed personal student profile details.';

  @override
  String viewCourses() => 'Student: Viewed registered course schedule & materials.';

  @override
  String viewAttendance() => 'Student: Viewed personal module attendance record (92%).';
}

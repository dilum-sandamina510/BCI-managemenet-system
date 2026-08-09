import '../core/interfaces/role_capabilities.dart';

class LecturerRole implements StudentRecordViewer, CourseRecordViewer, AttendanceViewer, AttendanceMarker {
  @override
  String viewStudents() => 'Lecturer: Viewed enrolled student roster for assigned modules.';

  @override
  String viewCourses() => 'Lecturer: Viewed assigned teaching schedule & course topics.';

  @override
  String viewAttendance() => 'Lecturer: Viewed class attendance summaries.';

  @override
  String markAttendance() => 'Lecturer: Marked daily attendance for CS-301 lecture session.';
}

import '../core/interfaces/role_capabilities.dart';

class AdministratorRole implements StudentRecordViewer, StudentRecordEditor, CourseRecordViewer, CourseRecordEditor, AttendanceViewer, AttendanceMarker, AttendanceExporter {
  @override
  String viewStudents() => 'Administrator: Viewed complete student database.';

  @override
  String addOrEditStudent() => 'Administrator: Executed Student Add/Edit/Delete administration.';

  @override
  String viewCourses() => 'Administrator: Viewed institutional course catalog.';

  @override
  String addOrEditCourse() => 'Administrator: Executed Course Add/Edit/Delete administration.';

  @override
  String viewAttendance() => 'Administrator: Viewed campus-wide attendance logs.';

  @override
  String markAttendance() => 'Administrator: Overrode/corrected attendance record for student.';

  @override
  String exportAttendance() => 'Administrator: Exported official institutional attendance CSV report.';
}
